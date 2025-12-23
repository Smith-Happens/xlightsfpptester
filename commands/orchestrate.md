---
description: Start full pipeline automation (Phase 1 → Phase 12)
---

# Pipeline Orchestration - Master Control

**🔧 WORKAROUND MODE ACTIVE** - Bypasses broken UserPromptSubmit hooks for pipeline startup.

## Your Task

You are activating the **Pipeline Orchestration** skill (`PIPELINE_ORCHESTRATION_V1`) to manage the complete development lifecycle from Phase 1 through Phase 12.

## Prerequisites Check

Before starting, verify:

```bash
# 1. PRD exists
[ -f docs/PRD.md ] && echo "✅ PRD found" || echo "❌ PRD missing"

# 2. Environment configured
[ -f .env ] && echo "✅ .env found" || echo "⚠️  .env missing (optional)"

# 3. Git repo initialized
git rev-parse --git-dir >/dev/null 2>&1 && echo "✅ Git initialized" || echo "❌ Git not initialized"

# 4. Tools available
which task-master && echo "✅ TaskMaster available" || echo "❌ TaskMaster missing"
which jq && echo "✅ jq available" || echo "❌ jq missing"
```

## Pipeline Overview (12 Phases)

You will orchestrate these 12 phases (Phase 1-12):

### Phase 1: Ideation (Optional)
- Vision elicitation and problem space exploration
- Blue-sky brainstorming and opportunity analysis
- If clear PRD exists, skip to Phase 3
- **Signal**: `PHASE1_COMPLETE`

### Phase 2: Project Discovery (Optional)
- Interactive PRD generation through guided stages
- If PRD exists, skip to Phase 3
- **Signal**: `PHASE2_COMPLETE`

### Phase 3: PRD Validation
- Validate PRD against v2.0 schema
- Check layers, interfaces, EARS format
- **Manual Gate**: Approve PRD validation
- **Signal**: `PHASE3_COMPLETE`

### Phase 4: PRD Audit
- Comprehensive 90-dimension quality audit
- Select audit profile (quick/security/production/full)
- **Manual Gate**: Resolve critical findings, acknowledge high findings
- **Signal**: `PHASE4_COMPLETE`

### Phase 5: Task Decomposition & Planning
- Parse PRD with TaskMaster
- Generate task hierarchy with dependencies
- Perform coupling analysis
- **Manual Gate**: Approve task breakdown
- **Signal**: `PHASE5_COMPLETE`

### Phase 6: Specification Generation
- Create OpenSpec proposals for coupled tasks
- Generate test strategies
- Define interfaces and contracts
- **Signal**: `PHASE6_COMPLETE`

### Phase 7: TDD Implementation
- Write tests first (RED phase)
- Implement code to pass tests (GREEN phase)
- Refactor with quality improvements (REFACTOR phase)
- **Signal**: `PHASE7_COMPLETE`

### Phase 8: Code Review Gate
- Human code review between implementation and testing
- Quality, security, and maintainability validation
- **Manual Gate**: Approve code or request fixes
- **Signal**: `PHASE8_COMPLETE`

### Phase 9: Component Integration Testing
- Validate component interactions
- Test API contracts
- Verify data flows
- **Signal**: `PHASE9_COMPLETE`

### Phase 10: E2E Production Validation
- Run end-to-end user workflows
- Validate production readiness
- **Manual Gate**: Request GO/NO-GO decision
- **Signal**: `PHASE10_COMPLETE` (after approval)

### Phase 11: Deployment & Rollout
- Deploy to staging
- Run canary deployment
- Full production rollout
- **Manual Gate**: Request production deployment approval
- **Signal**: `PHASE11_COMPLETE`

### Phase 12: Rollback (If Needed)
- Automated rollback procedures
- Health check monitoring
- State restoration
- **Signal**: `PHASE12_COMPLETE`

## Execution Steps

### Step 1: Initialize Pipeline State

```bash
# Create state directory
mkdir -p .claude/.signals

# Initialize workflow state
cat > .claude/pipeline-state.json <<'EOF'
{
  "currentPhase": 1,
  "phases": {
    "1": {"status": "pending", "name": "Ideation"},
    "2": {"status": "pending", "name": "Discovery"},
    "3": {"status": "pending", "name": "PRD Validation"},
    "4": {"status": "pending", "name": "PRD Audit"},
    "5": {"status": "pending", "name": "Task Decomposition"},
    "6": {"status": "pending", "name": "Specification"},
    "7": {"status": "pending", "name": "Implementation"},
    "8": {"status": "pending", "name": "Code Review"},
    "9": {"status": "pending", "name": "Integration Testing"},
    "10": {"status": "pending", "name": "E2E Validation"},
    "11": {"status": "pending", "name": "Deployment"},
    "12": {"status": "pending", "name": "Rollback"}
  },
  "signals": {},
  "lastSignal": null,
  "startTime": "'$(date -u +%Y-%m-%dT%H:%M:%SZ)'"
}
EOF

echo "✅ Pipeline state initialized"
```

