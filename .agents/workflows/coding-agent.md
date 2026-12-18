# Workflow: Coding Agent (standard loop)

Single-agent, human-supervised loop for this factory. **Phase 2 acceptance:** one agent completes an independent task with status + verification output.

## Preconditions

- Task comes from a GitHub Issue **or** an explicit `specs/<nnn>-*/` folder.
- Agent has read `AGENTS.md`, `specs/constitution.md`, and `.agents/tools/TOOLS.md`.
- Work happens on a dedicated branch (or git worktree): `agent/<issue-or-spec-slug>`.

## Steps

```text
Issue / Spec
    → Context assembly (ARCHITECTURE, GLOSSARY, related specs)
    → Plan + tasks (if missing)
    → Implement (scoped to tasks)
    → agent_run / verify (logs + retries)
    → review.sh (structured checklist)
    → Draft PR (status, verify log summary, risks)
    → Human approval → merge
```

| Step | Agent action | Artifact |
| --- | --- | --- |
| 1. Intake | Parse issue/spec; refuse out-of-scope or high-risk asks | Run report `intake` |
| 2. Spec | Create/update `specs/<nnn>-*/` from templates | `spec.md` `plan.md` `tasks.md` `acceptance.md` |
| 3. Context | Read only needed docs/files | — |
| 4. Implement | Code + tests; no drive-by refactors | Source diff |
| 5. Verify | `./scripts/agent_run.sh --task <id> ./scripts/verify.sh` | `.agents/runs/*.log` + `.json` |
| 6. Review | `./scripts/review.sh` | Review markdown in run dir |
| 7. Hand-off | Open draft PR with `.agents/templates/pr-body.md` | PR URL |

## Status vocabulary

Use these statuses in run reports and PR bodies:

- `planned` — spec/tasks ready, no code yet
- `in_progress` — implementing
- `verify_failed` — harness failed (see `failure_class`)
- `review_ready` — verify green; awaiting human
- `blocked` — needs human decision
- `done` — merged or explicitly closed

## Failure handling

1. Read `failure_class` from the run JSON (`lint` / `build` / `test` / `review` / `tool` / `unknown`).
2. Retry only when policy allows (see `agent_run.sh`); do not infinite-loop.
3. After budget exhausted → `blocked` with log path and next human action.

## Stop conditions (must escalate to human)

- Signing, bundle id, secrets, or release pipeline changes
- Ambiguous product behavior not covered by acceptance
- Verify still red after allowed retries
- Spec conflicts with constitution
