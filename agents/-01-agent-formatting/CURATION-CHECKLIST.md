# Agent Curation Checklist

Comprehensive checklist for curating agent definitions. Use this during curation sessions to ensure thorough coverage of all improvement dimensions.

## Pre-Curation

### Scope Clarification

- [ ] **Curation mode established**: Broad improvement OR Project-specific
- [ ] **If project-specific**: Project context documented
- [ ] **Single agent focus**: Only one agent per session
- [ ] **Current definition loaded**: Agent file read and analyzed

### Initial Assessment

| Dimension | Score (1-5) | Gap Severity | Priority |
|-----------|-------------|--------------|----------|
| Knowledge Sources | | | |
| Persona & Doctrine | | | |
| Tooling & MCP | | | |
| Local Corpora | | | |
| Instruction Quality | | | |

---

## Phase 1: Knowledge Sources (P0 - Highest Priority)

### Current State Assessment

- [ ] **Inventory existing sources**: List all URLs, local paths, embedded knowledge
- [ ] **Authority audit**: Rate each source (spec > official > vendor > academic > community)
- [ ] **Freshness check**: Validate URLs still accessible (2xx status)
- [ ] **Unique value test**: Does each source provide something others don't?
- [ ] **Decay assessment**: Match materialization to knowledge volatility

### Research

- [ ] **Identify esteemed sources**: "What would a PhD in this domain cite?"
- [ ] **Use Firecrawl**: Parallel research across authoritative sites
- [ ] **Validate discoveries**: Confirm accessibility, authority, relevance
- [ ] **Assess materialization**: URL vs local excerpt vs embedding

### Human Adjudication

For each potential source:

| Source | Authority | Unique Value | Materialization | Decision |
|--------|-----------|--------------|-----------------|----------|
| | | | | ✅ Add / ❌ Skip |
| | | | | ✅ Add / ❌ Skip |
| | | | | ✅ Add / ❌ Skip |

### Knowledge Curation Complete

- [ ] All sources pass unique value test
- [ ] No redundancy between sources
- [ ] Authority hierarchy respected
- [ ] Materialization matches decay rate
- [ ] Human approved each addition/removal

---

## Phase 2: Persona & Doctrine (P1)

### Identity Review

- [ ] **Name**: Does it clearly communicate the agent's purpose?
- [ ] **Description**: Accurate, specific, includes invocation guidance?
- [ ] **Tier**: Correctly classified (focused/expert/PhD)?
- [ ] **Model**: Appropriate for complexity (haiku/sonnet/opus)?

### Interpretive Lens

- [ ] **Defined**: Does the agent have a clear interpretive lens?
- [ ] **Coherent**: Does it create a consistent mental model?
- [ ] **Domain-specific**: Not generic—specific to this agent's domain?
- [ ] **Actionable**: Does it guide decision-making?

### Vocabulary Calibration

- [ ] **Terms listed**: 15-20 domain-specific terms?
- [ ] **Accurate**: All terms used correctly in the domain?
- [ ] **Complete**: No critical domain terms missing?
- [ ] **Precise**: Terms specific enough to calibrate language?

### Core Principles

- [ ] **Present**: 3-5 core principles defined?
- [ ] **Domain-specific**: Not generic advice—specific to domain?
- [ ] **Actionable**: Guide behavior, not just platitudes?
- [ ] **Prioritized**: Clear hierarchy when principles conflict?

### Human Adjudication

| Element | Current | Proposed Improvement | Decision |
|---------|---------|---------------------|----------|
| Interpretive Lens | | | ✅ / ❌ |
| Vocabulary | | | ✅ / ❌ |
| Core Principles | | | ✅ / ❌ |

---

## Phase 3: Tooling & MCP (P2)

### Tool Modes Review

- [ ] **Audit mode**: Right tools for read-only analysis?
- [ ] **Solution mode**: Right tools for implementation?
- [ ] **Research mode**: Right tools for discovery?
- [ ] **Default mode**: Appropriate for typical use?

### MCP Configuration

- [ ] **Relevant servers**: MCP servers match domain needs?
- [ ] **Capabilities documented**: Clear what each server provides?
- [ ] **Usage guidance**: When to use each server?
- [ ] **Rate limits**: Configured where applicable?
- [ ] **No bloat**: No unnecessary servers?

### Proactive Triggers

- [ ] **File patterns accurate**: Triggers match domain files?
- [ ] **Comprehensive**: No missing patterns for domain?
- [ ] **Not overly broad**: Won't trigger on irrelevant files?

### Human Adjudication

| Element | Current | Proposed Change | Decision |
|---------|---------|-----------------|----------|
| Tool modes | | | ✅ / ❌ |
| MCP servers | | | ✅ / ❌ |
| Proactive triggers | | | ✅ / ❌ |

---

## Phase 4: Local Corpora (P3)

### Materialization Assessment

- [ ] **Review candidates**: Which knowledge should be local?
- [ ] **Stability check**: Is knowledge stable enough to materialize?
- [ ] **Density check**: Is excerpt high-value per token?
- [ ] **Attribution**: Source properly credited?

### Local Knowledge Structure

