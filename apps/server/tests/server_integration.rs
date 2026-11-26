use axum::body::{Body, to_bytes};
use axum::http::{Request, StatusCode};
use chrono::Utc;
use cratestack::sqlx::PgPool;
use cratestack::{PgPoolConfig, Value};
use jsonwebtoken::{Algorithm, EncodingKey, Header, encode};
use rsa::RsaPrivateKey;
use rsa::pkcs8::EncodePrivateKey;
use rsa::traits::PublicKeyParts;
use serde::Serialize;
use tokio::sync::Mutex;
use tower::util::ServiceExt;
use uuid::Uuid;
use wiremock::matchers::{method, path};
use wiremock::{Mock, MockServer, ResponseTemplate};

use app_server::auth::{AppAuthProvider, AuthSettings};
use app_server::idempotency::{STALE_IN_PROGRESS_LEASE_SECS, execute_idempotent};
use app_server::install_rustls_ring_provider;
use app_server::migrations::load_postgres_migrations;
use app_server::router::build_app_router;

static DB_LOCK: std::sync::LazyLock<Mutex<()>> = std::sync::LazyLock::new(|| Mutex::new(()));

#[derive(Serialize)]
struct TestJwtClaims {
    iss: String,
    sub: String,
    aud: String,
    exp: usize,
    iat: usize,
    email: String,
    roles: Vec<String>,
}

struct TestKeypair {
    kid: String,
    encoding_key: EncodingKey,
    jwks_json: serde_json::Value,
}

impl TestKeypair {
    fn generate() -> Self {
        use base64::Engine as _;
        let mut rng = rsa::rand_core::OsRng;
        let priv_key = RsaPrivateKey::new(&mut rng, 2048).expect("generate RSA key");
        let pub_key = priv_key.to_public_key();
        let pem = priv_key
            .to_pkcs8_pem(rsa::pkcs8::LineEnding::LF)
            .expect("pkcs8 pem");
        let encoding_key =
            EncodingKey::from_rsa_pem(pem.as_bytes()).expect("encoding key from pem");

        let n = base64::engine::general_purpose::URL_SAFE_NO_PAD.encode(pub_key.n().to_bytes_be());
        let e = base64::engine::general_purpose::URL_SAFE_NO_PAD.encode(pub_key.e().to_bytes_be());
        let kid = "blueprint-kid-1".to_owned();
        let jwks_json = serde_json::json!({
            "keys": [{
                "kty": "RSA",
                "use": "sig",
                "alg": "RS256",
                "kid": kid,
                "n": n,
                "e": e
            }]
        });

        Self {
            kid,
            encoding_key,
            jwks_json,
        }
    }

    fn sign(
        &self,
        iss: &str,
        aud: &str,
        sub: &str,
        roles: Vec<&str>,
        exp_offset_secs: i64,
    ) -> String {
        self.sign_with_kid(iss, aud, sub, roles, exp_offset_secs, Some(&self.kid))
    }

    fn sign_with_kid(
        &self,
        iss: &str,
        aud: &str,
        sub: &str,
        roles: Vec<&str>,
        exp_offset_secs: i64,
        kid: Option<&str>,
    ) -> String {
        let now = Utc::now().timestamp();
        let mut header = Header::new(Algorithm::RS256);
        header.kid = kid.map(ToOwned::to_owned);
        let claims = TestJwtClaims {
            iss: iss.to_owned(),
            sub: sub.to_owned(),
            aud: aud.to_owned(),
            exp: (now + exp_offset_secs).max(0) as usize,
            iat: now as usize,
            email: format!("{sub}@example.com"),
            roles: roles.into_iter().map(ToOwned::to_owned).collect(),
        };
        encode(&header, &claims, &self.encoding_key).expect("encode JWT")
    }

    fn static_jwks(&self) -> authkestra::resource::jwt::Jwks {
        serde_json::from_value(self.jwks_json.clone()).expect("deserialize static JWKS")
    }
}

