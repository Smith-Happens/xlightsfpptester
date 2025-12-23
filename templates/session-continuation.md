# Session Continuation Template

Use this template when starting a new Claude Code terminal to resume work on a dev-system project.

---

## Quick Resume Prompt

Copy and paste this into your new Claude Code terminal:

```
Continue dev-system project. Read .claude/pipeline-state.json for current state.
```

That's it! The session-master agent will:
1. Read your pipeline state
2. Identify current phase and progress
3. Load the appropriate orchestrator
4. Present a continuation summary

---

## Detailed Resume Prompt (When Quick Resume Isn't Enough)

If the quick resume doesn't provide enough context, use this template:

```
I'm continuing work on [PROJECT NAME].

## Previous Session Summary
- Completed Phase(s): [list]
- Current Phase: [N] - [Phase Name]
- Last Action: [what you were doing]

## Key Artifacts
- PRD: docs/PRD.md
- Tasks: .taskmaster/tasks/tasks.json
- Pipeline State: .claude/pipeline-state.json

## Continue From
[Specific task, checkpoint, or action to resume]

Please read the pipeline state and continue from where we left off.
```

---

## Phase-Specific Resume Prompts

### Resuming Phase 1-2 (Ideation & Discovery)

```
Continue Phase 2 Discovery. The PRD is at docs/PRD.md.

Previous session: [summarize what was explored/decided]

Resume: [specific discovery stage, e.g., "Stage 2.5 Constraint Elicitation"]
```

### Resuming Phase 3-5 (Validation & Tasks)

```
Continue Phase [N]. The PRD has been validated.

Last session completed: [validation/audit/decomposition progress]

Resume: [specific action, e.g., "Task decomposition - 12 of 30 tasks created"]
```

### Resuming Phase 6-9 (Specification & Implementation)

```
Continue implementation work. We're in Phase [N].

Completed tasks: [list task IDs or count]
Current task: [task ID and name]

Resume: [specific file or test being worked on]

Key files to reference:
- Spec: .specs/task-XXX.openspec.md
- Tests: tests/[relevant test file]
- Code: src/[relevant source file]
```

### Resuming Phase 10-12 (E2E & Deployment)

```
Continue E2E validation / deployment.

Test status: [X of Y tests passing]
Critical blockers: [if any]

Resume: [specific test or deployment step]
```

---

## Checkpoint Resume (Most Precise)

If a checkpoint was saved, use the pre-generated resumption prompt:

```
Resume from checkpoint [CHECKPOINT_ID].

[Paste the resumption_prompt from the checkpoint]
```

---

## When to Start a New Terminal

### Recommended Session Boundaries

| After Phase | Why | Context Impact |
|-------------|-----|----------------|
| Phase 2 | PRD complete, natural break | ~20K tokens |
| Phase 5 | Tasks approved, implementation starts fresh | ~35K tokens |
| Phase 9 | Integration complete, E2E is separate concern | ~60K tokens |
| Phase 10 | GO/NO-GO gate, deployment is distinct | ~80K tokens |

### Warning Signs You Need a New Terminal

1. **Slow responses** - Context window filling up
2. **Repeated context** - Claude asking about things already discussed
3. **Lost nuance** - Earlier decisions being forgotten
4. **After human gates** - Natural break points in the pipeline

---

## Context Size Estimates by Phase

```
Phase 1-2:   ████░░░░░░░░░░░░░░░░  ~20K tokens (10% of limit)
Phase 3-5:   ████████░░░░░░░░░░░░  ~35K tokens (17%)
Phase 6-9:   ████████████░░░░░░░░  ~60K tokens (30%)
Phase 10:    ████████████████░░░░  ~80K tokens (40%)
Phase 11-12: ██████████████████░░  ~100K tokens (50%)
```

**Recommendation**: Start fresh terminals at Phase 2→3, Phase 5→6, and Phase 9→10 transitions.

---

## What Gets Preserved Between Sessions

| Preserved (in files) | Needs Re-explanation |
|----------------------|---------------------|
| Pipeline state | Complex reasoning chains |
| PRD content | Why certain options were rejected |
| Task list | Nuanced tradeoff discussions |
| Specs | Agent-to-agent conversations |
| Code & tests | Exploratory analysis |
| Cross-phase context | Conversation excerpts |
| Checkpoints | Real-time collaboration state |

---

## Emergency Resume (State Lost)

If .claude/pipeline-state.json is corrupted or missing:

```
I need to resume a dev-system project but the state file is missing.

Please detect the current state from artifacts:
- Check for docs/PRD.md
- Check for .taskmaster/tasks/tasks.json
- Check for .specs/*.openspec.md
- Check for tests/ and src/ directories

Reconstruct the pipeline state and suggest where to continue.
```

The session-master agent can reconstruct state from artifacts.

---

## Best Practices

1. **Before ending a session**:
   - Complete the current task if possible
   - Note where you stopped in your final message
   - Let the system create a checkpoint if in Phase 6-9

2. **When starting a new session**:
   - Use the quick resume prompt first
   - Provide additional context only if needed
   - Reference specific files/tasks to focus the agent

3. **For long-running phases** (6-9 especially):
   - Request checkpoints every 5-10 tasks
   - Keep a personal note of complex decisions
   - Consider splitting into Phase 6-7 and Phase 8-9 sessions
