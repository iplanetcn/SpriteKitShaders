#!/usr/bin/env python3
"""Task-graph helpers for Phase 3 orchestration."""

from __future__ import annotations

import json
import sys
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parents[2]
PROJECTS = ROOT / ".agents" / "orchestration" / "projects"


def find_project(project_id: str) -> Path:
    matches = sorted(PROJECTS.glob(f"{project_id}-*.json"))
    if not matches:
        matches = sorted(PROJECTS.glob(f"*{project_id}*.json"))
    if not matches:
        raise SystemExit(f"orchestrate: no project file for id={project_id}")
    return matches[0]


def load(project_id: str) -> tuple[Path, dict[str, Any]]:
    path = find_project(project_id)
    data = json.loads(path.read_text(encoding="utf-8"))
    return path, data


def save(path: Path, data: dict[str, Any]) -> None:
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def task_map(data: dict[str, Any]) -> dict[str, dict[str, Any]]:
    return {t["id"]: t for t in data["tasks"]}


def deps_satisfied(task: dict[str, Any], by_id: dict[str, dict[str, Any]]) -> bool:
    return all(by_id[d]["status"] == "done" for d in task.get("depends_on", []))


def refresh_ready(data: dict[str, Any]) -> None:
    by_id = task_map(data)
    for task in data["tasks"]:
        if task["status"] in ("done", "failed", "blocked", "in_progress"):
            continue
        task["status"] = "ready" if deps_satisfied(task, by_id) else "pending"


def ready_tasks(data: dict[str, Any]) -> list[dict[str, Any]]:
    refresh_ready(data)
    return [t for t in data["tasks"] if t["status"] == "ready"]


def get_task(data: dict[str, Any], task_id: str) -> dict[str, Any]:
    for task in data["tasks"]:
        if task["id"] == task_id:
            return task
    raise SystemExit(f"orchestrate: unknown task {task_id}")


def cmd_list() -> None:
    for path in sorted(PROJECTS.glob("*.json")):
        data = json.loads(path.read_text(encoding="utf-8"))
        print(f"{data.get('project_id')}\t{data.get('status')}\t{path.name}\t{data.get('title')}")


def cmd_status(project_id: str) -> None:
    path, data = load(project_id)
    refresh_ready(data)
    save(path, data)
    print(f"project\t{data['project_id']}\t{data['status']}\t{data['title']}")
    print(f"file\t{path.relative_to(ROOT)}")
    for task in data["tasks"]:
        deps = ",".join(task.get("depends_on") or []) or "-"
        group = task.get("parallel_group") or "-"
        print(
            f"task\t{task['id']}\t{task['status']}\trole={task['role']}\t"
            f"group={group}\tdeps={deps}\t{task['title']}"
        )


def cmd_next(project_id: str) -> None:
    path, data = load(project_id)
    ready = ready_tasks(data)
    save(path, data)
    if not ready:
        print("none")
        return
    for task in ready:
        group = task.get("parallel_group") or "-"
        print(f"{task['id']}\t{task['role']}\tgroup={group}\tworktree={task.get('worktree')}\t{task['title']}")


def cmd_start(project_id: str, task_id: str) -> None:
    path, data = load(project_id)
    refresh_ready(data)
    task = get_task(data, task_id)
    if task["status"] not in ("ready", "pending", "in_progress"):
        raise SystemExit(f"orchestrate: cannot start {task_id} from status={task['status']}")
    if not deps_satisfied(task, task_map(data)):
        raise SystemExit(f"orchestrate: dependencies not done for {task_id}")
    task["status"] = "in_progress"
    data["status"] = "in_progress"
    save(path, data)
    print(f"started\t{task_id}")


def cmd_done(project_id: str, task_id: str, artifact: str | None) -> None:
    path, data = load(project_id)
    task = get_task(data, task_id)
    task["status"] = "done"
    if artifact:
        task["artifact"] = artifact
    refresh_ready(data)
    if all(t["status"] == "done" for t in data["tasks"]):
        data["status"] = "done"
    elif any(t["status"] == "failed" for t in data["tasks"]):
        data["status"] = "blocked"
    else:
        data["status"] = "in_progress"
    save(path, data)
    print(f"done\t{task_id}")


def cmd_fail(project_id: str, task_id: str, note: str | None) -> None:
    path, data = load(project_id)
    task = get_task(data, task_id)
    task["status"] = "failed"
    if note:
        task["notes"] = note
    data["status"] = "blocked"
    save(path, data)
    print(f"failed\t{task_id}")


def main(argv: list[str]) -> None:
    if len(argv) < 2:
        raise SystemExit(
            "usage: agent_orch.py list|status|next|start|done|fail ..."
        )
    cmd = argv[1]
    if cmd == "list":
        cmd_list()
    elif cmd == "status":
        cmd_status(argv[2])
    elif cmd == "next":
        cmd_next(argv[2])
    elif cmd == "start":
        cmd_start(argv[2], argv[3])
    elif cmd == "done":
        artifact = None
        args = argv[2:]
        if "--artifact" in args:
            i = args.index("--artifact")
            artifact = args[i + 1]
            args = args[:i] + args[i + 2 :]
        cmd_done(args[0], args[1], artifact)
    elif cmd == "fail":
        note = None
        args = argv[2:]
        if "--note" in args:
            i = args.index("--note")
            note = args[i + 1]
            args = args[:i] + args[i + 2 :]
        cmd_fail(args[0], args[1], note)
    else:
        raise SystemExit(f"unknown command: {cmd}")


if __name__ == "__main__":
    main(sys.argv)
