# Spec 002 — Testable leaf hit zone

## Summary

Extract the leaf-drop hit test from a magic number in `mouseDown` into a named, unit-tested API so agents can verify interaction geometry without launching the scene.

## Goals

- Named constant for the water-local leaf drop radius (preserve current value `160`).
- Pure helper: given a point in water-local space, return whether a leaf should drop.
- Unit tests for inside / boundary / outside and for `CGPoint.distance`.
- `PoolScene.mouseDown` uses the helper (behavior unchanged).

## Non-goals

- Changing the radius value or click UX.
- Touch / trackpad gesture redesign.
- Injecting RNG or dependency injection into `PoolScene`.

## Constraints

- Keep helper free of `NSEvent` / view tree so XCTest can call it.
- No new dependencies.

## Risks

- Off-by-one at the exact radius boundary (`<` vs `<=`); preserve existing `<` semantics.
