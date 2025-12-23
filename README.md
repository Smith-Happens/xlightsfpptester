# Dev System

Agent-orchestrated development pipeline from ideation to deployment. 223 specialized agents, 5 phase orchestrators, 12 phases with 6 human gates.

## For Claude Code Users

**Point Claude Code to this system:**
```
"Use dev-system as my development pipeline"
```

Claude Code reads [CLAUDE.md](CLAUDE.md) automatically and integrates with the pipeline. The system is **automated with human checkpoints** — agents execute work autonomously until reaching a human gate that requires your approval.

**New users:** See [GETTING-STARTED.md](docs/GETTING-STARTED.md) for a guided introduction.

---

## Slash Commands

These commands are available anytime during your session:

| Command | Aliases | Purpose |
|---------|---------|---------|
| `/resume` | `/continue`, `/status` | Resume previous session, show current state |
| `/skills` | `/commands` | List all available skills by category |
| `/trace` | `/traceability`, `/req` | Manage requirement traceability chain |
| `/rollback` | - | Restore project to previous phase checkpoint |
| `/close-phase` | `/checkpoint` | Seal current phase, safe to close terminal |

### Command Details

```bash
# Session management
/resume              # Show current pipeline state and continue
/resume --details    # Show detailed checkpoint information

# Traceability
/trace               # Show traceability dashboard
/trace generate      # Scan artifacts and build matrix
/trace coverage      # Report coverage metrics
/trace REQ-xxx-nnn   # Trace a specific requirement

# Discovery
/skills              # List all skills
/skills session      # Show session management skills
/skills search deploy # Search for deployment skills

# Recovery
/rollback            # Show rollback options
/rollback 5          # Rollback to Phase 5
```

**Full skill reference:** [SKILL-CATALOG.md](docs/SKILL-CATALOG.md)

---

## Quick Start

### Option A: Start from Scratch

```
You: "Help me brainstorm an idea"
→ Ideation Triad explores and validates your idea
→ Discovery guides you through PRD creation
→ Pipeline proceeds automatically with human gates
```

### Option B: I Have a PRD

```
You: "I have a PRD at docs/PRD.md. Begin development."
→ Validation checks PRD structure
→ Audit runs 98-dimension analysis
→ Task decomposition creates implementation plan
```

### Option C: Resume Previous Work

```
You: "/resume"
→ Shows current phase and status
→ Continues where you left off
```

---

## Overview

```
USER INTENT → Session-Master → Phase Orchestrator → Specialized Agents → HUMAN GATE → Next Phase
```

**Architecture:**
- **Session-Master**: Always-on dispatcher that detects pipeline state and routes to appropriate orchestrator
- **5 Phase Orchestrators**: Opus-powered coordinators for phase groups (1-2, 3-5, 6-9, 10, 11-12)
- **223 Specialized Agents**: Domain experts from focused-tier to PhD-tier for every task type
- **6 Human Gates**: You make critical decisions; agents handle execution

**Core workflow:**
1. Session-master detects your intent and current pipeline state
2. Phase orchestrator coordinates appropriate agents for the current phase
3. Agents execute work (PRD creation, validation, implementation, testing)
4. Human gates pause for your approval at key decision points
5. Pipeline state persists across sessions in `.claude/pipeline-state.json`

## Installation

**Step 1:** Clone the repository:

```bash
git clone https://github.com/turbobeest/dev-system.git
```

**Step 2:** Install into your project:

```bash
cd your-project
bash /path/to/dev-system/scripts/install.sh
```

The installer copies hooks, skills, and config to your project's `.claude/` directory.

Options:
- `--auto` — Skip prompts, auto-update dependencies
- `--check-only` — Version check without install
- `--no-tools` — Skip dependency installation

## Session Architecture

The system uses a hierarchical agent architecture for pipeline execution:

