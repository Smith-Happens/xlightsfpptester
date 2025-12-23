# Pipeline Agent Evolution Plan

## Executive Summary

Transform the pipeline from **definition-only agents** to **auto-invoked, phase-aware orchestration** with human-in-the-loop agent selection at every phase boundary.

### Core Principles

1. **Session-Master (MC)** - Lightweight, always-on, prescriptive (never inventive)
2. **Phase Orchestrators** - Each phase group has a dedicated orchestrator for agent selection
3. **Human Conversation First** - Every phase begins with agent selection dialogue
4. **Dynamic Agent Management** - Add/invent/edit agents during phases as needed
5. **Outcome Tracking** - Persistent pipeline state across sessions
6. **Cross-Phase Memory** - Agents inherit context from previous phases

---

## New Architecture

```
SESSION START
┌─────────────────────────────────────────────────────────────┐
│  session-master (focused, sonnet, auto-injected)            │
│  ├─ Reads .claude/pipeline-state.json                       │
│  ├─ Detects: project type, current phase, pending work      │
│  ├─ Presents status (never invents, only reports)           │
│  └─ Routes to appropriate phase-orchestrator                │
└─────────────────────────────────────────────────────────────┘
                           ↓
PHASE START (human conversation)
┌─────────────────────────────────────────────────────────────┐
│  phase-X-orchestrator (expert, sonnet)                      │
│  ├─ Presents: "Phase N: {Name}"                             │
│  ├─ Shows default agents for this phase                     │
│  ├─ Invokes agent-selector for recommendations              │
│  ├─ Human options: [A]ccept [C]ustomize [I]nvent [E]dit    │
│  └─ Locks agent roster, begins phase execution              │
└─────────────────────────────────────────────────────────────┘
                           ↓
PHASE EXECUTION
┌─────────────────────────────────────────────────────────────┐
│  [Selected Agent Pool]                                      │
│  ├─ Execute phase tasks                                     │
│  ├─ Can request: "I need {capability}, add agent?"          │
│  ├─ Phase orchestrator mediates additions                   │
│  └─ Generate phase artifacts + completion signal            │
└─────────────────────────────────────────────────────────────┘
                           ↓
PHASE COMPLETION
┌─────────────────────────────────────────────────────────────┐
│  phase-X-orchestrator                                       │
│  ├─ Validates completion criteria                           │
│  ├─ Updates .claude/pipeline-state.json                     │
│  ├─ Presents human gate (if required)                       │
│  └─ Signals session-master → next phase                     │
└─────────────────────────────────────────────────────────────┘
                           ↓
              [NEXT PHASE - Process Repeats]
```

---

## Complete Agent Change Summary

### CREATE NEW AGENTS (8 agents)

| Agent | Tier | Model | Location | Purpose |
|-------|------|-------|----------|---------|
| `session-master` | focused | sonnet | `-pipeline-core/session/` | Always-on MC, detects state, routes to phase orchestrators. Prescriptive only. |
| `phase-1-2-orchestrator` | expert | **opus** | `-pipeline-core/phase-orchestrators/` | Ideation & Discovery agent selection. **Always includes first-principles-engineer + first-principles-advisor as default partners.** |
| `phase-3-5-orchestrator` | expert | **opus** | `-pipeline-core/phase-orchestrators/` | Validation & Planning agent selection, manages PRD/audit/decomposition |
| `phase-6-9-orchestrator` | expert | **opus** | `-pipeline-core/phase-orchestrators/` | Implementation agent selection, manages spec/TDD/review cycle |
| `phase-10-orchestrator` | expert | **opus** | `-pipeline-core/phase-orchestrators/` | E2E Testing orchestration, critical GO/NO-GO gate |
| `phase-11-12-orchestrator` | expert | **opus** | `-pipeline-core/phase-orchestrators/` | Deployment & Rollback, high-stakes agent selection |
| `pipeline-state-tracker` | focused | haiku | `-pipeline-core/session/` | Maintains .claude/pipeline-state.json AND live HTML dashboard. Auto-publishes every 30 seconds. |
| `outcome-recorder` | focused | haiku | `-pipeline-core/session/` | Records phase outcomes for cross-phase memory |