async fn connect_test_pg() -> Option<PgPool> {
    let Ok(url) = std::env::var("DATABASE_URL") else {
        if std::env::var("APP_SERVER_REQUIRE_DB").as_deref() == Ok("1") {
            panic!("APP_SERVER_REQUIRE_DB=1 is set but DATABASE_URL is missing");
        }
        eprintln!("skipping Postgres integration test: DATABASE_URL not set");
        return None;
    };

    let pool = PgPoolConfig::from_url(&url)
        .expect("valid DATABASE_URL")
        .connect()
        .await
        .expect("connect to Postgres");

    cratestack::sqlx::query(
        "DROP TABLE IF EXISTS post_auth_idempotency, app_items, cratestack_migrations CASCADE",
    )
    .execute(&pool)
    .await
    .expect("reset schema");

    let migrations = load_postgres_migrations().expect("load migrations");
    cratestack::apply_pending(&pool, &migrations)
        .await
        .expect("apply migrations");

    Some(pool)
}

async fn send_json(
    app: &axum::Router,
    method: &str,
    uri: &str,
    token: Option<&str>,
    idempotency_key: Option<&str>,
    body: Option<serde_json::Value>,
) -> (StatusCode, serde_json::Value) {
    let mut builder = Request::builder().method(method).uri(uri);
    if let Some(tok) = token {
        builder = builder.header("authorization", format!("Bearer {tok}"));
    }
    if let Some(key) = idempotency_key {
        builder = builder.header("idempotency-key", key);
    }
    let body_bytes = match body {
        Some(v) => {
            builder = builder.header("content-type", "application/json");
            Body::from(serde_json::to_vec(&v).unwrap())
        }
        None => Body::empty(),
    };
    let req = builder
        .header("accept", "application/json")
        .body(body_bytes)
        .unwrap();
    let resp = app.clone().oneshot(req).await.unwrap();
    let status = resp.status();
    let bytes = to_bytes(resp.into_body(), 2 * 1024 * 1024).await.unwrap();
    let json = if bytes.is_empty() {
        serde_json::Value::Null
    } else {
        serde_json::from_slice(&bytes).unwrap_or_else(|_| {
            serde_json::Value::String(String::from_utf8_lossy(&bytes).into_owned())
        })
    };
    (status, json)
}

