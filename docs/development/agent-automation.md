# Agent automation (Phase 2)

## Components

| Piece | Role |
| --- | --- |
| `scripts/agent_run.sh` | Execute verify (or other cmd) with retries + JSON status |
| `scripts/classify_failure.sh` | Map logs → `lint` / `build` / `test` / `review` / `tool` / `unknown` |
| `scripts/review.sh` | Deterministic review gate |
| `scripts/issue_bootstrap.sh` | Issue → branch + spec stub (+ optional draft PR) |
| `.agents/tools/TOOLS.md` | MCP / tool whitelist |
| `.github/workflows/agent-issue.yml` | Comment bootstrap steps on `agent-ready` |

## Retry policy

- Default: `--retries 1 --retry-on test`
- Never retry `lint` or `review` by default — fix the cause
- Do not raise retry budgets without human approval

## Status values

See `.agents/workflows/coding-agent.md` (`planned`, `in_progress`, `verify_failed`, `review_ready`, `blocked`, `done`).
