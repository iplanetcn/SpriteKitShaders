# Glossary — SpriteKitShaders

| Term | Meaning |
| --- | --- |
| PoolScene | Main `SKScene` demonstrating water, shaders, particles, and leaf drops |
| SKShader | SpriteKit fragment shader attached to a sprite (`*.fsh`) |
| SKWarpable / warp geometry | Grid-based mesh deformation on `SKSpriteNode` |
| Water warp | Periodic randomization of warp destination positions on the water sprite |
| Leaf drop | Click interaction that spawns a leaf sprite with fall/drift/fade animation |
| Leaf hit zone | Water-local circle (`PoolInteraction.leafDropRadius`) where clicks spawn leaves |
| Ripple | Additive `SKShapeNode` ellipses spawned when a leaf “hits” the water |
| Seeded random | RNG initialized with an explicit seed so sequences are reproducible |
| Spec | Versioned feature contract under `specs/<nnn>-*/` |
| Verify | Local merge gate: build + test + lint via `./scripts/verify.sh` |
| Agent harness | Scripts, tests, permissions, and specs that constrain agent work |
| Task graph | JSON DAG under `.agents/orchestration/projects/` with dependencies and roles |
| Worktree isolation | Separate git worktree/branch per parallel coding task |
| Evaluation | Metrics report from task status + `agent_run` JSON (`evaluate.sh`) |
| DemoConfig | Shared demo window/scene size (`700×600`) |
| FireworksEffect | Reusable collaborator: rocket ascent, multicolor burst, gravity, flicker/fade, node cleanup |
| FireworksConfig | Immutable emitter timing/speed/gravity parameters for fireworks |
| FireworksScene | Sidebar demo scene that triggers `FireworksEffect` on click |
| Inspector | Trailing SwiftUI pane toggled from the toolbar for demo parameter controls |
| fireworkSparkShader | Fragment shader for each firework spark: hue rotate, edge flicker, local UV warp |
| FireworkSparkShader | Shared `SKShader` helper; uniforms global, hue/seed via `SKAttribute` per sprite |
| LiquidSimulateScene | Sidebar demo with two interactive cups, slosh/spill/pour, and shader water |
| CupNode | Glass outline + shaded water sprite for one cup |
| LiquidConfig | Centralized inspector parameters for liquid appearance and pour dynamics |
| LiquidPhysics | Pure helpers for slosh integration, spill rate, pour eligibility, and fill transfer |
| liquidSurfaceShader | Fragment shader for cup fill mask, waves, highlight, and transparency |
| LiquidSurfaceShader | Factory for per-cup `SKShader` instances (uniforms must not be shared) |
