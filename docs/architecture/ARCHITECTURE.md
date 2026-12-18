# Architecture — SpriteKitShaders

## Overview

```text
SpriteKitShadersApp (@main)
  └─ WindowGroup → ContentView (NavigationSplitView)
       ├─ Sidebar → DemoDestination (`water-shader`, `fireworks`, `liquid-simulate`, …)
       └─ Detail
            ├─ WaterShaderSceneView → PoolScene
            │    ├─ backgroundNode   (poolBackground)
            │    ├─ waterNode        (water + poolWaterShader + SKWarpGeometryGrid)
            │    ├─ emitterNode      (LightSparkle)
            │    └─ spriteKitTextNode (simpleLiquidShader)
            ├─ FireworksSceneView → FireworksScene
            │    └─ FireworksEffect (launch → burst → cleanup)
            └─ LiquidSimulateSceneView → LiquidSimulateScene
                 ├─ fluidLayer (SKEffectNode + LiquidMetaballFilter)
                 ├─ fluid particles (SKPhysicsBody beads)
                 └─ leftCup / rightCup (CupNode walls + tilt lid)
```

## Layers

| Layer | Responsibility | Location |
| --- | --- | --- |
| App shell | Lifecycle, window size, RNG seed at launch | `App/` |
| Presentation | Sidebar + toolbar inspector + SpriteView hosts | `App/ContentView.swift`, `*SceneView.swift`, `*InspectorView.swift` |
| Scene / gameplay | Nodes, input, animations, ripples, leaves, fireworks, liquid cups | `Scenes/PoolScene.swift`, `Scenes/FireworksScene.swift`, `Scenes/LiquidSimulateScene.swift`, `Scenes/CupNode.swift` |
| Shaders | Fragment effects for water, title text, firework sparks, cup liquid | `Resources/Shaders/*.fsh` |
| Assets | Images, particles, asset catalog | `Resources/` |
| Utilities | Geometry helpers, easing, RNG, hit-zone, fireworks, liquid physics | `Utilities/` |

## Key behaviors

- **Water surface**: `SKWarpGeometryGrid` periodically warps toward randomized destination positions; fragment shader adds liquid look.
- **Interaction**: mouse down inside `PoolInteraction.leafDropRadius` on `waterNode` drops a leaf, then ripples (see `specs/002-leaf-hit-zone/`).
- **Randomness**: `Random` seeds process RNG used by warp jitter and leaf animation. Deterministic seeding enables reproducible tests (see `specs/001-seeded-random/`).
- **Fireworks**: `FireworksEffect.play(in:at:)` builds a world container (rocket trail → multicolor burst with gravity / fade) and removes it after the configured lifetime. See `specs/005-fireworks/`.
- **Firework sparks**: Shaded `SKSpriteNode`s share `fireworkSparkShader` (`FireworkSparkShader.shared`) with per-spark `a_hueShift` / `a_seed` attributes; uniforms tune hue / edge flicker / UV warp (`specs/007-firework-spark-shader/`). Not `SKEmitterNode` (no per-particle shader).
- **Inspector**: Toolbar SF Symbol (`sidebar.trailing`) toggles a trailing inspector; `fireworks` binds live `FireworksConfig` (see `specs/006-inspector-toolbar/`); `liquid-simulate` binds `LiquidConfig` (see `specs/008-liquid-simulate/`).
- **LiquidSimulate**: LiquidKit-style particle beads under a shared metaball `SKEffectNode`; cup edge colliders + tilt-gated lids; gravity pour between cups; inspector maps fill↔particle count, viscosity↔damping, blur/color on the filter (see `specs/008-liquid-simulate/`).
- **Agent harness**: `./scripts/agent_run.sh` + `./scripts/review.sh` produce status under `.agents/runs/` (see `docs/development/agent-automation.md`).

## Boundaries

- View/UI (SwiftUI) must not own shader or warp math.
- Prefer keeping pure numeric helpers free of `SKNode` so unit tests can run without rendering.
- New demo features should extend `PoolScene` or extract a named collaborator — avoid growing `ContentView` into a game controller.

## Build & verify

- Xcode scheme `SpriteKitShaders` builds the macOS app.
- Unit tests: target `SpriteKitShadersTests`.
- Agent merge gate: `./scripts/verify.sh`.
