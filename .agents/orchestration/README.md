# Orchestration (Phase 3)

Lightweight multi-agent control plane for this factory. Not a hosted Agent Framework — durable JSON task graphs + git worktrees + evaluation.

## Layout

```text
.agents/orchestration/
  roles.md
  projects/<id>-*.json    # task DAG + status
  schema/task-graph.md    # field reference
```

## Commands

```bash
./scripts/orchestrate.sh list [project]
./scripts/orchestrate.sh status <project>
./scripts/orchestrate.sh next <project>          # print ready tasks
./scripts/orchestrate.sh start <project> <task>  # mark in_progress
./scripts/orchestrate.sh done <project> <task> [--artifact PATH]
./scripts/orchestrate.sh fail <project> <task> [--note TEXT]
./scripts/worktree_spawn.sh <project> <task>     # isolated worktree
./scripts/worktree_list.sh
./scripts/evaluate.sh --project <id>
```

## Acceptance (Phase 3)

Spec → parallel coding (isolated) → verify → review → human merge, with evaluation report.
