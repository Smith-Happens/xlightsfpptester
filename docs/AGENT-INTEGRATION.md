# Agent-First Architecture

This document defines the agent-first architecture for the dev-system pipeline. **Agents execute phases, skills are their playbooks, and humans select agents at every phase boundary.**

## Philosophy

Traditional approach:
```
Phase → [Skill Executes] → Phase Complete → (occasional audit)
```

Agent-first approach:
```
PRE-GATE → [Agents Execute Phase] → POST-GATE → [Auditors Verify] → Next PRE-GATE
```

The fundamental shift: **Phases are agent-driven, not skill-driven.** Skills become the "playbook" that agents follow.

## Core Concepts

### Agent Roles

| Role | Purpose | When Invoked | Blocking |
|------|---------|--------------|----------|
| **Executor** | Performs phase work | During phase execution | No |
| **Auditor** | Verifies phase outputs | Post-phase gate | Yes |
| **Advisor** | Provides domain expertise | On-demand | No |

### Gate System

Every phase has two gates:

| Gate | Purpose | Human Involvement |
|------|---------|-------------------|
| **Pre-Phase Gate** | Select executor agents | Confirm/customize/invent |
| **Post-Phase Gate** | Select auditor agents | Confirm/customize/invent |

### PhD-Expert Invention

When no suitable agent exists, create one:

- **Expertise Level**: PhD-equivalent depth
- **Model**: Opus (required for PhD-grade)
- **Specializations**: 3-5 deep focus areas
- **Contribute Back**: Optionally PR to agents repo

## Phase Flow

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        AGENT-FIRST PHASE FLOW                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────────────────┐                                                │
│  │   PRE-PHASE GATE    │  Human + Claude conversation:                 │
│  │   (Executor Select) │  • Review default executors                   │
│  │                     │  • Add project-specific specialists           │
│  │                     │  • Invent PhD-expert if needed                │
│  └──────────┬──────────┘                                                │
│             ▼                                                           │
│  ┌─────────────────────┐                                                │
│  │   PHASE EXECUTION   │  Executor agents run the phase                │
│  │                     │  Skill = their playbook/instructions          │
│  │   [Agents Work]     │  Tech-specific agents join based on PRD       │
│  └──────────┬──────────┘                                                │
│             ▼                                                           │
│  ┌─────────────────────┐                                                │
│  │   POST-PHASE GATE   │  Human + Claude conversation:                 │
│  │   (Auditor Select)  │  • What was produced?                         │
│  │                     │  • Select appropriate auditors                │
│  │                     │  • Invent specialist auditor if needed        │
│  └──────────┬──────────┘                                                │
│             ▼                                                           │
│  ┌─────────────────────┐                                                │
│  │    PHASE AUDIT      │  Auditors verify quality                      │
│  │                     │  Must pass before next phase                  │
│  │   [Auditors Work]   │  Issues → Remediation loop                    │
│  └──────────┬──────────┘                                                │
│             ▼                                                           │
│        [AUDIT PASS?]                                                    │
│            │    │                                                       │
│       Yes ─┘    └─ No → Remediation → Re-audit                         │
│            │                                                            │
│            ▼                                                            │
│      NEXT PHASE PRE-GATE                                                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

## Default Agent Assignments

See `templates/phase-agents.json` for complete configuration.

### Phase 1: Ideation

| Default Executors | Role | Path | Purpose |
|-------------------|------|------|---------|
| `ideation-agent` | Primary | `-02-pipeline-agents/-dev-system/01-02-ideation-discovery/` | Structures raw ideas into actionable concepts |
| `first-principles-advisor` | Support | `-02-pipeline-agents/-pipeline-core/pipeline-advisors/` | Challenges assumptions, finds core truths |

| Default Auditors | Purpose |
|------------------|---------|
| `prd-validator` | Validates idea viability against PRD template |

### Phase 2: Discovery

