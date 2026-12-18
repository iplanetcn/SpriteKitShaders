# Multi-agent engineering (Phase 3)

See also: `.agents/orchestration/README.md`, `.agents/workflows/multi-agent.md`.

## Minimal stack (this factory)

Coding Agent sessions + JSON task DAG + git worktrees + `agent_run` + `evaluate.sh`.

Vendor frameworks (LangGraph / OpenAI Agents SDK) are optional later wrappers around the same graph — not required to meet Phase 3 acceptance here.

## Trial project

`003-demo-config-easing`: architect → parallel DemoConfig + easing tests → QA verify → review → evaluate.
