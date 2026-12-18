#!/usr/bin/env bash
# Evaluate a project from orchestration state + agent run JSON.
# Usage: ./scripts/evaluate.sh --project <id>
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

PROJECT_ID=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --project) PROJECT_ID="${2:?}"; shift 2 ;;
    *) echo "usage: $0 --project <id>" >&2; exit 2 ;;
  esac
done
[[ -n "$PROJECT_ID" ]] || { echo "usage: $0 --project <id>" >&2; exit 2; }

mkdir -p .agents/evals
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_JSON=".agents/evals/${STAMP}-${PROJECT_ID}.json"
OUT_MD=".agents/evals/${STAMP}-${PROJECT_ID}.md"
export ORCH_PROJECT_ID="$PROJECT_ID"
export ORCH_OUT_JSON="$OUT_JSON"
export ORCH_OUT_MD="$OUT_MD"

python3 <<'PY'
import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, "scripts/lib")
from agent_orch import ROOT, load, refresh_ready, save

project_id = os.environ["ORCH_PROJECT_ID"]
out_json = Path(os.environ["ORCH_OUT_JSON"])
out_md = Path(os.environ["ORCH_OUT_MD"])

path, data = load(project_id)
refresh_ready(data)
save(path, data)

tasks = data["tasks"]
total = len(tasks)
done = sum(1 for t in tasks if t["status"] == "done")
failed = sum(1 for t in tasks if t["status"] == "failed")
blocked = sum(1 for t in tasks if t["status"] == "blocked")
in_progress = sum(1 for t in tasks if t["status"] == "in_progress")
pendingish = sum(1 for t in tasks if t["status"] in ("pending", "ready"))

runs_dir = ROOT / ".agents" / "runs"
runs = []
for rf in runs_dir.glob("*.json"):
    try:
        payload = json.loads(rf.read_text(encoding="utf-8"))
    except Exception:
        continue
    tid = str(payload.get("task_id", ""))
    if tid == data["project_id"] or tid.startswith(str(data["project_id"])):
        runs.append(payload)

attempts = [int(r["attempts"]) if r.get("attempts") is not None else 0 for r in runs]
exit_codes = [int(r["exit_code"]) if r.get("exit_code") is not None else 1 for r in runs]
success_runs = sum(1 for c in exit_codes if c == 0)
verify_pass_rate = (success_runs / len(runs)) if runs else None


def parse_ts(value):
    if not value:
        return None
    try:
        return datetime.fromisoformat(value.replace("Z", "+00:00"))
    except Exception:
        return None


starts = [s for s in (parse_ts(r.get("started_at")) for r in runs) if s]
ends = [e for e in (parse_ts(r.get("finished_at")) for r in runs) if e]
duration_s = (max(ends) - min(starts)).total_seconds() if starts and ends else None

parallel_groups = {}
for task in tasks:
    group = task.get("parallel_group")
    if group:
        parallel_groups.setdefault(group, []).append(task["id"])

report = {
    "project_id": data["project_id"],
    "title": data["title"],
    "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    "project_status": data["status"],
    "metrics": {
        "task_completion_rate": round(done / total, 3) if total else 0.0,
        "tasks_total": total,
        "tasks_done": done,
        "tasks_failed": failed,
        "tasks_blocked": blocked,
        "tasks_in_progress": in_progress,
        "tasks_pending_or_ready": pendingish,
        "verify_runs": len(runs),
        "verify_pass_rate": round(verify_pass_rate, 3) if verify_pass_rate is not None else None,
        "avg_attempts": round(sum(attempts) / len(attempts), 3) if attempts else None,
        "wall_duration_seconds": duration_s,
        "parallel_groups": parallel_groups,
    },
    "correctness": {
        "all_tasks_done": done == total and failed == 0,
        "verify_green": verify_pass_rate == 1.0 if verify_pass_rate is not None else False,
    },
    "autonomy": {
        "human_in_the_loop_tasks": [t["id"] for t in tasks if t["role"] == "review"],
        "notes": "Human merge still required; review role is HITL.",
    },
    "runs": runs,
}

out_json.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")

metrics = report["metrics"]
correctness = report["correctness"]
lines = [
    f"# Evaluation — {data['project_id']} {data['title']}",
    "",
    f"- Generated: {report['generated_at']}",
    f"- Project status: `{data['status']}`",
    "",
    "## Metrics",
    "",
    f"- Task completion: **{metrics['tasks_done']}/{metrics['tasks_total']}** ({metrics['task_completion_rate']})",
    f"- Failed / blocked / in_progress: {metrics['tasks_failed']} / {metrics['tasks_blocked']} / {metrics['tasks_in_progress']}",
    f"- Verify runs: {metrics['verify_runs']} (pass rate: {metrics['verify_pass_rate']})",
    f"- Avg attempts: {metrics['avg_attempts']}",
    f"- Wall duration (matched runs): {metrics['wall_duration_seconds']}s",
    f"- Parallel groups: `{json.dumps(metrics['parallel_groups'])}`",
    "",
    "## Correctness",
    "",
    f"- All tasks done: {correctness['all_tasks_done']}",
    f"- Verify green: {correctness['verify_green']}",
    "",
    "## Autonomy",
    "",
    f"- HITL tasks: {', '.join(report['autonomy']['human_in_the_loop_tasks']) or '-'}",
    f"- {report['autonomy']['notes']}",
    "",
    "## Task snapshot",
    "",
]
for task in tasks:
    lines.append(f"- `{task['id']}` · {task['status']} · {task['role']} · {task['title']}")
lines.append("")
out_md.write_text("\n".join(lines) + "\n", encoding="utf-8")
print(f"evaluate: wrote {out_json}")
print(f"evaluate: wrote {out_md}")
PY
