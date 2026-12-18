# Spec 001 — Seeded Deterministic Random

## Summary

Make `Random` support explicit seeding so the same seed yields the same `between0And1()` sequence, enabling reproducible unit tests and future deterministic demos.

## Goals

- Preserve existing call sites: `Random.seed()` and `Random.between0And1()`.
- Add `Random.seed(_:)` with an integer seed.
- Same seed + same call count ⇒ identical `Float` sequence.
- Different seeds ⇒ sequences are not required to match.
- Unit tests cover determinism without launching the SpriteKit scene.

## Non-goals

- Cryptographic randomness.
- Thread-safe concurrent RNG across queues.
- Changing water-warp or leaf animation algorithms.
- Exposing seed controls in the UI (may be a later spec).

## Current behavior

- `Random.seed()` calls `srand48(Int(time(nil)))`.
- `Random.between0And1()` returns `Float(drand48())`.
- App launch seeds once in `SpriteKitShadersApp.init`.

## Constraints

- Stay on Foundation/Darwin `drand48` / `srand48` (no new dependencies).
- macOS 14+, Swift 5, existing module `SpriteKitShaders`.
- Do not break production launch behavior (time-based seed remains default).

## Risks

- Global `drand48` state is process-wide; tests must re-seed at the start of each case.
- Floating-point comparison in tests should use exact equality for identical `drand48` outputs (same platform).
