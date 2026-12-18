# ADR 0003: Local multi-agent orchestration + evaluation

- Status: Accepted
- Date: 2026-12-18

## Context

Phase 3 calls for task scheduling, parallel isolated agents, and evaluation. A full LangGraph/OpenAI Agents deployment is premature for this demo factory; we need durable, git-native control first.

## Decision

- Represent projects as JSON task DAGs under `.agents/orchestration/projects/`.
- Schedule with `scripts/orchestrate.sh` (Python helper).
- Isolate parallel coding via `scripts/worktree_spawn.sh` when branches are appropriate.
- Evaluate with `scripts/evaluate.sh` using task completion + `agent_run` JSON metrics.
- Keep humans as merge authority (`review` role = HITL).

## Consequences

- Portable across Coding Agents without locking to one vendor runtime.
- Can later wrap the same JSON graph with LangGraph/Agents SDK if needed.
- Worktrees require commits for rich isolation; dirty bootstrap trees may run parallel tracks logically in one workspace first.