### EDIT EXISTING AGENTS (11 agents)

| Agent | Current State | Changes | Rationale |
|-------|---------------|---------|-----------|
| `orchestrator.md` | PhD, Opus, monolithic | **Rename to `pipeline-conductor.md`**, demote to expert tier, scope reduced to macro-level coordination only (invoked by phase orchestrators for complex multi-phase decisions) | Phase orchestrators now handle per-phase coordination |
| `agent-selector.md` | PhD, Opus, standalone | **Keep as-is** but add explicit integration with phase orchestrators. Add `invoked_by: phase-orchestrators` to frontmatter. | Now a service invoked BY orchestrators, not standalone |
| `collaborator-coordinator.md` | Expert tier | Add `invoked_by: phase-orchestrators` pattern. Update to receive agent roster from orchestrator. | Coordinates agents selected by phase orchestrator |
| `quality-gate-controller.md` | Expert tier | Merge gate-checking logic into phase orchestrators. **Consider deprecation** if redundant. | Phase orchestrators now own gates |
| `validation-depth-controller.md` | Expert tier | Keep for specialized validation depth decisions. Add integration with phase-3-5-orchestrator. | Still valuable for PRD validation depth |
| `assignment-agent.md` | Expert tier | Update to receive assignments from phase orchestrators rather than operating standalone. | Part of orchestrator-mediated workflow |
| `ideation-agent.md` | Phase 1 executor | Add `orchestrated_by: phase-1-2-orchestrator`, `mandatory_partners: [first-principles-engineer, first-principles-advisor]`. Forms the **Ideation Triad** - never runs alone. | Always partners with FP agents |
| `discovery-agent.md` | Phase 2 executor | Add `orchestrated_by: phase-1-2-orchestrator`. Add outcome recording calls. | Produces artifacts tracked by outcome-recorder |
| `plan-guardian.md` | Background drift detector | Integrate with session-master for continuous drift awareness. Add cross-phase memory access. | Needs session-level visibility |
| `first-principles-engineer.md` | Advisor | Add `default_partner_in: phase-1-2`, `available_to: all phase-orchestrators`. **Mandatory in ideation.** | Challenges assumptions from first message |
| `first-principles-advisor.md` | Advisor | Add `default_partner_in: phase-1-2`, `available_to: all phase-orchestrators`. **Mandatory in ideation.** | Validates idea viability with ideation-agent |

### DELETE AGENTS (0 agents - deprecate only)

| Agent | Action | Rationale |
|-------|--------|-----------|
| `quality-gate-controller.md` | **DEPRECATE** (keep file, mark deprecated) | Functionality absorbed by phase orchestrators. May still be useful as reference. |

### KEEP UNCHANGED (19 agents)

| Agent | Rationale |
|-------|-----------|
| `prd-validator.md` | Phase executor, works within orchestrated workflow |
| `prd-auditor.md` | Phase executor |
| `task-decomposer.md` | Phase executor |
| `coupling-analyzer.md` | Phase executor |
| `architect-reviewer.md` | Auditor role, invoked by orchestrators |
| `security-auditor.md` | Auditor role, mandatory at certain phases |
| `specification-agent.md` | Phase executor |
| `tdd-implementation-agent.md` | Phase executor |
| `test-strategist.md` | Phase executor |
| `code-review-gate.md` | Phase executor |
| `integration-testing-gate.md` | Phase executor |
| `e2e-testing-gate.md` | Phase executor |
| `deployment-gate.md` | Phase executor |
| `mcp-orchestrator.md` | Infrastructure, orthogonal to phase orchestration |
| `expert-agent-editor.md` | Agent editing, invoked during [E]dit flow |
| `phd-agent-editor.md` | Agent editing |
| `focused-agent-editor.md` | Agent editing |
| `agent-curation-orchestrator.md` | Agent curation, orthogonal |
| `agent-knowledge-researcher.md` | Agent research, invoked during [I]nvent flow |

---

## New Directory Structure