### Step 2: Start Phase 3 (PRD Validation)

If PRD exists, start validation:

```
/validate-prd
```

**Wait for**: Phase 3 completion signal and user approval

### Step 3: Phase 4 PRD Audit

Run comprehensive PRD quality audit:

```
/audit-prd
```

Select audit profile when prompted:
- Quick (7 audits, ~30 min)
- Security (8 audits, ~2 hrs)
- Production (10 audits, ~2 hrs)
- Full (90 audits, ~4 hrs)

**Wait for**: Resolve critical findings, acknowledge high findings

### Step 4: Start Phase 5 (Task Decomposition)

Activate the prd-to-tasks skill:

```
/parse-prd
```

Or manually:
```bash
task-master parse-prd docs/PRD.md
```

**Wait for**: Phase 5 completion signal and user approval of task breakdown

### Step 5: Monitor Automatic Phase Transitions

The PostToolUse hook will automatically:
- Detect phase completion signals
- Inject next phase activation codewords
- Transition to subsequent phases

**You should monitor for these signals:**
- `PHASE5_COMPLETE` → Triggers `/generate-specs` (Phase 6)
- `PHASE6_COMPLETE` → Triggers `/implement-tdd` (Phase 7)
- `PHASE7_COMPLETE` → Triggers `/code-review` (Phase 8)
- `PHASE8_COMPLETE` → Triggers `/validate-integration` (Phase 9)
- `PHASE9_COMPLETE` → Triggers `/validate-e2e` (Phase 10)
- `PHASE10_COMPLETE` → Triggers `/deploy` (Phase 11)

### Step 6: Handle Manual Approval Gates

**Gate 1: Phase 3 PRD Validation**
- User must approve PRD validation results

**Gate 2: Phase 4 PRD Audit**
- Resolve all critical findings
- Acknowledge high-severity findings

**Gate 3: Phase 5 Task Breakdown**
- User must approve generated task breakdown

**Gate 4: Phase 8 Code Review**
- Human code review approval required
- Option to approve or request fixes

**Gate 5: Phase 10 → Phase 11 (GO/NO-GO Decision)**

After E2E validation completes, you MUST ask the user:

```
**🚦 GO/NO-GO DECISION REQUIRED**

Phase 10 E2E validation is complete. Before proceeding to deployment:

1. Review test results
2. Check production readiness
3. Verify rollback procedures

**Do you approve proceeding to Phase 11 deployment?**
- Type "GO" to approve and continue
- Type "NO-GO" to halt pipeline
```

**Gate 6: Phase 11 Production Deployment**

Before production rollout:

```
**🚀 PRODUCTION DEPLOYMENT APPROVAL REQUIRED**

Staging deployment successful. Ready for production rollout.

**Approve production deployment?**
- Type "DEPLOY PRODUCTION" to proceed
- Type "CANCEL" to abort
```

## Error Handling & Recovery

### If Phase Fails

```bash
# Check last error
tail -50 .claude/logs/pipeline.log

# Check current state
jq . .claude/pipeline-state.json

# Retry current phase
# Use the appropriate slash command for the failed phase
```

### If Signal Detection Fails

Manually inject the activation codeword:

```
[ACTIVATE:IDEATION_V1]               # For Phase 1
[ACTIVATE:PHASE2_DISCOVERY_V1]       # For Phase 2
[ACTIVATE:PRD_VALIDATOR_V2]          # For Phase 3
[ACTIVATE:PRD_AUDIT_V1]              # For Phase 4
[ACTIVATE:PRD_TO_TASKS_V1]           # For Phase 5
[ACTIVATE:SPEC_GEN_V1]               # For Phase 6
[ACTIVATE:TDD_IMPLEMENTER_V1]        # For Phase 7
[ACTIVATE:CODE_REVIEW_GATE_V1]       # For Phase 8
[ACTIVATE:INTEGRATION_VALIDATOR_V1]  # For Phase 9
[ACTIVATE:E2E_VALIDATOR_V1]          # For Phase 10
[ACTIVATE:DEPLOYMENT_ORCHESTRATOR_V1] # For Phase 11
[ACTIVATE:DEPLOYMENT_ROLLBACK_V1]    # For Phase 12
```

