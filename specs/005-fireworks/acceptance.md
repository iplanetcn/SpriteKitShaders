# Acceptance 005 — Reusable fireworks particle effect

## Functional

- [x] Sidebar shows title `fireworks` alongside `water-shader`
- [x] Selecting `fireworks` shows a SpriteKit scene that can launch fireworks
- [x] Effect includes ascent, multicolor radial burst, gravity fall, flicker/fade
- [x] Effect can be triggered repeatedly without orphaned emitter nodes after completion
- [x] `water-shader` / `PoolScene` behavior unchanged
- [x] Key parameters, color/direction randomness, trigger timing, and cleanup are encoded in `FireworksConfig` / `FireworksEffect` (readable in code)

## Verification

- [x] `./scripts/agent_run.sh --task 005-fireworks ./scripts/verify.sh` exits 0
- [x] `./scripts/review.sh` reports no blocking findings

## Documentation

- [x] Spec folder updated
- [ ] PR body includes verify evidence path / summary