```
agents/-02-pipeline-agents/
├── -pipeline-core/
│   ├── session/                          # NEW DIRECTORY
│   │   ├── session-master.md             # NEW: Always-on MC
│   │   ├── pipeline-state-tracker.md     # NEW: State + dashboard publisher
│   │   └── outcome-recorder.md           # NEW: Cross-phase memory
│   │
│   ├── phase-orchestrators/              # NEW DIRECTORY
│   │   ├── phase-1-2-orchestrator.md     # NEW: Ideation & Discovery (opus)
│   │   ├── phase-3-5-orchestrator.md     # NEW: Validation & Planning (opus)
│   │   ├── phase-6-9-orchestrator.md     # NEW: Implementation (opus)
│   │   ├── phase-10-orchestrator.md      # NEW: E2E Testing (opus)
│   │   └── phase-11-12-orchestrator.md   # NEW: Deployment & Rollback (opus)
│   │
│   ├── pipeline-control/
│   │   ├── pipeline-conductor.md         # RENAMED from orchestrator.md
│   │   ├── agent-selector.md             # EDITED: invoked by orchestrators
│   │   ├── collaborator-coordinator.md   # EDITED: receives roster from orchestrators
│   │   ├── assignment-agent.md           # EDITED: orchestrator-mediated
│   │   ├── validation-depth-controller.md # EDITED: integrated with phase-3-5
│   │   └── quality-gate-controller.md    # DEPRECATED: kept for reference
│   │
│   ├── pipeline-advisors/                # KEEP HERE (cross-phase utility)
│   │   ├── first-principles-advisor.md   # EDITED: default partner in Phase 1-2
│   │   └── first-principles-engineer.md  # EDITED: default partner in Phase 1-2
│   │
│   ├── agent-editors/                    # UNCHANGED
│   │   ├── expert-agent-editor.md
│   │   ├── phd-agent-editor.md
│   │   ├── focused-agent-editor.md
│   │   └── agent-curation-orchestrator.md
│   │
│   ├── agent-research/                   # UNCHANGED
│   │   └── agent-knowledge-researcher.md
│   │
│   └── agent-infrastructure/             # UNCHANGED
│       └── mcp-orchestrator.md
│
└── -dev-system/                          # PHASE EXECUTORS
    ├── 01-02-ideation-discovery/
    │   ├── ideation-agent.md             # EDITED: orchestrated, partners with FP agents
    │   └── discovery-agent.md
    ├── 03-05-validation-planning/
    ├── 06-09-implementation/
    ├── 10-testing/
    └── 11-12-deployment/

.claude/
├── pipeline-state.json                   # Pipeline state persistence
└── dashboard/                            # NEW: Live dashboard
    ├── index.html                        # Main status (auto-refresh 30s)
    ├── history.html                      # Phase history
    └── agents.html                       # Agent roster
```

### First-Principles Partnership Decision

**Decision: Keep first-principles agents in `-pipeline-core/pipeline-advisors/`**

Rationale:
- They provide value across ALL phases (not just ideation)
- Phase 6-9 benefits from first-principles thinking for architecture decisions
- Phase 10-12 benefits for debugging and root cause analysis
- **BUT** phase-1-2-orchestrator will have them as **mandatory default partners**

```
Phase 1-2 Default Agent Roster:
├── EXECUTORS
│   └── ideation-agent
├── MANDATORY ADVISORS (always included)
│   ├── first-principles-engineer
│   └── first-principles-advisor
└── OPTIONAL
    └── (additional agents via [C]ustomize)
```

This gives the best of both worlds:
- Tight partnership in ideation (always together)
- Available for other phases when needed

---

## Phase Orchestrator Responsibilities

Each phase orchestrator handles:

### 1. Agent Selection Conversation (Phase Start)

