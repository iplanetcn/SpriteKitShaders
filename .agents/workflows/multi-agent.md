# Workflow: Multi-agent orchestration

Phase 3 loop: orchestrator schedules; specialists execute in isolation; QA verifies; review + human merge.

```text
Human / CTO
    → Orchestrator (task graph)
        → Spec → Architect
        → Coding A ║ Coding B   (worktrees / branches)
        → QA (integrate + agent_run)
        → Review
    → Human merge
```

## Procedure

1. Create `specs/<nnn>-*/` and `.agents/orchestration/projects/<nnn>-*.json`.
2. `./scripts/orchestrate.sh next <nnn>` — only start **ready** tasks.
3. For `worktree: true` tasks: `./scripts/worktree_spawn.sh <nnn> <task-id>`.
4. Each coding agent: implement within `paths`, then `agent_run` inside that worktree when possible.
5. Mark `done` / `fail` via `orchestrate.sh`.
6. When all coding siblings done → QA integrates on primary branch → `agent_run` + `review.sh`.
7. `./scripts/evaluate.sh --project <nnn>` → store under `.agents/evals/`.
8. Human merges; orchestrator sets project `done`.

## Isolation rules

- Disjoint `paths` ⇒ parallel allowed.
- Overlapping paths ⇒ sequential or single owner.
- Never force-push shared branches; no auto-merge.
