# MCP Integration Guide

How to configure MCP (Model Context Protocol) servers in agent definitions to extend capabilities with real-time data access, external tools, and specialized APIs.

## What is MCP?

MCP servers provide agents with dynamic capabilities beyond static knowledge:
- **Real-time data access** (GitHub repos, databases, APIs)
- **Specialized tools** (web scraping, code execution, file operations)
- **External integrations** (Slack, Linear, cloud providers)

Unlike embedded knowledge (static), MCP provides **live connections** to information sources.

## When to Use MCP

| Scenario | Use MCP? | Why |
|----------|----------|-----|
| Need current API documentation | ✅ Yes | Documentation changes frequently |
| Need repo file contents | ✅ Yes | Files change with commits |
| Need package version info | ✅ Yes | Versions update constantly |
| Need core language concepts | ❌ No | Stable, embed in agent |
| Need design patterns | ❌ No | Stable, embed or link |
| Need real-time search | ✅ Yes | Results change based on query |

**Rule**: Use MCP for volatile data that changes frequently or depends on query context.

## Available MCP Servers

### Core Development

| Server | Capabilities | Use Cases |
|--------|--------------|-----------|
| **github** | Repo exploration, file reading, PR/issue access | Code context, dependency analysis, example finding |
| **filesystem** | Local file operations | Project file access, config reading |

### Package Ecosystems

| Server | Capabilities | Use Cases |
|--------|--------------|-----------|
| **npm** | Package metadata, versions, dependencies | JavaScript/TypeScript agents |
| **pypi** | Package info, versions | Python agents |
| **crates** | Rust package ecosystem | Rust agents |

### Web Research

| Server | Capabilities | Use Cases |
|--------|--------------|-----------|
| **firecrawl** | Autonomous web scraping, structured extraction | Knowledge research, documentation fetching |
| **browserbase** | Browser automation, JS rendering | Complex site interaction |

### Cloud & Infrastructure

| Server | Capabilities | Use Cases |
|--------|--------------|-----------|
| **aws** | AWS service interaction | AWS-focused agents |
| **docker** | Container management | DevOps agents |
| **kubernetes** | K8s cluster interaction | K8s deployment agents |

### Productivity & Communication

| Server | Capabilities | Use Cases |
|--------|--------------|-----------|
| **slack** | Channel reading, messaging | Communication coordination |
| **linear** | Issue tracking, project management | Task tracking |
| **notion** | Document access | Documentation agents |

## Configuring MCP in Agents

### Frontmatter Format

```yaml
mcp_servers:
  github:
    description: "Repository exploration and code examples"
    capabilities:
      - File content reading
      - PR and issue access
      - Commit history
    usage: |
      Use for:
      - Finding implementation examples
      - Checking dependency versions
      - Reviewing recent changes
    config:
      default_org: "anthropics"  # Optional defaults

  firecrawl:
    description: "Autonomous web agent for documentation research"
    capabilities:
      - Natural language search
      - JavaScript site handling
      - Structured extraction
    usage: |
      Use for:
      - Researching without known URLs
      - Extracting from complex documentation
    config:
      maxCredits: 50  # Rate limiting
```

### In Agent Body

```markdown
## MCP Servers

### github
Repository exploration for finding implementation patterns and current code state.

**Capabilities**:
- Read file contents from any public repo
- Access PR discussions and review comments
- Explore commit history and blame

**When to Use**:
- Need current implementation of a feature
- Looking for usage examples of an API
- Checking recent changes to a dependency

### firecrawl
Autonomous web research for documentation and knowledge gathering.

**Capabilities**:
- Search without knowing exact URLs
- Handle JavaScript-rendered sites
- Extract structured data

**When to Use**:
- Researching authoritative sources
- Building knowledge source lists
- Validating URL accessibility
```

## MCP Selection by Agent Domain

### Language Agents (typescript-pro, python-pro, rust-expert)