```
╔═══════════════════════════════════════════════════════════════════════╗
║  PHASE 6-9: IMPLEMENTATION                                            ║
╠═══════════════════════════════════════════════════════════════════════╣
║                                                                        ║
║  Current Project: {project-name}                                       ║
║  PRD: docs/PRD.md (validated)                                          ║
║  Tasks: 18 tasks, 34 subtasks ready                                   ║
║                                                                        ║
║  ┌────────────────────────────────────────────────────────────────┐   ║
║  │ DEFAULT AGENTS FOR THIS PHASE                                   │   ║
║  ├────────────────────────────────────────────────────────────────┤   ║
║  │ EXECUTORS:                                                      │   ║
║  │   • specification-agent (generates OpenSpec)                    │   ║
║  │   • tdd-implementation-agent (TDD cycle)                        │   ║
║  │   • typescript-pro (detected from PRD Section 8)                │   ║
║  │   • nextjs-expert (detected from PRD Section 8)                 │   ║
║  │                                                                 │   ║
║  │ AUDITORS:                                                       │   ║
║  │   • code-review-gate                                            │   ║
║  │   • security-auditor (mandatory)                                │   ║
║  │   • test-strategist                                             │   ║
║  │                                                                 │   ║
║  │ BACKGROUND:                                                     │   ║
║  │   • plan-guardian (drift detection)                             │   ║
║  └────────────────────────────────────────────────────────────────┘   ║
║                                                                        ║
║  agent-selector confidence: 0.89                                       ║
║                                                                        ║
╠═══════════════════════════════════════════════════════════════════════╣
║  [A] Accept defaults and begin phase                                   ║
║  [C] Customize - add/remove agents                                     ║
║  [I] Invent - create new PhD-expert for this project                  ║
║  [E] Edit - modify an existing agent's instructions                   ║
╚═══════════════════════════════════════════════════════════════════════╝
```

### 2. Dynamic Agent Addition (During Phase)

When an executing agent needs capability not in the roster:

```
╔═══════════════════════════════════════════════════════════════════════╗
║  AGENT REQUEST: tdd-implementation-agent                              ║
╠═══════════════════════════════════════════════════════════════════════╣
║                                                                        ║
║  "Task #7 requires GraphQL schema design. I lack deep GraphQL         ║
║   expertise. Request: Add graphql-architect to this phase."           ║
║                                                                        ║
║  agent-selector recommendation:                                        ║
║    • graphql-architect (score: 0.92)                                  ║
║    • Alternative: api-designer (score: 0.71)                          ║
║                                                                        ║
╠═══════════════════════════════════════════════════════════════════════╣
║  [A] Add graphql-architect to phase roster                            ║
║  [S] Skip - continue without addition                                 ║
║  [I] Invent - create project-specific GraphQL expert                  ║
╚═══════════════════════════════════════════════════════════════════════╝
```

### 3. Phase Completion & Handoff

```
╔═══════════════════════════════════════════════════════════════════════╗
║  PHASE 6-9 COMPLETE: IMPLEMENTATION                                   ║
╠═══════════════════════════════════════════════════════════════════════╣
║                                                                        ║
║  Duration: 4h 23m                                                      ║
║  Tasks Completed: 34/34                                               ║
║  Tests: 187 passing, 0 failing                                        ║
║  Coverage: 87% line, 76% branch                                       ║
║                                                                        ║
║  Agents Used:                                                          ║
║    • specification-agent: 18 specs generated                          ║
║    • tdd-implementation-agent: 34 subtasks implemented                ║
║    • typescript-pro: 12 invocations                                   ║
║    • graphql-architect: 3 invocations (added mid-phase)               ║
║    • security-auditor: 2 audits, 0 findings                           ║
║                                                                        ║
║  Drift Score: 0.94 (excellent alignment)                              ║
║                                                                        ║
║  OUTCOME RECORDED → .claude/pipeline-state.json                       ║
║                                                                        ║
╠═══════════════════════════════════════════════════════════════════════╣
║  Ready to proceed to Phase 10: E2E Testing                            ║
║  [P] Proceed to Phase 10                                              ║
║  [R] Review phase details before proceeding                           ║
╚═══════════════════════════════════════════════════════════════════════╝
```

---

## Live Pipeline Dashboard

The `pipeline-state-tracker` agent publishes a **live HTML dashboard** that humans can view in any browser.

### Dashboard Location

```
.claude/dashboard/
├── index.html          # Main dashboard (auto-refresh every 30s)
├── history.html        # Phase history view
└── agents.html         # Current agent roster
```

