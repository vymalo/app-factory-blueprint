# app-factory-blueprint

Container-only starter monorepo (`ADR 0073`) built with **CrateStack `0.20.4`**, **Authkestra `0.15.3`** (`rustls` + `ring`), **Fespalier `v0.26.0`**, **Docker Compose**, and **Caddy HTTPS**.

## Repository Layout

- `schema/app.cstack` & `s.contracts.lock` — Single-source-of-truth schema and locked wire contracts
- `apps/server/` — Rust CrateStack-PG + Authkestra API server (`cargo-chef` -> `distroless:nonroot`)
- `apps/mobile/` — Flutter + Fespalier `v0.26.0` mobile client with generated Dart SDK at `apps/mobile/lib/generated/`
- `deploy/compose/` — `compose.yaml`, `Caddyfile`, and `.env.example` (`postgres:17-alpine`, `app-server`, `caddy:2-alpine`)
- `.github/workflows/` — `pr-gate.yml` (`ubuntu-latest`) and `deploy.yml` (`ubuntu-latest` + `macos-15`)
- `docs/decisions/` — Architecture Decision Records (`ADR 0073` alignment)
- `.agents/skills/` & `AGENTS.md` — Vendored CrateStack, Authkestra, and Fespalier agent skills

## Quickstart (Compose)

```bash
cp deploy/compose/.env.example deploy/compose/.env
# Edit deploy/compose/.env with real secrets and OIDC issuer settings
docker compose -f deploy/compose/compose.yaml up -d --wait
```

## CI/CD Variables (`Deploy` workflow)

Configure optional repository variables in GitHub Actions to enable deployment targets on `main`:

- `DEPLOY_HOST` (plus `DEPLOY_USER`, `DEPLOY_PATH`, and secret `DEPLOY_SSH_KEY`) — triggers remote Docker Compose rollout
- `ENABLE_ANDROID_DEPLOY=true` — runs `android-play-internal` (`ubuntu-latest`)
- `ENABLE_IOS_DEPLOY=true` — runs `ios-testflight` (`macos-15`)

See `AGENTS.md` for full local verification and codegen commands.
