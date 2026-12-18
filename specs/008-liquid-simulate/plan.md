# Plan 008 — LiquidSimulate interactive cups

## Approach

1. Add `LiquidConfig` (Equatable) with defaults and inspector-facing parameters; add pure `LiquidPhysics` helpers for slosh damping, spill rate, pour eligibility, and fill transfer.
2. Add `liquidSurfaceShader.fsh` + `LiquidSurfaceShader` factory (per-instance uniforms: fill, wave amp/freq, surface offset, color, alpha, highlight).
3. Add `CupNode` (glass outline + shaded water sprite) and `LiquidSimulateScene` (two cups, drag/tilt input, `update` integration, splash emitters, pour transfer, fill sync callback).
4. Add `LiquidSimulateSceneView` + `LiquidInspectorView`; extend `DemoDestination` / `ContentView` inspector switch.
5. Unit-test physics helpers; update `ARCHITECTURE.md` / `GLOSSARY.md`; verify via agent harness.

## Design notes

- **Sidebar title**: `liquid-simulate` (raw value == title).
- **Interaction**: primary drag translates; **Option (⌥) + horizontal drag** adjusts `zRotation` (tilt). Release keeps tilt until next Option-drag.
- **Slosh**: on each frame, horizontal acceleration (from position delta) and tilt feed `surfaceOffset` / `surfaceVelocity`; viscosity damps velocity.
- **Overflow**: when `|tilt| > overflowThreshold` and fill > 0, spill amount = `f(pourSpeed, excessAngle, fill, viscosity)`; if peer cup is within pour radius and in the tip direction, add to peer; else lose as splash droplets.
- **Inspector sync**: `onChange(of: config)` updates visuals always; fill levels applied when left/right fill fields change. Scene `onFillLevelsChanged` writes back during pour.
- **Public scene API**: `LiquidSimulateScene.makeDemoScene`, `applyConfig(_:)`, fill callback.

## Out of scope this iteration

- Multi-cup chains, temperature, mixing colors between poured volumes beyond shared config color.
- iOS-only touch APIs.
