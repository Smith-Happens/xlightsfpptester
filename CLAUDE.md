# FPP Mobile Tester - Project & Development Guide

<!-- Copyright (c) 2025 James J Ter Beest III. All Rights Reserved. -->

## Project Overview

**FPP Mobile Tester** is a Progressive Web App (PWA) for testing Christmas light displays from a mobile phone, replacing the cumbersome laptop + xLights workflow for field testing.

### Vision
Enable field technicians to test individual props in a Christmas light display from their phone with one-tap testing, reducing test time from 60 seconds to under 5 seconds.

### Problem Solved
- **Current pain**: Laptops are heavy, xLights is complex, screens don't work in cold/dark
- **Solution**: Mobile PWA that imports xLights props and sends test patterns to FPP controllers via REST API

### Target Environment
- **Network**: Local WiFi (10.50.0.x subnet)
- **Controllers**: 10 FPP controllers (F16V4, FPP-Master, FPP-K32-AB-*, etc.)
- **User**: Single user (field technician/display owner)

---

## Current Status

| Field | Value |
|-------|-------|
| **Phase** | 2 - Discovery |
| **Session ID** | xlights-fpp-tester-001 |
| **PRD Location** | `docs/PRD.md` |
| **Next Gate** | PRD Approval (Phase 2→3) |

To resume work: `/resume` or check `.claude/pipeline-state.json`

---

## Tech Stack

| Component | Technology |
|-----------|------------|
| Frontend | HTML5, CSS3, Vanilla JavaScript (PWA) |
| Storage | IndexedDB (offline prop definitions) |
| HTTP Client | Fetch API |
| PWA | Service Worker for offline support |
| Deployment | GitHub Pages, Netlify, or local file |

### External Dependencies
- **FPP REST API**: `http://{controller-ip}/api/command`
- **xLights**: Model export (.xmodel or JSON)

---

## Repository Structure

```
xlightsfpptester/
├── CLAUDE.md              # This file - AI assistant guide
├── README.md              # Full technical reference
├── docs/
│   ├── PRD.md             # Product Requirements Document
│   ├── ARCHITECTURE.md    # System architecture deep-dive
│   ├── context-diagram.dot    # C4 Context diagram
│   └── container-diagram.dot  # C4 Container diagram
├── .claude/
│   ├── pipeline-state.json    # Current pipeline state
│   ├── rules/                 # Project-specific rules
│   └── dashboard/             # Status dashboard
├── agents/                # 223 specialized agents
│   ├── -01-agent-formatting/  # Agent design resources
│   ├── -02-pipeline-agents/   # Pipeline orchestration
│   ├── -03-agents/            # Domain experts
│   └── -04-knowledge/         # Knowledge resources
├── skills/                # 32 development skills
├── hooks/                 # Automation hooks
├── config/                # Configuration files
│   ├── pipeline-config.json   # Pipeline modes
│   └── skill-rules.json       # Skill activation rules
├── lib/                   # Shell support libraries
├── scripts/               # Installation & utility scripts
├── templates/             # PRD, spec, and agent templates
└── tests/                 # Test suites
```

---

## Dev-System Pipeline

This project uses an automated 12-phase development pipeline with human gates.

### Pipeline Flow
```
USER INTENT → Session-Master → Phase Orchestrator → Agents → HUMAN GATE → Next Phase
```

### Phases

| Phase | Name | Human Gate |
|-------|------|------------|
| 1 | Ideation | Interactive |
| 2 | Discovery | Interactive |
| 3 | PRD Validation | ✓ Approve |
| 4 | PRD Audit | ✓ Approve |
| 5 | Task Decomposition | ✓ Approve |
| 6 | Specification | — |
| 7 | TDD Implementation | — |
| 8 | Code Review | Conditional |
| 9 | Integration Testing | — |
| 10 | E2E Testing | ✓ GO/NO-GO |
| 11 | Deployment | ✓ Approve |
| 12 | Rollback | On failure |

### Human Gate Format
```
╔═══════════════════════════════════════════════════════════════════════╗
║  HUMAN GATE: [GATE NAME]                                              ║
╠═══════════════════════════════════════════════════════════════════════╣
║  Before approving, please review:                                      ║
║  • [Review checklist items]                                           ║
║                                                                        ║
║  [A] APPROVE  [F] FIX FIRST  [R] REJECT                               ║
╚═══════════════════════════════════════════════════════════════════════╝
```

---

## Slash Commands

| Command | Aliases | Purpose |
|---------|---------|---------|
| `/resume` | `/continue`, `/status`, `/where` | Resume previous session, show current state |
| `/skills` | `/commands`, `/help-skills` | List all available skills by category |
| `/trace` | `/traceability`, `/req` | Manage requirement traceability chain |
| `/rollback` | — | Restore project to previous phase checkpoint |
| `/close-phase` | `/checkpoint` | Seal current phase, externalize context |

### Examples
```
/resume              # Show current pipeline state and continue
/resume --details    # Show detailed checkpoint information
/trace               # Show traceability dashboard
/skills              # List all skills
/rollback            # Show rollback options
```

---

## Key Paths

| Path | Purpose |
|------|---------|
| `.claude/pipeline-state.json` | Pipeline state (persists across sessions) |
| `docs/PRD.md` | Product Requirements Document |
| `.taskmaster/tasks/tasks.json` | Task hierarchy (after Phase 5) |
| `openspec/changes/` | Implementation specifications |
| `.claude/closeouts/` | Phase summaries and checkpoints |
| `config/skill-rules.json` | Skill activation triggers |
| `config/pipeline-config.json` | Pipeline mode definitions |