### Dashboard Layout: Two-Part Design

```
┌─────────────────────────────────────────────────────────────────────────┐
│  PART 1: PHASE OVERVIEW (fixed header)                                  │
│  - All 12 phases with completion status                                 │
│  - High-level stats (duration, agents, drift score)                     │
│  - Current phase highlighted                                            │
├─────────────────────────────────────────────────────────────────────────┤
│  PART 2: LIVE ACTIVITY FEED (scrolling)                                 │
│  - Blog-style timeline of events                                        │
│  - Newest at top, scrolls as events arrive                              │
│  - Timestamps for every entry                                           │
│  - Plain English summaries                                              │
└─────────────────────────────────────────────────────────────────────────┘
```

### Dashboard HTML Template

```html
<!-- .claude/dashboard/index.html -->
<!DOCTYPE html>
<html>
<head>
  <meta http-equiv="refresh" content="30">
  <meta charset="UTF-8">
  <title>Pipeline Dashboard</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: system-ui, -apple-system, sans-serif;
      background: #0f172a;
      color: #e2e8f0;
      min-height: 100vh;
    }

    /* PART 1: Phase Overview Header */
    .phase-overview {
      background: #1e293b;
      padding: 24px;
      border-bottom: 1px solid #334155;
      position: sticky;
      top: 0;
      z-index: 100;
    }
    .header-row {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 20px;
    }
    .project-title { font-size: 1.5rem; font-weight: 600; }
    .last-update { color: #94a3b8; font-size: 0.875rem; }

    /* Phase Grid */
    .phase-grid {
      display: grid;
      grid-template-columns: repeat(12, 1fr);
      gap: 8px;
      margin-bottom: 20px;
    }
    .phase-cell {
      padding: 12px 8px;
      border-radius: 6px;
      text-align: center;
      font-size: 0.75rem;
    }
    .phase-cell.complete { background: #166534; }
    .phase-cell.in-progress { background: #1d4ed8; animation: pulse 2s infinite; }
    .phase-cell.pending { background: #334155; color: #64748b; }
    .phase-cell.gate-pending { background: #b45309; }
    .phase-number { font-weight: 700; font-size: 1rem; }
    .phase-name { font-size: 0.65rem; margin-top: 4px; opacity: 0.8; }

    @keyframes pulse {
      0%, 100% { opacity: 1; }
      50% { opacity: 0.7; }
    }

    /* Stats Row */
    .stats-row {
      display: flex;
      gap: 32px;
      flex-wrap: wrap;
    }
    .stat { display: flex; flex-direction: column; }
    .stat-value { font-size: 1.25rem; font-weight: 600; color: #f8fafc; }
    .stat-label { font-size: 0.75rem; color: #94a3b8; }

    /* Current Phase Banner */
    .current-phase {
      background: linear-gradient(135deg, #1e40af 0%, #7c3aed 100%);
      padding: 16px 20px;
      border-radius: 8px;
      margin-top: 16px;
    }
    .current-phase-title { font-weight: 600; margin-bottom: 4px; }
    .current-phase-status { opacity: 0.9; font-size: 0.875rem; }

    /* PART 2: Activity Feed */
    .activity-feed {
      padding: 24px;
      max-width: 800px;
      margin: 0 auto;
    }
    .feed-header {
      font-size: 1rem;
      font-weight: 600;
      margin-bottom: 16px;
      color: #94a3b8;
      text-transform: uppercase;
      letter-spacing: 0.05em;
    }

    /* Activity Entry (blog-style) */
    .activity-entry {
      background: #1e293b;
      border-radius: 8px;
      padding: 16px 20px;
      margin-bottom: 12px;
      border-left: 3px solid #3b82f6;
    }
    .activity-entry.phase-change { border-left-color: #8b5cf6; }
    .activity-entry.agent-action { border-left-color: #3b82f6; }
    .activity-entry.human-gate { border-left-color: #f59e0b; }
    .activity-entry.completion { border-left-color: #22c55e; }
    .activity-entry.error { border-left-color: #ef4444; }

    .activity-time {
      font-size: 0.75rem;
      color: #64748b;
      font-family: monospace;
    }
    .activity-title {
      font-weight: 600;
      margin: 8px 0 4px 0;
      color: #f8fafc;
    }
    .activity-detail {
      font-size: 0.875rem;
      color: #cbd5e1;
      line-height: 1.5;
    }
    .activity-agents {
      margin-top: 8px;
      font-size: 0.75rem;
      color: #94a3b8;
    }
    .agent-tag {
      display: inline-block;
      background: #334155;
      padding: 2px 8px;
      border-radius: 4px;
      margin-right: 6px;
    }
  </style>
</head>
<body>

  <!-- PART 1: Phase Overview (Sticky Header) -->
  <div class="phase-overview">
    <div class="header-row">
      <div class="project-title">{project_name}</div>
      <div class="last-update">Last updated: {timestamp}</div>
    </div>

    <!-- Phase Grid: All 12 Phases -->
    <div class="phase-grid">
      <div class="phase-cell complete">
        <div class="phase-number">1</div>
        <div class="phase-name">Ideation</div>
      </div>
      <div class="phase-cell complete">
        <div class="phase-number">2</div>
        <div class="phase-name">Discovery</div>
      </div>
      <div class="phase-cell complete">
        <div class="phase-number">3</div>
        <div class="phase-name">PRD Val</div>
      </div>
      <div class="phase-cell complete">
        <div class="phase-number">4</div>
        <div class="phase-name">Audit</div>
      </div>
      <div class="phase-cell complete">
        <div class="phase-number">5</div>
        <div class="phase-name">Tasks</div>
      </div>
      <div class="phase-cell in-progress">
        <div class="phase-number">6</div>
        <div class="phase-name">Spec</div>
      </div>
      <div class="phase-cell pending">
        <div class="phase-number">7</div>
        <div class="phase-name">TDD</div>
      </div>
      <div class="phase-cell pending">
        <div class="phase-number">8</div>
        <div class="phase-name">Review</div>
      </div>
      <div class="phase-cell pending">
        <div class="phase-number">9</div>
        <div class="phase-name">Integr</div>
      </div>
      <div class="phase-cell pending">
        <div class="phase-number">10</div>
        <div class="phase-name">E2E</div>
      </div>
      <div class="phase-cell pending">
        <div class="phase-number">11</div>
        <div class="phase-name">Deploy</div>
      </div>
      <div class="phase-cell pending">
        <div class="phase-number">12</div>
        <div class="phase-name">Rollback</div>
      </div>
    </div>

    <!-- Stats Row -->
    <div class="stats-row">
      <div class="stat">
        <div class="stat-value">5/12</div>
        <div class="stat-label">Phases Complete</div>
      </div>
      <div class="stat">
        <div class="stat-value">2h 47m</div>
        <div class="stat-label">Total Duration</div>
      </div>
      <div class="stat">
        <div class="stat-value">94%</div>
        <div class="stat-label">PRD Alignment</div>
      </div>
      <div class="stat">
        <div class="stat-value">4</div>
        <div class="stat-label">Active Agents</div>
      </div>
      <div class="stat">
        <div class="stat-value">7/18</div>
        <div class="stat-label">Tasks Complete</div>
      </div>
    </div>

    <!-- Current Phase Banner -->
    <div class="current-phase">
      <div class="current-phase-title">Phase 6: Specification</div>
      <div class="current-phase-status">Generating OpenSpec for task #8 of 18 • specification-agent active</div>
    </div>
  </div>

  <!-- PART 2: Live Activity Feed (Scrolling) -->
  <div class="activity-feed">
    <div class="feed-header">Live Activity Feed</div>

    <!-- Newest entries at top -->
    <div class="activity-entry agent-action">
      <div class="activity-time">2025-12-22 14:47:23</div>
      <div class="activity-title">Spec generation completed for task #7</div>
      <div class="activity-detail">
        specification-agent successfully generated OpenSpec for "User Authentication Flow".
        The spec includes 12 acceptance criteria and 3 edge cases.
      </div>
      <div class="activity-agents">
        <span class="agent-tag">specification-agent</span>
        <span class="agent-tag">typescript-pro</span>
      </div>
    </div>

    <div class="activity-entry agent-action">
      <div class="activity-time">2025-12-22 14:42:15</div>
      <div class="activity-title">Type validation completed</div>
      <div class="activity-detail">
        typescript-pro validated type definitions for the authentication module.
        No type errors found. Ready for implementation phase.
      </div>
      <div class="activity-agents">
        <span class="agent-tag">typescript-pro</span>
      </div>
    </div>

    <div class="activity-entry phase-change">
      <div class="activity-time">2025-12-22 14:35:00</div>
      <div class="activity-title">Agent added to phase roster</div>
      <div class="activity-detail">
        graphql-architect was added mid-phase to handle GraphQL schema design
        for the API layer. Requested by tdd-implementation-agent.
      </div>
      <div class="activity-agents">
        <span class="agent-tag">graphql-architect</span>
        <span class="agent-tag">phase-6-9-orchestrator</span>
      </div>
    </div>

    <div class="activity-entry human-gate">
      <div class="activity-time">2025-12-22 14:15:00</div>
      <div class="activity-title">Phase 6 started</div>
      <div class="activity-detail">
        Human approved agent roster for Specification phase.
        4 agents assigned: specification-agent, typescript-pro, nextjs-expert, security-auditor.
      </div>
      <div class="activity-agents">
        <span class="agent-tag">phase-6-9-orchestrator</span>
      </div>
    </div>

    <div class="activity-entry completion">
      <div class="activity-time">2025-12-22 14:10:00</div>
      <div class="activity-title">Phase 5 completed successfully</div>
      <div class="activity-detail">
        Task Decomposition finished. 18 tasks decomposed into 34 subtasks.
        All dependencies mapped. Ready for specification generation.
      </div>
      <div class="activity-agents">
        <span class="agent-tag">task-decomposer</span>
        <span class="agent-tag">coupling-analyzer</span>
      </div>
    </div>

    <!-- More entries continue below... -->

  </div>

</body>
</html>
```

