# Spec 004 — Sidebar navigation for water shader

## Summary

Host the existing water shader demo inside a `NavigationSplitView` with a Sidebar entry titled `water-shader`.

## Goals

- Root UI is `NavigationSplitView` (sidebar + detail).
- Sidebar contains an item whose title is exactly `water-shader`.
- Selecting that item shows the current `PoolScene` water shader demo in the detail column.
- `PoolScene` and shader/asset behavior remain unchanged.

## Non-goals

- Additional demo destinations beyond the first entry.
- Redesigning window chrome or shader visuals.
- Changing leaf/warp interaction logic.

## Constraints

- SwiftUI shell only; keep SpriteKit scene logic in `PoolScene`.
- macOS 14+.
