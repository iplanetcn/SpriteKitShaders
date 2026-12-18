# Acceptance 003 — DemoConfig + easing tests

## Functional

- [x] Window / scene default size is `DemoConfig.size` == `700×600`.
- [x] No remaining independent `DemoWindow` size constant (or it aliases `DemoConfig`).
- [x] `byEasingIn` ⇒ `.easeIn`; `byEasingInOut` ⇒ `.easeInEaseOut`.

## Orchestration

- [x] Project graph exists; parallel tasks share `parallel_group` and disjoint paths.
- [x] `./scripts/orchestrate.sh status 003` shows coding tasks `done` before QA.
- [x] Evaluation report written under `.agents/evals/`.

## Verification

- [x] `./scripts/agent_run.sh --task 003 ./scripts/verify.sh` exits 0
- [x] `./scripts/review.sh` has no blocking findings

