# Plan 007 — Per-spark fireworks fragment shader

## Approach

1. Author `fireworkSparkShader.fsh` with uniforms (`u_hueShift`, `u_flickerStrength`, `u_warpStrength`, speeds) and attributes (`a_hueShift`, `a_seed`).
2. Add `FireworkSparkShader` helper (shared `SKShader`, `applyUniforms`).
3. Rewrite `FireworksEffect` burst/trail to spawn shaded sprites with ballistic `customAction` + fade/cleanup.
4. Extend config + inspector; call `applyUniforms` from `FireworksScene.applyConfig`.
5. Unit-test pure config defaults / attribute seed mapping helpers; verify + review.

## Design notes

- Ballistic position: `p0 + v*t + 0.5*g*t^2` in local space.
- Trail spawn rate derived from `rocketBirthRate`, capped for node budget.
- Flash sprite also uses the shared shader when enabled.
