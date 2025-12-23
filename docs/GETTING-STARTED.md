# Getting Started with dev-system

Welcome to dev-system, an AI-powered software development pipeline that guides you from idea to production.

## What is dev-system?

dev-system is a 12-phase structured approach to building software with AI assistance. It combines:
- **Phase orchestrators** that guide you through each stage
- **Specialized agents** for specific tasks (security, testing, architecture, etc.)
- **Quality gates** that ensure nothing ships without proper validation
- **Full traceability** from requirements to deployed code

## Quick Start (5 minutes)

### 1. Start a New Project

Open Claude Code in your project directory:

```bash
cd your-project
claude
```

On first message, the session-master will detect you're starting fresh:

```
╔═══════════════════════════════════════════════════════════════════════╗
║  NEW SESSION                                                          ║
╠═══════════════════════════════════════════════════════════════════════╣
║                                                                        ║
║  This doesn't appear to be a dev-system project.                      ║
║  Would you like to initialize dev-system here?                        ║
║                                                                        ║
║  [Y] Yes, initialize   [N] No, continue without dev-system            ║
╚═══════════════════════════════════════════════════════════════════════╝
```

### 2. Describe Your Idea

When you select `[Y]`, you'll enter Phase 1 (Ideation). Simply describe what you want to build:

```
"I want to build a task management app with real-time collaboration"
```

The system will:
- Invoke the Ideation Triad to explore and validate your idea
- Ask clarifying questions
- Challenge assumptions
- Produce a structured foundation for your PRD

### 3. Follow the Phases

The pipeline guides you through 12 phases:

| Phase | Name | What Happens |
|-------|------|--------------|
| 1 | Ideation | Explore and validate your idea |
| 2 | Discovery | Research, define scope, produce PRD |
| 3 | PRD Validation | Validate PRD structure and completeness |
| 4 | PRD Audit | Deep audit for gaps, risks, security |
| 5 | Task Decomposition | Break PRD into implementable tasks |
| 6 | Specification | Write detailed specs for each task |
| 7 | TDD Implementation | Test-first development |
| 8 | Code Review | Automated and manual review |
| 9 | Integration Testing | Verify components work together |
| 10 | E2E Testing | Validate user journeys |
| 11 | Deployment | Ship to production |
| 12 | Monitoring | Health checks and rollback |

### 4. Human Gates

At key points, you'll be asked to approve before proceeding:

```
╔═══════════════════════════════════════════════════════════════════════╗
║  🚦 HUMAN GATE: AUDIT APPROVAL                                        ║
╠═══════════════════════════════════════════════════════════════════════╣
║                                                                        ║
║  Before approving, please review:                                      ║
║                                                                        ║
║  1. CRITICAL/HIGH FINDINGS                                             ║
║     Have all critical issues been addressed?                          ║
║                                                                        ║
║  Your options:                                                         ║
║    [A] APPROVE - Proceed to next phase                                ║
║    [F] FIX FIRST - Address findings before proceeding                 ║
║    [R] REJECT - Return to previous phase                              ║
╚═══════════════════════════════════════════════════════════════════════╝
```

## Learning Paths

Choose based on your goal:

### Path A: First Project (Recommended for Beginners)

1. **Read this guide** completely
2. **Start small** - A simple CRUD app or utility
3. **Follow all phases** without skipping
4. **Review artifacts** the system produces at each phase

**Estimated time**: 2-4 hours for a small project

### Path B: Understanding the Pipeline

1. Read the [Architecture Overview](ARCHITECTURE.md)
2. Explore the [Phase Orchestrators](../agents/-02-pipeline-agents/-pipeline-core/phase-orchestrators/)
3. Review the [PRD Template](../templates/PRD-template.md)
4. Try the `/help` command for available skills

### Path C: Power User

