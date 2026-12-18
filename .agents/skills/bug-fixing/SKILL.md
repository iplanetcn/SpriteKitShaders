# Skill: Bug Fixing

## When to use

Reproducing and fixing defects in build, tests, shaders, or interaction behavior.

## Procedure

1. Capture reproduction: steps, seed (if RNG-related), macOS/Xcode version, expected vs actual.
2. Prefer a failing test or scripted repro before the fix when the bug is in pure logic.
3. Fix the root cause; avoid masking with retries or wider tolerances unless justified.
4. Re-run `./scripts/verify.sh`.
5. Note regression risk (especially shader/warp timing) in the change summary.

## Guardrails

- Do not disable tests to “make CI green.”
- Do not commit binary crash logs with personal paths unless sanitized.
