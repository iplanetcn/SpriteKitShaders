# Spec 005 — Reusable fireworks particle effect

## Summary

Add a reusable SpriteKit fireworks effect (launch → multicolor burst → gravity fall → flicker/fade → cleanup) and expose it via a Sidebar destination titled `fireworks`.

## Goals

- Provide a reusable fireworks collaborator that can be triggered repeatedly from a scene without leaking nodes.
- Visual phases: rocket ascent with trail, radial multicolor explosion, gravity pull-down, brightness flicker, alpha fade-out.
- Document / encode key `SKEmitterNode` parameters, random color & direction selection, trigger timing, and end-of-life cleanup.
- Sidebar includes an entry whose title is exactly `fireworks`; selecting it shows a dedicated fireworks demo scene.
- Existing `water-shader` destination and `PoolScene` behavior remain unchanged.

## Non-goals

- Audio / haptics.
- Changing pool water shaders, warp, or leaf interaction.
- Shipping a binary `.sks` as the sole definition of the effect (code-driven emitters preferred for reuse and tests).
- Multi-platform layout restructuring.

## Constraints

- Platform: macOS 14+, SpriteKit, existing Xcode / `SpriteKitShaders/` layout.
- Pure timing/parameter helpers should be unit-testable without rendering when practical.
- SwiftUI remains a thin host (`SpriteView`); effect logic lives outside `ContentView`.

## Risks

- Overlapping bursts can raise node count; cleanup must remove container nodes after particle lifetime ends.
- Additive blend + high birth rates may impact FPS on low-end GPUs — keep burst particle counts bounded.

## Source

- User request: reusable fireworks + Sidebar `fireworks` entry (SDLC workflow).
