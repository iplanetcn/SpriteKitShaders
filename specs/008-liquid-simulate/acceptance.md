# Acceptance 008 — LiquidSimulate interactive cups

## Functional

- [x] Sidebar includes `liquid-simulate`; selecting it shows the liquid cups scene
- [x] Left cup starts empty; right cup starts about half-full
- [x] Water uses physics particles with LiquidKit-style metaball (blur + threshold tint)
- [x] Inspector exposes levels, disturbance, color, transparency, blur, viscosity, overflow, pour, particle budget; Reset restores defaults
- [x] Drag moves a cup; Option-drag tilts; past overflow threshold lid opens and particles spill
- [x] Tilting a filled cup near the other pours particles into it; fill levels update live
- [x] `water-shader` and `fireworks` behavior unchanged

## Verification

- [x] `./scripts/agent_run.sh --task 008-liquid-simulate ./scripts/verify.sh` exits 0
- [x] `./scripts/review.sh` reports no blocking findings

## Documentation

- [x] Spec folder updated (`spec` / `plan` / `tasks` / `acceptance`)
- [x] `docs/architecture/ARCHITECTURE.md` and `docs/GLOSSARY.md` mention LiquidSimulate
- [x] PR body includes verify evidence path / summary
