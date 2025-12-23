# Context Directory Structure

The `.context/` directory provides mandatory and optional artifacts for modular PRD development when a module is part of a larger system.

## Directory Layout

```
.context/
├── mandatory/                          # MUST be present for pipeline to proceed
│   ├── architecture.dot                # System context diagram (DOT/Graphviz)
│   ├── parent-prd.md                   # Parent system PRD (or relevant sections)
│   └── api-contracts.yaml              # Interface contracts (OpenAPI, etc.)
│
├── optional/                           # Enhances context but not blocking
│   ├── sibling-interfaces/             # Related module interfaces
│   │   ├── user-management.yaml
│   │   └── notification-service.yaml
│   ├── deployment-targets.yaml         # Where this module deploys
│   └── test-fixtures/                  # Shared test data from parent
│
└── context-manifest.json               # Declares what's required and relationships
```

## Context Manifest

The `context-manifest.json` file (see schema at `templates/context-manifest.schema.json`) declares:

1. **Module Identity** - This module's PRD ID and purpose
2. **Parent System** - The larger system this integrates with
3. **Mandatory Artifacts** - What MUST be present before Phase 3
4. **Optional Artifacts** - Additional context that helps
5. **Interface Contracts** - What this module imports/exports

## Architecture Diagram Requirements

The mandatory `architecture.dot` (or `.mmd` for Mermaid) must show:

1. **Module Boundary** - Clear box showing this module's scope
2. **Parent Context** - The larger system it's part of
3. **Interfaces** - Both IMPORTS (dependencies) and EXPORTS (provides)
4. **Trust Boundaries** - Security perimeters crossed

### Example DOT Diagram

```dot
digraph module_context {
    rankdir=TB
    compound=true

    // Styling
    node [shape=box, style=rounded]

    // Parent infrastructure
    subgraph cluster_infrastructure {
        label="Platform Infrastructure (PRD-000)"
        style=dashed
        color=gray

        gateway [label="API Gateway"]
        bus [label="Message Bus\n(PRD-001)"]
        users [label="User Store\n(PRD-030)"]
    }

    // This module
    subgraph cluster_this {
        label="Auth Module (PRD-025)"
        style=filled
        fillcolor=lightblue
        color=blue

        handler [label="Auth Handler"]
        validator [label="Token Validator"]
        session [label="Session Manager"]
    }

    // External
    idp [label="External IdP\n(OAuth/OIDC)" shape=box3d]

    // Relationships - IMPORTS
    gateway -> handler [label="routes /auth/*" color=green]
    users -> handler [label="user lookup" style=dashed]

    // Relationships - EXPORTS
    handler -> bus [label="auth.events" color=blue]
    validator -> gateway [label="validates tokens" color=blue dir=back]

    // External
    handler -> idp [label="OAuth flow"]

    // Internal
    handler -> validator
    handler -> session
}
```

## Validation

Before Phase 3 (PRD Validation), the pipeline checks:

1. `.context/context-manifest.json` exists and is valid
2. All files listed in `mandatory` section exist
3. Architecture diagram can be parsed (`dot -Tpng` or equivalent)
4. Parent PRD reference is accessible

## When to Use .context/

Use the `.context/` convention when:

- This module is part of a larger system (50+ PRD scenario)
- There are interface contracts with other modules
- Parent system constraints affect this module's design
- Deployment depends on infrastructure defined elsewhere

For standalone projects, `.context/` is optional.

## Pipeline Behavior

### Pre-Discovery Gate

When `.context/` is detected, the pipeline:

1. Validates context-manifest.json
2. Checks mandatory artifact presence
3. Shows human confirmation with context status
4. Offers to generate missing artifacts (e.g., architecture diagram)

### Discovery Enhance Mode

When existing PRD + context detected:

1. Loads existing PRD.md
2. Analyzes gaps against PRD template
3. Cross-references with parent system contracts
4. Asks targeted questions for missing sections
5. Merges new requirements without losing existing content

### Phase Validation

Phases 3-5 validate that:

- PRD interfaces match context-manifest declarations
- Layer dependencies respect parent system boundaries
- No interface version conflicts with declared contracts