### Plain English Updates

The dashboard writes in plain English, not technical jargon:

| Technical | Dashboard Shows |
|-----------|-----------------|
| `phase: 6, status: executing` | "Phase 6: Specification is in progress" |
| `agent: specification-agent, task: 7` | "Currently generating spec for task #7" |
| `drift_score: 0.94` | "Project is well-aligned with PRD (94%)" |
| `gate_pending: true` | "Waiting for your approval to continue" |

### Auto-Publish Behavior

```
pipeline-state-tracker publishes dashboard when:
├── Every 30 seconds (heartbeat)
├── Phase transition occurs
├── Agent joins/leaves roster
├── Human gate reached
├── Error or escalation needed
└── Drift score changes significantly
```

### Viewing the Dashboard

```bash
# Open in browser
open .claude/dashboard/index.html

# Or serve locally for auto-reload
python -m http.server 8080 --directory .claude/dashboard
# Then visit http://localhost:8080
```

---

## Pipeline State Schema

New file: `.claude/pipeline-state.json`

```json
{
  "project": {
    "name": "my-project",
    "prd": "docs/PRD.md",
    "started": "2025-12-20T10:00:00Z"
  },
  "current_phase": {
    "number": 6,
    "name": "Specification",
    "started": "2025-12-22T14:00:00Z",
    "orchestrator": "phase-6-9-orchestrator",
    "status": "in_progress"
  },
  "agent_roster": {
    "executors": ["specification-agent", "typescript-pro", "nextjs-expert"],
    "auditors": ["code-review-gate", "security-auditor"],
    "background": ["plan-guardian"],
    "added_mid_phase": ["graphql-architect"]
  },
  "phase_history": [
    {
      "phase": 1,
      "name": "Ideation",
      "completed": "2025-12-20T12:00:00Z",
      "duration_minutes": 120,
      "agents_used": ["ideation-agent", "first-principles-engineer"],
      "outcomes": {
        "ideas_generated": 5,
        "selected_direction": "AI-powered code review"
      }
    },
    {
      "phase": 2,
      "name": "Discovery",
      "completed": "2025-12-20T16:00:00Z",
      "duration_minutes": 240,
      "agents_used": ["discovery-agent", "docs-architect"],
      "outcomes": {
        "diagrams_created": ["C4-context", "C4-container"],
        "prd_drafted": true
      }
    }
  ],
  "cross_phase_context": {
    "tech_stack": ["TypeScript", "Next.js", "GraphQL", "PostgreSQL"],
    "key_decisions": [
      "Use GraphQL for API layer",
      "Implement TDD with 80% coverage requirement"
    ],
    "risks_identified": [
      "GraphQL complexity for team unfamiliar with it"
    ]
  },
  "drift_history": [
    {
      "phase": 5,
      "score": 0.92,
      "notes": "Minor scope clarification on auth module"
    }
  ]
}
```

