# Error Recovery Guide

This document describes how the dev-system pipeline handles errors and how to recover from common failure scenarios.

## Error Categories

### 1. Agent Failures

**Symptoms**: Agent doesn't produce expected output, returns error, or times out.

**Recovery**:
```
1. Check agent logs in .claude/logs/
2. Verify agent has required tools (see agent frontmatter)
3. Retry with explicit context: "Please retry {task}, the previous attempt failed because {reason}"
4. If persistent, escalate to human with: "Agent {name} failed. Manual intervention needed."
```

**Automatic Actions**:
- Orchestrator marks task as `blocked`
- Pipeline state records failure reason
- Human gate triggered for decision

### 2. Quality Gate Failures

**Symptoms**: Code review fails, tests fail, security scan finds blocking issues.

**Recovery**:
```
1. Read gate output for specific failures
2. Address each finding:
   - Test failures: Fix code, re-run tests
   - Review findings: Apply requested changes
   - Security issues: Remediate vulnerabilities
3. Re-submit to gate
4. If 3+ failures: Consider scope reduction
```

**Commands**:
- `/gate-status` - Show current gate blockers
- `/gate-override` - Request human override (with justification)

### 3. Phase Rollback Required

**Symptoms**: Work in current phase fundamentally flawed, need to return to earlier phase.

**Recovery**:
```
1. Run /rollback {phase-number}
2. System archives current phase work to .claude/archived/
3. Pipeline state resets to end of {phase-number}
4. Resume from that checkpoint
```

**Example**:
```bash
# Discovered PRD missing critical requirement during Phase 7
/rollback 2

# System response:
# Rolling back to Phase 2 (Discovery)
# Archived: Phase 3-7 work to .claude/archived/2024-01-15-1430/
# State: Ready to continue Phase 2
```

### 4. Context Window Exhausted

**Symptoms**: Claude responses become incomplete, loses track of context, starts hallucinating.

**Recovery**:
```
1. Immediately run /checkpoint
2. Close current terminal
3. Open new Claude Code terminal
4. Run: /resume
5. Continue from checkpoint
```

**Prevention**:
- Follow session boundary recommendations (see SESSION-BOUNDARIES.md)
- Run /checkpoint before complex operations
- Close terminal after each phase closeout

### 5. Pipeline State Corruption

**Symptoms**: .claude/pipeline-state.json invalid, conflicting signals, phase mismatch.

**Recovery**:
```
1. Check for backup: .claude/pipeline-state.json.bak
2. If backup exists: cp .claude/pipeline-state.json.bak .claude/pipeline-state.json
3. If no backup, reconstruct from artifacts:
   - Run session-master
   - Select "Detect state from artifacts"
4. Verify reconstruction is accurate
```

**Manual Reconstruction**:
```bash
# Read artifacts to determine phase
ls docs/PRD.md          # Phase 2+ if exists
ls .taskmaster/tasks/   # Phase 5+ if exists
ls openspec/changes/    # Phase 6+ if exists
ls tests/               # Phase 7+ if tests pass

# Create minimal pipeline-state.json
echo '{"current_phase": N, "status": "in_progress"}' > .claude/pipeline-state.json
```

### 6. Guardian Halt (Drift Detection)

**Symptoms**: Plan Guardian detects significant drift, halts implementation.

**Recovery**:
```
1. Review drift report in .claude/guardian/drift-{timestamp}.md
2. Assess drift severity:
   - Minor: Document justification, continue
   - Major: Return to specification to update
   - Critical: Escalate to human for PRD revision
3. If proceeding: /guardian-acknowledge {drift-id}
4. If reverting: /rollback {appropriate-phase}
```

**Drift Thresholds**:
| Score | Severity | Action |
|-------|----------|--------|
| > 0.9 | None | Continue |
| 0.8-0.9 | Minor | Log, continue |
| 0.6-0.8 | Major | Pause, review |
| < 0.6 | Critical | Halt, human decision |

### 7. External Service Failures

**Symptoms**: MCP server unavailable, API rate limited, network issues.

**Recovery**:
```
1. Check service status
2. If temporary: Wait and retry
3. If persistent: Switch to fallback if available
4. If no fallback: Document gap, proceed with limitation
```

**Fallbacks**:
| Service | Fallback |
|---------|----------|
| Firecrawl | Manual web research |
| GitHub API | Local git commands |
| Taskmaster MCP | Direct tasks.json edit |

### 8. Build/Test Infrastructure Failures

**Symptoms**: npm install fails, tests hang, build tools missing.

**Recovery**:
```
1. Check error output for specific issue
2. Common fixes:
   - npm install: Clear node_modules, npm cache clean
   - Tests hang: Increase timeout, check for async issues
   - Missing tools: Run setup script
3. If environment corrupt: Consider fresh clone
```

## Recovery Commands

| Command | Purpose |
|---------|---------|
| `/rollback` | Return to previous phase |
| `/rollback {N}` | Return to specific phase |
| `/checkpoint` | Save current state immediately |
| `/resume` | Resume from last checkpoint |
| `/gate-status` | Show gate blockers |
| `/guardian-status` | Show drift status |
| `/close-phase` | Gracefully close current phase |

## Escalation Path

When automatic recovery fails:

```
1. Agent retries exhausted
   ↓
2. Orchestrator marks as blocked
   ↓
3. Human gate presented with:
   - What failed
   - What was tried
   - Options for resolution
   ↓
4. Human decides:
   - Retry with guidance
   - Skip/defer
   - Manual intervention
   - Abort project
```

## Recovery Logs

All recovery actions are logged to:
- `.claude/logs/recovery-{date}.log`
- `.claude/pipeline-state.json` (recovery_history array)

Log format:
```json
{
  "timestamp": "2024-01-15T14:30:00Z",
  "error_type": "agent_failure",
  "agent": "security-auditor",
  "phase": 4,
  "task_id": "task-7",
  "recovery_action": "retry",
  "outcome": "success",
  "attempts": 2
}
```

## Prevention Checklist

Before starting each phase:
- [ ] Pipeline state is valid
- [ ] Required tools are accessible
- [ ] Context usage is reasonable (< 100K tokens)
- [ ] Previous phase closeout complete
- [ ] Checkpoints from prior phases available

## Emergency Procedures

### Complete Pipeline Reset

If everything is broken and you need a fresh start:

```bash
# Preserve what you can
cp docs/PRD.md ~/backup-PRD.md
cp .taskmaster/tasks/tasks.json ~/backup-tasks.json

# Reset pipeline state
rm -rf .claude/
rm -rf .phase-work/

# Reinitialize
mkdir -p .claude
echo '{"current_phase": 1, "status": "not_started"}' > .claude/pipeline-state.json

# Restore preserved work
cp ~/backup-PRD.md docs/PRD.md
# Manually set phase based on what was preserved
```

### Contact Points

- GitHub Issues: https://github.com/turbobeest/dev-system/issues
- Documentation: docs/
- Agent definitions: agents/