```
┌─────────────────────────────────────────────────────────────────────┐
│                         SESSION-MASTER                               │
│              (Always-on dispatcher, detects state)                   │
└─────────────────────────────┬───────────────────────────────────────┘
                              │
        ┌─────────────────────┼─────────────────────┐
        ▼                     ▼                     ▼
┌───────────────┐   ┌───────────────┐   ┌───────────────┐
│ Phase 1-2     │   │ Phase 3-5     │   │ Phase 6-9     │  ...
│ Orchestrator  │   │ Orchestrator  │   │ Orchestrator  │
└───────┬───────┘   └───────┬───────┘   └───────┬───────┘
        │                   │                   │
        ▼                   ▼                   ▼
  ┌───────────┐       ┌───────────┐       ┌───────────┐
  │ Ideation  │       │ Validator │       │ TDD Agent │
  │   Triad   │       │   Agent   │       │ + Reviewer│
  └───────────┘       └───────────┘       └───────────┘
```

### Phase Orchestrators

| Orchestrator | Phases | Responsibility | Human Gates |
|--------------|--------|----------------|-------------|
| `phase-1-2-orchestrator` | Ideation, Discovery | Brainstorming, PRD creation, web research | Interactive |
| `phase-3-5-orchestrator` | Validation, Audit, Decomposition | PRD validation, task breakdown | 3 gates |
| `phase-6-9-orchestrator` | Spec, TDD, Review, Integration | Implementation with Plan Guardian | 1 gate (Phase 9) |
| `phase-10-orchestrator` | E2E Testing | Critical GO/NO-GO validation | 1 gate |
| `phase-11-12-orchestrator` | Deployment, Rollback | Staged rollout with auto-rollback | 1 gate |

All orchestrators use the **Opus model** for complex coordination decisions.

### The Ideation Triad (Phase 1)

Phase 1 uses a mandatory three-agent ensemble that works as one unit:

| Agent | Role | Action |
|-------|------|--------|
| `ideation-agent` | Proposer | Generates ideas, structures requirements |
| `first-principles-engineer` | Challenger | Questions assumptions, tests fundamentals |
| `first-principles-advisor` | Validator | Validates viability, identifies risks |

The Triad ensures ideas are both creative and grounded before proceeding to Discovery.

### Agent Selection at Gates

At each phase gate, you're asked to approve agents. Options:

| Choice | Meaning |
|--------|---------|
| `[A]ccept` | Use recommended agents |
| `[C]ustomize` | Pick different agents from pool |
| `[I]nvent` | Create a PhD-expert on demand |
| `[?]` | Get agent recommendations |

### Pipeline State Persistence

State persists in `.claude/pipeline-state.json`:
- Current phase and stage
- Completed phases and gates
- Active tasks and assignments
- Plan Guardian alignment scores
- Cross-session continuity

View live status at `.claude/dashboard/index.html` (auto-refreshes every 30s).

## Requirements

**System:**
- macOS/Linux/WSL2
- Bash 3.2+
- Node.js 18+
- npm
- jq
- Claude Code CLI

**API Keys (in `.env`):**
- `ANTHROPIC_API_KEY` — Required for TaskMaster
- `FIRECRAWL_API_KEY` — Optional, for web research

## Dependencies

This system integrates several tools to form a complete development pipeline:

### TaskMaster

Task decomposition and management system. Breaks down PRD requirements into hierarchical tasks with dependencies, priorities, and test strategies.

**Location:** `.taskmaster/`

**Key files:**
- `.taskmaster/tasks/tasks.json` — Hierarchical task structure
- `.taskmaster/reports/` — Complexity analysis reports

**Usage:** Automatically invoked during Phase 5 (Task Decomposition). Can also be called directly:
```bash
npx task-master-ai parse-prd docs/PRD.md
npx task-master-ai list
npx task-master-ai next
```

**Documentation:** https://github.com/eyefate/task-master

### OpenSpec

Specification management system. Each task from TaskMaster maps to an OpenSpec proposal that defines implementation requirements, test strategy, and acceptance criteria.

**Location:** `openspec/`

**Structure:**
```
openspec/
├── project.md                    # Project overview
├── changes/                      # Change proposals
│   ├── [change-id]/
│   │   └── proposal.md          # Implementation spec
│   └── TASKMASTER_OPENSPEC_MAP.md
└── proposals/                    # Generated specs
```