---

## Session-Master Specification

### Key Constraints

The session-master is **PRESCRIPTIVE ONLY**:

| Allowed | NOT Allowed |
|---------|-------------|
| Read pipeline state | Modify pipeline state |
| Detect current phase | Skip phases |
| Present status | Make decisions |
| Route to orchestrator | Select agents |
| Report what exists | Invent anything |
| Follow documented process | Deviate from process |

### Session Start Behavior

```
1. Check: Is this a dev-system project?
   - Look for: docs/PRD.md, .taskmaster/, .claude/pipeline-state.json

2. If YES: Load pipeline state
   - Read .claude/pipeline-state.json
   - Determine current phase
   - Check for incomplete work

3. Present status (prescriptive only):
   "Project: {name}
    Current Phase: {N} - {name}
    Status: {in_progress | gate_pending | complete}
    Last Activity: {timestamp}

    Ready to continue with phase-{N}-orchestrator?"

4. Route to appropriate phase orchestrator
   - Never bypass orchestrator
   - Never select agents directly
   - Never invent or modify anything
```

---

## Implementation Order

### Wave 1: Foundation (Session Infrastructure)
1. Create `session-master.md`
2. Create `pipeline-state-tracker.md`
3. Create `outcome-recorder.md`
4. Create `.claude/pipeline-state.json` schema
5. Update `CLAUDE.md` to inject session-master

