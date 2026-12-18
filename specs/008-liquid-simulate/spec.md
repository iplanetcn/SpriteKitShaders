# Spec 008 — LiquidSimulate interactive cups

## Summary

Add a Sidebar destination `liquid-simulate` with two interactive cups (left empty, right half-full). Water uses an `SKShader` for surface waves, highlight, and transparency. Cups support drag/tilt; motion drives slosh, splash, and overflow. Tilting a cup near the other pours water continuously with live fill updates. Parameters live in a centralized `LiquidConfig` exposed in the inspector.

## Goals

- Sidebar entry titled exactly `liquid-simulate` opens a dedicated `LiquidSimulateScene`.
- Layout: left cup starts empty (`fill ≈ 0`); right cup starts half-full (`fill ≈ 0.5`).
- Water rendering via fragment shader: animated surface waves, specular highlight, configurable color/alpha.
- Inspector exposes: water levels (left/right), wave amplitude, wave frequency, color, transparency, viscosity, overflow threshold, pour speed (plus reset).
- Mouse (and trackpad-equivalent) drag moves a cup; modifier-drag (or equivalent) tilts it. Motion velocity/acceleration feeds surface slosh; past overflow threshold, water spills/splashes.
- When a tilted cup is close enough to the other and tipping toward it, water transfers continuously; both fill levels update in real time (scene + inspector sync).
- Structure stays clear: config / pure physics helpers / shader helper / cup node / scene / SwiftUI host — matching fireworks demo patterns.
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