**Mapping:** Each TaskMaster subtask generates one OpenSpec proposal (1:1 mapping).

**Key fields in proposals:**
- Title and description
- Test strategy (from TaskMaster)
- Acceptance criteria
- Dependency contracts (from discovery)
- Implementation boundaries

### DOT/Graphviz Diagrams

Architecture diagrams are required during Discovery (Phase 2) and must be in DOT/Graphviz or Mermaid format.

**Required diagrams:**

| Diagram | C4 Level | Purpose |
|---------|----------|---------|
| Context | Level 1 | System scope, external actors, trust boundaries |
| Container | Level 2 | Technology choices, communication protocols |
| Data Flow | — | Data movement, transformations, stores |
| Deployment | — | Infrastructure, network topology, scaling |

**File locations:**
- `docs/context.dot` — Context diagram
- `docs/containers.dot` — Container diagram
- Embedded in PRD using fenced code blocks

**Example DOT syntax:**
```dot
digraph context {
  rankdir=TB

  user [label="User" shape=box]
  system [label="My System" shape=box style=filled]
  external [label="External API" shape=box]

  user -> system [label="HTTP"]
  system -> external [label="REST"]
}
```

**Validation:** Phase 2 completion checks for diagram files (`.dot`, `.gv`, `.mmd`) or embedded diagram blocks in the PRD.

## Pipeline Phases

| Phase | Name | Human Gate | Mode |
|-------|------|------------|------|
| 1 | Ideation | Interactive | Optional |
| 2 | Discovery | Interactive | Optional |
| 3 | PRD Validation | Approve | Required |
| 4 | PRD Audit | Approve | Required |
| 5 | Task Decomposition | Approve | Required |
| 5.1 | Task Review Gate | Approve | Sub-phase |
| 5.2 | Coupling Analysis | — | Optional |
| 6 | Specification | — | Autonomous |
| 6.1 | Test Strategy | — | Sub-phase |
| 7 | TDD Implementation | — | Autonomous |
| 8 | Code Review | Approve | Conditional |
| 9 | Integration Testing | — | Autonomous |
| 10 | E2E Testing | GO/NO-GO | Required |
| 11 | Deployment | Approve | Required |
| 12 | Rollback | — | On failure |

### Human Gates Explained

The pipeline runs **autonomously** until it reaches a human gate. At each gate, the system presents a decision prompt and waits for your input:

```
╔═══════════════════════════════════════════════════════════════════════╗
║  HUMAN GATE: [GATE NAME]                                              ║
╠═══════════════════════════════════════════════════════════════════════╣
║                                                                        ║
║  Before approving, please review:                                      ║
║  • [Review checklist items specific to this gate]                     ║
║                                                                        ║
║  [A] APPROVE  [F] FIX FIRST  [R] REJECT                               ║
╚═══════════════════════════════════════════════════════════════════════╝
```

| Gate | When It Fires | What You Decide |
|------|---------------|-----------------|
| PRD Validation (Phase 3) | After PRD structure check | Is the PRD complete enough to audit? |
| PRD Audit (Phase 4) | After 98-dimension audit | Are critical findings addressed? |
| Task Review (Phase 5) | After task decomposition | Is the implementation plan correct? |
| Code Review (Phase 8) | After implementation (security-sensitive code) | Is the code safe and correct? |
| E2E GO/NO-GO (Phase 10) | After E2E tests complete | Ready for production? |
| Deployment (Phase 11) | Before production deploy | Confirm deployment? |

**Key principle:** The system will never proceed past a gate without explicit human approval.

## Discovery Stages

Discovery (Phase 2) has structured stages for comprehensive requirements capture:

