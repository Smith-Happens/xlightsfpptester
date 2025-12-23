# Agent Templates

Context-optimized agent templates for the dev-system pipeline.

## The Context Precision Principle

Claude Code's base prompt uses ~50 of ~150-200 reliable instructions. Every irrelevant instruction degrades adherence to ALL instructions.

**Design for precision, not verbosity.**

## Tiers

| Tier | Tokens | Instructions | Model | Use Case |
|------|--------|--------------|-------|----------|
| **Focused** | ~500 | 5-10 | sonnet/haiku | Bounded, well-defined tasks |
| **Expert** | ~1500 | 15-20 | sonnet/opus | Specialized domain work |
| **PhD** | ~3000 | 25-35 | opus | Deep, complex domain expertise |

## Template Files

| File | Tier | Purpose |
|------|------|---------|
| `tier1-focused-example.md` | Focused | Code reviewer example |
| `tier2-expert-example.md` | Expert | Security auditor example |
| `tier3-phd-template.md` | PhD | Template for agent-inventor |

## Format

All agents use Claude Code sub-agent format:

```markdown
---
name: agent-name
description: When/why to invoke
model: opus | sonnet | haiku
tools: Read, Grep, Glob, Bash
tier: focused | expert | phd
role: executor | auditor | advisor
phase_affinity: [1, 2, 3]
---

# Identity
[Persona + lens in 2-3 sentences]

# Critical Instructions
[5-10 non-negotiable behaviors]

# Never
[3-5 explicit anti-patterns]

# Specializations (expert/phd only)
[Deep domain knowledge]

# Knowledge Sources (expert/phd only)
[URLs, MCPs, local paths]

# Output Format
[How to structure responses]
```

## Design Checklist

Before creating an agent:

- [ ] Is the persona specific (not "helpful assistant")?
- [ ] Do tools match the task (principle of least privilege)?
- [ ] Are instructions domain-specific (not generic advice)?
- [ ] Are anti-patterns explicit failure modes?
- [ ] Is the tier appropriate to task complexity?

## Tool Profiles

| Profile | Tools | Use Case |
|---------|-------|----------|
| Read-only | Read, Grep, Glob | Analysis, review |
| Read-execute | Read, Grep, Glob, Bash | Analysis + tests/builds |
| Full-write | Read, Write, Edit, Grep, Glob, Bash | Implementation |
| Research | Read, Grep, Glob, WebSearch, WebFetch | Discovery |

## Schema Validation

Agents can be validated against `agent-schema.json`.

## Creating Agents

### Manual
```bash
cp tier1-focused-example.md .claude/agents/my-agent.md
# Edit to customize
```

### Via Agent Inventor
```
[ACTIVATE:AGENT_INVENTOR_V1]
```

The agent-inventor skill uses `tier3-phd-template.md` as its base.
