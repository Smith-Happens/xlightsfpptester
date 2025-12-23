# Discovery Phase Artifact Structure

This document defines the required folder structure and artifacts for Phase 2 (Discovery).
All artifacts must be stored in structured locations for human review and collaboration.

## Required Folder Structure

```
docs/
├── discovery/
│   │
│   ├── research/                    # Web research findings (LLM populates)
│   │   ├── technology-stack.md      # Research on chosen technologies
│   │   ├── competitor-analysis.md   # Similar solutions analyzed
│   │   ├── best-practices.md        # Industry best practices
│   │   └── sources.md               # All URLs and references used
│   │
│   ├── diagrams/                    # Architecture diagrams (C4 Model)
│   │   ├── context.mmd              # C4 Level 1: System Context
│   │   ├── container.mmd            # C4 Level 2: Containers
│   │   ├── dataflow.mmd             # Data Flow Diagram
│   │   ├── deployment.mmd           # Deployment/Infrastructure
│   │   └── README.md                # Diagram index and rendering instructions
│   │
│   ├── decisions/                   # Architecture Decision Records (ADRs)
│   │   ├── ADR-000-template.md      # ADR template
│   │   ├── ADR-001-*.md             # First decision
│   │   └── ...                      # Additional decisions
│   │
│   └── agreements/                  # Human-approved artifacts
│       ├── architecture-review.md   # Human review notes
│       ├── scope-confirmation.md    # Confirmed scope boundaries
│       └── approval-log.md          # Log of human approvals
│
└── PRD.md                           # Product Requirements Document
```

## Artifact Descriptions

### 1. Research Folder (`docs/discovery/research/`)

**Purpose:** Store all web research findings for human review before decisions are made.

#### technology-stack.md
```markdown
# Technology Stack Research

## Date Researched: YYYY-MM-DD

## Frontend Framework
### Options Considered
1. **React** - [source](url)
   - Pros: ...
   - Cons: ...
2. **Vue** - [source](url)
   - Pros: ...
   - Cons: ...

### Recommendation
[Framework] because [rationale with evidence]

### Human Review
- [ ] Reviewed by human
- [ ] Decision confirmed

---
## Backend Framework
[Same structure...]

---
## Database
[Same structure...]
```

#### competitor-analysis.md
```markdown
# Competitor/Similar Solution Analysis

## Date Researched: YYYY-MM-DD

## Solutions Analyzed

### 1. [Competitor Name]
- **URL:** [link]
- **What they do:** ...
- **Tech stack (if known):** ...
- **Strengths:** ...
- **Weaknesses:** ...
- **What we can learn:** ...

### 2. [Another Solution]
[Same structure...]

## Key Insights for Our System
1. ...
2. ...

## Human Review
- [ ] Reviewed by human
- [ ] Insights confirmed
```

#### sources.md
```markdown
# Research Sources

All URLs and references used during discovery.

## Official Documentation
- [Link 1](url) - Description
- [Link 2](url) - Description

## Articles/Tutorials
- [Link 1](url) - Description

## Stack Overflow/Forums
- [Link 1](url) - Specific problem addressed

## Date Compiled: YYYY-MM-DD
```

### 2. Diagrams Folder (`docs/discovery/diagrams/`)

**Purpose:** Store all C4 model and architecture diagrams.

#### context.mmd (Mermaid format)
```mermaid
---
title: System Context Diagram (C4 Level 1)
---
flowchart TB
    subgraph boundary [System Boundary]
        System["🖥️ Our System<br/>Description"]
    end

    User["👤 User<br/>Role description"] --> System
    Admin["👤 Admin<br/>Role description"] --> System
    System --> ExtAPI["🌐 External API<br/>What it provides"]
    System --> DB[("🗄️ Database<br/>Type")]
```

