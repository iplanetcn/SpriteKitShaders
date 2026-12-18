# Plan 001 — Seeded Deterministic Random

## Approach

1. Extend `Random` with `seed(_ value: Int)` that calls `srand48(value)`.
2. Keep parameterless `seed()` as time-based wrapper.
3. Add `SpriteKitShadersTests` target with `@testable import SpriteKitShaders`.
4. Add scripts + CI so verify is deterministic for agents.

## Design notes

- API stays a simple `struct`/`enum` namespace (no instance RNG yet) to minimize call-site churn.
- Tests re-seed before sampling sequences.

## Out of scope this iteration

- Dependency injection of RNG into `PoolScene`.
- UI seed field.
