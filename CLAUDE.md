# Dev System - Claude Code Integration

Autonomous development pipeline with 12 phases and 6 human gates. When a user points you to this system, use it as the development framework.

## How This System Works

```
USER INTENT → Session-Master → Phase Orchestrator → Specialized Agents → HUMAN GATE → Next Phase
```

**The pipeline is automated with human checkpoints.** Agents execute work autonomously until reaching a human gate that requires approval.

---

## Slash Commands (Human-Initiated)

These commands are typed by the user to invoke utilities:

| Command | Aliases | Purpose |
|---------|---------|---------|
| `/resume` | `/continue`, `/status`, `/where` | Resume previous session, show current state |
| `/skills` | `/commands`, `/help-skills` | List all available skills by category |
| `/trace` | `/traceability`, `/req` | Manage requirement traceability chain |
| `/rollback` | - | Restore project to previous phase checkpoint |
| `/close-phase` | `/checkpoint` | Seal current phase, externalize context |

### `/resume` - Check Status and Continue

```
/resume              # Show current pipeline state and continue
/resume --details    # Show detailed checkpoint information
/resume --rollback   # Show available rollback points
```

### `/trace` - Requirement Traceability

```
/trace               # Show traceability dashboard
/trace generate      # Scan artifacts and generate matrix
/trace coverage      # Report coverage metrics
/trace orphans       # Find artifacts without traces
/trace REQ-xxx-nnn   # Trace a single requirement
/trace impact REQ-xxx-nnn  # Impact analysis
```

### `/skills` - Discover Available Skills

```
/skills              # List all skills by category
/skills <category>   # Show skills in category (session, testing, etc.)
/skills search <term> # Search for skills
```

---

## Phase Skills (Auto-Activated)

These skills activate automatically at phase transitions. They run autonomously until hitting a human gate.

| Phase | Skill | Trigger |
|-------|-------|---------|
| 1 | ideation | User says "help me brainstorm" |
| 2 | discovery | After ideation or "start discovery" |
| 3 | prd-validator | After PRD created |
| 4 | prd-audit | After validation passes |
| 5 | task-decomposer | After audit approval |
| 6 | spec-gen | After task approval |
| 7 | tdd-implementer | After specs created |
| 8 | code-review-gate | After implementation (conditional) |
| 9 | integration-validator | After code review |
| 10 | e2e-validator | After integration tests |
| 11 | deployment-orchestrator | After E2E approval |
| 12 | deployment-rollback | On deployment failure |

**Background skill**: `plan-guardian` runs alongside Phases 6-9 to detect drift from original plan.

---

## Session Start Behavior

At every session start, **session-master** automatically:

1. Reads `.claude/pipeline-state.json` for current state
2. Presents status: current phase, progress, pending gates
3. Routes to appropriate phase orchestrator

**If no pipeline state exists**: Offers to initialize the pipeline or continue without it.

---

## Entry Points

### New Project (Start from Scratch)

```
User: "Help me brainstorm an idea"
→ Phase 1-2 Orchestrator activates Ideation Triad
→ Produces foundation for PRD
→ Discovery guides through 11 stages to complete PRD
```

### Existing PRD

```
User: "I have a PRD at docs/PRD.md. Begin development."
→ Phase 3-5 Orchestrator validates PRD
→ Audit runs multi-dimensional analysis
→ Task decomposition breaks into implementable units
```

### Resume Previous Session

```
User: "/resume"
→ Session-master reads pipeline-state.json
→ Shows current phase and status
→ Continues where left off
```

---

## Human Gates

At these points, the pipeline pauses for human approval:

| Gate | Phase | Options |
|------|-------|---------|
| PRD Validation | 3 | Approve / Fix / Reject |
| PRD Audit | 4 | Approve / Fix / Reject |
| Task Review | 5 | Approve / Modify / Reject |
| Code Review | 8 | Approve / Request Changes |
| E2E GO/NO-GO | 10 | GO / NO-GO |
| Deployment | 11 | Deploy / Abort |

**Gate presentation format:**
```
╔═══════════════════════════════════════════════════════════════════════╗
║  HUMAN GATE: [GATE NAME]                                              ║
╠═══════════════════════════════════════════════════════════════════════╣
║                                                                        ║
║  Before approving, please review:                                      ║
║  • [Review checklist items]                                           ║
║                                                                        ║
║  [A] APPROVE  [F] FIX FIRST  [R] REJECT                               ║
╚═══════════════════════════════════════════════════════════════════════╝
```

---

## Key Paths

| Path | Purpose |
|------|---------|
| `.claude/pipeline-state.json` | Pipeline state (persists across sessions) |
| `docs/PRD.md` | Product Requirements Document |
| `.taskmaster/tasks/tasks.json` | Task hierarchy |
| `openspec/changes/` | Implementation specifications |
| `.claude/closeouts/` | Phase summaries and checkpoints |
| `.claude/traceability/matrix.json` | Requirement traceability |

## Agent Locations

| Agent Type | Path |
|------------|------|
| Session-master | `agents/-02-pipeline-agents/-pipeline-core/session/session-master.md` |
| Phase Orchestrators | `agents/-02-pipeline-agents/-pipeline-core/phase-orchestrators/` |
| Ideation Triad | `agents/-02-pipeline-agents/-pipeline-core/pipeline-advisors/` |
| Domain Experts | `agents/-03-agents/` |

---

## Phase Orchestrators

| Orchestrator | Phases | Human Gates |
|--------------|--------|-------------|
| `phase-1-2-orchestrator` | Ideation, Discovery | Interactive |
| `phase-3-5-orchestrator` | Validation, Audit, Tasks | 3 gates |
| `phase-6-9-orchestrator` | Spec, TDD, Review, Integration | 1 gate (conditional) |
| `phase-10-orchestrator` | E2E Testing | GO/NO-GO gate |
| `phase-11-12-orchestrator` | Deployment, Rollback | 1 gate |

### The Ideation Triad (Phase 1)

Three agents work as an inseparable unit:
- **ideation-agent** — Proposes ideas, structures requirements
- **first-principles-engineer** — Challenges assumptions
- **first-principles-advisor** — Validates viability

---

## Anti-Patterns

- Never skip discovery diagrams
- Never use mock data in production tests
- Never force-push to main
- Never commit .env files
- Never proceed past a human gate without explicit approval

---

## Documentation

| Document | Purpose |
|----------|---------|
| [GETTING-STARTED.md](docs/GETTING-STARTED.md) | User onboarding guide |
| [SKILL-CATALOG.md](docs/SKILL-CATALOG.md) | Complete skill reference |
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | System architecture |
| [ERROR-RECOVERY.md](docs/ERROR-RECOVERY.md) | Recovery procedures |
| [README.md](README.md) | Full technical reference |

---

## Quick Activation Reference

| User Intent | Your Action |
|-------------|-------------|
| "Use dev-system for this project" | Read pipeline-state.json, present status, offer to initialize if needed |
| "Help me brainstorm" | Activate Ideation Triad via phase-1-2-orchestrator |
| "Start discovery" | Run 11-stage discovery process |
| "I have a PRD ready" | Route to phase-3-5-orchestrator for validation |
| "/resume" | Read pipeline-state.json, show status, continue |
| "/trace" | Show traceability dashboard |
| "/skills" | List available skills |
| "/rollback" | Show rollback options, require confirmation |
