---
paths:
  - skills/discovery/*
  - .discovery/*
  - docs/discovery/*
---
# Discovery Phase Rules

## Discovery Stages

| Stage | Name | Purpose |
|-------|------|---------|
| 2.1 | Artifact Collection | Gather context, web research |
| 2.2 | Project Context | Understand positioning |
| 2.2.5 | User Discovery | Personas, journeys, pain points |
| 2.3 | Scope Bounding | Define boundaries |
| 2.4 | Input/Output Definition | Specify interfaces |
| 2.4.5 | Dependency Documentation | Version-pinned API docs |
| 2.5 | Constraint Elicitation | Non-negotiables |
| 2.6 | Requirements Discovery | Define behavior |
| 2.6.5 | Architecture Design | C4 diagrams (MANDATORY) |
| 2.7 | PRD Synthesis | Generate PRD |
| 2.8 | Strategic Alignment | MVP scope |

## Required Artifacts

Before Phase 2 completion:

- [ ] `.discovery/` directory structure
- [ ] Research in `.research/` or `.discovery/research/`
- [ ] Architecture diagrams (C4 Level 1 & 2)
- [ ] Data flow diagram
- [ ] Deployment diagram

## Architecture Views (C4 Model)

| View | Level | Content |
|------|-------|---------|
| Context | L1 | System scope, external actors, trust boundaries |
| Container | L2 | Tech choices, protocols, data stores |
| Data Flow | DFD | Data movement, transformations |
| Deployment | Infra | Network topology, scaling |

## Diagram Format

Use DOT/Graphviz or Mermaid:

```dot
digraph context {
  user [label="User" shape=box]
  system [label="System" shape=box style=filled]
  user -> system
}
```

Files: `docs/*.dot`, `diagrams/*.dot`, or embedded in PRD.

## Blocking Conditions

Phase 2 CANNOT complete without:
1. Diagrams present (verified by hook)
2. Discovery artifacts exist
3. Human approval on architecture