| Stage | Name | Purpose |
|-------|------|---------|
| 2.1 | Artifact Collection | Gather context, web research |
| 2.2 | Project Context | Understand positioning |
| 2.2.5 | User Discovery | Personas, journeys, pain points |
| 2.3 | Scope Bounding | Define boundaries, software potential |
| 2.4 | Input/Output Definition | Specify interfaces, fetch API docs |
| 2.4.5 | Dependency Documentation | Capture version-pinned API docs |
| 2.5 | Constraint Elicitation | Non-negotiables, benchmarks |
| 2.6 | Requirements Discovery | Define system behavior |
| 2.6.5 | Architecture Design | C4 diagrams, human approval |
| 2.7 | PRD Synthesis | Generate PRD from artifacts |
| 2.8 | Strategic Alignment | Business validation, MVP scope |

**Modes:**

| Mode | Activation | Duration | Use Case |
|------|------------|----------|----------|
| Full | `start discovery` | 45-120 min | Greenfield projects |
| Quick | `quick discovery` | 5-10 min | Known requirements |
| Component | `component mode` | 5-10 min | Libraries, skips deployment |

## Web Research

Web research during Ideation/Discovery using Claude Code's built-in WebSearch/WebFetch.

```
> research competitors for scheduling apps
> technical research for real-time collaboration
> market research for project management
```

**Research types:**

| Type | Extracts | PRD Section |
|------|----------|-------------|
| `competitor` | Pricing, features, differentiators | Section 3, 5 |
| `technical` | Patterns, libraries, trade-offs | Section 8 |
| `market` | Size, trends, opportunities | Section 3, 4 |

**Output:** `.research/findings.json` + markdown summaries.

## Pipeline Modes

Configure in `config/pipeline-config.json`:

| Mode | Phases | Use Case |
|------|--------|----------|
| `full` | 1-12 | Complete product |
| `component` | 1-9 | Library/component |
| `library` | 2,3,5,7,9 | Reusable package |
| `prototype` | 2,5,7 | Quick validation |
| `microservice` | 2-10 | Container-deployed service |

## Usage

**Standard run:**
```bash
claude
> I've completed my PRD at docs/PRD.md. Begin automated development.
```

**Autonomous mode:**
```bash
claude --dangerously-skip-permissions
```

**Skip PRD parsing (existing tasks.json):**
```
> /use-existing-tasks
```

**Resume interrupted session:**
```
> resume discovery
> resume implementation
```

## Skill Activation

Skills activate via signal chain or user patterns:

| Phase | Skill | Primary Trigger |
|-------|-------|-----------------|
| 1 | ideation | `help me brainstorm`, `what should I build` |
| 2 | discovery | `start discovery`, `IDEATION_COMPLETE` signal |
| 3 | prd-validator | `validate PRD`, `PHASE2_COMPLETE` signal |
| 4 | prd-audit | `audit PRD`, `PRD_VALIDATED` signal |
| 5 | prd-to-tasks | `generate tasks`, `PRD_AUDIT_COMPLETE` signal |
| 7 | tdd-implementer | `start implementation`, `TEST_STRATEGY_COMPLETE` signal |
| 11 | deployment-orchestrator | `deploy to production`, `PHASE10_COMPLETE` signal |

Full mapping in `config/skill-rules.json`.

## Error Recovery

| Signal | Recovery |
|--------|----------|
| `PRD_VALIDATION_FAILED` | Return to Phase 2 |
| `PRD_AUDIT_BLOCKED` | Return to Phase 3 |
| `CODE_REVIEW_REJECTED` | Return to Phase 7 |
| `DEPLOYMENT_FAILED` | Auto-trigger Phase 12 |
| `ROLLBACK_FAILED` | Manual intervention |
| `GUARDIAN_HALT` | Human review of plan drift |

## Plan Guardian

Background monitoring agent that detects drift from the original plan during execution.

**How it works:**
1. Creates **Plan Digest** from PRD at pipeline start
2. **Samples** work-in-progress every N actions
3. **Compares** changes against plan digest
4. **Injects warnings** when drift detected

**Response levels:**

| Level | Score | Action |
|-------|-------|--------|
| OK | > 0.8 | Silent, continue |
| WARN | 0.6-0.8 | Warning injected to agent |
| DRIFT | 0.4-0.6 | Execution paused, acknowledgment required |
| HALT | < 0.2 | Blocked, human review required |

**Configuration:** `templates/guardian-config.json`

