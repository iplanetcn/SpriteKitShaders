# Multi-agent roles

Roles are **logical** Coding Agent personas. One human/Cursor session may play several roles; parallel work must still use separate branches/worktrees when files overlap risk is non-trivial.

| Role | Owns | Must not |
| --- | --- | --- |
| `orchestrator` | Task graph, dependencies, status, spawning worktrees | App feature code |
| `spec` | `specs/<nnn>-*/`, acceptance criteria | Implementation beyond stubs |
| `architect` | Interfaces, module boundaries, ADR updates | Unrelated refactors |
| `coding` | Feature implementation in assigned paths | Signing / unrelated modules |
| `qa` | Tests, `agent_run`, failure classification | Changing product behavior without spec |
| `review` | `review.sh`, PR checklist, risk notes | Silent merge |
| `devops` | CI scripts, harness, eval plumbing | Feature logic |

## Handoff rules

1. A task may start only when every `depends_on` task is `done`.
2. `coding` tasks that touch disjoint paths may run **parallel** (`parallel_group` set).
3. Integration (`qa` verify on the integration branch) waits for all parallel siblings.
4. `review` is always after green verify; humans remain merge authority.
