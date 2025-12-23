---
paths:
  - .taskmaster/*
  - skills/prd-to-tasks/*
  - skills/task-decomposer/*
---
# TaskMaster Rules

## Overview

TaskMaster decomposes PRD into hierarchical tasks with dependencies.

## Commands

```bash
# Parse PRD into tasks
npx task-master-ai parse-prd docs/PRD.md

# List all tasks
npx task-master-ai list

# Get next task
npx task-master-ai next

# Show task details
npx task-master-ai show <id>

# Update task status
npx task-master-ai set-status <id> <status>
```

## Task Structure

```json
{
  "master": {
    "tasks": [
      {
        "id": 1,
        "name": "User Authentication",
        "subtasks": [
          {"id": 1, "title": "Create user model", "testStrategy": "..."},
          {"id": 2, "title": "Add authentication", "testStrategy": "..."}
        ]
      }
    ]
  }
}
```

## Key Files

- `.taskmaster/tasks/tasks.json` — Task hierarchy
- `.taskmaster/reports/` — Complexity analysis
- `.taskmaster/config.json` — Configuration

## Task Fields

| Field | Purpose |
|-------|---------|
| id | Unique identifier |
| title | Short description |
| description | Detailed spec |
| testStrategy | How to test |
| acceptanceCriteria | Done conditions |
| dependencies | Blocking tasks |
| priority | Execution order |

## Mapping to OpenSpec

Each subtask generates exactly ONE OpenSpec proposal:

```
Master Task 1 (3 subtasks) → 3 proposals
Master Task 2 (4 subtasks) → 4 proposals
Total: 7 proposals
```

## Large PRD Warning

PRDs > 25K tokens require chunked processing:

```bash
.claude/lib/large-file-reader.sh docs/PRD.md
```

The prd-to-tasks skill handles this automatically.
