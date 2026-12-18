# Plan 002 — Testable leaf hit zone

## Approach

1. Add `PoolInteraction` (or equivalent) with `leafDropRadius` and `containsLeafDropPoint(_:)`.
2. Point `PoolScene.mouseDown` at that API.
3. Add XCTest coverage for distance and hit zone.
4. Prove Phase 2 harness: `agent_run` + `review.sh`.

## Design notes

- Prefer a small `enum` namespace in `Utilities` over bloating `PoolScene` with test-only surface, while still documenting the constant as pool interaction policy.

## Out of scope this iteration

- Visual debug overlay for the hit circle.
