# Acceptance 008 — LiquidSimulate interactive cups

## Functional

- [x] Sidebar includes `liquid-simulate`; selecting it shows the liquid cups scene
- [x] Left cup starts empty; right cup starts about half-full
- [x] Water uses a fragment shader with visible waves / highlight / alpha from config
- [x] Inspector exposes levels, wave amp/freq, color, transparency, viscosity, overflow threshold, pour speed; Reset restores defaults
- [x] Drag moves a cup; Option-drag tilts; motion produces slosh; past threshold spills/splashes
- [x] Tilting a filled cup near the other transfers water; both levels update live
- [x] `water-shader` and `fireworks` behavior unchanged

## Verification

- [x] `./scripts/agent_run.sh --task 008-liquid-simulate ./scripts/verify.sh` exits 0
- [x] `./scripts/review.sh` reports no blocking findings

## Documentation

- [x] Spec folder updated (`spec` / `plan` / `tasks` / `acceptance`)
- [x] `docs/architecture/ARCHITECTURE.md` and `docs/GLOSSARY.md` mention LiquidSimulate
- [ ] PR body includes verify evidence path / summary
