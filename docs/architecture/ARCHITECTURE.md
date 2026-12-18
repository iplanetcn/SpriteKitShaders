# Architecture — SpriteKitShaders

## Overview

```text
SpriteKitShadersApp (@main)
  └─ WindowGroup → ContentView (NavigationSplitView)
       ├─ Sidebar → DemoDestination (`water-shader`, …)
       └─ Detail → WaterShaderSceneView
            └─ SpriteView → PoolScene (SKScene)
                 ├─ backgroundNode   (poolBackground)
                 ├─ waterNode        (water + poolWaterShader + SKWarpGeometryGrid)
                 ├─ emitterNode      (LightSparkle)
                 └─ spriteKitTextNode (simpleLiquidShader)
```

## Layers

| Layer | Responsibility | Location |
| --- | --- | --- |
| App shell | Lifecycle, window size, RNG seed at launch | `App/` |
| Presentation | Sidebar navigation + SpriteView hosts | `App/ContentView.swift`, `WaterShaderSceneView.swift` |
| Scene / gameplay | Nodes, input, animations, ripples, leaves | `Scenes/PoolScene.swift` |
| Shaders | Fragment effects for water and title text | `Resources/Shaders/*.fsh` |
| Assets | Images, particles, asset catalog | `Resources/` |
| Utilities | Geometry helpers, easing wrappers, RNG, hit-zone policy | `Utilities/` |

## Key behaviors

- **Water surface**: `SKWarpGeometryGrid` periodically warps toward randomized destination positions; fragment shader adds liquid look.
- **Interaction**: mouse down inside `PoolInteraction.leafDropRadius` on `waterNode` drops a leaf, then ripples (see `specs/002-leaf-hit-zone/`).
- **Randomness**: `Random` seeds process RNG used by warp jitter and leaf animation. Deterministic seeding enables reproducible tests (see `specs/001-seeded-random/`).
- **Agent harness**: `./scripts/agent_run.sh` + `./scripts/review.sh` produce status under `.agents/runs/` (see `docs/development/agent-automation.md`).

## Boundaries

- View/UI (SwiftUI) must not own shader or warp math.
- Prefer keeping pure numeric helpers free of `SKNode` so unit tests can run without rendering.
- New demo features should extend `PoolScene` or extract a named collaborator — avoid growing `ContentView` into a game controller.

## Build & verify

- Xcode scheme `SpriteKitShaders` builds the macOS app.
- Unit tests: target `SpriteKitShadersTests`.
- Agent merge gate: `./scripts/verify.sh`.