#[tokio::test]
async fn auth_provider_enforces_jwt_claims_and_post_auth_idempotency_key() {
    install_rustls_ring_provider();
    let keys = TestKeypair::generate();
    let mock_server = MockServer::start().await;
    Mock::given(method("GET"))
        .and(path("/jwks"))
        .respond_with(ResponseTemplate::new(200).set_body_json(&keys.jwks_json))
        .mount(&mock_server)
        .await;

    let jwks_url = format!("{}/jwks", mock_server.uri());
    let auth = AppAuthProvider::from_settings(AuthSettings {
        issuer: Some("https://auth.example.test".to_owned()),
        jwks_url: Some(jwks_url),
        static_jwks: None,
        audiences: vec!["blueprint-app".to_owned()],
        require_kid: true,
        leeway_secs: 0,
    })
    .expect("auth provider");

    // 1. Missing token -> 401 BEFORE inspecting Idempotency-Key (even an invalid empty one)
    let extensions = http::Extensions::new();
    let mut bad_idem_headers = http::HeaderMap::new();
    bad_idem_headers.insert("idempotency-key", "".parse().unwrap());
    let req = cratestack::RequestContext {
        method: "POST",
        path: "/$procs/createItem",
        query: None,
        headers: &bad_idem_headers,
        body: &[],
        extensions: &extensions,
    };
    let err = cratestack::AuthProvider::authenticate(&auth, &req)
        .await
        .expect_err("unauthenticated request must fail");
    assert_eq!(err.status_code(), StatusCode::UNAUTHORIZED);

    // 2. Valid JWT + valid Idempotency-Key -> extracts sub, roles, email, idempotency_key
    let token = keys.sign(
        "https://auth.example.test",
        "blueprint-app",
        "user-123",
        vec!["member"],
        300,
    );
    let mut headers = http::HeaderMap::new();
    headers.insert("authorization", format!("Bearer {token}").parse().unwrap());
    headers.insert("idempotency-key", "idem-001".parse().unwrap());
    let req = cratestack::RequestContext {
        method: "POST",
        path: "/$procs/createItem",
        query: None,
        headers: &headers,
        body: &[],
        extensions: &extensions,
    };
    let ctx = cratestack::AuthProvider::authenticate(&auth, &req)
        .await
        .expect("valid JWT must authenticate");
    assert_eq!(ctx.subject().as_deref(), Some("user-123"));
    assert_eq!(
        ctx.auth_field("idempotency_key"),
        Some(&Value::String("idem-001".to_owned()))
    );

    // 3. Authenticated caller with invalid empty Idempotency-Key -> 400 Bad Request
    let mut auth_bad_idem = http::HeaderMap::new();
    auth_bad_idem.insert("authorization", format!("Bearer {token}").parse().unwrap());
    auth_bad_idem.insert("idempotency-key", "".parse().unwrap());
    let req = cratestack::RequestContext {
        method: "POST",
        path: "/$procs/createItem",
        query: None,
        headers: &auth_bad_idem,
        body: &[],
        extensions: &extensions,
    };
    let err = cratestack::AuthProvider::authenticate(&auth, &req)
        .await
        .expect_err("empty Idempotency-Key post-auth must fail with 400");
    assert_eq!(err.status_code(), StatusCode::BAD_REQUEST);

    // 4. Expired token -> 401
    let expired = keys.sign(
        "https://auth.example.test",
        "blueprint-app",
        "user-123",
        vec!["member"],
        -300,
    );
    let mut exp_headers = http::HeaderMap::new();
    exp_headers.insert(
        "authorization",
        format!("Bearer {expired}").parse().unwrap(),
    );
    let req = cratestack::RequestContext {
        method: "POST",
        path: "/$procs/createItem",
        query: None,
        headers: &exp_headers,
        body: &[],
        extensions: &extensions,
    };
    let err = cratestack::AuthProvider::authenticate(&auth, &req)
        .await
        .expect_err("expired JWT must fail");
    assert_eq!(err.status_code(), StatusCode::UNAUTHORIZED);

    // 5. Missing kid & unknown kid -> 401
    let no_kid = keys.sign_with_kid(
        "https://auth.example.test",
        "blueprint-app",
        "user-123",
        vec!["member"],
        300,
        None,
    );
    let mut no_kid_headers = http::HeaderMap::new();
    no_kid_headers.insert("authorization", format!("Bearer {no_kid}").parse().unwrap());
    let req = cratestack::RequestContext {
        method: "POST",
        path: "/$procs/createItem",
        query: None,
        headers: &no_kid_headers,
        body: &[],
        extensions: &extensions,
    };
    let err = cratestack::AuthProvider::authenticate(&auth, &req)
        .await
        .expect_err("missing kid must fail");
    assert_eq!(err.status_code(), StatusCode::UNAUTHORIZED);

    let unknown_kid = keys.sign_with_kid(
        "https://auth.example.test",
        "blueprint-app",
        "user-123",
        vec!["member"],
        300,
        Some("unknown-kid"),
    );
    let mut unknown_kid_headers = http::HeaderMap::new();
    unknown_kid_headers.insert(
        "authorization",
        format!("Bearer {unknown_kid}").parse().unwrap(),
    );
    let req = cratestack::RequestContext {
        method: "POST",
        path: "/$procs/createItem",
        query: None,
        headers: &unknown_kid_headers,
        body: &[],
        extensions: &extensions,
    };
    let err = cratestack::AuthProvider::authenticate(&auth, &req)
        .await
        .expect_err("unknown kid must fail");
    assert_eq!(err.status_code(), StatusCode::UNAUTHORIZED);

    // 6. Wrong audience -> 401
    let wrong_aud = keys.sign(
        "https://auth.example.test",
        "other-service",
        "user-123",
        vec!["member"],
        300,
    );
    let mut wrong_aud_headers = http::HeaderMap::new();
    wrong_aud_headers.insert(
        "authorization",
        format!("Bearer {wrong_aud}").parse().unwrap(),
    );
    let req = cratestack::RequestContext {
        method: "POST",
        path: "/$procs/createItem",
        query: None,
        headers: &wrong_aud_headers,
        body: &[],
        extensions: &extensions,
    };
    let err = cratestack::AuthProvider::authenticate(&auth, &req)
        .await
        .expect_err("wrong audience must fail");
    assert_eq!(err.status_code(), StatusCode::UNAUTHORIZED);
}

