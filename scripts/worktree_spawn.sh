#!/usr/bin/env bash
# Create an isolated git worktree for a project task.
# Usage: ./scripts/worktree_spawn.sh <project-id> <task-id>
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

PROJECT_ID="${1:?project id}"
TASK_ID="${2:?task id}"

META="$(python3 - <<PY
import json, sys
from pathlib import Path
sys.path.insert(0, "scripts/lib")
from agent_orch import load, get_task, refresh_ready, save
path, data = load("$PROJECT_ID")
refresh_ready(data)
task = get_task(data, "$TASK_ID")
print(task.get("branch") or "")
print("yes" if task.get("worktree") else "no")
print(task.get("status"))
PY
)"

BRANCH="$(echo "$META" | sed -n '1p')"
WANT_WT="$(echo "$META" | sed -n '2p')"
STATUS="$(echo "$META" | sed -n '3p')"

if [[ "$WANT_WT" != "yes" ]]; then
  echo "worktree_spawn: task ${TASK_ID} has worktree=false; use main tree" >&2
  exit 1
fi
if [[ -z "$BRANCH" ]]; then
  echo "worktree_spawn: task ${TASK_ID} missing branch" >&2
  exit 1
fi

WT_ROOT="${ROOT}/../SpriteKitShaders-worktrees"
WT_PATH="${WT_ROOT}/${TASK_ID}"
mkdir -p "$WT_ROOT"

if [[ -d "$WT_PATH" ]]; then
  echo "worktree_spawn: already exists ${WT_PATH}"
  echo "$WT_PATH"
  exit 0
fi

# Prefer creating branch from HEAD; if branch exists, just add worktree.
if git show-ref --verify --quiet "refs/heads/${BRANCH}"; then
  git worktree add "$WT_PATH" "$BRANCH"
else
  git worktree add -b "$BRANCH" "$WT_PATH" HEAD
fi

echo "worktree_spawn: status_was=${STATUS} path=${WT_PATH} branch=${BRANCH}"
echo "$WT_PATH"
