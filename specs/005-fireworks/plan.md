# Plan 005 — Reusable fireworks particle effect

## Approach

1. Add `FireworksConfig` (immutable defaults + key emitter parameters) and pure helpers for random color / launch angle / burst timing.
2. Add `FireworksEffect` collaborator that builds a container `SKNode`, runs launch → burst → cleanup via `SKAction` sequences, and removes itself when finished.
3. Add `FireworksScene` + `FireworksSceneView`; click (and optional auto demo) call `FireworksEffect.play(in:at:)`.
4. Extend `DemoDestination` with `fireworks` and wire `ContentView` detail switch.
5. Unit-test config/helper math; verify with agent harness; update glossary/architecture briefly.

## Design notes

### Lifecycle

```text
trigger (mouse / API)
  → container SKNode added to scene
  → rocket emitter + upward move (launchDuration)
  → at apex: stop rocket birth, spawn N colored burst emitters (full 2π)
  → wait max(particleLifetime + ranges) + margin
  → container.removeFromParent()
```

### Key emitter parameters (defaults)

| Phase | Parameter | Role |
| --- | --- | --- |
| Rocket | `particleBirthRate` ~80, upward `emissionAngle`, short lifetime | Trail while ascending |
| Burst | `numParticlesToEmit` bounded (~40–80), `emissionAngleRange` = 2π | Radial shell |
| Burst | `particleSpeed` + range | Spread distance |
| Burst | `yAcceleration` negative | Gravity fall |
| Burst | `particleAlphaSequence` + scale/color sequences | Flicker + fade |
| Both | `particleTexture` = `lightburst`, blend `.add` | Soft glow |

### Randomness

- Color: pick from a fixed festive palette via `Random.between0And1()`.
- Launch height / duration / horizontal drift: slight jitter per shot.
- Burst direction: full circle; optional slight bias via angle offset.

### Trigger timing

- Public API: `FireworksEffect.play(in:at:config:)` returns immediately; animation is async via actions.
- Demo scene: `mouseDown` launches at click x, ground y; optional first auto-burst after short delay.

### Cleanup

- Single container owns rocket + burst emitters.
- Final action: `.removeFromParent()` after computed `totalLifetime`.
- Emitters use finite `numParticlesToEmit` so birth stops without manual pause (rocket trail stopped at burst).

## Out of scope this iteration

- Sound cues, preset “show” choreography editor, pooling of emitters beyond container removal.