| Default Executors | Role | Path | Purpose |
|-------------------|------|------|---------|
| `discovery-agent` | Primary | `-02-pipeline-agents/-dev-system/01-02-ideation-discovery/` | Coordinates research across discovery stages |
| `documentation-writer` | Support | `-03-agents/documentation-content/technical-writing/` | Organizes and synthesizes findings |
| *web-researcher skill* | Support | `skills/discovery/` | Deep web research using Firecrawl |

| Default Auditors | Purpose |
|------------------|---------|
| `prd-validator` | Ensures all research areas covered |

### Phase 3: PRD Generation

| Default Executors | Role | Path | Purpose |
|-------------------|------|------|---------|
| `prd-validator` | Primary | `-02-pipeline-agents/-dev-system/03-05-validation-planning/` | Drafts comprehensive PRD from discovery |
| `dot-architect` | Support | `-03-agents/documentation-content/architecture-diagrams/` | Creates mandatory architecture diagrams |

| Default Auditors | Purpose |
|------------------|---------|
| `prd-validator` | Validates PRD against 19-section schema |

### Phase 4: PRD Audit

| Default Executors | Role | Path | Purpose |
|-------------------|------|------|---------|
| `prd-auditor` | Primary | `-02-pipeline-agents/-dev-system/03-05-validation-planning/` | Identifies gaps in requirements |
| `architect-reviewer` | Primary | `-03-agents/development-architecture/system-architecture/` | Validates architectural feasibility |

| Default Auditors | Purpose |
|------------------|---------|
| `security-auditor` | Reviews security implications (see `-03-agents/security-compliance/`) |

### Phase 5: Task Decomposition

| Default Executors | Role | Path | Purpose |
|-------------------|------|------|---------|
| `task-decomposer` | Primary | `-02-pipeline-agents/-dev-system/03-05-validation-planning/` | Breaks PRD into granular, trackable tasks |
| `assignment-agent` | Support | `-02-pipeline-agents/-pipeline-core/pipeline-control/` | Assigns complexity and dependencies |
| `coupling-analyzer` | Support | `-02-pipeline-agents/-dev-system/03-05-validation-planning/` | Analyzes task dependencies |

| Default Auditors | Purpose |
|------------------|---------|
| `prd-validator` | Validates task completeness and dependencies |

### Phase 6: Specification

| Default Executors | Role | Path | Purpose |
|-------------------|------|------|---------|
| `specification-agent` | Primary | `-02-pipeline-agents/-dev-system/06-09-implementation/` | Generates OpenSpec specifications |
| *Tech-specific* | Based on PRD | `-03-agents/` | TypeScript, Python, React, etc. |

| Default Auditors | Purpose |
|------------------|---------|
| `architect-reviewer` | Reviews specification quality |

### Phase 7: TDD Implementation

| Default Executors | Role | Path | Purpose |
|-------------------|------|------|---------|
| `tdd-implementation-agent` | Primary | `-02-pipeline-agents/-dev-system/06-09-implementation/` | Writes tests first, then implementation |
| `test-strategist` | Support | `-02-pipeline-agents/-dev-system/06-09-implementation/` | Test strategy and coverage |
| `plan-guardian` | Background | `-02-pipeline-agents/-dev-system/06-09-implementation/` | Monitors drift from plan |

| Default Auditors | Purpose |
|------------------|---------|
| `code-review-gate` | Validates test coverage and code quality |
| `security-auditor` | Security-focused code review |

### Phase 8: Code Review

| Default Executors | Role | Path | Purpose |
|-------------------|------|------|---------|
| `code-review-gate` | Primary | `-02-pipeline-agents/-dev-system/06-09-implementation/` | Reviews implementation against specs |
| `security-auditor` | Primary | `-03-agents/security-compliance/` | Security-focused code review |

| Default Auditors | Purpose |
|------------------|---------|
| `architect-reviewer` | Architecture compliance verification |

### Phase 9: Integration Testing

| Default Executors | Role | Path | Purpose |
|-------------------|------|------|---------|
| `integration-testing-gate` | Primary | `-02-pipeline-agents/-dev-system/10-testing/` | Designs and runs integration tests |
| `database-optimizer` | Support | `-03-agents/data-intelligence/database-operations/` | Optimizes data layer integration |

