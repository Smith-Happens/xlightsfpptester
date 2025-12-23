---
name: output-format-validator
description: Post-execution hook that validates agent output format compliance
trigger: post-execution
applies_to: all-agents
---

# Output Format Validator Hook

## Purpose

This hook runs after agent execution to validate that outputs conform to expected format standards. It ensures consistent, parseable outputs across all agents.

## Validation Rules

### 1. Required Output Envelope

All agent outputs should include:

```
**Result**: {deliverable}
**Confidence**: high | medium | low
**Verification**: {how to verify}
```

**Validation**: Check for presence of these three fields in output.

### 2. Confidence Level Values

Valid values: `high`, `medium`, `low`

**Validation**: Regex match `\*\*Confidence\*\*:\s*(high|medium|low)`

### 3. Severity Classification (Audit Outputs)

When findings are present, must use standard severities:

- `CRITICAL` - Must fix, blocks progress
- `HIGH` - Should fix, impacts quality
- `MEDIUM` - Consider fixing
- `LOW` - Nice to have

**Validation**: Findings must be tagged with `[SEVERITY]` prefix.

### 4. File References

File references must use format: `path/to/file.ext:line_number`

**Validation**: Regex match for file references should include line numbers.

### 5. Decision Boxes

Human-facing decisions must use boxed format:

```
╔═══════════════════════════════════════════════════════════════════════╗
║  TITLE                                                                ║
╠═══════════════════════════════════════════════════════════════════════╣
║  Content...                                                           ║
╚═══════════════════════════════════════════════════════════════════════╝
```

**Validation**: Human gate outputs must contain box characters.

## Validation Logic

```yaml
checks:
  - name: envelope_present
    required: true
    pattern: '\*\*Result\*\*:.*\n.*\*\*Confidence\*\*:.*\n.*\*\*Verification\*\*:'
    severity: warning
    message: "Output missing required envelope (Result/Confidence/Verification)"

  - name: confidence_valid
    required: true
    pattern: '\*\*Confidence\*\*:\s*(high|medium|low)'
    severity: warning
    message: "Confidence must be high, medium, or low"

  - name: severity_format
    applies_to: audit_outputs
    pattern: '\[(CRITICAL|HIGH|MEDIUM|LOW)\]'
    severity: warning
    message: "Findings should use [SEVERITY] prefix"

  - name: file_reference_format
    pattern: '[a-zA-Z0-9_\-\/]+\.[a-z]+:\d+'
    severity: info
    message: "File references should include line numbers"

  - name: decision_box_format
    applies_to: human_gates
    pattern: '╔═.*╗'
    severity: warning
    message: "Human-facing decisions should use boxed format"
```

## Hook Execution

### When to Run

- After every agent completes execution
- Before returning output to orchestrator
- Before human-facing presentation

### Actions on Failure

| Severity | Action |
|----------|--------|
| `error` | Block output, return for reformatting |
| `warning` | Log warning, continue with advisory |
| `info` | Log for metrics, no user notification |

### Metrics Collected

- `output_compliance_rate` - % of outputs passing all checks
- `common_violations` - Most frequently failed checks
- `agent_compliance_by_type` - Compliance rates per agent tier

## Integration

### With Pipeline State Tracker

Report compliance metrics:

```json
{
  "validation_results": {
    "agent": "security-auditor",
    "checks_passed": 4,
    "checks_failed": 1,
    "failed_checks": ["file_reference_format"],
    "compliance_rate": 0.8
  }
}
```

### With Outcome Recorder

Record validation outcomes for pattern analysis:

```yaml
validation:
  timestamp: 2024-01-15T10:30:00Z
  agent: security-auditor
  output_type: audit_findings
  compliance: partial
  issues:
    - check: file_reference_format
      count: 3
      samples: ["src/auth.ts (missing line)", "utils/crypto.js"]
```

## Gradual Rollout

1. **Phase 1**: Warning-only mode (current)
   - Log all violations
   - Don't block any outputs
   - Collect baseline metrics

2. **Phase 2**: Advisory mode
   - Show warnings to user
   - Suggest format improvements
   - Track improvement trends

3. **Phase 3**: Enforcement mode
   - Block non-compliant outputs
   - Require reformatting
   - Exception list for edge cases

## Bypass Conditions

Skip validation for:
- Session-master status outputs (special format)
- Raw tool outputs (grep, bash, etc.)
- Emergency/rollback scenarios
- Explicitly marked `format: raw` outputs