#[tokio::test]
async fn auth_provider_check_readiness_and_unreachable_jwks_fail_closed() {
    install_rustls_ring_provider();
    let keys = TestKeypair::generate();
    let unreachable = AppAuthProvider::from_settings(AuthSettings {
        issuer: Some("https://auth.example.test".to_owned()),
        jwks_url: Some("http://127.0.0.1:9/jwks".to_owned()),
        static_jwks: None,
        audiences: vec!["blueprint-app".to_owned()],
        require_kid: true,
        leeway_secs: 0,
    })
    .expect("auth provider");

    assert!(unreachable.check_readiness().await.is_err());

    let token = keys.sign(
        "https://auth.example.test",
        "blueprint-app",
        "user-123",
        vec!["member"],
        300,
    );
    let extensions = http::Extensions::new();
    let mut headers = http::HeaderMap::new();
    headers.insert("authorization", format!("Bearer {token}").parse().unwrap());
    let req = cratestack::RequestContext {
        method: "POST",
        path: "/$procs/createItem",
        query: None,
        headers: &headers,
        body: &[],
        extensions: &extensions,
    };
    let err = cratestack::AuthProvider::authenticate(&unreachable, &req)
        .await
        .expect_err("unreachable JWKS must fail with 503");
    assert_eq!(err.status_code(), StatusCode::SERVICE_UNAVAILABLE);

    let mock_server = MockServer::start().await;
    Mock::given(method("GET"))
        .and(path("/jwks"))
        .respond_with(ResponseTemplate::new(200).set_body_json(&keys.jwks_json))
        .mount(&mock_server)
        .await;

    let reachable = AppAuthProvider::from_settings(AuthSettings {
        issuer: Some("https://auth.example.test".to_owned()),
        jwks_url: Some(format!("{}/jwks", mock_server.uri())),
        static_jwks: None,
        audiences: vec!["blueprint-app".to_owned()],
        require_kid: true,
        leeway_secs: 0,
    })
    .expect("auth provider");
    reachable
        .check_readiness()
        .await
        .expect("reachable JWKS must pass readiness check");
}

