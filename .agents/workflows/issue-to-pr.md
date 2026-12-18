# Workflow: Issue → Pull Request

## Goal

Turn a GitHub Issue into a reviewable draft PR with durable specs and verify evidence — without unsupervised merge.

## Labels

| Label | Meaning |
| --- | --- |
| `agent-ready` | Issue is scoped enough for an agent to bootstrap |
| `agent-running` | Bootstrap or implementation in progress |
| `needs-human` | Agent blocked; human must decide |
| `agent-review` | Draft PR open; verify green |

CI workflow `.github/workflows/agent-issue.yml` comments bootstrap instructions when `agent-ready` is applied.

## Local / agent bootstrap

```bash
./scripts/issue_bootstrap.sh <issue-number> [--draft-pr] [--spec-id NNN]
```

What it does:

1. Reads issue title/body via `gh`.
2. Creates branch `agent/issue-<n>-<slug>`.
3. Scaffolds `specs/<nnn>-from-issue-<n>/` from `.agents/templates/` if missing.
4. Writes a run report stub under `.agents/runs/`.
5. With `--draft-pr`, pushes and opens a **draft** PR using the PR template (never auto-merges).

## After bootstrap

Follow [coding-agent.md](coding-agent.md): fill spec → implement → `agent_run` → `review.sh` → mark PR ready for human.
