# Workflows

| Workflow | File | Purpose |
| --- | --- | --- |
| Coding Agent | [coding-agent.md](coding-agent.md) | Spec → implement → verify → review → draft PR |
| Issue → PR | [issue-to-pr.md](issue-to-pr.md) | Label `agent-ready` → bootstrap → draft PR |
| Multi-agent | [multi-agent.md](multi-agent.md) | DAG schedule → parallel worktrees → eval |

Default local loop:

```bash
./scripts/issue_bootstrap.sh <n>          # optional
# fill specs, implement…
./scripts/agent_run.sh --task <id>
./scripts/review.sh
```

Parallel loop:

```bash
./scripts/orchestrate.sh next 003
./scripts/worktree_spawn.sh 003 <task>
./scripts/evaluate.sh --project 003
```
