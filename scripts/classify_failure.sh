#!/usr/bin/env bash
# Classify a command log into a failure class.
# Usage: classify_failure.sh <log-file> <exit-code>
# Prints one of: ok | lint | build | test | review | tool | unknown
set -euo pipefail

LOG="${1:-}"
CODE="${2:-1}"

if [[ -z "$LOG" || ! -f "$LOG" ]]; then
  echo "unknown"
  exit 0
fi

if [[ "$CODE" -eq 0 ]]; then
  echo "ok"
  exit 0
fi

# Order matters: more specific gates first.
if grep -Eqi 'review: (blocking|failed)|blocking findings' "$LOG"; then
  echo "review"
  exit 0
fi

if grep -Eqi 'lint: missing|lint: suspicious|lint: failed' "$LOG"; then
  echo "lint"
  exit 0
fi

if grep -Eqi '\*\* TEST FAILED \*\*|Test Case .* failed|Testing failed|xcodebuild: error:.*test' "$LOG"; then
  echo "test"
  exit 0
fi

if grep -Eqi 'error: |BUILD FAILED|\*\* BUILD FAILED \*\*|xcodebuild: error:' "$LOG"; then
  echo "build"
  exit 0
fi

if grep -Eqi 'gh: |not logged in|HTTP 40[13]|permission denied|mcp.*(fail|error)|tool.*(fail|error)' "$LOG"; then
  echo "tool"
  exit 0
fi

echo "unknown"