---

## Agent Architecture

### Phase Orchestrators

| Orchestrator | Phases | Model |
|--------------|--------|-------|
| `phase-1-2-orchestrator` | Ideation, Discovery | opus |
| `phase-3-5-orchestrator` | Validation, Audit, Tasks | opus |
| `phase-6-9-orchestrator` | Spec, TDD, Review, Integration | opus |
| `phase-10-orchestrator` | E2E Testing | opus |
| `phase-11-12-orchestrator` | Deployment, Rollback | opus |

### Agent Tiers

| Tier | Tokens | Model | Use Case |
|------|--------|-------|----------|
| Focused | ~500 | sonnet/haiku | Bounded tasks, state management |
| Expert | ~1500 | sonnet/opus | Domain specialization, orchestration |
| PhD | ~3000 | opus | Research-level depth, novel domains |

---

## Entry Points

### Resume Previous Work
```
User: "/resume"
→ Session-master reads pipeline-state.json
→ Shows current phase and status
→ Continues where left off
```

### Start Discovery (Current Phase)
```
User: "start discovery" or "continue discovery"
→ Runs 11-stage discovery process
→ Produces completed PRD
```

### From Existing PRD
```
User: "I have a PRD at docs/PRD.md. Begin development."
→ Phase 3-5 Orchestrator validates PRD
→ Audit runs multi-dimensional analysis
→ Task decomposition creates implementation plan
```

---

## FPP Mobile Tester - Technical Details

### Data Model

**Prop Entity:**
```javascript
{
  "id": "uuid-v4",
  "name": "Candy Cane 1",
  "controller_ip": "10.50.0.3",
  "controller_name": "F16V4",
  "port": 2,
  "universe": 6,
  "start_channel": 1,
  "channel_count": 150,
  "protocol": "DDP",
  "tested": false
}
```

### FPP API Integration
```
POST http://{controller_ip}/api/command
{
  "command": "Set Channel Output",
  "args": {
    "channel": 1,
    "value": 255,
    "count": 150
  }
}
```

### Test Patterns Supported
- Solid White, Red, Green, Blue
- Rainbow (color cycle)
- Chase (sequential pixel activation)
- Off (all pixels to 0)

### Controllers in Scope
| Name | IP Address |
|------|------------|
| F16V4 | 10.50.0.3 |
| FPP-Master | 10.50.0.2 |
| FPP-K32-AB-1 | 10.50.0.4 |
| FPP-K32-AB-2 | 10.50.0.5 |
| FPP-K8 | 10.50.0.6 |
| F16V3 | 10.50.0.7 |
| FPP-K23-AB-3 | 10.50.0.8 |
| FPP-Matrix | 10.50.0.209 |
| Matrix Tune To | 10.50.0.222 |

---

## Conventions

### Code Style
- Vanilla JavaScript (no frameworks)
- PWA manifest and service worker required
- IndexedDB for persistent storage
- Fetch API for HTTP requests

### Testing Strategy
- Unit tests for model importer and controller manager
- Integration tests for FPP API communication
- Manual field testing on actual display

### Anti-Patterns
- Never skip discovery diagrams
- Never use mock data in production tests
- Never force-push to main
- Never commit .env files
- Never proceed past a human gate without explicit approval

---

## Quick Activation Reference

| User Intent | Action |
|-------------|--------|
| "Use dev-system for this project" | Read pipeline-state.json, present status |
| "Help me brainstorm" | Activate Ideation Triad |
| "Start discovery" | Run 11-stage discovery process |
| "I have a PRD ready" | Route to phase-3-5-orchestrator for validation |
| "/resume" | Read pipeline-state.json, show status, continue |
| "/trace" | Show traceability dashboard |
| "/skills" | List available skills |
| "/rollback" | Show rollback options |

---

## Documentation

| Document | Purpose |
|----------|---------|
| [docs/PRD.md](docs/PRD.md) | Product Requirements Document |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | System architecture |
| [docs/GETTING-STARTED.md](docs/GETTING-STARTED.md) | User onboarding |
| [docs/SKILL-CATALOG.md](docs/SKILL-CATALOG.md) | Complete skill reference |
| [docs/ERROR-RECOVERY.md](docs/ERROR-RECOVERY.md) | Recovery procedures |
| [README.md](README.md) | Full technical reference |

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Skills not activating | Check patterns in `config/skill-rules.json` |
| State corruption | `rm .claude/pipeline-state.json` and restart |
| Dashboard not updating | Verify pipeline-state-tracker is running |
| Wrong orchestrator | Check `.claude/pipeline-state.json` for current phase |
| TaskMaster timeout | Use `lib/task-master-wrapper.sh` |
| Missing diagrams | Add `.dot` files to `docs/` or embed in PRD |

---

## Project-Specific Requirements

Per `.claude/rules/copyright.md`:
- All code files must include copyright header
- Files must not reference Anthropic or Claude Code

Per `.claude/rules/agents.md`:
- Agents execute phases; skills are playbooks
- Pre/post gates require human approval for agent selection

Per `.claude/rules/pipeline.md`:
- Signal-driven phase transitions
- Human gates at phases 3, 4, 5, 8 (conditional), 10, 11
