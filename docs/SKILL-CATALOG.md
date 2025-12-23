# Skill Catalog

A complete reference of all available skills (slash commands and activation triggers) in dev-system.

## Quick Reference

### Slash Commands (Direct Invocation)

| Command | Aliases | Purpose |
|---------|---------|---------|
| `/resume` | `/continue`, `/status`, `/where` | Resume previous session, show current state |
| `/close-phase` | `/checkpoint` | Seal current phase with context externalization |
| `/rollback` | - | Restore project to previous phase checkpoint |
| `/trace` | `/traceability`, `/req` | Manage requirement traceability chain |

### Phase Skills (Auto-Activated)

| Phase | Skill | Activation Code | Purpose |
|-------|-------|-----------------|---------|
| 1 | ideation | `IDEATION_V1` | Pre-discovery brainstorming and exploration |
| 2 | discovery | `PHASE2_DISCOVERY_V1` | PRD generation through 11-stage process |
| 1-2 | web-researcher | `WEB_RESEARCHER_V1` | External research during ideation/discovery |
| 3 | prd-validator | `PRD_VALIDATOR_V2` | Schema and structure validation |
| 3 | prd-compliance-validator | - | Template compliance checking |
| 4 | prd-audit | `PRD_AUDIT_V1` | Deep multi-dimensional PRD audit |
| 5 | task-decomposer | `TASK_DECOMPOSER_V1` | Break PRD into implementable tasks |
| 5 | task-review-gate | `TASK_REVIEW_GATE_V1` | Human approval of task breakdown |
| 6 | spec-gen | `SPEC_GEN_V1` | Generate OpenSpec proposals from tasks |
| 7 | tdd-implementer | `TDD_IMPLEMENTER_V1` | RED-GREEN-REFACTOR implementation |
| 7 | mock-detector | - | Detect incomplete mock implementations |
| 8 | code-review-gate | `CODE_REVIEW_GATE_V1` | Human code review checkpoint |
| 9 | integration-validator | `INTEGRATION_VALIDATOR_V1` | Verify component integration |
| 10 | e2e-validator | `E2E_VALIDATOR_V1` | End-to-end journey validation |
| 11 | deployment-orchestrator | `DEPLOYMENT_ORCHESTRATOR_V1` | Production deployment |
| 11 | infrastructure-validator | `INFRASTRUCTURE_VALIDATOR_V1` | Infrastructure readiness check |
| 12 | deployment-rollback | `DEPLOYMENT_ROLLBACK_V1` | Production rollback capability |

---

## Session Management Skills

### `/resume` - Resume Session

**Activation**: `/resume`, `/continue`, `/status`, `/where`

Resume a previous session by reading pipeline state and presenting current status.

```
/resume              - Show current state and continue
/resume --details    - Show detailed checkpoint info
/resume --rollback   - Show available rollback points
```

**When to Use**:
- Starting work in a new terminal
- Coming back to a project after a break
- Checking current pipeline status
- Finding where you left off

---

### `/close-phase` - Close Phase

**Activation**: `/close-phase`, `/checkpoint`

Seal the current phase with complete context externalization.

**When to Use**:
- At human gate approval (end of major phase)
- When switching to a new terminal
- Before a long break from the project
- When context window is filling up

**What It Does**:
1. Verifies gate approval
2. Generates AI-written summary
3. Captures decisions with rationale
4. Preserves key conversation excerpts
5. Creates rollback checkpoint
6. Confirms safe to close terminal

---

### `/rollback` - Rollback

**Activation**: `/rollback`, `/rollback <phase>`

Restore the project to a previous phase checkpoint.

```
/rollback           - Show available rollback points
/rollback 5         - Rollback to Phase 5
```

**When to Use**:
- Specifications were wrong, need to redo
- Implementation went in wrong direction
- Major requirements change
- Fundamental issues discovered in testing

