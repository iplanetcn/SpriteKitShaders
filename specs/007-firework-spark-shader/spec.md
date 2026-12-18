# Spec 007 — Per-spark fireworks fragment shader

## Summary

Give each firework spark its own fragment-shader look: hue variation, flickering edges, and light local UV warp. Because `SKEmitterNode` cannot attach per-particle shaders, burst (and rocket trail) sparks are shaded `SKSpriteNode`s sharing one `SKShader` with per-node `SKAttribute`s.

## Goals

- Add `fireworkSparkShader.fsh` (hue shift, edge flicker, local warp).
- Spawn shaded sparks for burst + rocket trail; clean up with existing lifetime rules.
- Expose enable + strength uniforms in `FireworksConfig` / inspector.
- Document uniforms, attributes, and that emitters are not used for shaded sparks.

## Non-goals

- Metal compute particles, custom SKRenderer pipeline.
- Changing water shaders / `PoolScene`.

## Constraints

- macOS 14+, existing Xcode layout; keep teaching clarity.
- Shared shader + attributes (not one `SKShader` instance per spark).
- Bound particle counts remain inspector-controlled for GPU cost.

## Risks

- Many shaded sprites cost more than `SKEmitterNode`; auto-launch + high counts may drop FPS.
- Live uniform edits affect in-flight sparks (acceptable for demo tuning).

## Source

- User request: per-particle shader for hue / flicker edge / local warp.