```yaml
mcp_servers:
  github:
    description: "Repository exploration and code examples"
  {package_manager}:  # npm, pypi, crates
    description: "Package ecosystem and dependency info"
```

### Infrastructure Agents (aws-expert, kubernetes-expert)

```yaml
mcp_servers:
  github:
    description: "IaC templates and configuration examples"
  {cloud_provider}:  # aws, gcp, azure
    description: "Cloud service interaction and resource info"
```

### Research Agents (agent-knowledge-researcher, web-researcher)

```yaml
mcp_servers:
  firecrawl:
    description: "Autonomous web research"
    config:
      maxCredits: 100  # Higher limit for research
  github:
    description: "Repository research"
```

### Orchestration Agents (orchestrator, collaborator-coordinator)

```yaml
mcp_servers:
  # Usually minimal - orchestrators delegate to specialists
  github:
    description: "Context gathering when needed"
```

## MCP Usage Patterns

### Direct vs Delegated Access

**Direct**: Agent uses MCP server itself
```yaml
tools:
  full: Read, Write, Edit, Bash, MCPSearch  # Has MCP access
mcp_servers:
  github:
    description: "Direct repo access"
```

**Delegated**: Agent asks sub-agent to use MCP
```yaml
# Orchestrator - no direct MCP access
tools:
  full: Read, Write, Edit, Bash, Task  # Uses Task to delegate

# In instructions:
# "Delegate GitHub research to code-researcher agent"
```

**Rule**: PhD orchestrators often delegate MCP usage to specialized sub-agents.

### Rate Limiting & Credits

Some MCP servers have usage limits:

```yaml
mcp_servers:
  firecrawl:
    config:
      maxCredits: 50  # Per session limit
      warningThreshold: 40  # Warn when approaching limit
```

Document limits in agent instructions:
```markdown
### P2: Resource Management

15. Monitor Firecrawl credit usage; stop parallel research at 80% budget
16. Prefer cached results over fresh fetches when data freshness isn't critical
```

### Error Handling

Include MCP failure patterns in escalation triggers:

```yaml
escalation:
  triggers:
    - "MCP server unavailable after retry"
    - "Rate limit exceeded for critical operation"
    - "Unexpected MCP response format"
```

## Common MCP Configurations by Tier

### Focused Tier

```yaml
# Minimal MCP - focused agents do one thing well
mcp_servers:
  # Usually none, or just one relevant server
  npm:
    description: "Package version checking"
```

### Expert Tier

```yaml
# Domain-appropriate MCP servers
mcp_servers:
  github:
    description: "Code examples and patterns"
  {domain_package_manager}:
    description: "Package ecosystem"
```

### PhD Tier

```yaml
# Comprehensive MCP for deep research
mcp_servers:
  github:
    description: "Repository exploration"
  firecrawl:
    description: "Web research and documentation"
  {domain_specific}:
    description: "Domain-specific data access"
```

## MCP vs Static Knowledge Trade-offs

| Factor | Static Knowledge | MCP |
|--------|------------------|-----|
| **Freshness** | May be stale | Always current |
| **Availability** | Always available | Depends on server |
| **Token cost** | Embedded in context | Fetched on demand |
| **Reliability** | 100% | Network/server dependent |
| **Speed** | Instant | Latency for fetch |

**Guidance**:
- Core concepts → Static
- Current versions/state → MCP
- Examples → MCP (github) or static (if canonical)
- Documentation → Static links + MCP for deep research

## Curation Checklist for MCP

When curating an agent's MCP configuration:

- [ ] MCP servers match agent's domain needs
- [ ] Capabilities documented clearly
- [ ] Usage guidance included
- [ ] Rate limits configured where applicable
- [ ] Error handling in escalation triggers
- [ ] Delegation patterns documented (if orchestrator)
- [ ] No unnecessary MCP servers (minimalism)
- [ ] Config defaults set appropriately
