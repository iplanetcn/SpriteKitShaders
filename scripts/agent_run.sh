#!/usr/bin/env bash
# Run a command with logging, failure classification, and limited retries.
# Usage:
#   ./scripts/agent_run.sh [--task ID] [--retries N] [--retry-on class,class] [-- command...]
# Default command: ./scripts/verify.sh
# Retry policy: only classes listed in --retry-on (default: test). lint/review never retry.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

TASK_ID="manual"
RETRIES=1
RETRY_ON="test"
COMMAND=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --task)
      TASK_ID="${2:?}"
      shift 2
      ;;
    --retries)
      RETRIES="${2:?}"
      shift 2
      ;;
    --retry-on)
      RETRY_ON="${2:?}"
      shift 2
      ;;
    --)
      shift
      COMMAND=("$@")
      break
      ;;
    *)
      COMMAND+=("$1")
      shift
      ;;
  esac
done

if [[ ${#COMMAND[@]} -eq 0 ]]; then
  COMMAND=("./scripts/verify.sh")
fi

mkdir -p .agents/runs
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
SAFE_TASK="$(echo "$TASK_ID" | tr -cd '[:alnum:]._-')"
RUN_ID="${STAMP}-${SAFE_TASK}"
LOG_PATH=".agents/runs/${RUN_ID}.log"
JSON_PATH=".agents/runs/${RUN_ID}.json"
REPORT_PATH=".agents/runs/${RUN_ID}.md"

STARTED_AT="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
ATTEMPT=0
EXIT_CODE=1
FAILURE_CLASS="unknown"
STATUS="verify_failed"

should_retry() {
  local klass="$1"
  [[ "$klass" == "ok" ]] && return 1
  case ",${RETRY_ON}," in
    *",${klass},"*) return 0 ;;
    *) return 1 ;;
  esac
}

{
  echo "agent_run: task=${TASK_ID}"
  echo "agent_run: command=${COMMAND[*]}"
  echo "agent_run: retries=${RETRIES} retry_on=${RETRY_ON}"
  echo "agent_run: started=${STARTED_AT}"
  echo "-----"
} >"$LOG_PATH"

while true; do
  ATTEMPT=$((ATTEMPT + 1))
  echo "agent_run: attempt ${ATTEMPT}" | tee -a "$LOG_PATH"
  set +e
  "${COMMAND[@]}" >>"$LOG_PATH" 2>&1
  EXIT_CODE=$?
  set -e

  FAILURE_CLASS="$(./scripts/classify_failure.sh "$LOG_PATH" "$EXIT_CODE")"
  echo "agent_run: exit=${EXIT_CODE} failure_class=${FAILURE_CLASS}" | tee -a "$LOG_PATH"

  if [[ "$EXIT_CODE" -eq 0 ]]; then
    STATUS="review_ready"
    break
  fi

  if [[ "$ATTEMPT" -le "$RETRIES" ]] && should_retry "$FAILURE_CLASS"; then
    echo "agent_run: retrying (${FAILURE_CLASS})" | tee -a "$LOG_PATH"
    continue
  fi

  STATUS="verify_failed"
  break
done

FINISHED_AT="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

cat >"$JSON_PATH" <<EOF
{
  "task_id": "$(printf '%s' "$TASK_ID" | sed 's/"/\\"/g')",
  "run_id": "${RUN_ID}",
  "status": "${STATUS}",
  "started_at": "${STARTED_AT}",
  "finished_at": "${FINISHED_AT}",
  "attempts": ${ATTEMPT},
  "exit_code": ${EXIT_CODE},
  "failure_class": "${FAILURE_CLASS}",
  "command": "$(printf '%s' "${COMMAND[*]}" | sed 's/"/\\"/g')",
  "log_path": "${LOG_PATH}",
  "retries_configured": ${RETRIES},
  "retry_on": "${RETRY_ON}"
}
EOF

NOTES="Automated harness output. See log for details."
if [[ "$STATUS" != "review_ready" ]]; then
  NOTES="Failed with class \`${FAILURE_CLASS}\`. Fix root cause; do not widen retry budget without human approval."
fi

sed \
  -e "s|{{TASK_ID}}|${TASK_ID}|g" \
  -e "s|{{STATUS}}|${STATUS}|g" \
  -e "s|{{STARTED_AT}}|${STARTED_AT}|g" \
  -e "s|{{FINISHED_AT}}|${FINISHED_AT}|g" \
  -e "s|{{ATTEMPTS}}|${ATTEMPT}|g" \
  -e "s|{{FAILURE_CLASS}}|${FAILURE_CLASS}|g" \
  -e "s|{{COMMAND}}|${COMMAND[*]}|g" \
  -e "s|{{LOG_PATH}}|${LOG_PATH}|g" \
  -e "s|{{JSON_PATH}}|${JSON_PATH}|g" \
  -e "s|{{NOTES}}|${NOTES}|g" \
  .agents/templates/run-report.md >"$REPORT_PATH"

echo "agent_run: status=${STATUS} class=${FAILURE_CLASS} log=${LOG_PATH} json=${JSON_PATH}"
exit "$EXIT_CODE"