**Safety**:
- Archives work (doesn't delete)
- Requires human confirmation
- Shows impact before proceeding

---

## Traceability Skills

### `/trace` - Traceability

**Activation**: `/trace`, `/traceability`, `/req`

Manage requirement traceability from REQ → US → TASK → SPEC → CODE → TEST.

```
/trace                      - Show traceability dashboard
/trace generate             - Scan artifacts and generate matrix
/trace coverage             - Report coverage metrics
/trace orphans              - Find artifacts without proper traces
/trace REQ-xxx-nnn          - Show full trace chain for a requirement
/trace impact REQ-xxx-nnn   - Show what would be affected if REQ changes
/trace validate             - Verify all trace links are valid
/trace suggest              - Auto-suggest traces for orphan artifacts
```

**When to Use**:
- Verifying requirement coverage
- Impact analysis before changes
- Finding orphan code or tests
- Audit preparation

---

## Ideation & Discovery (Phases 1-2)

### Ideation Skill

**Activation**: `IDEATION_V1` or say "help me brainstorm"

Pre-discovery ideation orchestrator for "blue sky" thinking.

**When to Use**:
- Have a vague idea but don't know what to build
- Want to explore different approaches
- Need help articulating your vision
- Stuck on "what should I build?"

**What It Does**:
- Invokes the Ideation Triad (ideation-agent, first-principles-engineer, first-principles-advisor)
- Explores problem space
- Generates structured ideas
- Produces foundation for PRD

---

### Discovery Skill

**Activation**: `PHASE2_DISCOVERY_V1` or say "begin project discovery"

Interactive project discovery through 11-stage conversational process.

**When to Use**:
- After ideation phase
- When starting a new project with clear vision
- To generate a PRD from requirements

**Features**:
- Pre-Discovery Gate with artifact detection
- Enhance Mode for existing PRDs
- .context/ integration for modular development

---

### Web Researcher Skill

**Activation**: `WEB_RESEARCHER_V1`

Web research using WebSearch and WebFetch tools for context gathering.

**When to Use**:
- Competitor analysis
- Market research
- Technical pattern research
- Design inspiration

**Key Principle**: Enriches understanding but does not define requirements. User's vision remains primary.

---

## Validation (Phases 3-4)

### PRD Validator Skill

**Activation**: `PRD_VALIDATOR_V2`

Schema and structural validation of PRD documents.

**When to Use**:
- After PRD creation
- Before PRD audit
- After significant PRD modifications

---

### PRD Audit Skill

**Activation**: `PRD_AUDIT_V1` or say "audit PRD"

Agent-based PRD audit across 90+ dimensions using LLM reasoning.

**When to Use**:
- After Phase 3 validation
- Before task decomposition
- Quality gate checkpoint

**Audit Categories**:
- Functional requirements
- Security considerations
- Performance requirements
- Compliance needs
- Architecture decisions

---

## Task Decomposition (Phase 5)

### Task Decomposer Skill

**Activation**: `TASK_DECOMPOSER_V1`

Break PRD into implementable tasks with proper ordering.

**When to Use**:
- After PRD audit approval
- When ready to start implementation planning

**Features**:
- Dependency analysis
- Effort estimation
- Priority assignment
- Coupling analysis

---

### prd-to-tasks Skill

**Activation**: Via task-decomposer

Specialized skill for converting PRD requirements to task format.

---

### Coupling Analysis Skill

**Activation**: Via task-decomposer

Analyzes task interdependencies and implementation order.

---

### Task Review Gate Skill

**Activation**: `TASK_REVIEW_GATE_V1`

Human approval checkpoint for task breakdown.

**When to Use**:
- Before starting specifications
- After task decomposition completes

---

## Specification (Phase 6)

### Spec Generator Skill

**Activation**: `SPEC_GEN_V1`

Generates OpenSpec proposals from TaskMaster tasks.

**When to Use**:
- After task review approval
- When entering Phase 6

**Outputs**:
- OpenSpec proposals in `openspec/changes/*.md`
- Detailed implementation specifications

---

## Implementation (Phase 7)

### TDD Implementer Skill

**Activation**: `TDD_IMPLEMENTER_V1`

Guides RED-GREEN-REFACTOR test-driven development cycle.

**When to Use**:
- After specifications complete
- During implementation phase

**Workflow**:
1. Write failing test (RED)
2. Implement minimum code (GREEN)
3. Improve code quality (REFACTOR)

---

### Implementation Verifier Skill

**Activation**: Via TDD process

Verifies implementations match specifications.

---

### Mock Detector Skill

**Activation**: During implementation review

Detects incomplete mock implementations that need replacement.

---

## Code Review (Phase 8)

### Code Review Gate Skill

**Activation**: `CODE_REVIEW_GATE_V1`

Human code review checkpoint for critical components.

**Automatic Triggers**:
- Security-sensitive paths (`src/auth/`, `src/security/`)
- High-complexity code
- Large changes

**When to Use**:
- Between implementation and integration testing
- For security-critical code

---

## Testing (Phases 9-10)

### Integration Validator Skill

**Activation**: `INTEGRATION_VALIDATOR_V1`

Verify components work together correctly.

**When to Use**:
- After code review approval
- Before E2E testing

---

### E2E Validator Skill

**Activation**: `E2E_VALIDATOR_V1`

End-to-end user journey validation.

**When to Use**:
- After integration testing
- Before deployment

---

### Test Strategy Skill

**Activation**: As needed

Develops test strategy and coverage plan.

---

## Deployment (Phases 11-12)

### Deployment Orchestrator Skill

**Activation**: `DEPLOYMENT_ORCHESTRATOR_V1`

Orchestrates deployment to production.

**Prerequisites**:
- All tests passing
- Production readiness validated

---

### Infrastructure Validator Skill

**Activation**: `INFRASTRUCTURE_VALIDATOR_V1`

Validates infrastructure readiness.

**Checks**:
- Environment configuration
- Service dependencies
- Health endpoints
- Monitoring setup

---

### Deployment Rollback Skill

**Activation**: `DEPLOYMENT_ROLLBACK_V1` or say "rollback deployment"

Rollback production deployment if issues detected.

---

## Pipeline Management

### Pipeline Orchestration Skill

**Activation**: `PIPELINE_ORCHESTRATION_V1` or say "start pipeline"

Master orchestrator for automated development from Phase 2-12.

**When to Use**:
- After PRD complete
- For automated pipeline progression

---

### Phase Gate Skill

**Activation**: At phase boundaries

Manages phase transitions and gate approvals.

---

### Plan Guardian Skill

**Activation**: Runs automatically alongside active agents

Background monitoring agent that detects drift from original plan.

**Features**:
- Samples work-in-progress
- Compares against plan digest
- Catches misalignment early
- Alerts before significant rework needed

---

## Agent Management

### Agent Curator Skill

**Activation**: `AGENT_CURATOR_V1`

Deep curation of a single agent definition through structured conversation.

**When to Use**:
- Improving existing agents
- Preparing agents for specific projects

---

### Agent Provisioner Skill

**Activation**: `AGENT_PROVISIONER_V1`

Provision and configure agents for a specific project.

---

### Agent Selector Skill

**Activation**: Via orchestrators

Selects appropriate agents for current task context.

---

### Agent Inventor Skill

**Activation**: `AGENT_INVENTOR_V1`

Create new agent definitions from scratch.

---

### Agent PR Reviewer Skill

**Activation**: During agent PR reviews

Reviews pull requests that modify agent definitions.

---

## Skill Discovery

To see available skills:
- Run `/help` in Claude Code
- Check this catalog
- Look in `skills/` directory

Skills activate through:
1. **Slash commands** - Type directly (e.g., `/trace`)
2. **Activation codes** - Injected by hooks at phase transitions
3. **Natural language** - Say what you want (e.g., "help me brainstorm")

---

## Adding New Skills

New skills should:
1. Be placed in `skills/<skill-name>/SKILL.md` or `skills/<skill-name>.SKILL.md`
2. Include frontmatter with activation metadata
3. Define clear activation criteria
4. Specify prerequisites and outputs
5. Document usage examples

See [AGENT-INTEGRATION.md](AGENT-INTEGRATION.md) for skill development guidelines.
