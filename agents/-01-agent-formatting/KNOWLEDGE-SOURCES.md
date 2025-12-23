# Knowledge Sources Guide

How to identify, evaluate, and integrate authoritative knowledge sources into agent definitions.

## The Knowledge Grounding Problem

Agents perform better when grounded in authoritative knowledge. But context windows are limited, and not all knowledge adds unique value. The goal isn't comprehensive sourcing—it's **optimal knowledge density**.

```
More sources ≠ Better agent
Right sources = Better agent
```

## Authority Hierarchy

When evaluating sources, prioritize by authority tier:

| Tier | Source Type | Examples | Trust Level |
|------|-------------|----------|-------------|
| **1** | Specifications | RFCs, W3C specs, ISO standards, language specs | Canonical |
| **2** | Official Documentation | Language docs, framework docs, vendor docs | Authoritative |
| **3** | Vendor/Maintainer | GitHub repos, release notes, official blogs | High |
| **4** | Academic | Peer-reviewed papers, conference proceedings | High (domain-dependent) |
| **5** | Community | Stack Overflow, tutorials, blog posts | Verify before trusting |

**Rule**: Always prefer higher-tier sources. Only use lower-tier when higher-tier doesn't cover the topic.

## The Unique Value Test

Before including any source, ask:

1. **Does this provide knowledge the model doesn't already have?**
   - Claude has broad training data. Don't include basic references.
   - Focus on: current versions, obscure APIs, domain-specific patterns

2. **Does this provide knowledge other included sources don't cover?**
   - Eliminate redundancy. One excellent source beats three overlapping sources.
   - If two sources cover the same topic, choose the higher-authority one.

3. **Does this directly improve task performance?**
   - "Relevant" is insufficient. The source must make the agent measurably better.
   - Ask: "Would the agent fail or underperform without this?"

## Materialization Strategies

Once a source passes the unique value test, decide how to include it:

### URL Reference

```yaml
knowledge_sources:
  authoritative:
    - url: "https://docs.python.org/3/library/asyncio.html"
      description: "Python asyncio official documentation"
      why: "Canonical reference for async patterns"
```

**Use when**:
- Source is large (full documentation sites)
- Source updates frequently (release notes, changelogs)
- Context benefits from full exploration

**Considerations**:
- URL must be stable and accessible
- Validate 2xx status before including
- Consider Wayback Machine for critical but unstable sources

### Local Excerpt

```markdown
## Local Knowledge

### asyncio Core Patterns (from Python docs)

The event loop is the core of every asyncio application...
[extracted key passages]
```

**Use when**:
- Specific sections are critical and stable
- Source is behind authentication or rate-limited
- Key knowledge fits within token budget
- You want guaranteed availability

**Considerations**:
- Include source attribution
- Note extraction date for decay tracking
- Keep excerpts focused—don't extract entire pages

### Agent Embedding

Include knowledge directly in the agent definition's specializations or instructions.

```markdown
### Specialization: Async Patterns

**Expertise Depth**:
- Event loop architecture: single-threaded, cooperative multitasking
- Task lifecycle: pending → running → done/cancelled
- Synchronization: asyncio.Lock, asyncio.Event, asyncio.Semaphore
```

