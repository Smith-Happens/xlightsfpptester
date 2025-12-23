---
paths:
  - docs/PRD.md
  - docs/PRD*.md
  - templates/PRD*
  - "*.prd.md"
---
# PRD Rules

## Structure

PRD must have 19 sections (0-18):

| Section | Content |
|---------|---------|
| 0 | Document Control |
| 1 | Project Overview, Layer Assignment (L0-L5) |
| 2 | Technical Requirements |
| 3 | Competitive Analysis |
| 4 | Business Context |
| 5 | Features & Requirements |
| 6 | Non-Functional Requirements |
| 7 | User Stories |
| 8 | Technical Architecture |
| 9 | Data Model |
| 10 | API Specification |
| 11 | Security Requirements |
| 12 | Testing Strategy |
| 13 | Deployment Plan |
| 14 | Success Metrics |
| 15 | Risks & Mitigations |
| 16 | Timeline (no estimates) |
| 17 | Appendices |
| 18 | Future Potential |
| 19 | Research References |

## EARS Syntax

Requirements MUST use EARS format:

```
WHEN [trigger], the system SHALL [behavior]
IF [condition], the system SHALL [behavior]
The system SHALL [behavior] WHILE [state]
```

## RFC 2119 Keywords

- **SHALL** / **MUST**: Mandatory
- **SHOULD**: Recommended
- **MAY**: Optional

## Layer Definitions (L0-L5)

| Layer | Scope | Dependencies |
|-------|-------|--------------|
| L0 | Core domain | None |
| L1 | Application services | L0 |
| L2 | Interface adapters | L0, L1 |
| L3 | Infrastructure | L0-L2 |
| L4 | External integrations | L0-L3 |
| L5 | Deployment/DevOps | All |

Flow: L5 → L4 → L3 → L2 → L1 → L0

## Interface Contracts

Define EXPORTS/IMPORTS in YAML:

```yaml
EXPORTS:
  - name: UserService
    methods: [create, get, update, delete]

IMPORTS:
  - from: AuthModule
    uses: [validateToken, refreshToken]
```

## Audit

98 dimensions in 22 categories. Must pass before Phase 5.
