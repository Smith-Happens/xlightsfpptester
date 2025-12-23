# Session Boundaries Guide

Managing context limits across the 12-phase dev-system pipeline.

---

## Why Session Boundaries Matter

Claude Code operates within a context window (~200K tokens). As your project progresses through phases, context accumulates:

- Each agent interaction adds to context
- PRD, specs, code, and test content consume tokens
- Cross-phase decisions and rationale build up
- By Phase 10, you may have consumed 40-50% of available context

**The risk**: Running out of context mid-task causes:
- Lost nuance from earlier discussions
- Repeated explanations
- Slower responses
- Potential for inconsistent decisions

**The solution**: Strategic session boundaries at natural break points.

---

## The Four-Session Model

For most projects, we recommend 4 terminal sessions:

```
┌─────────────────────────────────────────────────────────────────────┐
│  SESSION 1: IDEATION & DISCOVERY                                    │
│  ─────────────────────────────────────────────────────────────────  │
│  Phases: 1-2                                                        │
│  Duration: 2-4 hours typical                                        │
│  Context: ~20K tokens (10%)                                         │
│                                                                     │
│  START: "Let's build [project idea]"                               │
│  END: Human Gate 1 - PRD approved                                   │
│                                                                     │
│  Artifacts Created:                                                 │
│  • docs/PRD.md (complete with all 20 sections)                     │
│  • C4 architecture diagrams                                         │
│  • .claude/pipeline-state.json                                      │
└─────────────────────────────────────────────────────────────────────┘
                              ↓
                    [Open new terminal]
                              ↓
┌─────────────────────────────────────────────────────────────────────┐
│  SESSION 2: VALIDATION & TASK DECOMPOSITION                         │
│  ─────────────────────────────────────────────────────────────────  │
│  Phases: 3-5                                                        │
│  Duration: 1-3 hours typical                                        │
│  Context: ~35K tokens (17%)                                         │
│                                                                     │
│  START: "Continue dev-system. Read .claude/pipeline-state.json"    │
│  END: Human Gate 2 - Tasks approved                                 │
│                                                                     │
│  Artifacts Created:                                                 │
│  • Validation report                                                │
│  • Audit findings                                                   │
│  • .taskmaster/tasks/tasks.json (full task hierarchy)              │
└─────────────────────────────────────────────────────────────────────┘
                              ↓
                    [Open new terminal]
                              ↓
┌─────────────────────────────────────────────────────────────────────┐
│  SESSION 3: SPECIFICATION & IMPLEMENTATION                          │
│  ─────────────────────────────────────────────────────────────────  │
│  Phases: 6-9                                                        │
│  Duration: 4-12 hours (longest phase)                               │
│  Context: ~60K tokens (30%)                                         │
│                                                                     │
│  START: "Continue dev-system. Read .claude/pipeline-state.json"    │
│  END: Human Gate 3 - Integration tests pass                         │
│                                                                     │
│  NOTE: For large projects (>30 tasks), split into:                 │
│  • Session 3a: Phases 6-7 (specs + TDD)                            │
│  • Session 3b: Phases 8-9 (review + integration)                   │
│                                                                     │
│  Artifacts Created:                                                 │
│  • .specs/*.openspec.md files                                      │
│  • src/ implementation code                                         │
│  • tests/ with coverage                                             │
│  • Integration test results                                         │
└─────────────────────────────────────────────────────────────────────┘
                              ↓
                    [Open new terminal]
                              ↓
┌─────────────────────────────────────────────────────────────────────┐
│  SESSION 4: E2E & DEPLOYMENT                                        │
│  ─────────────────────────────────────────────────────────────────  │
│  Phases: 10-12                                                      │
│  Duration: 1-4 hours                                                │
│  Context: ~40K tokens (fresh start)                                │
│                                                                     │
│  START: "Continue dev-system. Read .claude/pipeline-state.json"    │
│  END: Production deployment complete                                │
│                                                                     │
│  Artifacts Created:                                                 │
│  • E2E test results                                                 │
│  • Deployment logs                                                  │
│  • Production health metrics                                        │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Context Accumulation by Phase

```
Cumulative Context Through Pipeline:

Phase 1 ██░░░░░░░░░░░░░░░░░░ ~10K  (5%)   Ideation
Phase 2 ████░░░░░░░░░░░░░░░░ ~20K  (10%)  Discovery
        ─────────────────────────────────  SESSION 1 END
Phase 3 █████░░░░░░░░░░░░░░░ ~25K  (12%)  Validation
Phase 4 ██████░░░░░░░░░░░░░░ ~30K  (15%)  Audit
Phase 5 ████████░░░░░░░░░░░░ ~35K  (17%)  Tasks
        ─────────────────────────────────  SESSION 2 END
Phase 6 ██████████░░░░░░░░░░ ~45K  (22%)  Specs
Phase 7 ████████████░░░░░░░░ ~55K  (27%)  TDD
Phase 8 █████████████░░░░░░░ ~60K  (30%)  Review
Phase 9 ██████████████░░░░░░ ~65K  (32%)  Integration
        ─────────────────────────────────  SESSION 3 END
