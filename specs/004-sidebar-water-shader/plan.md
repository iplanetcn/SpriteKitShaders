# Plan 004 — Sidebar navigation

1. Introduce a small destination enum for sidebar selection.
2. Refactor `ContentView` to `NavigationSplitView`.
3. Move existing `SpriteView` + `PoolScene` hosting into a detail view (no `PoolScene` edits).
4. Widen default window to fit sidebar + demo size.
5. Update architecture doc; verify build/tests.
