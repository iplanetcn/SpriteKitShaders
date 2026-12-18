# ADR 0002: Agent automation harness (Phase 2)

- Status: Accepted
- Date: 2026-12-18

## Context

Phase 1 established specs, AGENTS.md, and `verify.sh`. Phase 2 requires a single agent to complete independent tasks with durable status, verification, and a path from Issue → draft PR — without unsupervised merge.

## Decision

- Standardize on `.agents/workflows/coding-agent.md` and `issue-to-pr.md`.
- Whitelist tools in `.agents/tools/TOOLS.md`.
- Add `scripts/agent_run.sh` (logs, JSON status, classified failures, limited retries).
- Add `scripts/review.sh` and `scripts/issue_bootstrap.sh`.
- CI runs the harness and uploads `.agents/runs/` artifacts; `agent-ready` issues get bootstrap comments only (no auto-merge).

## Consequences

- Agents produce machine-readable run reports for evaluation later (Phase 3).
- Retry budget is intentionally narrow (default: flaky `test` only).
- Humans remain the merge authority.
