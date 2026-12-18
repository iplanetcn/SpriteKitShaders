# Spec 008 — LiquidSimulate interactive cups

## Summary

Add a Sidebar destination `liquid-simulate` with two interactive cups (left empty, right half-full). Water is a **particle fluid** (SpriteKit physics beads) rendered with a **LiquidKit-style metaball** (`SKEffectNode` + blur/threshold tint), inspired by LiquidKit / Magnum APIC particle fluids / spritekit-water-node disturbance. Cups support drag/tilt; tilting past an overflow lid spills particles that can pour into a nearby cup. Parameters live in `LiquidConfig` in the inspector.

## Goals

- Sidebar entry titled exactly `liquid-simulate` opens a dedicated `LiquidSimulateScene`.
- Layout: left cup starts empty (`fill ≈ 0`); right cup starts half-full (`fill ≈ 0.5`).
- Water is physics particles fused visually via metaball CIFilter (blur + threshold tint); color/alpha/blur/highlight tunable.
- Inspector exposes: levels, disturbance amp/freq, color, transparency, blur, viscosity, overflow threshold, pour speed, particle budget (plus reset).
- Drag moves a cup; ⌥-drag tilts. Rim lid opens past overflow threshold so particles spill under gravity; near a peer cup, pour guidance helps stream into it.
- Fill levels are derived from particles inside each cup and sync to the inspector.
- Structure: `LiquidConfig` / `LiquidPhysics` / `LiquidMetaballFilter` / `FluidParticleFactory` / `CupNode` / `LiquidSimulateScene` / SwiftUI host.
- Existing `water-shader` and `fireworks` destinations remain unchanged.

## Non-goals

- Full 3D fluid simulation or SPH.
- Audio / haptics.
- Persisting inspector values across launches.
- Touch-specific UIGestureRecognizers beyond SpriteKit mouse/touch event parity on macOS.
- Changing pool water shaders, fireworks, or signing/bundle id.

## Constraints

- Platform: macOS 14+, SpriteKit, existing Xcode / `SpriteKitShaders/` layout.
- Pure numeric helpers (slosh integration, spill rate, pour transfer, proximity) unit-testable without `SKNode` when practical.
- SwiftUI remains a thin host; do not recreate the `SKScene` on every inspector tick.
- Each cup’s water sprite uses its own shader instance (per-cup uniforms).

## Risks

- Shared `SKShader` uniforms would cross-talk between cups — must clone shaders per water node.
- Bidirectional fill binding can feedback-loop; apply inspector fills only when those fields change, sync scene→config on pour.
- Dense inspector; keep grouped scrollable form and sensible ranges.
- High splash particle counts can hurt FPS — keep bursts bounded.

## Source

- User request: 场景3 LiquidSimulate (SDLC workflow).