### Wave 2: Phase Orchestrators
6. Create `phase-1-2-orchestrator.md`
7. Create `phase-3-5-orchestrator.md`
8. Create `phase-6-9-orchestrator.md`
9. Create `phase-10-orchestrator.md`
10. Create `phase-11-12-orchestrator.md`

### Wave 3: Integration
11. Rename `orchestrator.md` → `pipeline-conductor.md`
12. Edit `agent-selector.md` for orchestrator integration
13. Edit `collaborator-coordinator.md`
14. Edit phase executor agents (add orchestrated_by)
15. Deprecate `quality-gate-controller.md`

### Wave 4: Validation
16. Update skills to work with new orchestration
17. Update hooks for phase orchestrator signals
18. Test full pipeline flow
19. Document in README

---

## Migration Path

For existing projects:

1. **No pipeline-state.json**: Session-master prompts to initialize
2. **Partial state**: Session-master reconstructs from artifacts
3. **Complete state**: Normal operation

Session-master reconstruction logic:
```
If no pipeline-state.json:
  - Check for PRD → implies Phase 2+ complete
  - Check for tasks.json → implies Phase 5+ complete
  - Check for openspec/ → implies Phase 6+ complete
  - Check for test coverage → implies Phase 7+ complete
  - Prompt human to confirm reconstructed state
```

---

## Success Metrics

| Metric | Before | After |
|--------|--------|-------|
| Agent utilization | Manual invocation only | Auto-orchestrated |
| Phase transitions | Manual codewords | Orchestrator-mediated |
| Agent selection | Human guesses | Human approves recommendations |
| Cross-phase memory | None | Persistent state |
| Session awareness | Cold start | Warm resume |
| Human gates | Sometimes missed | Always presented |

---

## See Also

- `agents/-01-agent-formatting/` - Agent creation standards
- `skills/phase-gate/SKILL.md` - Phase gate skill (to be updated)
- `skills/agent-selector/SKILL.md` - Agent selection skill
- `.claude/rules/agents.md` - Agent rules (to be updated)