1. Learn the [slash commands](#slash-commands) below
2. Understand [session management](SESSION-BOUNDARIES.md)
3. Explore [custom agent creation](AGENT-INTEGRATION.md)
4. Review [traceability](../templates/requirement-traceability.schema.yaml)

## Core Concepts

### Agents

Specialized AI personas for specific tasks:

| Agent Type | Examples | When Invoked |
|------------|----------|--------------|
| **Orchestrators** | phase-1-2-orchestrator | Guide each phase |
| **Executors** | ideation-agent, specification-agent | Do the work |
| **Auditors** | security-auditor, prd-auditor | Check quality |
| **Advisors** | first-principles-advisor | Provide guidance |

### The Ideation Triad

Three agents that work together in Phase 1:
- **ideation-agent** - Generates and structures ideas
- **first-principles-engineer** - Challenges assumptions
- **first-principles-advisor** - Validates viability

### Quality Gates

Blocking checkpoints that require passing criteria:
- Code review gate (Phase 8)
- Integration testing gate (Phase 9)
- E2E testing gate (Phase 10)
- Deployment gate (Phase 11)

### Traceability

Every requirement traces forward to code and tests:

```
REQ-AUTH-001 (Requirement)
    └── US-001 (User Story)
        └── TASK-003 (Task)
            └── SPEC-003-01 (Specification)
                └── src/api/auth/login.ts (Code)
                    └── tests/unit/auth/login.test.ts (Test)
```

Use `/trace` to explore the traceability chain.

## Slash Commands

| Command | Purpose |
|---------|---------|
| `/resume` | Resume a previous session |
| `/skills` | List all available skills |
| `/trace` | View traceability dashboard |
| `/trace REQ-xxx` | Trace a specific requirement |
| `/rollback` | Roll back to a previous phase |
| `/checkpoint` | Save current state |
| `/close-phase` | Explicitly close current phase |
| `/help` | Show all available commands |

For a complete list of all skills with detailed usage, see [SKILL-CATALOG.md](SKILL-CATALOG.md).

## Session Management

### When to Start a New Terminal

For best results, start fresh terminals at these boundaries:
- After Phase 2 (PRD complete)
- After Phase 5 (Tasks approved)
- After Phase 9 (Integration approved)
- After Phase 10 (E2E approved)

The system will remind you:

```
║  🧠 CONTEXT FULLY EXTERNALIZED - Safe to close terminal              ║
```

### Resuming Work

When you start a new terminal:

```bash
cd your-project
claude
```

The session-master will detect your project state and offer to resume:

```
╔═══════════════════════════════════════════════════════════════════════╗
║  SESSION RESUMED                                                      ║
╠═══════════════════════════════════════════════════════════════════════╣
║                                                                        ║
║  Project: task-manager                                                ║
║  Current Phase: 6 - Specification                                     ║
║  Status: in_progress                                                  ║
║                                                                        ║
║  Previous Session:                                                     ║
║    • Ended: 2024-01-15 10:30                                          ║
║    • Tasks completed: 3/18                                            ║
║                                                                        ║
╠═══════════════════════════════════════════════════════════════════════╣
║  [Y] Continue  [D] Dashboard  [R] Rollback                            ║
╚═══════════════════════════════════════════════════════════════════════╝
```

## Key Files

| File | Purpose |
|------|---------|
| `.claude/pipeline-state.json` | Current pipeline state |
| `.claude/closeouts/phase-*.yaml` | Phase summaries and decisions |
| `.claude/traceability/matrix.json` | Requirement traceability |
| `docs/PRD.md` | Your Product Requirements Document |
| `.taskmaster/tasks/tasks.json` | Task breakdown |
| `openspec/changes/*.md` | Task specifications |

## Common Workflows

### "I want to add a feature to an existing project"

1. Start claude in project directory
2. Describe the feature
3. System will create a mini-PRD for the feature
4. Follow phases 5-10 (Task → Deployment)

### "I need to fix a bug"

1. Describe the bug
2. System may suggest debugging approach
3. For significant fixes, may route through phases 6-9

### "I want to understand the codebase"

```
"Explore the codebase and explain the architecture"
```

The system will use exploration agents to map the codebase.

### "I want to review/audit existing code"

```
"Audit this codebase for security issues"
```

The audit-orchestrator will select appropriate audit dimensions.

## Troubleshooting

### "The system seems stuck"

Run `/checkpoint` to save state, then start a new terminal.

### "I want to go back to a previous phase"

Run `/rollback` or `/rollback <phase-number>`.

### "I lost my session state"

The system can reconstruct state from artifacts:
- If `docs/PRD.md` exists → Phase 2+ complete
- If `.taskmaster/tasks/` exists → Phase 5+ complete
- If tests passing → Phase 7+ complete

### "Too many agents involved"

At phase start, you can customize the agent roster. Remove optional agents you don't need.

## Next Steps

1. **Try it**: Start a small project
2. **Explore**: Read [ARCHITECTURE.md](ARCHITECTURE.md) for deeper understanding
3. **Customize**: Review agent definitions in `agents/`
4. **Contribute**: See [CONTRIBUTING.md](CONTRIBUTING.md)

## Help

- Run `/help` in Claude Code for command reference
- See [ERROR-RECOVERY.md](ERROR-RECOVERY.md) for recovery procedures
- Report issues: https://github.com/turbobeest/dev-system/issues
