# Plan 003 — DemoConfig + easing tests

## Approach

1. Spec + architect lock names (`DemoConfig`, test cases).
2. Parallel:
   - Track A: add `DemoConfig`, point `ContentView` / `SpriteKitShadersApp` at it; remove duplicate `DemoWindow` if fully replaced.
   - Track B: add `SKActionEasingTests` without touching App sources.
3. QA: full `agent_run` + `review.sh` on integrated tree.
4. Evaluate with `evaluate.sh`.

## Design notes

- Prefer `enum DemoConfig` with `static let size` for namespace-style API.
- Keep `PoolScene.makeDemoScene` default size aligned via `DemoConfig.size`.