#[tokio::test]
async fn postgres_end_to_end_crud_health_readyz_and_post_auth_idempotency() {
    let _guard = DB_LOCK.lock().await;
    let Some(pool) = connect_test_pg().await else {
        return;
    };
    install_rustls_ring_provider();

    let keys = TestKeypair::generate();
    let auth = AppAuthProvider::from_settings(AuthSettings {
        issuer: Some("https://auth.example.test".to_owned()),
        jwks_url: None,
        static_jwks: Some(keys.static_jwks()),
        audiences: vec!["blueprint-app".to_owned()],
        require_kid: true,
        leeway_secs: 30,
    })
    .expect("static jwks auth");

    let app = build_app_router(pool.clone(), auth);

    // /healthz & /readyz
    let (status, _) = send_json(&app, "GET", "/healthz", None, None, None).await;
    assert_eq!(status, StatusCode::OK);
    let (status, _) = send_json(&app, "GET", "/readyz", None, None, None).await;
    assert_eq!(status, StatusCode::OK);

    // Unauthenticated call -> 401
    let (status, _) = send_json(
        &app,
        "POST",
        "/$procs/createItem",
        None,
        Some("idem-unauth"),
        Some(serde_json::json!({ "args": { "title": "Should fail" } })),
    )
    .await;
    assert_eq!(status, StatusCode::UNAUTHORIZED);

    let alice_tok = keys.sign(
        "https://auth.example.test",
        "blueprint-app",
        "alice",
        vec!["member"],
        300,
    );
    let bob_tok = keys.sign(
        "https://auth.example.test",
        "blueprint-app",
        "bob",
        vec!["member"],
        300,
    );

    // Alice creates item with Idempotency-Key -> 200
    let (status, created_1) = send_json(
        &app,
        "POST",
        "/$procs/createItem",
        Some(&alice_tok),
        Some("create-item-key-1"),
        Some(serde_json::json!({
            "args": { "title": "First Item", "notes": "hello" }
        })),
    )
    .await;
    assert_eq!(status, StatusCode::OK, "createItem failed: {created_1}");
    let item_id: Uuid = serde_json::from_value(created_1["id"].clone()).unwrap();

    // Replay same key & payload as Alice -> returns exact same item ID
    let (status, created_replay) = send_json(
        &app,
        "POST",
        "/$procs/createItem",
        Some(&alice_tok),
        Some("create-item-key-1"),
        Some(serde_json::json!({
            "args": { "title": "First Item", "notes": "hello" }
        })),
    )
    .await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(created_replay["id"], created_1["id"]);

    // Replay same key with different payload as Alice -> 422 Validation conflict
    let (status, _) = send_json(
        &app,
        "POST",
        "/$procs/createItem",
        Some(&alice_tok),
        Some("create-item-key-1"),
        Some(serde_json::json!({
            "args": { "title": "Mutated Title", "notes": "hello" }
        })),
    )
    .await;
    assert_eq!(status, StatusCode::UNPROCESSABLE_ENTITY);

    // Bob uses the exact same Idempotency-Key -> isolated per subject, succeeds with new item
    let (status, bob_created) = send_json(
        &app,
        "POST",
        "/$procs/createItem",
        Some(&bob_tok),
        Some("create-item-key-1"),
        Some(serde_json::json!({
            "args": { "title": "First Item", "notes": "hello" }
        })),
    )
    .await;
    assert_eq!(status, StatusCode::OK);
    assert_ne!(bob_created["id"], created_1["id"]);

    // Bob cannot read or update Alice's item -> row-level @@allow("read") yields 404 NotFound
    let (status, _) = send_json(
        &app,
        "POST",
        "/$procs/updateItem",
        Some(&bob_tok),
        None,
        Some(serde_json::json!({
            "args": { "id": item_id, "title": "Hijacked" }
        })),
    )
    .await;
    assert_eq!(status, StatusCode::NOT_FOUND);

    // Alice updates and archives her item
    let (status, updated) = send_json(
        &app,
        "POST",
        "/$procs/updateItem",
        Some(&alice_tok),
        None,
        Some(serde_json::json!({
            "args": { "id": item_id, "status": "archived" }
        })),
    )
    .await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(updated["status"], "archived");

    // Alice lists her items
    let (status, listed) = send_json(
        &app,
        "POST",
        "/$procs/listItems",
        Some(&alice_tok),
        None,
        Some(serde_json::json!({ "args": { "status": "archived" } })),
    )
    .await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(listed.as_array().map(Vec::len), Some(1));

    // Alice deletes her item
    let (status, deleted) = send_json(
        &app,
        "POST",
        "/$procs/deleteItem",
        Some(&alice_tok),
        None,
        Some(serde_json::json!({ "args": { "id": item_id } })),
    )
    .await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(deleted["deleted"], true);
}

