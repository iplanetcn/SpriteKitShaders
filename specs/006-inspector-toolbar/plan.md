# Plan 006 — Toolbar inspector toggle

## Approach

1. Lift `@State` for `showInspector` and `fireworksConfig` into `ContentView`.
2. Attach `.toolbar` with a toggle button (`sidebar.trailing` SF Symbol) and `.inspector(isPresented:)`.
3. Add `FireworksInspectorView` form bound to `FireworksConfig`.
4. Pass config into `FireworksScene` via `FireworksSceneView` without recreating the scene; scene reads live `config` on each launch.
5. Document ranges; unit-test any pure clamping helpers if introduced.

## Design notes

- Inspector symbol: `sidebar.trailing` (standard trailing inspector affordance).
- Gravity UI: expose positive “Gravity” magnitude; store as negative `gravityY`.
- Reset button restores `FireworksConfig.default`.

## Out of scope this iteration

- Per-destination inspector registry beyond fireworks + placeholder.
