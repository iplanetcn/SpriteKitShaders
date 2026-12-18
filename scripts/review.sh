#!/usr/bin/env bash
# Structured review checklist against the working tree / staged diff.
# Usage: ./scripts/review.sh [--base REF]
# Exit 0 = no blocking findings; 1 = blocking.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

BASE_REF=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --base)
      BASE_REF="${2:?}"
      shift 2
      ;;
    *)
      echo "usage: $0 [--base REF]" >&2
      exit 2
      ;;
  esac
done

mkdir -p .agents/runs
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT=".agents/runs/${STAMP}-review.md"
DIFF_STAT=""
BLOCK=0
FINDINGS=()

if [[ -n "$BASE_REF" ]]; then
  DIFF_STAT="$(git diff --stat "$BASE_REF"...HEAD 2>/dev/null || git diff --stat "$BASE_REF")"
  DIFF_NAMES="$(git diff --name-only "$BASE_REF"...HEAD 2>/dev/null || git diff --name-only "$BASE_REF")"
else
  DIFF_STAT="$(git diff --stat HEAD; git diff --cached --stat)"
  DIFF_NAMES="$(git diff --name-only HEAD; git diff --cached --name-only; git ls-files --others --exclude-standard)"
fi

add_finding() {
  local severity="$1"
  local msg="$2"
  FINDINGS+=("- **${severity}**: ${msg}")
  if [[ "$severity" == "blocking" ]]; then
    BLOCK=1
  fi
}

# Blocking: secrets-ish or real signing / app identity churn
while IFS= read -r path; do
  [[ -z "$path" ]] && continue
  case "$path" in
    *.pem|.env|credentials.json|*.p12)
      add_finding "blocking" "sensitive path in diff: \`$path\`"
      ;;
    *secret*)
      add_finding "blocking" "sensitive path in diff: \`$path\`"
      ;;
    *.entitlements|*/project.pbxproj|*.xcodeproj/project.pbxproj)
      diff_out="$(git diff --unified=0 HEAD -- "$path" 2>/dev/null || true)"
      # New test-target CODE_SIGN_STYLE is fine; flag team/profile/identity or removed app bundle id.
      if echo "$diff_out" | grep -Eqi '^[+-].*(DEVELOPMENT_TEAM|PROVISIONING_PROFILE|CODE_SIGN_IDENTITY)'; then
        add_finding "blocking" "signing identity/team/profile changed in \`$path\` — needs human approval"
      fi
      if echo "$diff_out" | grep -Eq '^-.*PRODUCT_BUNDLE_IDENTIFIER'; then
        add_finding "blocking" "PRODUCT_BUNDLE_IDENTIFIER removed/changed in \`$path\` — needs human approval"
      fi
      ;;
  esac
done <<<"$DIFF_NAMES"

# Warning: shader/asset changes without a specs/ touch
ASSET_CHANGED=0
SPEC_CHANGED=0
while IFS= read -r path; do
  [[ -z "$path" ]] && continue
  case "$path" in
    specs/*)
      SPEC_CHANGED=1
      ;;
    *.fsh|*.sks)
      ASSET_CHANGED=1
      ;;
    *Resources/Images/*|*Assets.xcassets*)
      ASSET_CHANGED=1
      ;;
  esac
done <<<"$DIFF_NAMES"

if [[ "$ASSET_CHANGED" -eq 1 && "$SPEC_CHANGED" -eq 0 ]]; then
  add_finding "warning" "shader/asset changes without \`specs/\` update — confirm visual acceptance"
fi

# Warning: no tests when Swift sources changed
SWIFT_CHANGED=0
TEST_CHANGED=0
while IFS= read -r path; do
  [[ -z "$path" ]] && continue
  case "$path" in
    SpriteKitShadersTests/*)
      TEST_CHANGED=1
      ;;
    SpriteKitShaders/*.swift|SpriteKitShaders/*/*.swift|SpriteKitShaders/*/*/*.swift)
      SWIFT_CHANGED=1
      ;;
  esac
done <<<"$DIFF_NAMES"

if [[ "$SWIFT_CHANGED" -eq 1 && "$TEST_CHANGED" -eq 0 ]]; then
  add_finding "warning" "app Swift changes without test updates — confirm acceptance still covered"
fi

# Require AGENTS / constitution present (repo health)
if [[ ! -f AGENTS.md || ! -f specs/constitution.md ]]; then
  add_finding "blocking" "missing AGENTS.md or specs/constitution.md"
fi

{
  echo "# Automated review"
  echo
  echo "- Generated: ${STAMP}"
  echo "- Base: ${BASE_REF:-working tree}"
  echo
  echo "## Diff stat"
  echo
  echo '```'
  echo "${DIFF_STAT:-"(no diff)"}"
  echo '```'
  echo
  echo "## Findings"
  echo
  if [[ ${#FINDINGS[@]} -eq 0 ]]; then
    echo "- none"
  else
    printf '%s\n' "${FINDINGS[@]}"
  fi
  echo
  echo "## Checklist"
  echo
  echo "- [ ] Change maps to a spec/task"
  echo "- [ ] \`./scripts/agent_run.sh\` (or verify) green"
  echo "- [ ] No secrets / signing surprise"
  echo "- [ ] Residual risks noted for human"
  echo
  if [[ "$BLOCK" -eq 0 ]]; then
    echo "review: ok"
  else
    echo "review: blocking findings"
  fi
} >"$OUT"

echo "review: wrote ${OUT}"
if [[ "$BLOCK" -ne 0 ]]; then
  echo "review: blocking findings" >&2
  exit 1
fi
echo "review: ok"
