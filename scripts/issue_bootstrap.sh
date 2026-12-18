#!/usr/bin/env bash
# Bootstrap an agent branch + spec stub from a GitHub issue.
# Usage: ./scripts/issue_bootstrap.sh <issue-number> [--draft-pr] [--spec-id NNN]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [[ $# -lt 1 ]]; then
  echo "usage: $0 <issue-number> [--draft-pr] [--spec-id NNN]" >&2
  exit 2
fi

ISSUE="$1"
shift
DRAFT_PR=0
SPEC_ID=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --draft-pr) DRAFT_PR=1; shift ;;
    --spec-id) SPEC_ID="${2:?}"; shift 2 ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
done

if ! command -v gh >/dev/null 2>&1; then
  echo "issue_bootstrap: gh CLI required" >&2
  exit 1
fi

TITLE="$(gh issue view "$ISSUE" --json title --jq .title)"
URL="$(gh issue view "$ISSUE" --json url --jq .url)"
BODY="$(gh issue view "$ISSUE" --json body --jq .body)"

slug="$(echo "$TITLE" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//; s/^(.{40}).*/\1/' | sed -E 's/-$//')"
[[ -z "$slug" ]] && slug="task"
BRANCH="agent/issue-${ISSUE}-${slug}"

if [[ -z "$SPEC_ID" ]]; then
  max=0
  for d in specs/[0-9][0-9][0-9]-*; do
    [[ -e "$d" ]] || continue
    n="$(basename "$d" | cut -d- -f1)"
    if [[ "$n" =~ ^[0-9]+$ ]] && ((10#$n > max)); then
      max=$((10#$n))
    fi
  done
  SPEC_ID="$(printf '%03d' $((max + 1)))"
fi

SPEC_DIR="specs/${SPEC_ID}-from-issue-${ISSUE}"
SUMMARY="$(echo "$BODY" | head -n 20 | tr '\n' ' ' | cut -c1-240)"
[[ -z "$SUMMARY" ]] && SUMMARY="$TITLE"

echo "issue_bootstrap: issue=#${ISSUE} branch=${BRANCH} spec=${SPEC_DIR}"

git fetch origin 2>/dev/null || true
DEFAULT_BRANCH="$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/origin/@@' || true)"
[[ -z "$DEFAULT_BRANCH" ]] && DEFAULT_BRANCH="main"

if git rev-parse --verify "$BRANCH" >/dev/null 2>&1; then
  git checkout "$BRANCH"
else
  git checkout -b "$BRANCH" "$DEFAULT_BRANCH" 2>/dev/null || git checkout -b "$BRANCH"
fi

if [[ ! -d "$SPEC_DIR" ]]; then
  mkdir -p "$SPEC_DIR"
  for f in spec plan tasks acceptance; do
    sed \
      -e "s|{{SPEC_ID}}|${SPEC_ID}|g" \
      -e "s|{{TITLE}}|${TITLE}|g" \
      -e "s|{{SUMMARY}}|${SUMMARY}|g" \
      -e "s|{{ISSUE_URL}}|${URL}|g" \
      ".agents/templates/${f}.md" >"${SPEC_DIR}/${f}.md"
  done
  echo "issue_bootstrap: created ${SPEC_DIR}"
else
  echo "issue_bootstrap: reuse existing ${SPEC_DIR}"
fi

mkdir -p .agents/runs
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
cat >".agents/runs/${STAMP}-issue-${ISSUE}-bootstrap.json" <<EOF
{
  "task_id": "${SPEC_ID}",
  "status": "planned",
  "issue": ${ISSUE},
  "issue_url": "${URL}",
  "branch": "${BRANCH}",
  "spec_dir": "${SPEC_DIR}"
}
EOF

git add "$SPEC_DIR"
if ! git diff --cached --quiet; then
  git commit -m "$(cat <<EOF
chore(spec): bootstrap ${SPEC_ID} from issue #${ISSUE}

EOF
)"
fi

if [[ "$DRAFT_PR" -eq 1 ]]; then
  git push -u origin HEAD
  GOAL="$TITLE"
  PR_BODY="$(sed \
    -e "s|{{SPEC_ID}}|${SPEC_ID}|g" \
    -e "s|{{GOAL}}|${GOAL}|g" \
    -e "s|{{VERIFY_RESULT}}|pending|g" \
    -e "s|{{RUN_ID}}|pending|g" \
    -e "s|{{REVIEW_RESULT}}|pending|g" \
    -e "s|{{MANUAL_CHECKS}}|see acceptance.md|g" \
    -e "s|{{RISKS}}|draft bootstrap only|g" \
    .agents/templates/pr-body.md)"
  gh pr create --draft --title "agent: #${ISSUE} ${TITLE}" --body "$PR_BODY"
  gh issue edit "$ISSUE" --add-label "agent-running" 2>/dev/null || true
fi

echo "issue_bootstrap: ok"
echo "next: fill ${SPEC_DIR}, implement, then ./scripts/agent_run.sh --task ${SPEC_ID}"
