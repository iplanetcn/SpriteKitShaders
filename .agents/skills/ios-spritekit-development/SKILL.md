# Skill: iOS / macOS SpriteKit Development

## When to use

Implementing or changing SpriteKit scenes, shaders, warping, particles, or SwiftUI `SpriteView` hosting in this repo (or similar macOS/iOS SpriteKit apps).

## Procedure

1. Read `AGENTS.md`, `docs/architecture/ARCHITECTURE.md`, and the active `specs/*/spec.md`.
2. Prefer logic changes in scene/helpers; keep SwiftUI as a thin host.
3. For shaders: note uniform names, coordinate space, and performance cost in the PR.
4. Build with `./scripts/build.sh` (or `xcodebuild -scheme SpriteKitShaders -project SpriteKitShaders.xcodeproj`).
5. Add/adjust unit tests for pure helpers; do not rely on manual FPS-only checks for logic.
6. Run `./scripts/verify.sh` before claiming completion.

## Guardrails

- Do not move `SpriteKitShaders/` sources into non-Xcode layouts.
- Do not “fix” visual timing by removing animations unless the spec says so.
- Treat `.fsh` / `.sks` / image assets as part of the product contract.
