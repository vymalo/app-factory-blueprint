# Repository Guidelines (`app-factory-blueprint`)

This repository is the container-only starter monorepo for the App Factory pipeline (`ADR 0073`), compatible with the model-pinned coding fleet (`adam-architect`, `adam-coder-fast`, `adam-coder-light`).

## Architecture & Pinned Stack

- **Schema-first single source of truth**: `schema/app.cstack` defines models, `@allow` authorization rules, `auth Principal`, and RPC procedures. Wire contracts are locked in `s.contracts.lock`.
- **CrateStack `0.20.4`**: Always enforce `CRATESTACK_REQUIRE_VERSION=0.20.4`.
- **Rust Backend (`apps/server/`)**:
  - `cratestack-pg = "=0.20.4"` + `cratestack-service = "=0.20.4"`, mounting `CodecSet::new(CborCodec, JsonCodec)` so both Fespalier CBOR clients and REST JSON callers work seamlessly.
  - `authkestra = "0.15.3"` with `default-features = false`, features `["axum", "engine", "resource", "rustls-no-provider"]`, paired with `rustls = { version = "0.23", default-features = false, features = ["ring", "std", "tls12"] }` and `rustls::crypto::ring::default_provider().install_default()` at startup. `deny.toml` bans `aws-lc-rs`, `aws-lc-sys`, `openssl`, and `openssl-sys`.
  - JWT verification uses `ValidationConfig`, `Jwks`, `JwtStrategy`, and `Guard<Claims>` with `map_resource_refusal` mapping missing/unknown `kid` to `401` and upstream JWKS HTTP errors to `503`.
  - **Post-auth `Idempotency-Key`**: Captured in `AppAuthProvider::authenticate` *only after* JWT verification succeeds, and enforced via `execute_idempotent` inside CrateStack procedures (never via an outer pre-auth layer).
  - **Startup migrations & probes**: Postgres connection + `cratestack::apply_pending` run before `TcpListener::bind`. Exposes `GET /healthz` (`200 ok`) and `GET /readyz` (`SELECT 1` + JWKS readiness), plus native `--healthcheck <URL>` CLI probe for `distroless:nonroot`.
- **Mobile App (`apps/mobile/`)**:
  - Fespalier `v0.26.0` (`fsp 0.26.0`, Flutter `3.44.4`, Dart `3.12.2`).
  - Generated Dart client lives at `apps/mobile/lib/generated` via:
    `cratestack generate-dart --schema schema/app.cstack --out apps/mobile/lib/generated --library-name app_client --preset fespalier --fespalier-ref v0.26.0 --run-build-runner`
  - CI workflows using `vymalo/flutter-tools` must always pass explicit `project-dir: apps/mobile` (except `play-submit`, which takes `aab`).
- **Container-Only Runtime (`deploy/compose/`)**:
  - Multi-stage `cargo-chef` -> `gcr.io/distroless/cc-debian12:nonroot` (`USER 65532:65532`) server `apps/server/Dockerfile`.
  - `deploy/compose/compose.yaml`: `postgres:17-alpine`, `app-server` (`/readyz` healthcheck), and `caddy:2-alpine` (`depends_on: app-server: condition: service_healthy`) with `Caddyfile` HTTPS reverse proxy.
- **Vendored Agent Skills**: `.agents/skills/` vendors the pinned `authkestra`, `cratestack`, and `fespalier` skill packs.

## Pre-PR Verification Commands

Run all checks before opening or updating a PR:

```bash
# 1. Schema, contract lock, diff, and Dart SDK drift check
export CRATESTACK_REQUIRE_VERSION=0.20.4
cratestack check --schema schema/app.cstack
cratestack contract check --schema schema/app.cstack --lock s.contracts.lock
cratestack diff schema/app.cstack schema/app.cstack
cratestack generate-dart --schema schema/app.cstack --out apps/mobile/lib/generated --library-name app_client --preset fespalier --fespalier-ref v0.26.0 --check

# 2. Mobile Fespalier & Flutter checks
(cd apps/mobile && flutter pub get && fsp check && flutter test)

# 3. Rust server checks
(cd apps/server && \
  CARGO_BUILD_JOBS=2 CARGO_INCREMENTAL=0 CARGO_PROFILE_DEV_DEBUG=0 cargo fmt --check && \
  CARGO_BUILD_JOBS=2 CARGO_INCREMENTAL=0 CARGO_PROFILE_DEV_DEBUG=0 cargo clippy --all-targets -- -D warnings && \
  CARGO_BUILD_JOBS=2 CARGO_INCREMENTAL=0 CARGO_PROFILE_DEV_DEBUG=0 cargo test --locked && \
  cargo deny check)

# 4. OCI & Compose validation
docker compose -f deploy/compose/compose.yaml config -q
docker build -f apps/server/Dockerfile -t app-server:verify .
```
