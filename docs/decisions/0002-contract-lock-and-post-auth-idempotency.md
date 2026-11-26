# ADR 0002: Contract Lock and Post-Auth Idempotency

- **Status**: Accepted
- **Date**: 2026-11-26
- **Context**: `ADR 0073` & `E1-T2`

## Decision

1. **Contract Lock (`s.contracts.lock`)**: Every wire-breaking schema change must be detected before merge via `cratestack contract check --schema schema/app.cstack --lock s.contracts.lock` and `cratestack diff`.
2. **Post-Auth `Idempotency-Key`**:
   - Unauthenticated requests MUST be rejected (`401 Unauthorized`) before inspecting `Idempotency-Key`, preventing unauthenticated cache poisoning or key validation probes.
   - `AppAuthProvider::authenticate` extracts and validates `Idempotency-Key` only after `authkestra` JWT verification succeeds, attaching it to `CratestackContext`.
   - Mutating procedures invoke `execute_idempotent`, persisting `(subject, op, idempotency_key)` and a SHA-256 canonical argument digest in `post_auth_idempotency` (returning `422` on payload mismatch and `409` on concurrent in-flight execution).

## Consequences

- No outer pre-auth idempotency middleware is permitted.
- Retrying failed network requests from mobile Fespalier clients is safe and strictly scoped per authenticated principal.