Phase 10 ████████████████░░░░ ~75K (37%)  E2E
Phase 11 █████████████████░░░ ~85K (42%)  Deploy
Phase 12 ██████████████████░░ ~90K (45%)  Rollback (if needed)
        ─────────────────────────────────  SESSION 4 END
```

**Note**: These are estimates. Actual consumption varies by:
- Project complexity
- Number of tasks
- Depth of specifications
- Amount of code generated

---

## Human Gates as Natural Boundaries

The pipeline has 6 human gates that serve as natural session boundaries:

| Gate | Location | Purpose | Session Break? |
|------|----------|---------|----------------|
| Gate 1 | End Phase 4 | PRD Audit approval | RECOMMENDED |
| Gate 2 | End Phase 5 | Task breakdown approval | RECOMMENDED |
| Gate 3 | End Phase 9 | Integration approval | RECOMMENDED |
| Gate 4 | End Phase 10 | GO/NO-GO deployment | RECOMMENDED |
| Gate 5 | Phase 11 | Production deployment | Optional |
| Gate 6 | Phase 12 | Rollback confirmation | Optional |

---

## What Gets Preserved Between Sessions

### Fully Preserved (File-Based)

| Artifact | Location | Purpose |
|----------|----------|---------|
| Pipeline state | `.claude/pipeline-state.json` | Phase, roster, context |
| PRD | `docs/PRD.md` | Requirements source |
| Tasks | `.taskmaster/tasks/tasks.json` | Work breakdown |
| Specs | `.specs/*.openspec.md` | Implementation guides |
| Code | `src/` | Implementation |
| Tests | `tests/` | Quality gates |
| Cross-phase context | In pipeline-state | Decisions, risks, stack |
| Checkpoints | In pipeline-state | Mid-phase state |

### Partially Preserved (Summarized)

| Information | How Preserved | Quality |
|-------------|---------------|---------|
| Key decisions | `cross_phase_context.key_decisions` | Good |
| Technology choices | `cross_phase_context.tech_stack` | Good |
| Active risks | `cross_phase_context.risks_identified` | Good |
| Constraints | `cross_phase_context.constraints` | Good |

### Not Preserved (Lost Between Sessions)

| Information | Impact | Mitigation |
|-------------|--------|------------|
| Reasoning chains | Medium | Document key reasoning in PRD |
| Rejected alternatives | Low | Note in ADRs |
| Agent conversations | Low | Key findings in outcomes |
| Exploratory analysis | Medium | Save findings to files |
| Nuanced context | Medium | Use detailed resume prompts |

---

## Quick Reference: Resume Commands

### After Session 1 (Phases 1-2)
```
Continue dev-system project. Read .claude/pipeline-state.json.
PRD is complete at docs/PRD.md. Ready for Phase 3 validation.
```

### After Session 2 (Phases 3-5)
```
Continue dev-system project. Read .claude/pipeline-state.json.
Tasks are at .taskmaster/tasks/tasks.json. Ready for Phase 6 specification.
```

### After Session 3 (Phases 6-9)
```
Continue dev-system project. Read .claude/pipeline-state.json.
Implementation complete. Ready for Phase 10 E2E validation.
```

### Mid-Session Resume (e.g., Phase 7 interrupted)
```
Continue dev-system project. Read .claude/pipeline-state.json.
Was working on Phase 7 TDD implementation.
Last completed task: [TASK-ID]
Current task in progress: [TASK-ID]
```

---

## Warning Signs: Time for New Terminal

1. **Responses getting slower**
   - Context window filling up
   - Action: Complete current task, start new terminal

2. **Claude asking about already-discussed topics**
   - Earlier context being compressed/lost
   - Action: Provide key context in next message or start new terminal

3. **Inconsistent decisions**
   - Loss of nuanced context
   - Action: Reference specific decisions from cross_phase_context

4. **At a human gate**
   - Natural boundary
   - Action: Approve gate, start new terminal

5. **After 3-4 hours of continuous work**
   - Proactive context management
   - Action: Consider checkpoint and new terminal

---

## Large Project Considerations

For projects with >30 tasks, consider:

### 5-Session Model
```
Session 1: Phases 1-2 (Ideation + Discovery)
Session 2: Phases 3-5 (Validation + Tasks)
Session 3a: Phase 6-7 (Specification + TDD)     ← SPLIT
Session 3b: Phases 8-9 (Review + Integration)   ← SPLIT
Session 4: Phases 10-12 (E2E + Deployment)
```

### 6-Session Model (Very Large Projects)
```
Session 1: Phases 1-2
Session 2: Phases 3-5
Session 3: Phase 6 (Specification only)          ← SPLIT
Session 4: Phase 7 (TDD Implementation)          ← SPLIT
Session 5: Phases 8-9 (Review + Integration)
Session 6: Phases 10-12 (E2E + Deployment)
```

---

## Best Practices

1. **Let sessions end at gates** - Don't force continuation past human gates
2. **Save checkpoints in Phase 6-9** - Longest phase, most risk
3. **Use quick resume first** - Only add context if needed
4. **Reference specific files** - Helps Claude focus
5. **Check dashboard** - `.claude/dashboard/index.html` shows current state
6. **Don't fear new terminals** - State is preserved in files
