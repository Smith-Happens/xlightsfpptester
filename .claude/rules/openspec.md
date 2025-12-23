---
paths:
  - openspec/*
  - skills/spec-gen/*
---
# OpenSpec Rules

## Overview

OpenSpec manages implementation specifications. Each TaskMaster subtask maps to one proposal.

## Structure

```
openspec/
├── project.md                    # Project overview
├── changes/
│   ├── [change-id]/
│   │   └── proposal.md          # Implementation spec
│   └── TASKMASTER_OPENSPEC_MAP.md
└── proposals/
```

## Proposal Content

Each proposal includes:

| Section | Content |
|---------|---------|
| Title | From subtask.title |
| Description | Implementation details |
| Test Strategy | From subtask.testStrategy |
| Acceptance Criteria | Done conditions |
| Dependencies | Blocking tasks |
| Dependency Contracts | From discovery docs |

## Dependency Contracts (REQUIRED)

Proposals MUST reference `docs/discovery/dependencies/`:

```markdown
## Dependency Contracts

### axios 1.6.0
- Timeout: MUST set (default is infinite)
- Error handling: Check error.response vs error.request

### macOS Accessibility
- Permission: Check AXIsProcessTrusted() before use
```

## Mapping

```markdown
## Master Task 1: User Authentication
- Subtask 1.1 → Proposal: user-authentication-subtask-1
- Subtask 1.2 → Proposal: user-authentication-subtask-2
```

## Pre-Generation Check

Before generating proposals, verify:

```bash
ls docs/discovery/dependencies/
# Must have dependency-manifest.yaml
```

If missing, HALT and request dependency documentation capture.
