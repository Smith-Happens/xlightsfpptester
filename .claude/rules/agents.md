# Agent-First Pipeline Rules

## Architecture

**Agents execute phases. Skills are playbooks. Humans select agents at boundaries.**

```
PRE-GATE → [Agents Execute] → POST-GATE → [Auditors Verify] → Next PRE-GATE
```

## Agent Pool

251 specialized agents bundled locally in `agents/` directory.
Upstream reference: [turbobeest/agents](https://github.com/turbobeest/agents).

## Gate System

Every phase has two gates:

| Gate | Purpose | Action |
|------|---------|--------|
| **Pre-Phase** | Select executors | Confirm defaults, customize, or invent |
| **Post-Phase** | Select auditors | Choose based on phase outputs |

## Default Agents by Phase

| Phase | Default Executors | Default Auditors |
|-------|-------------------|------------------|
| 1 Ideation | ideation-architect, first-principles-engineer | requirements-analyst |
| 2 Discovery | discovery-orchestrator, documentation-curator | completeness-auditor |
| 3 PRD Gen | prd-engineer, requirements-engineer | prd-validator |
| 4 PRD Audit | security-auditor, architect-reviewer | audit-meta-reviewer |
| 5 Task Decomp | taskmaster-integrator, assignment-agent | task-validator |
| 6 Specification | spec-generator, *tech-specific* | spec-reviewer |
| 7 TDD | tdd-engineer, *language-specific* | test-coverage-auditor, security-auditor |
| 8 Code Review | code-reviewer, security-auditor | architect-reviewer |
| 9 Integration | integration-engineer, database-optimizer | integration-auditor |
| 10 E2E | e2e-engineer, performance-engineer | qa-auditor, performance-auditor |
| 11 Deployment | deployment-engineer, *infra-specific* | security-auditor, compliance-checker |
| 12 Rollback | incident-responder, database-admin | post-mortem-analyst |

## Agent Roles

| Role | Blocking | When |
|------|----------|------|
| **Executor** | No | During phase |
| **Auditor** | Yes | Post-phase gate |
| **Advisor** | No | On-demand |

## PhD-Expert Invention

Create world-class specialists when pool is insufficient:

```
[ACTIVATE:AGENT_INVENTOR_V1]
```

Requirements:
- **Model**: Opus (required)
- **Expertise**: PhD-equivalent depth
- **Specializations**: 3-5 deep focus areas
- **Contribute**: Optionally PR to agents repo

## Proactive Agents

Auto-activate on file patterns:

| Agent | Triggers |
|-------|----------|
| security-auditor | `*auth*`, `*secret*`, `*crypto*` |
| rust-safety-validator | `*.rs` (unsafe blocks) |
| sql-pro | `*query*`, `*migration*`, `*.sql` |

## Mandatory Phase Gates

| Phase | Required Auditors |
|-------|-------------------|
| 4 | security-auditor |
| 8 | architect-reviewer, security-auditor |
| 11 | security-auditor, compliance-checker |

## Gate Invocation

Quick confirm:
```
Phase 5 Pre-Gate: [taskmaster-integrator, assignment-agent]
Quick confirm? [Y/n]:
```

Full selection:
```
[A] Accept defaults
[C] Customize selection
[I] Invent new PhD-expert
```

## Configuration

- `templates/phase-agents.json` — Default assignments
- `.claude/agent-config.json` — Project-specific config
- `.claude/phase-state.json` — Runtime state

## Skills

| Skill | Purpose |
|-------|---------|
| `phase-gate` | Pre/post phase agent selection |
| `agent-inventor` | Create PhD-grade experts |

## Signals

| Signal | Meaning |
|--------|---------|
| `PRE_PHASE_{N}_COMPLETE` | Executors locked, phase begins |
| `POST_PHASE_{N}_COMPLETE` | Auditors locked, audit begins |
| `PHASE_{N}_AUDITED` | Audit passed |
| `AGENT_INVENTED` | New PhD-expert created |

## Meta Agents (Pipeline Self-Improvement)

Agents that improve the pipeline itself, not the projects it builds:

| Agent | Purpose | Activation |
|-------|---------|------------|
| `claude-code-expert` | Monitor Claude Code releases, propose pipeline enhancements | Monthly or on-demand |

### Invoking Meta Agents

```
Activate claude-code-expert to:
1. Review latest Claude Code release notes
2. Assess new features for pipeline applicability
3. Propose priority enhancements
4. Identify deprecation concerns
```

Meta agents are PhD-tier (opus model) and focus on:
- Monitoring Claude Code documentation and releases
- Identifying underutilized features
- Proposing architectural improvements
- Ensuring the pipeline stays current with capabilities

## Sync Agents

```bash
./scripts/pull-agents.sh --all  # Sync all agents from agents/
./scripts/pull-agents.sh --config .claude/agent-config.json  # Sync configured agents only
```
