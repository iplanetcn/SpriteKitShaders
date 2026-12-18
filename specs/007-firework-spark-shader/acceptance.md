# Acceptance 007 — Per-spark fireworks fragment shader

## Functional

- [x] Burst sparks render with fragment shader (hue / edge flicker / local warp)
- [x] Per-spark variation via `SKAttribute` (hue + seed)
- [x] Inspector can enable/disable shader and tune strengths
- [x] Nodes still clean up after lifetime; auto-launch / click still work
- [x] Water-shader demo unchanged

## Verification

- [x] `./scripts/agent_run.sh --task 007-firework-spark-shader ./scripts/verify.sh` exits 0
- [x] `./scripts/review.sh` reports no blocking findings

## Documentation

- [x] Spec folder updated; architecture/glossary note shader approach
