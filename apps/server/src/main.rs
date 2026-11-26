use std::io::{Read, Write};
use std::net::{TcpStream, ToSocketAddrs};
use std::time::Duration;

use app_server::auth::{AppAuthProvider, AuthSettings};
use app_server::config::AppConfig;
use app_server::install_rustls_ring_provider;
use app_server::migrations::connect_and_migrate;
use app_server::router::build_app_router;
use tracing_subscriber::EnvFilter;

fn run_healthcheck(url: &str) -> Result<(), String> {
    let rest = url
        .strip_prefix("http://")
        .ok_or_else(|| format!("--healthcheck only supports http:// URLs, got '{url}'"))?;
    let (host_port, path) = match rest.split_once('/') {
        Some((hp, p)) => (hp, format!("/{p}")),
        None => (rest, "/readyz".to_owned()),
    };
    let addr = host_port
        .to_socket_addrs()
        .map_err(|e| format!("failed to resolve '{host_port}': {e}"))?
        .next()
        .ok_or_else(|| format!("no socket address resolved for '{host_port}'"))?;

    let mut stream = TcpStream::connect_timeout(&addr, Duration::from_secs(3))
        .map_err(|e| format!("healthcheck connect failed: {e}"))?;
    let _ = stream.set_read_timeout(Some(Duration::from_secs(3)));
    let _ = stream.set_write_timeout(Some(Duration::from_secs(3)));

    let req = format!("GET {path} HTTP/1.1\r\nHost: {host_port}\r\nConnection: close\r\n\r\n");
    stream
        .write_all(req.as_bytes())
        .map_err(|e| format!("healthcheck write failed: {e}"))?;

    let mut buf = [0u8; 256];
    let n = stream
        .read(&mut buf)
        .map_err(|e| format!("healthcheck read failed: {e}"))?;
    let head = std::str::from_utf8(&buf[..n]).unwrap_or("");
    let status_line = head.lines().next().unwrap_or("");
    if status_line.starts_with("HTTP/1.1 200") || status_line.starts_with("HTTP/1.0 200") {
        Ok(())
    } else {
        Err(format!("healthcheck failed: '{status_line}'"))
    }
}

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let mut args = std::env::args().skip(1);
    if let Some(flag) = args.next()
        && flag == "--healthcheck"
    {
        let url = args
            .next()
            .unwrap_or_else(|| "http://127.0.0.1:8080/readyz".to_owned());
        if let Err(err) = run_healthcheck(&url) {
            eprintln!("{err}");
            std::process::exit(1);
        }
        return Ok(());
    }

    install_rustls_ring_provider();

    tracing_subscriber::fmt()
        .with_env_filter(
            EnvFilter::try_from_default_env().unwrap_or_else(|_| EnvFilter::new("info")),
        )
        .init();

    let cfg = AppConfig::from_env().map_err(|e| format!("configuration error: {e}"))?;

    // Run database connection & startup migrations BEFORE binding HTTP listener.
    let pool = connect_and_migrate(&cfg.database_url)
        .await
        .map_err(|e| format!("database startup failed: {e}"))?;

    let auth = AppAuthProvider::from_settings(AuthSettings {
        issuer: cfg.oidc_issuer.clone(),
        jwks_url: cfg.oidc_jwks_url.clone(),
        static_jwks: None,
        audiences: cfg.oidc_audiences.clone(),
        require_kid: cfg.oidc_require_kid,
        leeway_secs: 60,
    })
    .map_err(|e| format!("auth configuration failed: {e}"))?;

    let app = build_app_router(pool, auth);

    let listener = tokio::net::TcpListener::bind(cfg.listen_addr).await?;
    tracing::info!(addr = %cfg.listen_addr, "app-server listening");

    axum::serve(listener, app.into_make_service())
        .with_graceful_shutdown(shutdown_signal())
        .await?;

    Ok(())
}

async fn shutdown_signal() {
    let ctrl_c = async {
        let _ = tokio::signal::ctrl_c().await;
    };

    #[cfg(unix)]
    let terminate = async {
        if let Ok(mut sig) =
            tokio::signal::unix::signal(tokio::signal::unix::SignalKind::terminate())
        {
            sig.recv().await;
        }
    };

    #[cfg(not(unix))]
    let terminate = std::future::pending::<()>();

    tokio::select! {
        _ = ctrl_c => {},
        _ = terminate => {},
    }
    tracing::info!("shutdown signal received");
}
