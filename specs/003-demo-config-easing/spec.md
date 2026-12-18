# Spec 003 — DemoConfig + easing test coverage

## Summary

Split a small factory trial into parallel agent tracks: (A) extract shared `DemoConfig` for window size, (B) unit-test `SKAction` easing helpers — then integrate and evaluate.

## Goals

- Single source of truth for demo window size (`DemoConfig.size`), used by app shell.
- Preserve current size `700×600`.
- Unit tests for `byEasingIn` / `byEasingInOut` timing modes.
- Orchestration project graph with parallel coding tasks + evaluation report.

## Non-goals

- Resizable windows or SwiftUI layout redesign.
- Changing warp/leaf animation durations.
- Hosted LangGraph/OpenAI Agents runtime (factory uses local DAG + worktrees).

## Constraints

- macOS 14+, existing Xcode layout.
- Parallel tracks must not edit the same files.

## Parallel ownership

| Track | Role | Paths |
| --- | --- | --- |
| A | coding | `SpriteKitShaders/App/`, new `DemoConfig.swift` |
| B | qa/coding | `SpriteKitShadersTests/` (easing tests only) |
