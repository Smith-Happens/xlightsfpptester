# Agent Evolution Architecture

This document defines how agents evolve within the dev-system ecosystem.

## Source of Truth

**`turbobeest/dev-system`** is the canonical source for all agents.

There is no separate `turbobeest/agents` repository. Agents are bundled directly within dev-system and are tied to Claude Code.

## Architecture

```
turbobeest/dev-system (GitHub)
├── claude branch       ← Primary, includes all agents
│   └── agents/
│       ├── -01-agent-formatting/   (standards, templates)
│       ├── -02-pipeline-agents/    (pipeline-specific)
│       ├── -03-agents/             (domain specialists)
│       └── -04-knowledge/          (local knowledge)
│
├── cursor branch       ← Cursor IDE variant (future)
├── cursor-local branch ← Cursor offline (future)
├── windsurf branch     ← Windsurf IDE variant (future)
└── windsurf-local branch ← Windsurf offline (future)
```

**Key Principle**: Agents are custom to dev-system and Claude Code. Cursor and Windsurf variants will evolve separately as those ecosystems mature.

## Contribution Model

### For External Contributors

```
┌─────────────────────────────────────────────────────────────────────────┐
│                     CONTRIBUTION WORKFLOW                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. Fork turbobeest/dev-system                                         │
│                                                                         │
│  2. Make agent improvements                                             │
│     • Use /agent-curator for existing agents                           │
│     • Use /agent-provisioner for new agents                            │
│                                                                         │
│  3. Submit PR to turbobeest/dev-system                                 │
│     • Target: claude branch (or appropriate variant)                   │
│     • Include: curation record, rationale                              │
│                                                                         │
│  4. PR Review                                                           │
│     • /agent-pr-reviewer evaluates changes                             │
│     • Agents analyze the PR and provide recommendation                 │
│     • turbobeest (human) makes final decision                          │
│                                                                         │
│  5. Merge or Request Changes                                            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### PR Review Process

1. **Automated Analysis**: The `/agent-pr-reviewer` skill:
   - Validates agent structure against `-01-agent-formatting/` standards
   - Checks for tier compliance
   - Verifies knowledge sources
   - Compares diff for regressions
   - Generates summary and recommendation

2. **Human Review**: turbobeest reviews:
   - Agent quality and usefulness
   - Alignment with dev-system philosophy
   - Potential conflicts or duplications
   - Community benefit

3. **Decision**: Approve, request changes, or decline with rationale

## Version Pinning

Projects can pin to specific agent versions via git commit references.

### In Project Configuration

```json
{
  "dev_system": {
    "version": "v1.2.0",
    "agents_ref": "abc123def",
    "allow_override": true
  }
}
```

### Override Behavior

When `allow_override: true`:
- If an agent revision improves the project, it can be upgraded mid-project
- The decision is made by the human during curation
- Override is logged in `.claude/agent-overrides.log`

When `allow_override: false`:
- Agents are strictly pinned to the specified ref
- Upgrades require explicit version bump

## Local Customization

Projects may have local agent customizations that should NOT be pushed upstream.

### Project-Specific Agents

Location: `.claude/agent-overrides/`

```
my-project/
├── .claude/
│   └── agent-overrides/
│       ├── typescript-pro.local.md    ← Project-specific tweaks
│       └── custom-domain-agent.md     ← Project-only agent
```

These files:
- Override bundled agents of the same name
- Are gitignored from dev-system contributions
- Stay local to the project

### Curation Modes

The `/agent-curator` skill supports two modes:

| Mode | Purpose | Upstream? |
|------|---------|-----------|
| **Broad** | General improvements | Yes, via PR |
| **Project-Specific** | Project customization | No, stays local |

## Agent Lifecycle

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        AGENT LIFECYCLE                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  CREATION                                                               │
│  └─► /agent-provisioner (mandatory workflow)                           │
│      └─► Domain analysis → Tier classification → Knowledge research    │
│          → Identity design → Instructions → Tooling → Validation       │
│                                                                         │
│  CURATION                                                               │
│  └─► /agent-curator (improvement workflow)                             │
│      └─► Knowledge audit → Persona refinement → Tooling optimization   │
│          → Instruction quality → Human adjudication                    │
│                                                                         │
│  CONTRIBUTION                                                           │
│  └─► Fork → Improve → PR → /agent-pr-reviewer → Human review → Merge  │
│                                                                         │
│  DEPLOYMENT                                                             │
│  └─► Clone dev-system → Pin version → Optional local overrides        │
│                                                                         │
│  EVOLUTION                                                              │
│  └─► Community PRs → turbobeest review → Merge to claude branch       │
│      └─► Users pull updates when ready                                 │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

## Principles

1. **Agents are first-class citizens** - Not an afterthought, central to dev-system
2. **Quality over quantity** - 200 excellent agents > 1000 mediocre ones
3. **Human in the loop** - All agent changes require human adjudication
4. **Community contribution** - External improvements welcome via PR
5. **Local flexibility** - Projects can customize without polluting upstream
6. **Version stability** - Projects can pin to known-good agent versions

## Related Documents

- `agents/-01-agent-formatting/AGENT-CREATION-GUIDE.md` - How to create agents
- `agents/-01-agent-formatting/CURATION-CHECKLIST.md` - Curation standards
- `skills/agent-provisioner/SKILL.md` - New agent workflow
- `skills/agent-curator/SKILL.md` - Agent improvement workflow
- `hooks/agent-creation-validator.sh` - Enforcement hook
