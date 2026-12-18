# Project Constitution — SpriteKitShaders

Operating principles for humans and agents in this repository.

## Purpose

Maintain a clear, teachable SpriteKit shader & geometry demo while evolving it with an AI-native engineering loop: **spec → plan → implement → verify**.

## Non-negotiables

1. **Spec before non-trivial code.** Features that change behavior, APIs, or visuals need a `specs/` entry with goals, non-goals, and acceptance criteria.
2. **Deterministic verification beats model confidence.** Build, tests, and scripts are the source of truth for “done.”
3. **Preserve the demo’s educational clarity.** Refactors should make shaders/warping easier to understand, not hide them behind unnecessary abstraction.
4. **One task source.** Active work is tracked in `specs/*/tasks.md` (and git history). Do not duplicate status across chat-only notes.
5. **Minimal permissions.** Agents must not alter signing, secrets, or unrelated project settings.
6. **Platform honesty.** Keep native Xcode/SpriteKit layout; do not force Unity/Android-style trees onto this app.

## Quality bar for merge

- Spec/acceptance updated if behavior changed.
- `./scripts/agent_run.sh` (or `./scripts/verify.sh`) passes; run report retained under `.agents/runs/` (CI artifacts OK).
- `./scripts/review.sh` has no blocking findings.
- Diff matches the stated task; no drive-by refactors.
- PR (or commit message) records what was verified and any residual risk.
- No unsupervised merge from Issue automation — draft PR + human approval only.
- Parallel agent work must declare disjoint `paths` in the task graph; overlapping edits stay sequential.
