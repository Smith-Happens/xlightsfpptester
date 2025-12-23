---
paths:
  - skills/plan-guardian/*
  - .claude/plan-digest.json
  - .claude/guardian-*
---
# Plan Guardian Rules

## Overview

Background drift detection agent that monitors for plan deviation.

## How It Works

1. Creates Plan Digest from PRD at pipeline start
2. Samples work every N actions
3. Compares changes against plan
4. Injects warnings when drift detected

## Response Levels

| Level | Score | Action |
|-------|-------|--------|
| OK | > 0.8 | Continue silently |
| WARN | 0.6-0.8 | Warning injected |
| DRIFT | 0.4-0.6 | Execution paused |
| HALT | < 0.2 | Blocked, human required |

## Warning Format

```
[GUARDIAN:WARN] Potential drift detected.
Concern: Implementation adding OAuth flow.
Plan states: "API-key-only authentication for MVP"
Action: Review and confirm this is intentional.
```

## Configuration

`.claude/guardian-config.json`:

```json
{
  "enabled": true,
  "samplingRate": 5,
  "sensitivity": "normal",
  "phases": {
    "7": {"samplingRate": 3, "sensitivity": "strict"}
  }
}
```

## Key Files

- `.claude/plan-digest.json` — Lightweight plan summary
- `.claude/guardian-log.jsonl` — Assessment audit trail
- `.claude/guardian-config.json` — Runtime config

## Commands

```
> enable plan guardian
> disable plan guardian
```

## What It Monitors

- Scope creep
- Architecture deviation
- Constraint violations
- Unplanned dependencies
- Feature drift
