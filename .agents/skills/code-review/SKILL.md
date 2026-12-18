# Skill: Code Review

## When to use

Reviewing a diff, PR, or agent-produced change before merge.

## Checklist

1. Does the change map to a task/spec acceptance item?
2. Is the diff scoped (no unrelated drive-by edits)?
3. Did `./scripts/agent_run.sh` / CI harness pass? Note `failure_class` if red.
4. Run `./scripts/review.sh` and resolve **blocking** findings.
5. Any secrets, signing, or bundle-id changes? Require human approval.
6. Architecture boundaries respected (`PoolScene` vs SwiftUI vs utilities)?
7. Tests cover new logic; flaky time-based assertions avoided.
8. Residual risks documented; tool use obeyed `.agents/tools/TOOLS.md`.

## Output format

- Verdict: approve / request changes
- Findings: severity + file + why
- Missing verification steps, if any
- Attach or cite `.agents/runs/*` when available