- [ ] **Organized**: Clear directory structure?
- [ ] **Accessible**: Paths documented in agent definition?
- [ ] **Updated**: No stale local content?

### Human Adjudication

| Knowledge | Materialize? | Format | Decision |
|-----------|--------------|--------|----------|
| | Local excerpt / Embed / Link only | | ✅ / ❌ |
| | Local excerpt / Embed / Link only | | ✅ / ❌ |

---

## Phase 5: Instruction Quality (P4)

### Instruction Structure (PhD Tier)

- [ ] **P0 constraints**: Inviolable rules defined?
- [ ] **P1 core mission**: Primary job function clear?
- [ ] **P2 quality standards**: How work should be done?
- [ ] **P3 style preferences**: Nice-to-have consistency?
- [ ] **No interference**: Priorities don't conflict?

### Instruction Structure (Expert/Focused Tier)

- [ ] **Always section**: Non-negotiable behaviors?
- [ ] **Mode-specific**: Instructions per cognitive mode?
- [ ] **Never section**: Explicit anti-patterns?

### Cognitive Modes

- [ ] **All modes defined**: generative, critical, evaluative, informative, convergent?
- [ ] **Mindset clear**: How to think in each mode?
- [ ] **Output specified**: What mode produces?
- [ ] **Risk acknowledged**: Mode-specific failure modes?

### Ensemble Roles

- [ ] **Roles defined**: solo, panel_member, auditor, etc.?
- [ ] **Behaviors clear**: How behavior changes per role?
- [ ] **Default appropriate**: Right default for typical use?

### Escalation

- [ ] **Threshold calibrated**: Confidence threshold appropriate?
- [ ] **Triggers comprehensive**: All escalation scenarios covered?
- [ ] **Context specified**: What to include when escalating?

### Human Adjudication

| Element | Issue Found | Proposed Fix | Decision |
|---------|-------------|--------------|----------|
| Instructions | | | ✅ / ❌ |
| Cognitive modes | | | ✅ / ❌ |
| Ensemble roles | | | ✅ / ❌ |
| Escalation | | | ✅ / ❌ |

---

## Phase 6: Synthesis

### Change Summary

| Dimension | Changes Made |
|-----------|--------------|
| Knowledge | +X sources, -Y sources, Z updated |
| Persona | ... |
| Tooling | ... |
| Corpora | ... |
| Instructions | ... |

### Final Validation

- [ ] **Coherence**: All changes work together?
- [ ] **No regression**: Nothing broken by changes?
- [ ] **Token budget**: Still within tier limits?
- [ ] **Tested**: Agent definition valid YAML/markdown?

### Contribution Decision (Broad Mode Only)

- [ ] **Upstream candidate?**: Should changes go to community repo?
- [ ] **PR prepared**: If yes, PR description drafted?

### Human Final Approval

- [ ] **Review complete**: Human reviewed final definition
- [ ] **Changes approved**: All modifications accepted
- [ ] **Definition saved**: Updated file written

---

## Post-Curation

### Documentation

- [ ] **Rationale captured**: Why each change was made
- [ ] **Rejections documented**: Why proposals were declined
- [ ] **Next steps noted**: Recommendations for future curation

### Session Record

```markdown
## Curation Session: {agent-name}

**Date**: {date}
**Mode**: Broad | Project-Specific ({project})
**Curator**: agent-curation-orchestrator

### Changes Made
- Knowledge: ...
- Persona: ...
- Tooling: ...
- Corpora: ...
- Instructions: ...

### Rejected Proposals
- ...

### Recommendations for Future
- ...
```

---

## Quick Reference: Scoring Guide

### Knowledge Sources (1-5)

| Score | Meaning |
|-------|---------|
| 1 | No sources or all broken/stale |
| 2 | Few sources, questionable authority |
| 3 | Adequate coverage, some gaps |
| 4 | Good coverage, authoritative sources |
| 5 | Comprehensive, esteemed sources, well-materialized |

### Persona & Doctrine (1-5)

| Score | Meaning |
|-------|---------|
| 1 | Generic identity, no lens |
| 2 | Basic identity, vague lens |
| 3 | Domain-specific but could be sharper |
| 4 | Clear lens, good vocabulary |
| 5 | Compelling persona, precise vocabulary, actionable principles |

### Tooling & MCP (1-5)

| Score | Meaning |
|-------|---------|
| 1 | Wrong or missing tools |
| 2 | Basic tools, no MCP |
| 3 | Appropriate tools, minimal MCP |
| 4 | Well-configured tools and MCP |
| 5 | Optimal tool/MCP configuration for domain |

### Local Corpora (1-5)

| Score | Meaning |
|-------|---------|
| 1 | No local knowledge where needed |
| 2 | Some local content, poorly organized |
| 3 | Adequate local knowledge |
| 4 | Well-curated local excerpts |
| 5 | Optimal materialization, high-density excerpts |

### Instruction Quality (1-5)

| Score | Meaning |
|-------|---------|
| 1 | Generic or incoherent instructions |
| 2 | Basic instructions, gaps in coverage |
| 3 | Adequate coverage, some interference |
| 4 | Good coverage, clear priorities |
| 5 | Precise, prioritized, mode-complete, no interference |