**Use when**:
- Knowledge is foundational to the agent's identity
- Information is stable (won't change version-to-version)
- Density is high (significant insight per token)

**Considerations**:
- This is the highest-commitment option
- Updating requires agent definition changes
- Best for timeless domain knowledge

## Knowledge Decay Awareness

All knowledge has a half-life. Consider:

| Decay Rate | Examples | Materialization |
|------------|----------|-----------------|
| **Stable** | Algorithms, protocols, design patterns | Embed or extract |
| **Slow** | Language features, framework patterns | Extract, review annually |
| **Fast** | API versions, library updates, best practices | URL reference only |
| **Volatile** | Release notes, security advisories | Don't include, search when needed |

**Rule**: Match materialization to decay rate. Don't embed volatile knowledge.

## Finding Esteemed Sources

### Step 1: Identify What a Domain Expert Would Know

Ask: "What would a PhD in this domain consider canonical references?"

For example, for a Rust agent:
- The Rust Book (official)
- Rustonomicon (advanced unsafe)
- std library documentation
- Rust RFCs for language design decisions
- Key crates documentation (tokio, serde, etc.)

### Step 2: Research with Authority in Mind

Use these query patterns:

```
"{domain} specification site:ietf.org OR site:w3.org"
"{domain} documentation official"
"{domain} RFC"
"{domain} peer-reviewed paper"
"{domain} {author known as expert}"
```

### Step 3: Validate Source Quality

For each potential source:

| Check | How |
|-------|-----|
| **Authorship** | Who wrote it? Are they authoritative? |
| **Currency** | When updated? Still maintained? |
| **Accuracy** | Cross-reference with other sources |
| **Accessibility** | Can agents access it? (no paywall, no JS-only) |
| **Stability** | Will URL stay valid? |

### Step 4: Use Firecrawl for Deep Research

When you need parallel, comprehensive research:

```
Use Firecrawl to:
- Search without knowing exact URLs
- Handle JavaScript-rendered documentation
- Extract structured data from complex sites
- Research multiple domains simultaneously
```

## Formatting Knowledge Sources

### In Agent Frontmatter

```yaml
knowledge_sources:
  authoritative:
    - url: "https://example.com/docs"
      description: "What this provides"
      authority: specification | official | vendor | academic | community

  mcp_servers:
    - server: "github"
      purpose: "Repository exploration"
    - server: "npm"
      purpose: "Package ecosystem data"

  local:
    - path: "-04-knowledge/{domain}/"
      contents: "Extracted patterns and examples"
```

### In Agent Body

```markdown
## Knowledge Sources

### Authoritative References

- [Python Documentation](https://docs.python.org/3/) — Canonical language reference
- [PEP Index](https://peps.python.org/) — Language design decisions
- [PyPI](https://pypi.org/) — Package ecosystem

### MCP Servers

- `github` — Repository exploration and code examples
- `pypi` — Package metadata and dependency information

### Local Knowledge

- `-04-knowledge/python/async-patterns.md` — Extracted async best practices
```

## Common Mistakes

### 1. Including Too Many Sources

❌ 20 sources with overlapping coverage
✅ 5 sources with distinct, high-density value

### 2. Including Basic References

❌ "Python tutorial for beginners"
✅ "Asyncio internals documentation"

### 3. Ignoring Decay

❌ Embedding current library version numbers
✅ Linking to version-specific documentation

### 4. Skipping Validation

❌ Adding URLs without checking accessibility
✅ Fetching each URL to verify 2xx status

### 5. Redundant Materialization

❌ Embedding + linking the same content
✅ Choose one materialization strategy per piece of knowledge

## Knowledge Source Template

When documenting a new source:

```markdown
### Source: {Name}

**URL**: {url}
**Authority Tier**: {1-5}
**Decay Rate**: stable | slow | fast | volatile

**Unique Value**:
{What does this provide that nothing else does?}

**Materialization Recommendation**: URL | Extract | Embed
**Rationale**: {Why this materialization strategy?}

**Validation**:
- [ ] URL accessible (2xx status)
- [ ] Content current (last updated: {date})
- [ ] No paywall/authentication
- [ ] Stable URL (not likely to break)
```

## Curation Checklist

When curating an agent's knowledge sources:

- [ ] Every source passes the unique value test
- [ ] No redundancy between sources
- [ ] Authority hierarchy respected
- [ ] Decay rate matches materialization strategy
- [ ] All URLs validated and accessible
- [ ] Local excerpts have attribution and dates
- [ ] Embedded knowledge is stable/foundational
- [ ] MCP servers configured for dynamic knowledge needs