Or use slash commands:
```
/ideate              # Phase 1
/discover            # Phase 2
/validate-prd        # Phase 3
/audit-prd           # Phase 4
/parse-prd           # Phase 5
/generate-specs      # Phase 6
/implement-tdd       # Phase 7
/code-review         # Phase 8
/validate-integration # Phase 9
/validate-e2e        # Phase 10
/deploy              # Phase 11
/rollback            # Phase 12
```

## Progress Monitoring

### Real-Time Dashboard

```bash
# Start web dashboard
python3 .claude/monitor-dashboard.py
# Open: http://localhost:8888
```

### CLI Monitoring

```bash
# Watch pipeline status
watch -n 2 'jq ".currentPhase,.phases" .claude/pipeline-state.json'

# Stream logs
tail -f .claude/logs/pipeline.log

# Check signals
ls -lth .claude/.signals/
```

## Automation Level

**95% Automation:**
- ✅ Phase 1 → 2: Automatic (if ideation complete)
- ✅ Phase 2 → 3: Automatic (if PRD exists)
- ⚠️  Phase 3 → 4: **Manual approval** (PRD validation)
- ⚠️  Phase 4 → 5: **Manual approval** (PRD audit gate)
- ⚠️  Phase 5 → 6: **Manual approval** (task breakdown)
- ✅ Phase 6 → 7: Automatic (PostToolUse hook)
- ✅ Phase 7 → 8: Automatic (PostToolUse hook)
- ⚠️  Phase 8 → 9: **Manual approval** (code review gate)
- ✅ Phase 9 → 10: Automatic (PostToolUse hook)
- ⚠️  Phase 10 → 11: **Manual approval** (GO/NO-GO gate)
- ⚠️  Phase 11 production: **Manual approval** (deployment gate)

**6 Human Decision Points:**
1. Phase 3 → PRD validation approval
2. Phase 4 → PRD audit gate (critical findings, acknowledge high)
3. Phase 5 → Task breakdown approval
4. Phase 8 → Code review approval
5. Phase 10 → GO/NO-GO decision
6. Phase 11 → Production deployment approval

## Expected Timeline

Typical timeline for medium-sized project (50-100 tasks):

- Phase 1: 30-60 minutes (optional ideation, if needed)
- Phase 2: 30-60 minutes (optional discovery, if needed)
- Phase 3: 5-10 minutes (PRD validation)
- Phase 4: 30 min - 4 hours (PRD audit, depending on profile)
- Phase 5: 5-10 minutes (task generation)
- Phase 6: 15-30 minutes (spec generation, test strategies)
- Phase 7: 2-4 hours (TDD implementation)
- Phase 8: 15-30 minutes (code review)
- Phase 9: 30-60 minutes (integration testing)
- Phase 10: 30-60 minutes (E2E validation)
- Phase 11: 30-60 minutes (deployment)
- Phase 12: As needed (rollback, if deployment fails)

**Total: 5-10 hours of development (with full audit)**

## Success Criteria

Pipeline complete when:
- ✅ All 12 phases (1-12) show "complete" status
- ✅ PRD audit passed (no critical, high acknowledged)
- ✅ All tests passing
- ✅ Code review approved
- ✅ Production deployment successful
- ✅ No errors in logs
- ✅ Signal: `PHASE11_COMPLETE` emitted

## Troubleshooting

**Pipeline stuck?**
- Check `.claude/pipeline-state.json` for current phase
- Review `.claude/logs/pipeline.log` for errors
- Use slash commands to manually advance phases

**Automatic transitions not working?**
- Verify PostToolUse hook is executing (check logs)
- Manually inject codewords if detection fails
- Fall back to slash commands for reliability

**Phase 4 blocked (audit)?**
- Resolve all critical findings before proceeding
- Type "acknowledge" to accept high-severity items

**Phase 8 blocked (code review)?**
- Requires human code review approval
- Type "approve" to proceed or "reject" to request fixes

**Phase 10 or 11 blocked?**
- These require manual approval - check for approval prompts
- Type "GO" or "DEPLOY PRODUCTION" to proceed

## Notes

- This command starts the FULL pipeline (all 12 phases)
- For individual phase control, use specific slash commands
- PostToolUse hook handles automatic transitions (Phase 6-7, 9-10)
- Manual intervention at 6 approval gates
- Progress saved at each phase (can resume from checkpoint)

## Related Commands

- `/ideate` - Phase 1 only
- `/discover` - Phase 2 only
- `/validate-prd` - Phase 3 only
- `/audit-prd` - Phase 4 only
- `/parse-prd` - Phase 5 only
- `/generate-specs` - Phase 6 only
- `/implement-tdd` - Phase 7 only
- `/code-review` - Phase 8 only
- `/validate-integration` - Phase 9 only
- `/validate-e2e` - Phase 10 only
- `/deploy` - Phase 11 only
- `/rollback` - Phase 12 only