#### README.md (in diagrams/)
```markdown
# Architecture Diagrams

## How to View
- Mermaid diagrams (.mmd) can be viewed in:
  - GitHub (native rendering)
  - VS Code with Mermaid extension
  - Mermaid Live Editor: https://mermaid.live

## Diagram Index
| File | Type | Description | Status |
|------|------|-------------|--------|
| context.mmd | C4 L1 | System context | ⏳ Pending Review |
| container.mmd | C4 L2 | Containers | ⏳ Pending Review |
| dataflow.mmd | DFD | Data flow | ⏳ Pending Review |
| deployment.mmd | Deployment | Infrastructure | ⏳ Pending Review |

## Human Approval Status
- [ ] Context diagram approved
- [ ] Container diagram approved
- [ ] Data flow diagram approved
- [ ] Deployment diagram approved
```

### 3. Decisions Folder (`docs/discovery/decisions/`)

**Purpose:** Capture architectural decisions using ADR (Architecture Decision Record) format.

#### ADR-000-template.md
```markdown
# ADR-NNN: [Title]

## Status
[Proposed | Accepted | Deprecated | Superseded]

## Date
YYYY-MM-DD

## Context
What is the issue that we're seeing that is motivating this decision or change?

## Options Considered

### Option 1: [Name]
- **Description:** ...
- **Pros:** ...
- **Cons:** ...
- **Research:** [link to research]

### Option 2: [Name]
- **Description:** ...
- **Pros:** ...
- **Cons:** ...
- **Research:** [link to research]

## Decision
What is the change that we're proposing and/or doing?

## Rationale
Why this option over others? Reference research.

## Consequences
What becomes easier or more difficult because of this change?

## Human Approval
- [ ] Reviewed by: [Name]
- [ ] Approved on: [Date]
- [ ] Notes: ...
```

### 4. Agreements Folder (`docs/discovery/agreements/`)

**Purpose:** Explicit human-approved artifacts. Nothing proceeds without entries here.

#### architecture-review.md
```markdown
# Architecture Review

## Reviewer: [Human Name]
## Date: YYYY-MM-DD

## Diagrams Reviewed

### Context Diagram
- **Status:** ✅ Approved / ❌ Needs Changes
- **Notes:** ...

### Container Diagram
- **Status:** ✅ Approved / ❌ Needs Changes
- **Notes:** ...

### Data Flow Diagram
- **Status:** ✅ Approved / ❌ Needs Changes
- **Notes:** ...

### Deployment Diagram
- **Status:** ✅ Approved / ❌ Needs Changes
- **Notes:** ...

## Overall Architecture
- **Status:** ✅ APPROVED / ❌ NOT APPROVED
- **Signature:** [Human confirms with explicit statement]

## Change Requests
1. ...
2. ...
```

#### approval-log.md
```markdown
# Approval Log

Track all human approvals during discovery.

| Date | Artifact | Approver | Status | Notes |
|------|----------|----------|--------|-------|
| YYYY-MM-DD | Context Diagram | [Name] | ✅ Approved | - |
| YYYY-MM-DD | Tech Stack | [Name] | ✅ Approved | Chose React |
| ... | ... | ... | ... | ... |

## Final Discovery Approval
- **Date:** YYYY-MM-DD
- **Approver:** [Name]
- **Statement:** "I approve the architecture and discovery artifacts for this project."
```

## Workflow

### LLM Responsibilities
1. Create folder structure at start of discovery
2. Conduct web research and populate `research/` folder
3. Create diagrams in `diagrams/` folder
4. Draft ADRs for major decisions
5. Wait for human review before proceeding

### Human Responsibilities
1. Review research findings in `research/` folder
2. Review diagrams and provide feedback
3. Approve/reject ADRs
4. Sign off in `agreements/` folder
5. Explicitly state "Architecture approved" when ready

### Phase 2 Completion Criteria
- [ ] All research files populated with sources
- [ ] All 4 C4 diagrams created
- [ ] Key ADRs drafted and approved
- [ ] Human approval logged in `agreements/approval-log.md`
- [ ] Human stated "Architecture approved"

## Detection Patterns

The pipeline hook checks for:
1. `docs/discovery/` folder exists
2. `docs/discovery/research/sources.md` exists (research was done)
3. `docs/discovery/diagrams/*.mmd` files exist
4. `docs/discovery/agreements/approval-log.md` contains approvals