**Enable/disable:**
```
> enable plan guardian
> disable plan guardian
```

## PRD Requirements

Template enforces:
- **19 sections** (0-18) including Vision, Anti-Requirements, Future Potential
- **EARS syntax:** `WHEN [trigger], the system SHALL [behavior]`
- **L0-L5 layers** with dependency validation
- **Interface contracts** (EXPORTS/IMPORTS YAML)
- **RFC 2119 keywords** (SHALL, SHOULD, MAY)

## Audit Framework

98 audit dimensions organized into 22 categories. Profiles:

```
> audit PRD --quick       # ~10 dimensions, 30 min
> audit PRD --security    # 7 dimensions, 2 hrs
> audit PRD --production  # ~25 dimensions, 2 hrs
> audit PRD --full        # 98 dimensions, 4 hrs
```

Key audit categories:
- Structural Integrity
- Requirements Completeness
- Security & Compliance
- Architecture Validation
- Context Hygiene
- Dependency Contract Compliance

## Agents

223 specialized agents organized by tier and domain. Agent-first architecture where orchestrators coordinate agents and skills are their playbooks.

### Core Architecture Agents

These agents form the backbone of pipeline coordination:

**Session Infrastructure** (`-02-pipeline-agents/-pipeline-core/session-agents/`):
| Agent | Tier | Model | Purpose |
|-------|------|-------|---------|
| `session-master` | Focused | sonnet | Always-on dispatcher, state detection, orchestrator routing |
| `pipeline-state-tracker` | Focused | sonnet | State persistence, dashboard updates |
| `outcome-recorder` | Focused | sonnet | Decision logging, audit trail |

**Phase Orchestrators** (`-02-pipeline-agents/-pipeline-core/phase-orchestrators/`):
| Agent | Tier | Model | Phases |
|-------|------|-------|--------|
| `phase-1-2-orchestrator` | Expert | opus | Ideation, Discovery |
| `phase-3-5-orchestrator` | Expert | opus | Validation, Audit, Decomposition |
| `phase-6-9-orchestrator` | Expert | opus | Spec, TDD, Review, Integration |
| `phase-10-orchestrator` | Expert | opus | E2E Testing |
| `phase-11-12-orchestrator` | Expert | opus | Deployment, Rollback |

**Pipeline Control** (`-02-pipeline-agents/-pipeline-core/pipeline-control/`):
| Agent | Purpose |
|-------|---------|
| `pipeline-conductor` | Cross-phase decisions, escalation resolution |
| `agent-selector` | Matches tasks to appropriate agents |
| `assignment-agent` | Task distribution and workload balancing |
| `validation-depth-controller` | Schema validation, phase-entry criteria |

### Directory Structure

```
agents/
├── -01-agent-formatting/    # Agent design resources
│   ├── AGENT-CREATION-GUIDE.md
│   ├── TIER-CLASSIFICATION.md
│   └── templates/           # Tier-specific templates
├── -02-pipeline-agents/     # Pipeline orchestration
│   ├── -pipeline-core/
│   │   ├── session-agents/      # session-master, state-tracker, outcome-recorder
│   │   ├── phase-orchestrators/ # 5 phase orchestrators
│   │   ├── pipeline-control/    # conductor, selector, assignment
│   │   └── pipeline-advisors/   # first-principles-advisor/engineer
│   └── -dev-system/             # Phase execution agents by phase
│       ├── 01-02-ideation-discovery/
│       ├── 03-05-validation-planning/
│       ├── 06-09-implementation/
│       ├── 10-testing/
│       └── 11-12-deployment/
├── -03-agents/              # Domain expert agents (140+)
│   ├── backend-ecosystems/
│   ├── frontend-ecosystems/
│   ├── data-intelligence/
│   ├── infrastructure-security/
│   └── ...
└── -04-knowledge/           # Knowledge resources
```

### Agent Tiers

| Tier | Tokens | Model | Use Case |
|------|--------|-------|----------|
| Focused | ~500 | sonnet/haiku | Bounded tasks, state management |
| Expert | ~1500 | sonnet/opus | Domain specialization, orchestration |
| PhD | ~3000 | opus | Research-level depth, novel domains |

