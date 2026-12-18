# Acceptance 001 — Seeded Deterministic Random

## Functional

- [x] `Random.seed(42)` then N calls to `between0And1()` matches a second run after `Random.seed(42)` for the same N.
- [x] `Random.seed()` without arguments still compiles and is used at app launch.
- [x] Existing `PoolScene` / leaf / warp call sites compile unchanged.

## Verification

- [x] `./scripts/build.sh` succeeds.
- [x] `./scripts/test.sh` succeeds (includes determinism tests).
- [x] `./scripts/verify.sh` succeeds.

## Documentation

- [x] Spec folder complete under `specs/001-seeded-random/`.
- [x] Architecture glossary mentions seeded random.
