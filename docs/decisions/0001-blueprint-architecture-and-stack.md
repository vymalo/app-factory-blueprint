# ADR 0001: Blueprint Architecture and Pinned Stack (ADR 0073)

- **Status**: Accepted
- **Date**: 2026-11-26
- **Context**: `ADR 0073` (`another-agentic-system/docs/decisions/0073-app-factory-board-and-model-selection.md`)

## Decision

`app-factory-blueprint` establishes the golden starter monorepo for the App Factory pipeline:

1. **Container-Only Runtime**: Services run exclusively as OCI containers managed by Docker Compose (`deploy/compose/compose.yaml`) with `postgres:17-alpine` and `caddy:2-alpine` HTTPS edge termination. There are no cluster orchestrator manifests or external operator dependencies.
2. **Schema-First Contract**: `schema/app.cstack` is the single source of truth for data models, authorization policies (`auth Principal`), and RPC procedures, compiled with CrateStack `0.20.4` (`CRATESTACK_REQUIRE_VERSION=0.20.4`).
3. **Pure-Rust Server (`apps/server/`)**: Built with `cratestack-pg = "=0.20.4"`, `cratestack-service = "=0.20.4"`, and `authkestra = "0.15.3"` (`rustls-no-provider` + `rustls` `ring` TLS provider; `deny.toml` forbids `aws-lc-rs`, `aws-lc-sys`, `openssl`, `openssl-sys`). Migrations are embedded via `include_dir!` and applied before binding the HTTP listener. Both `CborCodec` and `JsonCodec` are mounted via `CodecSet`.
4. **Fespalier Mobile App (`apps/mobile/`)**: Built with Fespalier `v0.26.0` (`fsp 0.26.0`, Flutter `3.44.4`) and a generated Dart SDK at `apps/mobile/lib/generated` produced via `cratestack generate-dart --schema schema/app.cstack --out apps/mobile/lib/generated --library-name app_client --preset fespalier --fespalier-ref v0.26.0`.
5. **Agent Tooling Compatibility**: Repository workflows and `.agents/skills/` support the model-pinned coding fleet (`adam-architect`, `adam-coder-fast`, `adam-coder-light`) defined in `ADR 0073`.

## Consequences

- Multi-stage `cargo-chef` builds produce a minimal `gcr.io/distroless/cc-debian12:nonroot` server image (`USER 65532:65532`) with a native `--healthcheck` probe for `/readyz`.
- CI enforces schema, contract lock, Dart client drift, Fespalier route checks, Rust lint/tests/advisories, and Compose validation on every PR.
