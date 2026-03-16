---
name: backlog-md
description: >
  Backlog.md issues store for a team of agents. Tasks live as Markdown files in your
  configured backlog directory (default: `backlog/tasks/`). Status is a field on each
  task file; state transitions happen via the `backlog` CLI. Supports dependencies,
  acceptance criteria, Kanban board view, and a browser UI.
  Activate when: `issue:create` — work needs tracking across sessions; `issue:update` —
  claiming, updating, or completing a task; `issue:read` — checking available or
  in-progress work; `issue:ready` — finding actionable work at session start or before
  planning.
  DO NOT USE FOR: decisions, insights, or context — use the memory skill.
  Inbox messages — use the inbox skill.
license: MIT
metadata:
  version: "0.1"
---

## Overview

Tasks are stored as Markdown files managed by the `backlog` CLI. View the board with
`backlog board`; open the browser UI with `backlog browser`.

**Status workflow:**

| Status        | Meaning                                       |
| ------------- | --------------------------------------------- |
| `To Do`       | Unstarted — ready to claim                    |
| `In Progress` | Claimed by an agent this session              |
| `Done`        | Completed; archive with `backlog task archive` |

> **Task IDs** use the prefix configured during `backlog init` (e.g. `task-1`, `BACK-1`).
> Run `backlog task list --plain` to see the actual IDs in your project.

---

## Session Start

Run these at the top of each session:

```sh
# 1. Your claimed work from prior sessions
backlog task list -s "In Progress" --plain

# 2. Available work
backlog task list -s "To Do" --plain
```

**Recovery from a prior session:** Read the `## Notes` section of each in-progress task
you own:

```sh
backlog task task-N --plain     # replace task-N with your task ID
```

Find `COMPLETED:` / `IN PROGRESS:` / `NEXT:` in the Notes — that is your resumption
point.

---

## Create `issue:create`

```sh
# Minimal
backlog task create "Add OAuth System"

# With full context (recommended for agents)
backlog task create "Add OAuth System" \
  -d "Implement Google and GitHub OAuth flows" \
  --priority high \
  --ac "Must pass auth tests,Must not break existing sessions" \
  --dep task-3

# Discovered while working on another task
backlog task create "Fix token refresh bug" \
  -d "Found while implementing OAuth — token refresh fails after 1h" \
  --priority medium \
  --notes "Discovered while working on task-7"
```

**Always provide on every task:**

- `-d "..."` — what needs to be done; specific enough to start without asking
- `--ac "..."` — comma-separated acceptance criteria; what completion looks like

**Before creating:** search for duplicates first:

```sh
backlog search "oauth" --plain
backlog task list -s "To Do" --plain
```

---

## Claim `issue:update`

Before claiming, check for unresolved dependencies:

```sh
backlog task task-N --plain     # look at ## Dependencies — any [ ] items?
```

Claim by setting status to "In Progress" and assigning to yourself:

```sh
backlog task edit task-N -s "In Progress" -a @{agent-name}
```

---

## Update Notes (Compaction Survival) `issue:update`

Context compaction discards conversation history. Before any long operation or when
ending a session, write a progress snapshot into the task's Notes field.

```sh
backlog task edit task-N --notes $'COMPLETED: initial schema\nIN PROGRESS: writing tests\nNEXT: fix failing test in auth.test.ts\nKEY DECISIONS: using JWT not sessions'
```

**Notes format:**

```
COMPLETED: {what is fully done}
IN PROGRESS: {exact current state — be specific, not vague}
NEXT: {first concrete action when resuming}
KEY DECISIONS: {choices made that affect future work}
```

> Use `--notes` to **replace** the notes field (rolling snapshot).
> Use `--append-notes` only when you want to accumulate a log rather than overwrite.

**When to write notes:**

- Before any file-heavy implementation run
- When ending a session or handing off
- Any time you would lose context if the conversation reset right now

---

## Complete `issue:update`

When a task is done:

```sh
# 1. Write final snapshot
backlog task edit task-N --notes "COMPLETED: all acceptance criteria met. Shipped OAuth with Google + GitHub"

# 2. Mark as Done
backlog task edit task-N -s "Done"

# 3. Archive (removes from active board; optional — or run backlog cleanup in batch)
backlog task archive task-N
```

After completing, check if any other tasks listed this one as a dependency — those tasks
are now unblocked.

---

## Ready Tasks `issue:ready`

Returns "To Do" tasks with no unresolved dependencies.

**Three-step process:**

1. List all "To Do" tasks: `backlog task list -s "To Do" --plain`
2. For each task, check `backlog task task-N --plain` — look at `## Dependencies`;
   skip any with `[ ]` (incomplete) items
3. Sort by priority: `high` → `medium` → `low` → unset

```sh
# Quick ready-work scan
backlog task list -s "To Do" --plain
```

---

## MCP Integration (optional)

For agents that support MCP (Claude Code, Cursor, Codex, Gemini CLI), Backlog.md also
exposes its workflow via a native MCP server. Run `backlog init` and choose the
**MCP connector** option to auto-configure it. Once connected, the workflow resource
`backlog://docs/task-workflow` provides the full agent workflow guide.

CLI commands documented in this skill remain valid regardless of whether MCP is also
configured.

---

## Rules

- Search before creating: `backlog search "keyword" --plain` and `backlog task list -s "To Do" --plain` — avoid duplicates
- Claim before starting: set status to "In Progress" and assign to yourself
- Check `## Dependencies` before claiming — don't start blocked work
- **Notes is a rolling snapshot** — use `--notes` to replace; keep it current at all times
- Write a Notes snapshot before any long operation and before ending a session
- When you complete a task, check if any other tasks depended on it — unblock them
- Link lineage: when a new task surfaces while working on another, add `--notes "Discovered while working on task-N"` to connect the thread
- Always use `--plain` when reading task output in agent sessions — avoids interactive TUI