#[tokio::test]
async fn postgres_idempotency_stale_in_progress_lock_recovery() {
    let _guard = DB_LOCK.lock().await;
    let Some(pool) = connect_test_pg().await else {
        return;
    };
    install_rustls_ring_provider();

    let keys = TestKeypair::generate();
    let auth = AppAuthProvider::from_settings(AuthSettings {
        issuer: Some("https://auth.example.test".to_owned()),
        jwks_url: None,
        static_jwks: Some(keys.static_jwks()),
        audiences: vec!["blueprint-app".to_owned()],
        require_kid: true,
        leeway_secs: 30,
    })
    .expect("static jwks auth");
    let app = build_app_router(pool.clone(), auth);

    let alice_tok = keys.sign(
        "https://auth.example.test",
        "blueprint-app",
        "alice",
        vec!["member"],
        300,
    );

    #[derive(Serialize)]
    struct CreateItemPayload {
        title: String,
        notes: Option<String>,
    }

    let payload = CreateItemPayload {
        title: "Recovered Item".to_owned(),
        notes: Some("from stale lock".to_owned()),
    };
    let idem_key = "stale-lock-key-1";

    // Simulate an in-flight request held open in another task, then aborted mid-flight (SIGKILL/OOM).
    let ctx = cratestack::CratestackContext::builder("alice".to_owned())
        .claim("idempotency_key", Value::String(idem_key.to_owned()))
        .build();
    let entered = std::sync::Arc::new(tokio::sync::Notify::new());
    let release = std::sync::Arc::new(tokio::sync::Notify::new());
    let entered_task = entered.clone();
    let release_task = release.clone();
    let pool_task = pool.clone();

    let handle = tokio::spawn(async move {
        let _ = execute_idempotent(&pool_task, &ctx, "createItem", &payload, || async move {
            entered_task.notify_one();
            release_task.notified().await;
            Ok::<serde_json::Value, cratestack::CratestackError>(serde_json::json!({}))
        })
        .await;
    });

    entered.notified().await;

    // 1. Active 'in_progress' lock within lease -> 409 Conflict
    let (status, body) = send_json(
        &app,
        "POST",
        "/$procs/createItem",
        Some(&alice_tok),
        Some(idem_key),
        Some(serde_json::json!({
            "args": { "title": "Recovered Item", "notes": "from stale lock" }
        })),
    )
    .await;
    assert_eq!(
        status,
        StatusCode::CONFLICT,
        "active in-progress lock must return 409: {body}"
    );

    // Abort the in-flight task without running Err cleanup, leaving a genuine 'in_progress' row.
    handle.abort();
    let _ = handle.await;

    // 2. Freshly orphaned 'in_progress' row (still within lease) -> 409 Conflict
    let (status, _) = send_json(
        &app,
        "POST",
        "/$procs/createItem",
        Some(&alice_tok),
        Some(idem_key),
        Some(serde_json::json!({
            "args": { "title": "Recovered Item", "notes": "from stale lock" }
        })),
    )
    .await;
    assert_eq!(status, StatusCode::CONFLICT);

    // 3. Backdate updated_at past STALE_IN_PROGRESS_LEASE_SECS to simulate expired lease.
    cratestack::sqlx::query(
        "UPDATE post_auth_idempotency \
         SET updated_at = now() - make_interval(secs => $1) \
         WHERE subject = 'alice' AND op = 'createItem' AND idempotency_key = $2",
    )
    .bind((STALE_IN_PROGRESS_LEASE_SECS + 10) as f64)
    .bind(idem_key)
    .execute(&pool)
    .await
    .expect("backdate updated_at");

    // 4. Stale lock with DIFFERENT request payload -> still 422 Validation conflict (never reclaimed!)
    let (status, _) = send_json(
        &app,
        "POST",
        "/$procs/createItem",
        Some(&alice_tok),
        Some(idem_key),
        Some(serde_json::json!({
            "args": { "title": "Tampered Payload", "notes": "from stale lock" }
        })),
    )
    .await;
    assert_eq!(status, StatusCode::UNPROCESSABLE_ENTITY);

    // 5. Stale lock with MATCHING payload -> atomically reclaimed and completes cleanly (200 OK)
    let (status, reclaimed) = send_json(
        &app,
        "POST",
        "/$procs/createItem",
        Some(&alice_tok),
        Some(idem_key),
        Some(serde_json::json!({
            "args": { "title": "Recovered Item", "notes": "from stale lock" }
        })),
    )
    .await;
    assert_eq!(
        status,
        StatusCode::OK,
        "stale lock with matching hash must be reclaimed: {reclaimed}"
    );
    assert_eq!(reclaimed["title"], "Recovered Item");

    // 6. Replay after recovery returns the exact cached item ID
    let (status, replayed) = send_json(
        &app,
        "POST",
        "/$procs/createItem",
        Some(&alice_tok),
        Some(idem_key),
        Some(serde_json::json!({
            "args": { "title": "Recovered Item", "notes": "from stale lock" }
        })),
    )
    .await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(replayed["id"], reclaimed["id"]);
}
