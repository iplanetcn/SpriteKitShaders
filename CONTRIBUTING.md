# Contributing

## Workflow

1. Prefer a feature branch or git worktree per `specs/<nnn>-*/`.
2. For behavior changes, update the spec and acceptance checklist first.
3. Implement the smallest change that satisfies acceptance.
4. Run `./scripts/verify.sh` before opening a PR.
5. PR description: summary, verification record, residual risks.

## Commit messages

Use Conventional Commits, e.g. `feat(random): add deterministic seed API`.

## Review focus

- Spec alignment and test coverage for the claimed behavior.
- No unrelated refactors or signing/bundle-id churn.
- Shader/asset changes called out with visual impact notes.
