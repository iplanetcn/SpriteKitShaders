# Acceptance 006 — Toolbar inspector toggle

## Functional

- [x] Toolbar shows an SF Symbol button that toggles the inspector
- [x] Inspector can be opened and closed
- [x] On `fireworks`, inspector adjusts parameters that affect subsequent launches
- [x] Inspector Auto Launch toggle starts/stops periodic random volleys
- [x] Random Count bounds how many fireworks each auto volley may fire
- [x] Changing sliders does not recreate / reset the SpriteKit scene unexpectedly
- [x] `water-shader` demo still works; inspector does not break navigation

## Verification

- [x] `./scripts/agent_run.sh --task 006-inspector-toolbar ./scripts/verify.sh` exits 0
- [x] `./scripts/review.sh` reports no blocking findings

## Documentation

- [x] Spec folder updated