### Agent-First Flow

```
SESSION START
    │
    ▼
Session-Master detects state → Routes to Phase Orchestrator
    │
    ▼
Phase Orchestrator selects agents → PRE-GATE (human approval)
    │
    ▼
Agents execute phase work → Plan Guardian monitors (Phases 6-9)
    │
    ▼
POST-GATE → Auditor agents verify → State persisted
    │
    ▼
NEXT PHASE (or human gate if required)
```

### Key Agent Metadata

Agents declare their integration points in YAML frontmatter:

```yaml
# Who invokes this agent
invoked_by:
  - phase-3-5-orchestrator

# Who orchestrates this agent
orchestrated_by: phase-1-2-orchestrator

# Mandatory partners (must work together)
mandatory_partners:
  - first-principles-engineer
  - first-principles-advisor

# Background execution
background_agent: true
reports_to:
  - phase-6-9-orchestrator
  - pipeline-state-tracker
```

### Creating Agents

See [AGENT-CREATION-GUIDE.md](agents/-01-agent-formatting/AGENT-CREATION-GUIDE.md) for comprehensive documentation.

### Agent Curation

Use the `agent-curator` skill to improve existing agents:
```
[ACTIVATE:AGENT_CURATOR_V1]
  agent: agents/-03-agents/.../typescript-pro.md
  mode: broad | project
```

## Project Structure

```
.claude/
├── skills/        # 22 development skills
├── hooks/         # 17 automation hooks
├── config/        # skill-rules.json, pipeline-config.json
├── lib/           # Support libraries
├── templates/     # PRD, validation, config templates
└── commands/      # Slash commands
```

## Key Files

| File | Purpose |
|------|---------|
| `.claude/pipeline-state.json` | Pipeline state persistence |
| `.claude/dashboard/index.html` | Live status dashboard |
| `agents/-02-pipeline-agents/-pipeline-core/session-agents/` | Session-master, state-tracker, outcome-recorder |
| `agents/-02-pipeline-agents/-pipeline-core/phase-orchestrators/` | 5 phase orchestrators |
| `config/skill-rules.json` | Skill triggers, signals, transitions |
| `config/pipeline-config.json` | Mode definitions, phase dependencies |
| `templates/PRD-template.md` | 19-section PRD format |
| `lib/signal-manager.sh` | HMAC-authenticated signal chain |
| `templates/openspec/` | OpenSpec templates |

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Skills not activating | Check patterns in `skill-rules.json` |
| State corruption | `rm .claude/pipeline-state.json` |
| Dashboard not updating | Verify `pipeline-state-tracker` is running |
| Wrong orchestrator selected | Check `.claude/pipeline-state.json` for current phase |
| Agent not invoked | Verify `invoked_by` field in agent's YAML frontmatter |
| TaskMaster timeout | Use `.claude/lib/task-master-wrapper.sh` |
| Layer violation | Review L0-L5 in PRD Section 1 |
| Missing diagrams | Add `.dot` files to `docs/` or embed in PRD |
| Plan Guardian drift | Check alignment score in dashboard, may need re-planning |

## Documentation

| Document | Purpose |
|----------|---------|
| [CLAUDE.md](CLAUDE.md) | Claude Code integration guide (LLM entry point) |
| [GETTING-STARTED.md](docs/GETTING-STARTED.md) | User onboarding and learning paths |
| [SKILL-CATALOG.md](docs/SKILL-CATALOG.md) | Complete skill reference with usage |
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | System architecture deep-dive |
| [ERROR-RECOVERY.md](docs/ERROR-RECOVERY.md) | Recovery procedures for common issues |

## Version

**6.1** — Added slash commands, traceability system, skill catalog, improved LLM integration

## License

MIT

## Links

- [PRD Template](templates/PRD-template.md)
- [Traceability Schema](templates/requirement-traceability.schema.yaml)
- [Pipeline Config](config/pipeline-config.json)
- [Skill Rules](config/skill-rules.json)
- [TaskMaster](https://github.com/eyefate/task-master)
