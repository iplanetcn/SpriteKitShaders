# Task graph fields

Project JSON files under `.agents/orchestration/projects/`:

| Field | Type | Meaning |
| --- | --- | --- |
| `project_id` | string | Short id (`003`) |
| `title` | string | Human title |
| `spec_dir` | string | Path to spec folder |
| `status` | string | `planned` \| `in_progress` \| `blocked` \| `review_ready` \| `done` |
| `tasks[]` | array | DAG nodes |

### Task node

| Field | Type | Meaning |
| --- | --- | --- |
| `id` | string | Unique within project |
| `role` | string | See `roles.md` |
| `title` | string | Short description |
| `depends_on` | string[] | Task ids that must be `done` |
| `parallel_group` | string\|null | Same group ⇒ eligible to run together |
| `worktree` | bool | Prefer isolated git worktree |
| `branch` | string\|null | Branch name when using worktree |
| `paths` | string[] | Path hints / ownership |
| `status` | string | `pending` \| `ready` \| `in_progress` \| `done` \| `failed` \| `blocked` |
| `artifact` | string\|null | Output path or run id |
| `notes` | string | Free text |
