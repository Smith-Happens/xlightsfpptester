#!/usr/bin/env bash
#
# Initialize Discovery Phase Folder Structure
#
# Creates the required folder structure for Phase 2 Discovery artifacts.
# Run this at the start of any new project.
#

set -euo pipefail

# Colors
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly CYAN='\033[0;36m'
readonly NC='\033[0m'

log_info() { echo -e "${CYAN}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }

# Create directory structure
create_structure() {
    log_info "Creating discovery folder structure..."

    mkdir -p docs/discovery/research
    mkdir -p docs/discovery/diagrams
    mkdir -p docs/discovery/decisions
    mkdir -p docs/discovery/agreements

    log_success "Folder structure created"
}

# Create research templates
create_research_templates() {
    log_info "Creating research templates..."

    # technology-stack.md
    cat > docs/discovery/research/technology-stack.md << 'EOF'
# Technology Stack Research

## Date Researched: [YYYY-MM-DD]

> **Instructions:** Research each technology choice. Do not assume - find sources.
> After populating, request human review.

---

## Frontend Framework

### Options Considered
1. **[Option 1]** - [source URL]
   - Pros:
   - Cons:
   - Community/Support:

2. **[Option 2]** - [source URL]
   - Pros:
   - Cons:
   - Community/Support:

### Recommendation
[Chosen option] because [rationale with evidence from research]

### Human Review
- [ ] Reviewed by human
- [ ] Decision confirmed
- Notes:

---

## Backend Framework

### Options Considered
[Same structure as above]

### Recommendation
[...]

### Human Review
- [ ] Reviewed by human
- [ ] Decision confirmed

---

## Database

### Options Considered
[Same structure as above]

### Recommendation
[...]

### Human Review
- [ ] Reviewed by human
- [ ] Decision confirmed

---

## Additional Technologies
[Add sections as needed: caching, message queues, etc.]
EOF

    # competitor-analysis.md
    cat > docs/discovery/research/competitor-analysis.md << 'EOF'
# Competitor/Similar Solution Analysis

## Date Researched: [YYYY-MM-DD]

> **Instructions:** Research existing solutions in the problem space.
> Document what works, what doesn't, and what we can learn.

---

## Solutions Analyzed

### 1. [Solution Name]
- **URL:** [link]
- **What they do:**
- **Target users:**
- **Tech stack (if known):**
- **Pricing model:**
- **Strengths:**
  -
- **Weaknesses:**
  -
- **What we can learn:**
  -

### 2. [Solution Name]
[Same structure...]

### 3. [Solution Name]
[Same structure...]

---

## Key Insights for Our System

1. **Feature Gap:** [Something competitors don't do well]
2. **Avoid:** [Something competitors do that we should avoid]
3. **Adopt:** [Best practice we should adopt]

---

## Human Review
- [ ] Analysis reviewed by human
- [ ] Insights confirmed
- Notes:
EOF

    # best-practices.md
    cat > docs/discovery/research/best-practices.md << 'EOF'
# Industry Best Practices Research

## Date Researched: [YYYY-MM-DD]

> **Instructions:** Research current (2024-2025) best practices for the chosen stack.

---

## Architecture Patterns

### Researched Patterns
| Pattern | Source | Applicable? | Notes |
|---------|--------|-------------|-------|
| [Pattern 1] | [URL] | Yes/No | |
| [Pattern 2] | [URL] | Yes/No | |

### Chosen Approach
[Description with rationale]

---

## Security Best Practices

### Sources Consulted
- [OWASP Guidelines](url)
- [Stack-specific security](url)

### Key Practices to Implement
1.
2.
3.

---

## Performance Best Practices

### Sources Consulted
- [URL]

### Key Practices to Implement
1.
2.

---

## Testing Best Practices

### Sources Consulted
- [URL]

### Strategy
[Testing approach based on research]

---

## Human Review
- [ ] Best practices reviewed
- [ ] Approach confirmed
EOF

    # sources.md
    cat > docs/discovery/research/sources.md << 'EOF'
# Research Sources

All URLs and references used during discovery phase.

## Date Compiled: [YYYY-MM-DD]

---

## Official Documentation
| Technology | URL | Notes |
|------------|-----|-------|
| | | |

## Articles & Tutorials
| Title | URL | Key Insight |
|-------|-----|-------------|
| | | |

## Stack Overflow / Forums
| Question | URL | Problem Addressed |
|----------|-----|-------------------|
| | | |

## Books / Papers
| Title | Author | Relevance |
|-------|--------|-----------|
| | | |

## Tools & Services Evaluated
| Tool | URL | Decision |
|------|-----|----------|
| | | |

---

**Total Sources Consulted:** [N]

**Human Verification:**
- [ ] Sources reviewed for credibility
- [ ] Key sources verified
EOF

    log_success "Research templates created"
}

# Create diagram templates
create_diagram_templates() {
    log_info "Creating diagram templates..."

    # README for diagrams
    cat > docs/discovery/diagrams/README.md << 'EOF'
# Architecture Diagrams

## How to View

Mermaid diagrams (.mmd) can be viewed in:
- **GitHub:** Native rendering in markdown files
- **VS Code:** Install "Mermaid Preview" extension
- **Online:** https://mermaid.live

## Diagram Index

| File | Type | Description | Status |
|------|------|-------------|--------|
| context.mmd | C4 Level 1 | System in environment | ⏳ Pending |
| container.mmd | C4 Level 2 | Technical building blocks | ⏳ Pending |
| dataflow.mmd | DFD | Data flow through system | ⏳ Pending |
| deployment.mmd | Physical | Infrastructure layout | ⏳ Pending |

## Human Approval Status

- [ ] Context diagram approved - Date: ____
- [ ] Container diagram approved - Date: ____
- [ ] Data flow diagram approved - Date: ____
- [ ] Deployment diagram approved - Date: ____

## References

- [C4 Model](https://c4model.com/)
- [Mermaid Syntax](https://mermaid.js.org/syntax/flowchart.html)
EOF

    # Context diagram template
    cat > docs/discovery/diagrams/context.mmd << 'EOF'
---
title: System Context Diagram (C4 Level 1)
---
flowchart TB
    subgraph boundary ["System Boundary"]
        System["🖥️ System Name<br/><i>Brief description</i>"]
    end

    %% Users/Actors
    User["👤 Primary User<br/><i>Role description</i>"]
    Admin["👤 Admin<br/><i>Role description</i>"]

    %% External Systems
    ExtAPI["🌐 External API<br/><i>What it provides</i>"]
    ExtService["☁️ External Service<br/><i>What it provides</i>"]

    %% Relationships
    User -->|"Uses"| System
    Admin -->|"Manages"| System
    System -->|"Calls"| ExtAPI
    System -->|"Integrates with"| ExtService

    %% Styling
    classDef system fill:#1168bd,stroke:#0b4884,color:#fff
    classDef external fill:#999999,stroke:#666666,color:#fff
    classDef person fill:#08427b,stroke:#052e56,color:#fff

    class System system
    class ExtAPI,ExtService external
    class User,Admin person
EOF

    # Container diagram template
    cat > docs/discovery/diagrams/container.mmd << 'EOF'
---
title: Container Diagram (C4 Level 2)
---
flowchart TB
    subgraph boundary ["System Boundary"]
        WebApp["🌐 Web Application<br/><i>Technology: [e.g., React]</i><br/>Delivers the UI"]
        API["⚙️ API Server<br/><i>Technology: [e.g., Node.js]</i><br/>Handles business logic"]
        DB[("🗄️ Database<br/><i>Technology: [e.g., PostgreSQL]</i><br/>Stores data")]
        Cache["📦 Cache<br/><i>Technology: [e.g., Redis]</i><br/>Session/cache storage"]
    end

    User["👤 User"]

    User -->|"HTTPS"| WebApp
    WebApp -->|"REST/JSON"| API
    API -->|"SQL"| DB
    API -->|"Redis Protocol"| Cache

    classDef container fill:#438dd5,stroke:#2e6295,color:#fff
    classDef database fill:#438dd5,stroke:#2e6295,color:#fff
    classDef person fill:#08427b,stroke:#052e56,color:#fff

    class WebApp,API,Cache container
    class DB database
    class User person
EOF

    # Data flow diagram template
    cat > docs/discovery/diagrams/dataflow.mmd << 'EOF'
---
title: Data Flow Diagram
---
flowchart LR
    subgraph Input ["📥 Data Entry"]
        UserInput["User Input"]
        APIInput["External API"]
        FileUpload["File Upload"]
    end

    subgraph Process ["⚙️ Processing"]
        Validate["Validation"]
        Transform["Transformation"]
        BusinessLogic["Business Logic"]
    end

    subgraph Store ["🗄️ Storage"]
        PrimaryDB[("Primary DB")]
        Cache[("Cache")]
        FileStore[("File Storage")]
    end

    subgraph Output ["📤 Output"]
        Response["API Response"]
        Notification["Notifications"]
        Report["Reports"]
    end

    UserInput --> Validate
    APIInput --> Validate
    FileUpload --> Validate

    Validate --> Transform
    Transform --> BusinessLogic

    BusinessLogic --> PrimaryDB
    BusinessLogic --> Cache
    BusinessLogic --> FileStore

    PrimaryDB --> Response
    BusinessLogic --> Notification
    PrimaryDB --> Report
EOF

    # Deployment diagram template
    cat > docs/discovery/diagrams/deployment.mmd << 'EOF'
---
title: Deployment Diagram
---
flowchart TB
    subgraph Cloud ["☁️ Cloud Provider (e.g., AWS)"]
        subgraph LB ["Load Balancer"]
            ALB["Application LB"]
        end

        subgraph Compute ["Compute Layer"]
            App1["App Instance 1"]
            App2["App Instance 2"]
        end

        subgraph Data ["Data Layer"]
            RDS[("RDS Database<br/>Primary")]
            RDSReplica[("RDS Replica<br/>Read")]
            ElastiCache["ElastiCache<br/>Redis"]
        end

        subgraph Storage ["Storage"]
            S3["S3 Bucket<br/>Static Assets"]
        end
    end

    subgraph External ["External Services"]
        CDN["CloudFront CDN"]
        DNS["Route 53"]
    end

    Users["👥 Users"] --> DNS
    DNS --> CDN
    CDN --> ALB
    ALB --> App1
    ALB --> App2
    App1 --> RDS
    App2 --> RDS
    App1 --> ElastiCache
    App2 --> ElastiCache
    RDS --> RDSReplica
    CDN --> S3
EOF

    log_success "Diagram templates created"
}

# Create ADR template
create_adr_template() {
    log_info "Creating ADR template..."

    cat > docs/discovery/decisions/ADR-000-template.md << 'EOF'
# ADR-NNN: [Short Title]

## Status
**[Proposed | Accepted | Deprecated | Superseded by ADR-XXX]**

## Date
YYYY-MM-DD

## Context
What is the issue that we're seeing that is motivating this decision or change?

## Options Considered

### Option 1: [Name]
- **Description:** Brief description
- **Pros:**
  - Pro 1
  - Pro 2
- **Cons:**
  - Con 1
  - Con 2
- **Research:** [Link to research in docs/discovery/research/]

### Option 2: [Name]
- **Description:** Brief description
- **Pros:**
  - Pro 1
- **Cons:**
  - Con 1
- **Research:** [Link to research]

### Option 3: [Name] (if applicable)
[...]

## Decision
We will use **[Option N]** because [brief rationale].

## Rationale
Detailed explanation of why this option was chosen:
1. Reason 1 (reference research)
2. Reason 2 (reference research)
3. Trade-offs accepted

## Consequences

### Positive
- What becomes easier

### Negative
- What becomes more difficult

### Risks
- Potential risks and mitigations

## Human Approval

- [ ] **Reviewed by:** [Name]
- [ ] **Approved on:** [Date]
- [ ] **Notes:**

---
*This ADR follows the format from https://adr.github.io/*
EOF

    log_success "ADR template created"
}

# Create agreements templates
create_agreement_templates() {
    log_info "Creating agreement templates..."

    # Architecture review
    cat > docs/discovery/agreements/architecture-review.md << 'EOF'
# Architecture Review

## Reviewer Information
- **Reviewer:** [Human Name]
- **Date:** [YYYY-MM-DD]
- **Project:** [Project Name]

---

## Diagrams Reviewed

### Context Diagram (C4 Level 1)
- **Location:** `docs/discovery/diagrams/context.mmd`
- **Status:** ⏳ Pending Review
- **Feedback:**
  - [ ] System boundary clear
  - [ ] All users/actors identified
  - [ ] External dependencies complete
  - [ ] Trust boundaries marked
- **Notes:**

### Container Diagram (C4 Level 2)
- **Location:** `docs/discovery/diagrams/container.mmd`
- **Status:** ⏳ Pending Review
- **Feedback:**
  - [ ] All containers identified
  - [ ] Technology choices specified
  - [ ] Communication protocols clear
  - [ ] Data stores identified
- **Notes:**

### Data Flow Diagram
- **Location:** `docs/discovery/diagrams/dataflow.mmd`
- **Status:** ⏳ Pending Review
- **Feedback:**
  - [ ] Data entry points clear
  - [ ] Processing steps logical
  - [ ] Storage locations identified
  - [ ] Output formats specified
- **Notes:**

### Deployment Diagram
- **Location:** `docs/discovery/diagrams/deployment.mmd`
- **Status:** ⏳ Pending Review
- **Feedback:**
  - [ ] Infrastructure appropriate
  - [ ] Scaling approach clear
  - [ ] Network topology understood
  - [ ] Cost implications considered
- **Notes:**

---

## Research Review

- [ ] Technology research is thorough
- [ ] Competitor analysis is complete
- [ ] Best practices documented
- [ ] Sources are credible and current

**Notes:**

---

## Overall Architecture Decision

### Status: ⏳ PENDING APPROVAL

- [ ] **APPROVED** - Architecture is sound, proceed to next phase
- [ ] **NEEDS CHANGES** - See change requests below
- [ ] **REJECTED** - Major rework required

### Change Requests (if any)
1.
2.
3.

### Final Approval Statement
> **[To be filled by human reviewer]**
>
> I, [Name], have reviewed the architecture and discovery artifacts.
> Status: [APPROVED / NOT APPROVED]
> Date: [YYYY-MM-DD]
EOF

    # Approval log
    cat > docs/discovery/agreements/approval-log.md << 'EOF'
# Discovery Phase Approval Log

Track all human approvals during the discovery phase.

---

## Approval Records

| Date | Artifact | Approver | Status | Notes |
|------|----------|----------|--------|-------|
| | Research: Technology Stack | | ⏳ Pending | |
| | Research: Competitor Analysis | | ⏳ Pending | |
| | Diagram: Context | | ⏳ Pending | |
| | Diagram: Container | | ⏳ Pending | |
| | Diagram: Data Flow | | ⏳ Pending | |
| | Diagram: Deployment | | ⏳ Pending | |
| | ADR-001: [Title] | | ⏳ Pending | |

---

## Final Discovery Phase Approval

**Date:** [YYYY-MM-DD]

**Approver:** [Human Name]

**Checklist:**
- [ ] All research reviewed and verified
- [ ] All diagrams reviewed and approved
- [ ] All ADRs reviewed and accepted
- [ ] PRD is complete and accurate
- [ ] Architecture is sound for requirements

**Final Statement:**
> I approve the discovery phase artifacts and architecture.
> The project may proceed to Phase 3 (PRD Validation).
>
> Signature: ________________
> Date: ________________

---

## Revision History

| Date | Change | By |
|------|--------|-----|
| | Initial creation | |
EOF

    log_success "Agreement templates created"
}

# Main
main() {
    echo ""
    echo "╔═══════════════════════════════════════════════════════════════╗"
    echo "║  Initializing Discovery Phase Structure                       ║"
    echo "╚═══════════════════════════════════════════════════════════════╝"
    echo ""

    create_structure
    create_research_templates
    create_diagram_templates
    create_adr_template
    create_agreement_templates

    echo ""
    echo "╔═══════════════════════════════════════════════════════════════╗"
    echo "║  ✅ Discovery structure initialized!                          ║"
    echo "╠═══════════════════════════════════════════════════════════════╣"
    echo "║                                                               ║"
    echo "║  Next steps:                                                  ║"
    echo "║  1. Conduct web research → populate research/ folder          ║"
    echo "║  2. Create diagrams → edit diagrams/*.mmd files               ║"
    echo "║  3. Document decisions → create ADRs in decisions/            ║"
    echo "║  4. Request human review → update agreements/                 ║"
    echo "║  5. Get 'Architecture approved' before Phase 3                ║"
    echo "║                                                               ║"
    echo "╚═══════════════════════════════════════════════════════════════╝"
    echo ""
}

main "$@"
