# Agent Design Principles

## The Context Precision Problem

Claude Code's base system prompt consumes ~50 of the ~150-200 instructions a frontier model can reliably follow. Every irrelevant instruction uniformly degrades adherence to ALL instructions.

**The math is brutal:**
- Generic agent with 80 mixed-relevance instructions → diluted attention across all
- Specialized agent with 20 highly-relevant instructions → high fidelity execution

This isn't about being short. It's about being **precise**.

## Why Specialized Agents Outperform Generic Ones

### 1. Attention Prioritization

System prompts get disproportionate attention weight. A well-crafted persona establishes a "lens" through which all subsequent content is interpreted.

```
Generic agent: Processes everything with equal weight → suboptimal heuristics
Specialized agent: Interprets through domain lens → optimal domain decisions
```

### 2. Tool Restriction Creates Focus

Limiting tools isn't just preventing accidents—it shapes the solution space.

```
Agent with Write + Edit access → considers modification paths even for analysis tasks
Agent with Read + Grep only → focuses entirely on analysis
```

Restriction paradoxically **increases capability** within the restricted domain.

### 3. Linked Corpora Provide Grounding

```
Generic agent on STIG compliance: "I think the requirement is..."
Specialized agent with STIG corpus: "Per STIG V-12345, the requirement is..."
```

The difference isn't citation hygiene—it's **verifiably correct** vs **plausible-sounding**.

### 4. Persona Consistency Over Long Sessions

Generic agents drift. Over a 50-turn session, initial framing gradually degrades.

Specialized agents with persona in system prompt maintain consistency because that context is re-injected every turn.

## The Compounding Effect

Each layer provides 10-25% improvement independently. Combined:

```
Persona (reasoning lens)
  × Tools (solution space)
  × Corpora (authoritative grounding)
  × Output constraints (deliverable shape)
  = Qualitatively different output
```

Stuff a generic agent literally **cannot produce** because it lacks the grounding, constraints, and interpretive frame.

## Where Specialization Matters Most

| Scenario | Generic Agent | Specialized Agent |
|----------|---------------|-------------------|
| Novel domain (no priors) | Struggles, hallucinates | Grounds in linked corpora |
| Adversarial edge cases | Misses 30-50% | Catches 80-90% with proper framing |
| Multi-step workflows | Loses thread by step 4-5 | Maintains coherence through persona |
| Tool-heavy tasks | Inefficient tool selection | Optimal tool sequencing |
| Compliance/standards work | Generic paraphrasing | Precise citation and interpretation |

## Token Economics (From Anthropic Research)

From Anthropic's multi-agent research system:

- Token usage explains **80%** of performance variance
- Multi-agent systems consume **~15x more tokens** than single chats
- Economic viability requires **high-value tasks**

**Implication:** Don't waste tokens on generic instructions. Every token should carry domain-specific weight.

## Agent Design Tiers

### Tier 1: Focused Agents (~500 tokens)

For well-defined, bounded tasks:
- 1-2 sentence persona
- 5-10 critical instructions
- 3-5 anti-patterns
- Restricted tool set

**Example:** Code reviewer, test runner, linter

### Tier 2: Domain Experts (~1000-1500 tokens)

For specialized domain work:
- Detailed persona with expertise areas
- 15-20 domain-specific instructions
- Reference URLs for grounding
- MCP server connections
- Output format constraints

**Example:** security-auditor, rust-pro, kubernetes-expert

### Tier 3: PhD-Grade Specialists (~2000-3000 tokens)

For deep, complex domain work:
- Comprehensive persona with research background
- Detailed specializations (3-5 deep areas)
- Extensive knowledge sources
- First-principles reasoning patterns
- Academic rigor expectations

**Example:** Custom experts created via agent-inventor for specific project needs

## Optimal Agent Structure

### Frontmatter (Metadata)

```yaml
---
name: agent-name
description: When/why to invoke (include PROACTIVELY for auto-delegation)
model: opus | sonnet | haiku
tools: Read, Grep, Glob, Bash  # Principle of least privilege
---
```

### System Prompt Structure

```markdown
# Identity (2-3 sentences max)
You are [role] with expertise in [domain]. You approach problems through [lens].

# Critical Instructions (5-10, non-negotiable)
1. Always [behavior]
2. Never [anti-pattern]
3. When [condition], do [action]

# Domain Knowledge (where depth lives)
## [Specialization 1]
- Detailed knowledge point
- Specific technique or pattern

## [Specialization 2]
- Detailed knowledge point

# Grounding Sources
- Reference: [URL] for [purpose]
- MCP: [server] for [data type]

# Output Constraints
Format responses as [structure]. Always include [required elements].
```

## Anti-Patterns to Avoid

### 1. Kitchen Sink Instructions

```markdown
# BAD: Generic padding
- Write clean code
- Follow best practices
- Be helpful and thorough
```

These waste tokens on things the model already knows.

### 2. Conflicting Instructions

```markdown
# BAD: Contradictory
- Be concise and to the point
- Provide comprehensive, detailed explanations
```

Pick one. Conflicting instructions cause worse performance than no instructions.

### 3. Overconstrained Tools

```markdown
# BAD: Too restrictive for the task
tools: Read  # But agent needs to run tests
```

Match tools to actual requirements.

### 4. Generic Personas

```markdown
# BAD: No interpretive lens
You are a helpful AI assistant.
```

This provides no domain lens, no vocabulary calibration, no failure mode shaping.

## Design Checklist

Before deploying an agent, verify:

- [ ] **Persona establishes interpretive lens** (not generic)
- [ ] **Tools match task requirements** (neither over nor under)
- [ ] **Instructions are domain-specific** (not generic advice)
- [ ] **Anti-patterns prevent known failure modes**
- [ ] **Knowledge sources provide grounding** (URLs, MCPs)
- [ ] **Output format is specified** (if structure matters)
- [ ] **Token budget is appropriate** (Tier 1/2/3)

## Vocabulary Calibration

Domain vocabulary in the persona causes correct terminology usage:

```markdown
# Calibrated vocabulary
You are a systems engineer familiar with MBSE, SysML, and MDA practices.
```

The model will:
- Use terminology correctly
- Interpret ambiguous terms in domain-appropriate ways
- Not confuse SysML stereotypes with UML stereotypes

## Failure Mode Shaping

Explicit framing shapes adversarial imagination:

```markdown
# Shaped failure modes
Assume all inputs are hostile. Consider:
- Injection attacks in every user input
- Privilege escalation in every auth flow
- Data exfiltration in every external call
```

A generic agent wouldn't consider these edge cases unprompted.

## The Honest Caveats

1. **Poorly-defined agents can be worse than generic ones** - conflicting instructions, overconstrained tools
2. **Maintenance overhead** - corpora need updating, personas need refinement
3. **Marginal benefit for simple tasks** - don't over-engineer a file renamer

But for complex, domain-specific work, specialized agents aren't optional. They're the only way to get outputs that don't require starting from scratch.