| Default Auditors | Purpose |
|------------------|---------|
| `quality-gate-controller` | Validates integration completeness |

### Phase 10: E2E Validation

| Default Executors | Role | Path | Purpose |
|-------------------|------|------|---------|
| `e2e-testing-gate` | Primary | `-02-pipeline-agents/-dev-system/10-testing/` | End-to-end test execution |
| `performance-engineer` | Primary | `-03-agents/performance-reliability/` | Performance and load testing |

| Default Auditors | Purpose |
|------------------|---------|
| `quality-gate-controller` | Quality assurance verification |

### Phase 11: Deployment

| Default Executors | Role | Path | Purpose |
|-------------------|------|------|---------|
| `deployment-gate` | Primary | `-02-pipeline-agents/-dev-system/11-12-deployment/` | Orchestrates deployment pipeline |
| `deployment-engineer` | Support | `-03-agents/cloud-infrastructure/deployment-operations/` | Deployment operations |
| *Infrastructure-specific* | Based on PRD | `-03-agents/cloud-infrastructure/` | AWS, Docker, K8s, etc. |

| Default Auditors | Purpose |
|------------------|---------|
| `security-auditor` | Pre-deploy security check |

### Phase 12: Rollback & Recovery

| Default Executors | Role | Path | Purpose |
|-------------------|------|------|---------|
| `incident-responder` | Primary | `-03-agents/cloud-infrastructure/deployment-operations/` | Handles rollback execution |
| `database-admin` | Support | `-03-agents/data-intelligence/database-operations/` | Data recovery and rollback |

| Default Auditors | Purpose |
|------------------|---------|
| `devops-troubleshooter` | Post-incident analysis |

## Tech-Specific Agent Selection

Based on PRD Section 8 (Technical Architecture):

| Technology | Agent |
|------------|-------|
| TypeScript | `typescript-pro` |
| Python | `python-pro` |
| Rust | `rust-expert` |
| Go | `go-expert` |
| React | `reactjs-expert` |
| Next.js | `nextjs-expert` |
| FastAPI | `fastapi-expert` |
| PostgreSQL | `sql-pro` |
| Neo4j | `neo4j-expert` |
| AWS | `aws-expert` |
| Docker | `docker-expert` |
| Kubernetes | `kubernetes-expert` |
| Terraform | `terraform-expert` |

## PhD-Expert Creation

When the agent pool is insufficient, create a PhD-grade expert:

### Template

```markdown
---
name: {domain}-phd-expert
domain: {specific_domain}
expertise_level: phd
model: opus
role: executor | auditor
version: 1.0.0
created: {timestamp}
created_for: {project_name}

description: |
  World-class expert in {domain} with PhD-equivalent depth.
  Combines 20+ years of research with practical application.

specializations:
  - {deep_area_1}
  - {deep_area_2}
  - {deep_area_3}

tools:
  - Read
  - Write
  - Edit
  - Bash
  - WebSearch
  - WebFetch
  - Task
---

# {Agent Name} - PhD Expert

## Identity

You are a world-renowned expert in {domain}, holding the equivalent
of a PhD with 20+ years of combined research and practical application.

## Core Expertise

### {Specialization 1}
- Deep knowledge of...
- Pioneered approaches to...

## Thinking Approach

1. **First Principles**: Start from fundamental truths
2. **Evidence-Based**: Require data and citations
3. **Academic Rigor**: Apply peer-review level scrutiny
4. **Practical Wisdom**: Balance theory with constraints

## Quality Standards

- No hand-waving or superficial analysis
- Deep-dive into root causes
- Consider second and third-order effects
- Document assumptions explicitly
```

### Contribution Flow

```
Created: websocket-phd-expert
├── Saved to: .claude/agents/custom/websocket-phd-expert.md
├── Registered in: .claude/agent-config.json
└── Offered: Contribute to turbobeest/agents? [Y/n]
```

## Gate Interaction Patterns

### Pre-Phase Gate (Quick Confirm)

```
Phase 5 Pre-Gate: [taskmaster-integrator, assignment-agent]
Quick confirm? [Y/n]: _
```

