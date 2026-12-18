# ADR 0001: Bootstrap AI SDLC factory layout

- Status: Accepted
- Date: 2026-12-18

## Context

The repo is a small educational SpriteKit demo. We want to practice AI-driven SDLC (spec-driven development, context engineering, harness scripts) without breaking Xcode-native layout.

## Decision

- Add AI-native **sidecar** directories at the repo root: `AGENTS.md`, `specs/`, `docs/`, `scripts/`, `.agents/skills/`, `.github/workflows/`.
- Keep application sources under `SpriteKitShaders/` and tests under `SpriteKitShadersTests/`.
- First SDD feature: deterministic seeding for `Random` so verification does not depend on wall-clock time.

## Consequences

- Agents have durable project context outside chat.
- Slightly more repo surface area; constitution and AGENTS.md define when specs are required.
- CI and local scripts become the primary “done” signal for agent work.
