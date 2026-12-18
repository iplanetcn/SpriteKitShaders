# Acceptance 002 — Testable leaf hit zone

## Functional

- [x] Radius remains `160` (water-local units).
- [x] Points with distance `< 160` are accepted; distance `== 160` and beyond are rejected.
- [x] `mouseDown` uses the shared helper (no duplicated magic number).

## Verification

- [x] `./scripts/agent_run.sh --task 002 ./scripts/verify.sh` exits 0
- [x] `./scripts/review.sh` reports no blocking findings

## Documentation

- [x] Spec folder under `specs/002-leaf-hit-zone/`
- [x] Glossary mentions leaf hit zone