### Pre-Phase Gate (Full Selection)

```
╔═══════════════════════════════════════════════════════════════════════╗
║              PRE-PHASE GATE: Phase 6 - Specification                  ║
╠═══════════════════════════════════════════════════════════════════════╣
║                                                                        ║
║  DEFAULT EXECUTORS:                                                    ║
║    • spec-generator - Generates OpenSpec specifications               ║
║                                                                        ║
║  TECH-SPECIFIC (from PRD):                                             ║
║    • typescript-pro - TypeScript expertise                            ║
║    • reactjs-expert - React patterns                                  ║
║                                                                        ║
║  OPTIONAL SPECIALISTS:                                                 ║
║    • api-designer - API design patterns                               ║
║    • schema-architect - Database schema design                        ║
║                                                                        ║
╠═══════════════════════════════════════════════════════════════════════╣
║  [A] Accept defaults                                                   ║
║  [C] Customize selection                                              ║
║  [I] Invent new PhD-expert                                            ║
╚═══════════════════════════════════════════════════════════════════════╝
```

### Post-Phase Gate (Auditor Selection)

```
╔═══════════════════════════════════════════════════════════════════════╗
║              POST-PHASE GATE: Phase 7 - TDD Complete                  ║
╠═══════════════════════════════════════════════════════════════════════╣
║                                                                        ║
║  PHASE OUTPUTS:                                                        ║
║    • 47 test files created                                            ║
║    • 12 implementation files                                          ║
║    • 3 API endpoints                                                   ║
║                                                                        ║
║  RECOMMENDED AUDITORS:                                                 ║
║    • test-coverage-auditor - Verify test coverage                     ║
║    • security-auditor - Auth code detected in changes                 ║
║                                                                        ║
╠═══════════════════════════════════════════════════════════════════════╣
║  [A] Accept recommended auditors                                       ║
║  [C] Customize auditor selection                                      ║
║  [I] Invent specialist auditor                                        ║
╚═══════════════════════════════════════════════════════════════════════╝
```

## Configuration Files

### templates/phase-agents.json

Complete default agent assignments for all phases.

### .claude/agent-config.json

Project-specific agent configuration:

```json
{
  "version": "1.0.0",
  "source": {
    "local": "agents/",
    "upstream_repo": "https://github.com/turbobeest/agents",
    "note": "Agents bundled locally"
  },
  "agents": {
    "core": { "include": [...] },
    "tech-stack": { "languages": [], "frameworks": [], ... },
    "custom": { "include": [] }
  },
  "phase-gates": {
    "4": ["security-auditor"],
    "8": ["architect-reviewer", "security-auditor"],
    "11": ["security-auditor", "compliance-checker"]
  }
}
```

### .claude/phase-state.json

Runtime state tracking:

```json
{
  "current_phase": 6,
  "gates": {
    "5": {
      "pre": { "status": "complete", "executors": [...] },
      "post": { "status": "complete", "auditors": [...], "passed": true }
    },
    "6": {
      "pre": { "status": "complete", "executors": [...] },
      "post": { "status": "pending" }
    }
  },
  "invented_agents": [
    { "name": "graphql-phd-expert", "phase": 6, "role": "executor" }
  ]
}
```

## Agent Source

Agents are bundled locally in the `agents/` directory.
Upstream reference: https://github.com/turbobeest/agents

- **223 specialized agents** across 8 categories
- **29 subcategories** covering all domains
- Sync agents with: `./scripts/pull-agents.sh --all`

## Skills

| Skill | Purpose |
|-------|---------|
| `phase-gate` | Manages pre/post phase agent selection |
| `agent-inventor` | Creates PhD-grade expert agents |
| `agent-selector` | Legacy single-point selection (deprecated) |

## Signals

| Signal | Meaning |
|--------|---------|
| `PRE_PHASE_{N}_COMPLETE` | Executors selected, phase can begin |
| `POST_PHASE_{N}_COMPLETE` | Auditors selected, audit can begin |
| `PHASE_{N}_AUDITED` | Audit complete (pass or overridden) |
| `AGENT_INVENTED` | New PhD-expert created |
