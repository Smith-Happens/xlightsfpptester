# Pipeline Rules

The 12-phase development pipeline with signal-driven transitions.

## Phase Flow

```
Ideation(1) → Discovery(2) → PRD Validation(3) → PRD Audit(4)
    → Task Decomposition(5) → Specification(6) → TDD(7)
    → Code Review(8) → Integration(9) → E2E(10)
    → Deployment(11) → Rollback(12)
```

## Human Gates

| Phase | Gate Type |
|-------|-----------|
| 3 | Approve PRD |
| 4 | Approve Audit |
| 5 | Approve Tasks |
| 8 | Conditional Review |
| 10 | GO/NO-GO |
| 11 | Approve Deploy |

## Signal System

Signals are JSON files in `.claude/.signals/`:

```json
{
  "signal": "PHASE2_COMPLETE",
  "phase": "phase2-complete",
  "timestamp": "2025-01-15T10:30:00Z"
}
```

Hooks detect signals and inject next skill activation.

## Error Recovery

| Signal | Recovery |
|--------|----------|
| PRD_VALIDATION_FAILED | Return to Phase 2 |
| PRD_AUDIT_BLOCKED | Return to Phase 3 |
| CODE_REVIEW_REJECTED | Return to Phase 7 |
| DEPLOYMENT_FAILED | Auto-trigger Phase 12 |
| GUARDIAN_HALT | Human review required |

## Pipeline Modes

| Mode | Phases | Use Case |
|------|--------|----------|
| full | 1-12 | Complete product |
| component | 1-9 | Library/component |
| prototype | 2,5,7 | Quick validation |
