# Spec 006 — Toolbar inspector toggle for demo parameters

## Summary

Add a toolbar inspector button (SF Symbol) that toggles an inspector pane. For the `fireworks` destination, the inspector exposes adjustable `FireworksConfig` parameters that apply to subsequent launches.

## Goals

- Detail column has a toolbar control using a system SF Symbol that toggles the inspector open/closed.
- When `fireworks` is selected, the inspector shows controls for the key fireworks parameters (launch, burst, gravity, lifetime/cleanup).
- Inspector includes **Auto Launch** toggle and **Random Count** (plus interval) that drive periodic random volleys in the demo scene.
- Parameter changes apply to new firework launches without restarting the app.
- Non-fireworks destinations either show a lightweight “no parameters” placeholder or an empty inspector; water-shader behavior is unchanged.

## Non-goals

- Persisting inspector values across launches.
- Live-editing particles already in flight.
- Full particle-editor parity with Xcode’s particle editor.

## Constraints

- macOS 14+ SwiftUI (`inspector` / toolbar).
- Keep SpriteKit math in scene/helpers; SwiftUI owns binding + controls only.
- Do not change `PRODUCT_BUNDLE_IDENTIFIER` or signing.

## Risks

- Dense slider list can crowd small windows — use a scrollable form and sensible ranges.
- Binding updates must not recreate the `SKScene` on every slider tick (preserve scene identity).

## Source

- User request: toolbar inspector toggle with fireworks parameter controls.
