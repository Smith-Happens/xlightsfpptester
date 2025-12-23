# PRD-[XXX]: [Component/Feature Name]

## Document Metadata

| Field | Value |
|-------|-------|
| PRD ID | PRD-[XXX] |
| Version | [MAJOR.MINOR.PATCH] |
| Status | [Draft / Review / Approved / Deprecated] |
| Author | [Name] |
| Created | [YYYY-MM-DD] |
| Last Updated | [YYYY-MM-DD] |
| Reviewers | [Names] |

---

## 0. Vision & Problem Statement

### 0.1 Vision Statement

**What world are we trying to create?**

[Describe the future state this software enables. Focus on the positive change, not the features.]

> Example: "A world where every developer can build production-ready software in hours, not months."

### 0.2 Problem Statement

**What specific problem are we solving?**

| Dimension | Description |
|-----------|-------------|
| Problem | [What is the core problem?] |
| Who suffers | [Who experiences this problem?] |
| Current solutions | [How do people solve it today?] |
| Why inadequate | [Why are current solutions insufficient?] |
| Consequences | [What happens if unsolved?] |

### 0.3 Target Users (Personas)

#### Primary Persona: [Name]

| Attribute | Description |
|-----------|-------------|
| Role | [Job title or role] |
| Goals | [What they want to achieve] |
| Pain Points | [Current frustrations] |
| Tech Savviness | [Low / Medium / High] |
| Usage Context | [When/where they'd use this] |

#### Secondary Persona: [Name]

| Attribute | Description |
|-----------|-------------|
| Role | [Job title or role] |
| Goals | [What they want to achieve] |
| Pain Points | [Current frustrations] |

### 0.4 Value Proposition

**Why would users choose this over alternatives?**

| Element | Description |
|---------|-------------|
| Core Benefit | [Primary value delivered] |
| Unique Differentiator | [What makes this different?] |
| Key Features | [Top 3 features that deliver value] |
| Why Now | [Why is this the right time?] |

**Value Proposition Statement:**
> For [target user] who [has problem], [product name] is a [category] that [key benefit]. Unlike [alternatives], we [unique differentiator].

### 0.5 Success Definition

**How will we know we succeeded?**

| Success Metric | Target | Measurement Method |
|----------------|--------|-------------------|
| User adoption | [e.g., 1000 users in 3 months] | [Analytics] |
| User satisfaction | [e.g., NPS > 50] | [Survey] |
| Problem resolution | [e.g., 80% report problem solved] | [User feedback] |
| Business impact | [e.g., $X revenue, Y% cost reduction] | [Business metrics] |

### 0.6 Scope Boundaries

| Boundary | In Scope | Out of Scope | Future Consideration |
|----------|----------|--------------|---------------------|
| MVP | [What's in v1] | [What's NOT in v1] | [What might come later] |
| Users | [Who we serve] | [Who we don't serve] | [Future user segments] |
| Platforms | [Supported platforms] | [Unsupported] | [Future platforms] |
| Integrations | [Included integrations] | [Excluded] | [Future integrations] |

---

## 1. Architectural Layer Assignment

### 1.1 This Component's Layer

**Assigned Layer:** L[0-5] - [Layer Name]

| Layer | Name | Description | This Component? |
|-------|------|-------------|-----------------|
| L0 | Primitives | Basic types, math utilities, constants | [ ] |
| L1 | Infrastructure | Logging, config, I/O, networking | [ ] |
| L2 | Spatial | Coordinate systems, transforms, geometry | [ ] |
| L3 | Processing | Algorithms, data processing, ML models | [ ] |
| L4 | Fusion | Multi-source integration, state estimation | [ ] |
| L5 | Interface | APIs, UIs, external integrations | [ ] |

**Rationale:** [Why this layer assignment is appropriate]

### 1.2 Layer Dependency Rules

This component at **L[N]** may ONLY depend on layers L0 through L[N-1].

| Rule | Constraint | Violation Severity |
|------|------------|-------------------|
| No Upward Dependencies | Cannot import from L[N+1] or higher | BLOCKING ERROR |
| L0 Zero-Dependency | L0 has zero external dependencies | BLOCKING ERROR |
| Same-Layer Dependencies | Discouraged; extract to lower layer | WARNING |

---

## 2. Dependency Declaration

### 2.1 External Dependencies

| Dependency | Type | Layer | Required? | Fallback |
|------------|------|-------|-----------|----------|
| [Library/Service] | [npm/pip/system/service] | N/A | [SHALL/SHOULD/MAY] | [Alternative] |

### 2.2 Internal PRD Dependencies (IMPORTS)

| Interface | From PRD | Source Layer | Version Constraint | Purpose |
|-----------|----------|--------------|-------------------|---------|
| [InterfaceName] | PRD-[XXX] | L[N] | >= X.Y.Z | [Why needed] |

**Validation:** All source layers must be < this component's layer (L[N]).

---

## 3. Interface Contract Summary

### 3.1 Exported Interfaces (EXPORTS)

```yaml
exports:
  - interface: [InterfaceName]
    version: [X.Y.Z]
    stability: [stable|experimental|deprecated]
    description: |
      [What this interface provides]
    consumers:
      - PRD-[XXX]  # Known consumers
```

### 3.2 Imported Interfaces (IMPORTS)

```yaml
imports:
  - interface: [InterfaceName]
    from: PRD-[XXX]
    version_constraint: ">= X.Y.Z"
    usage: |
      [How this interface is used]
```

### 3.3 Interface Compatibility Matrix

| This Component Exports | Consumed By | Version Match | Status |
|-----------------------|-------------|---------------|--------|
| [Interface v1.2.0] | PRD-[XXX] | >= 1.0.0 | ✅ Compatible |

| This Component Imports | Provided By | Version Match | Status |
|-----------------------|-------------|---------------|--------|
| [Interface v2.0.0] | PRD-[YYY] | >= 1.5.0 | ✅ Compatible |

---

### RFC 2119 Keyword Usage Guide

This document uses RFC 2119 keywords. Target distribution:
- **SHALL/MUST** (60-70%): Absolute requirements - blocks release if not met
- **SHOULD/RECOMMENDED** (20-30%): Best practices - implement unless justified exception
- **MAY/OPTIONAL** (5-15%): Implementer's choice - no release gate

---

## 4. Executive Summary

**One paragraph**: What are we building, why, and what's the success criteria?

[Description of the component/feature, its purpose, and primary value proposition]

### Production-Ready Definition

This component is considered production-ready when ALL of the following are met:
- [ ] All SHALL requirements implemented and tested
- [ ] Test coverage: >80% line, >70% branch
- [ ] All integration tests passing
- [ ] Security scan: no high/critical findings
- [ ] Performance benchmarks met (see Section 5)
- [ ] Monitoring and alerting configured
- [ ] Documentation complete
- [ ] Runbook reviewed by ops team

---

## 5. System Architecture

### 5.1 Architecture Diagram

[Include or reference path/URL to architecture diagram]

```
┌─────────────────┐     ┌─────────────────┐
│   Component A   │────▶│   Component B   │
└─────────────────┘     └─────────────────┘
         │                       │
         ▼                       ▼
┌─────────────────┐     ┌─────────────────┐
│   Data Store    │     │  External API   │
└─────────────────┘     └─────────────────┘
```

### 5.2 Technology Stack

| Category | Technology | Version | License |
|----------|------------|---------|---------|
| Language | [e.g., Python] | [e.g., 3.10+] | [e.g., PSF] |
| Framework | [e.g., FastAPI] | [e.g., 0.100+] | [e.g., MIT] |
| Database | [e.g., PostgreSQL] | [e.g., 15+] | [e.g., PostgreSQL] |
| Messaging | [e.g., Redis] | [e.g., 7+] | [e.g., BSD] |
| Testing | [e.g., pytest] | [e.g., 7+] | [e.g., MIT] |

### 5.3 Component Boundaries

| Component | Responsibility | Interface Type |
|-----------|---------------|----------------|
| [Name] | [What it does] | [REST/gRPC/DDS/etc.] |

### 5.4 External Dependencies

| Dependency | Purpose | Required? | Fallback |
|------------|---------|-----------|----------|
| [Service/Library] | [Why needed] | [SHALL/SHOULD/MAY] | [What if unavailable] |

---

## 6. Feature Requirements

### Requirement Writing Guide (EARS Syntax)

All requirements MUST use EARS (Easy Approach to Requirements Syntax):

| Pattern | Template | Use Case |
|---------|----------|----------|
| Ubiquitous | The system SHALL [behavior] | Always-on requirements |
| Event-Driven | WHEN [trigger], the system SHALL [behavior] | Triggered behaviors |
| State-Driven | WHILE [state], the system SHALL [behavior] | State-dependent behaviors |
| Optional | WHERE [feature enabled], the system SHALL [behavior] | Configurable features |
| Unwanted | IF [condition], THEN the system SHALL NOT [behavior] | Constraints |

### PRD Compliance Patterns

Use explicit patterns for requirement extraction:
- **MUST use [technology/approach]** - Mandatory component
- **REQUIRES [capability]** - Required functionality
- **DO NOT substitute [X] with [Y]** - Forbidden replacements
- **CANNOT use [technology]** - Prohibited components

### Requirement ID Format (REQ-ID)

All requirements MUST have a unique REQ-ID for traceability:

| Category | Pattern | Example |
|----------|---------|---------|
| Authentication/Authorization | REQ-AUTH-NNN | REQ-AUTH-001 |
| Data Handling | REQ-DATA-NNN | REQ-DATA-015 |
| API/Endpoints | REQ-API-NNN | REQ-API-007 |
| User Interface | REQ-UI-NNN | REQ-UI-003 |
| Performance | REQ-PERF-NNN | REQ-PERF-002 |
| Security | REQ-SEC-NNN | REQ-SEC-010 |
| Integration | REQ-INT-NNN | REQ-INT-004 |
| Infrastructure | REQ-INFRA-NNN | REQ-INFRA-001 |
| Compliance | REQ-COMP-NNN | REQ-COMP-005 |
| Business Logic | REQ-BIZ-NNN | REQ-BIZ-012 |
| User Experience | REQ-UX-NNN | REQ-UX-006 |
| Accessibility | REQ-ACC-NNN | REQ-ACC-002 |
| Internationalization | REQ-I18N-NNN | REQ-I18N-001 |
| Operational | REQ-OPS-NNN | REQ-OPS-003 |

**Traceability Chain:**
```
REQ-ID → User Story (US-NNN) → Task (TASK-NNN) → Spec (SPEC-NNN) → Test (TEST-NNN) → Code
```

---

### Feature [ID]: [Feature Name]

**User Story**: As a [role], I want to [action], so that [benefit].

**Business Value**: [Why this matters - revenue, user satisfaction, efficiency]

**Priority**: [Critical / High / Medium / Low]

**Component Boundaries**: [Which parts of system architecture this touches]

#### Functional Requirements

##### REQ-[CATEGORY]-[NNN]: [Requirement Title]

**ID**: REQ-[CATEGORY]-[NNN]
**Priority**: P0 | P1 | P2
**Type**: functional | non-functional | constraint

**Description**: [Clear, unambiguous statement using EARS syntax]

> WHEN [trigger condition], the system SHALL [specific behavior].

**Traces To**: [US-NNN that implements this]

**Acceptance Criteria** (Testability Score: [1-5]):

| AC ID | Criterion | Test Method | Pass/Fail |
|-------|-----------|-------------|-----------|
| AC-[ID].1.1 | [Testable criterion - must be objectively verifiable] | [Unit/Integration/E2E] | |
| AC-[ID].1.2 | [Testable criterion] | [Test method] | |
| AC-[ID].1.3 | [Testable criterion] | [Test method] | |

**Test Scenarios** (Given/When/Then):

```gherkin
Scenario: [Happy path scenario name]
  Given [precondition]
  When [action]
  Then [expected outcome]

Scenario: [Error case scenario name]
  Given [precondition]
  When [invalid action]
  Then [error handling behavior]

Scenario: [Edge case scenario name]
  Given [boundary condition]
  When [action]
  Then [expected outcome]
```

**Dependencies**:
- Blocks: [This must be done before...]
- Blocked By: [This cannot start until...]
- Related To: [This interacts with...]

##### FR-[ID].2: [Next Requirement]

[Repeat structure above]

---

### Anti-Requirements (What We Will NOT Build)

**Purpose:** Explicitly document decisions about what is OUT OF SCOPE to prevent scope creep and clarify boundaries.

| AR ID | Anti-Requirement | Reason | Revisit Trigger |
|-------|------------------|--------|-----------------|
| AR-001 | The system SHALL NOT [prohibited behavior] | [Why this is excluded] | [Condition that would change this] |
| AR-002 | The system SHALL NOT support [unsupported feature] | [Rationale] | [Future consideration] |
| AR-003 | The system SHALL NOT integrate with [excluded system] | [Why excluded] | [When to reconsider] |

**Common Anti-Requirement Categories:**

| Category | Example |
|----------|---------|
| Legacy Support | "SHALL NOT support IE11, Safari < 14" |
| Security Anti-Patterns | "SHALL NOT store passwords in plaintext" |
| Build vs Buy | "SHALL NOT build custom CMS - use existing solution" |
| Scope Boundaries | "SHALL NOT include mobile app in v1" |
| Technical Debt | "SHALL NOT implement custom ORM - use proven library" |
| Performance Trade-offs | "SHALL NOT optimize for <100ms if it adds complexity" |

---

## 7. Non-Functional Requirements

### 7.1 Performance Requirements

#### NFR-[ID].1: Latency

| Metric | Target | Measurement Method |
|--------|--------|-------------------|
| p50 Latency | [e.g., 50ms] | [e.g., Prometheus histogram] |
| p99 Latency | [e.g., 200ms] | [e.g., Prometheus histogram] |
| Max Latency | [e.g., 500ms] | [e.g., Load test with k6] |

**Acceptance**: The system SHALL respond within [p99 target] for 99% of requests under [load condition].

#### NFR-[ID].2: Throughput

| Metric | Target | Measurement Method |
|--------|--------|-------------------|
| Sustained RPS | [e.g., 1000] | [e.g., k6 load test, 5 min] |
| Peak RPS | [e.g., 2000] | [e.g., k6 spike test] |
| Burst Duration | [e.g., 30s] | [e.g., k6 stress test] |

**Acceptance**: The system SHALL sustain [target RPS] for [duration] without degradation.

#### NFR-[ID].3: Resource Constraints

| Resource | Minimum | Maximum | Edge Profile |
|----------|---------|---------|--------------|
| Memory | [e.g., 256MB] | [e.g., 2GB] | [e.g., 512MB] |
| CPU | [e.g., 0.5 cores] | [e.g., 4 cores] | [e.g., 1 core] |
| Storage | [e.g., 1GB] | [e.g., 100GB] | [e.g., 10GB] |
| Network | [e.g., 10Mbps] | [e.g., 1Gbps] | [e.g., 100Mbps] |

### 7.2 Security Requirements

#### NFR-[ID].4: Authentication

- The system MUST use [authentication method, e.g., OAuth2/mTLS/API key]
- Token format: [e.g., JWT with RS256]
- Token lifetime: [e.g., 1 hour access, 7 day refresh]
- The system SHALL NOT accept expired or malformed tokens

#### NFR-[ID].5: Authorization (RBAC)

| Role | Permissions | Default? |
|------|-------------|----------|
| [Role name] | [List of permissions] | [Yes/No] |

- The system MUST enforce least privilege
- The system SHALL log all authorization denials

#### NFR-[ID].6: Data Protection

- At-rest encryption: The system MUST use [e.g., AES-256]
- In-transit encryption: The system MUST use [e.g., TLS 1.3]
- Key rotation: [e.g., Every 90 days]
- The system SHALL NOT store [sensitive data type] in plaintext
- The system MUST NOT log PII or credentials

#### NFR-[ID].7: Audit Logging

| Event | Severity | Required Fields |
|-------|----------|-----------------|
| Authentication success | INFO | user_id, timestamp, method |
| Authentication failure | WARN | attempted_user, timestamp, reason, source_ip |
| Authorization denied | WARN | user_id, resource, action, reason |
| Configuration change | INFO | user_id, before_hash, after_hash |
| Data export | INFO | user_id, data_type, record_count |

### 7.3 Reliability Requirements

#### NFR-[ID].8: Availability

| SLA | Annual Downtime | Monthly Downtime |
|-----|-----------------|------------------|
| Target: [e.g., 99.9%] | [e.g., 8.76 hours] | [e.g., 43.8 minutes] |

- Planned maintenance windows: [e.g., Sunday 02:00-04:00 UTC]
- Degraded operation modes: [What functionality remains during partial outage]

#### NFR-[ID].9: Fault Tolerance

- Single points of failure: [List and mitigation]
- Redundancy model: [e.g., N+1, 2N, Active-Passive]
- Failover time: [e.g., <30 seconds]
- Data consistency during failover: [e.g., Eventual consistency, max 5s lag]

#### NFR-[ID].10: Recovery

| Metric | Target |
|--------|--------|
| RTO (Recovery Time Objective) | [e.g., 15 minutes] |
| RPO (Recovery Point Objective) | [e.g., 5 minutes] |
| Backup frequency | [e.g., Hourly incremental, daily full] |
| Backup retention | [e.g., 30 days] |

#### NFR-[ID].11: Resilience Patterns

| Pattern | Configuration |
|---------|---------------|
| Retry policy | [e.g., 3 retries, exponential backoff 100ms-10s] |
| Circuit breaker | [e.g., Open after 5 failures in 30s, half-open after 60s] |
| Timeout | [e.g., 30s default, 5s for health checks] |
| Bulkhead | [e.g., Max 100 concurrent requests per downstream] |
| Fallback | [e.g., Return cached data, return degraded response] |

### 7.4 Scalability Requirements

| Dimension | Current | Target | Max |
|-----------|---------|--------|-----|
| Concurrent connections | [N] | [N] | [N] |
| Entities managed | [N] | [N] | [N] |
| Data volume | [N GB] | [N GB] | [N TB] |
| Geographic regions | [N] | [N] | [N] |

- Horizontal scaling: [Supported? How?]
- Vertical scaling limits: [Max instance size]
- Scaling triggers: [e.g., CPU >70% for 5 min]

---

## 8. Code Structure

### 8.1 Module Organization

```
src/
├── [component]/
│   ├── __init__.py
│   ├── api/              # API endpoints/handlers
│   │   ├── __init__.py
│   │   ├── routes.py
│   │   └── schemas.py    # Request/response models
│   ├── core/             # Business logic
│   │   ├── __init__.py
│   │   ├── services.py
│   │   └── models.py     # Domain models
│   ├── data/             # Data access layer
│   │   ├── __init__.py
│   │   ├── repositories.py
│   │   └── migrations/
│   └── utils/            # Shared utilities
│       └── __init__.py
├── tests/
│   ├── unit/
│   ├── integration/
│   └── e2e/
└── config/
    └── settings.py
```

### 8.2 Naming Conventions

| Element | Convention | Example |
|---------|------------|---------|
| Files | snake_case | `user_service.py` |
| Classes | PascalCase | `UserService` |
| Functions | snake_case | `get_user_by_id()` |
| Constants | SCREAMING_SNAKE | `MAX_RETRY_COUNT` |
| Interfaces | IPascalCase or Protocol | `IUserRepository` |

### 8.3 Key Interfaces

```python
# Example interface definition
from typing import Protocol

class IRepository(Protocol):
    """Repository interface for data access."""

    async def get(self, id: str) -> Entity | None:
        """Retrieve entity by ID."""
        ...

    async def save(self, entity: Entity) -> Entity:
        """Persist entity."""
        ...
```

---

## 9. TDD Implementation

### 9.1 TDD Phase Structure

All implementation MUST follow the TDD cycle:

```
┌─────────┐    ┌─────────┐    ┌──────────┐    ┌─────────┐
│   RED   │───▶│  GREEN  │───▶│ REFACTOR │───▶│ VERIFY  │
│  Write  │    │  Make   │    │ Improve  │    │  Scan   │
│ Failing │    │  Pass   │    │  Code    │    │ Security│
│  Tests  │    │         │    │ Quality  │    │         │
└─────────┘    └─────────┘    └──────────┘    └─────────┘
     │                                              │
     └──────────────── Next Cycle ◀─────────────────┘
```

### 9.2 RED Phase: Write Failing Tests

**Objective**: Define behavior through tests before implementation.

**Tasks**:
1. Write unit test for happy path
2. Write unit tests for error cases
3. Write unit tests for edge cases
4. Verify all tests fail with meaningful messages

**Exit Criteria**:
- [ ] All planned test cases written
- [ ] Tests fail for the right reasons (not syntax errors)
- [ ] Test names clearly describe expected behavior

**Test Skeleton Template**:

```python
import pytest
from [module] import [function_or_class]

class TestFeatureName:
    """Tests for FR-[ID]: [Feature Name]"""

    # Happy Path
    def test_should_[expected_behavior]_when_[condition](self):
        """AC-[ID].1: [Acceptance criterion description]"""
        # Arrange
        [setup]

        # Act
        result = [function_call]

        # Assert
        assert [expected_outcome]

    # Error Cases
    def test_should_raise_[error]_when_[invalid_condition](self):
        """AC-[ID].2: [Error handling criterion]"""
        with pytest.raises([ExpectedError]):
            [function_call_with_invalid_input]

    # Edge Cases
    @pytest.mark.parametrize("input,expected", [
        ([boundary_value_1], [expected_1]),
        ([boundary_value_2], [expected_2]),
    ])
    def test_boundary_conditions(self, input, expected):
        """AC-[ID].3: [Boundary condition criterion]"""
        assert [function_call](input) == expected
```

### 9.3 GREEN Phase: Implement Minimum Code

**Objective**: Write the simplest code that makes tests pass.

**Tasks**:
1. Implement minimum viable code
2. Run tests until all pass
3. Do NOT optimize or refactor yet

**Exit Criteria**:
- [ ] All unit tests passing
- [ ] No test skipped or ignored
- [ ] Implementation matches acceptance criteria

### 9.4 REFACTOR Phase: Improve Code Quality

**Objective**: Clean up code while maintaining passing tests.

**Tasks**:
1. Remove duplication
2. Improve naming
3. Extract methods/classes as needed
4. Add type hints
5. Run linters (ruff, mypy)

**Exit Criteria**:
- [ ] All tests still passing
- [ ] Linter warnings resolved
- [ ] Type hints complete
- [ ] Code review ready

### 9.5 VERIFY Phase: Security and Compliance

**Objective**: Validate security and compliance requirements.

**Tasks**:
1. Run SAST scanner (e.g., bandit, semgrep)
2. Run dependency vulnerability scan
3. Verify no secrets in code
4. Check OWASP compliance

**Exit Criteria**:
- [ ] No high/critical SAST findings
- [ ] No high/critical dependency vulnerabilities
- [ ] No hardcoded secrets
- [ ] Security requirements from Section 4.2 verified

---

## 10. Integration Testing

### 10.1 Component Integration Points

| Source | Target | Interface | Protocol |
|--------|--------|-----------|----------|
| [Component A] | [Component B] | [Interface name] | [REST/gRPC/DDS] |
| [Component A] | [External Service] | [API name] | [Protocol] |

### 10.2 Integration Test Scenarios

#### Scenario: [Integration scenario name]

**Components Involved**: [List of components]

**Test Steps**:
1. [Step 1]
2. [Step 2]
3. [Step 3]

**Expected Outcome**: [What success looks like]

**Failure Cases**:
| Failure | Detection | Recovery |
|---------|-----------|----------|
| [Component B unavailable] | [Timeout after 30s] | [Return cached data] |
| [Invalid response format] | [Schema validation] | [Log and retry] |

### 10.3 End-to-End User Workflows

#### Critical User Journey: [Journey Name]

**Steps**:
1. User [action 1]
2. System [response 1]
3. User [action 2]
4. System [response 2]

**Expected Outcomes**:
- [ ] [Outcome 1]
- [ ] [Outcome 2]

**Test Method**: [Playwright/Cypress/Manual QA]

### 10.4 Contract Testing

| Provider | Consumer | Contract Location |
|----------|----------|-------------------|
| [Service A] | [Service B] | `contracts/service-a-b.json` |

---

## 11. Documentation Requirements

### 11.1 Required Documentation

| Document | Location | Owner | Status |
|----------|----------|-------|--------|
| API Documentation (OpenAPI) | `docs/api/openapi.yaml` | [Name] | [ ] |
| README | `README.md` | [Name] | [ ] |
| Architecture Decision Records | `docs/adr/` | [Name] | [ ] |
| Runbook | `docs/runbook.md` | [Name] | [ ] |
| Integration Guide | `docs/integration.md` | [Name] | [ ] |

### 11.2 Code Documentation Standards

- Public APIs: Docstrings required with parameters, returns, raises
- Complex logic: Inline comments explaining "why" not "what"
- Type hints: Required for all public functions
- Examples: Required for public APIs in docstrings

---

## 12. Operational Readiness

### 12.1 Deployment Artifacts

| Artifact | Location | Validation |
|----------|----------|------------|
| Dockerfile | `deploy/Dockerfile` | hadolint |
| docker-compose.yaml | `deploy/docker-compose.yaml` | `docker compose config` |
| Kubernetes manifests | `deploy/k8s/` | kubeval |
| CI/CD workflow | `.github/workflows/` | N/A |

### 12.2 Monitoring Configuration

#### Metrics (Prometheus format)

| Metric | Type | Labels | Purpose |
|--------|------|--------|---------|
| `[component]_requests_total` | Counter | method, status | Request count |
| `[component]_request_duration_seconds` | Histogram | method | Latency |
| `[component]_errors_total` | Counter | type | Error count |
| `[component]_connections_active` | Gauge | - | Connection pool |

#### Dashboards

| Dashboard | Content | Tool |
|-----------|---------|------|
| Overview | Request rate, error rate, latency | Grafana |
| Resources | CPU, memory, network | Grafana |
| Business | [Domain-specific metrics] | Grafana |

### 12.3 Alerting Configuration

| Alert | Condition | Severity | Runbook Section |
|-------|-----------|----------|-----------------|
| HighErrorRate | error_rate > 1% for 5m | Critical | 5.1 |
| HighLatency | p99 > 500ms for 5m | Warning | 5.2 |
| ServiceDown | up == 0 for 1m | Critical | 5.3 |
| DiskFull | disk_usage > 90% | Warning | 5.4 |

### 12.4 Logging Configuration

| Log Level | When to Use | Retention |
|-----------|-------------|-----------|
| ERROR | Unrecoverable failures | 90 days |
| WARN | Recoverable issues, deprecations | 30 days |
| INFO | State changes, request summaries | 14 days |
| DEBUG | Detailed troubleshooting | 3 days |

**Log Format** (JSON):
```json
{
  "timestamp": "2024-01-15T10:30:00.000Z",
  "level": "INFO",
  "message": "Request processed",
  "trace_id": "abc123",
  "span_id": "def456",
  "component": "[component_name]",
  "duration_ms": 45
}
```

### 12.5 Health Checks

| Endpoint | Purpose | Timeout | Failure Action |
|----------|---------|---------|----------------|
| `/health/live` | Process alive | 1s | Restart container |
| `/health/ready` | Ready for traffic | 5s | Remove from LB |
| `/health/startup` | Initial startup | 30s | Delay readiness |

### 12.6 Runbook Sections

The runbook MUST include:
1. Service overview and architecture
2. Startup/shutdown procedures
3. Health check verification
4. Common issues and resolutions
5. Alert response procedures
6. Escalation contacts
7. Rollback procedures
8. Log locations and queries
9. Metric dashboard links

---

## 13. Compliance & Audit

### 13.1 Regulatory Compliance

| Regulation | Applicability | Requirements | Status |
|------------|---------------|--------------|--------|
| GDPR | [Yes/No/Partial] | [Specific requirements] | [ ] |
| SOC 2 | [Yes/No/Partial] | [Specific requirements] | [ ] |
| HIPAA | [Yes/No/Partial] | [Specific requirements] | [ ] |
| PCI-DSS | [Yes/No/Partial] | [Specific requirements] | [ ] |
| [Other] | [Yes/No/Partial] | [Specific requirements] | [ ] |

### 13.2 Audit Trail Requirements

| Event Category | Retention | Immutability | Access Control |
|----------------|-----------|--------------|----------------|
| Authentication events | [Duration] | [Yes/No] | [Who can access] |
| Authorization changes | [Duration] | [Yes/No] | [Who can access] |
| Data modifications | [Duration] | [Yes/No] | [Who can access] |
| Configuration changes | [Duration] | [Yes/No] | [Who can access] |
| Security incidents | [Duration] | [Yes/No] | [Who can access] |

### 13.3 Audit Checkpoints

| Checkpoint | Trigger | Validation | Blocking? |
|------------|---------|------------|-----------|
| Pre-deployment security scan | Before deploy | No critical/high CVEs | Yes |
| License compliance | Build time | All dependencies approved | Yes |
| Data classification | Design phase | Sensitive data identified | Yes |
| Access review | Quarterly | Permissions validated | No |

### 13.4 Evidence Collection

| Evidence Type | Location | Format | Automation |
|---------------|----------|--------|------------|
| Test results | CI/CD artifacts | JUnit XML | Automated |
| Security scans | `.claude/reports/` | SARIF | Automated |
| Code reviews | PR history | GitHub API | Automated |
| Deployment logs | Kubernetes events | JSON | Automated |

---

## 14. Migration & Rollback

### 14.1 Migration Strategy

**Migration Type:** [Big Bang / Phased / Blue-Green / Canary / Shadow]

| Phase | Description | Duration | Rollback Point |
|-------|-------------|----------|----------------|
| Phase 1 | [Description] | [Duration] | [Can rollback to] |
| Phase 2 | [Description] | [Duration] | [Can rollback to] |
| Phase N | [Description] | [Duration] | [Can rollback to] |

### 14.2 Data Migration

| Data Set | Source | Destination | Transformation | Validation |
|----------|--------|-------------|----------------|------------|
| [Dataset] | [Source system] | [Target system] | [Any transforms] | [How to verify] |

**Data Migration Checklist:**
- [ ] Backup source data before migration
- [ ] Validate record counts match
- [ ] Verify referential integrity
- [ ] Test application with migrated data
- [ ] Document any data loss or transformation

### 14.3 Rollback Procedures

#### Automatic Rollback Triggers

| Trigger | Threshold | Action | Notification |
|---------|-----------|--------|--------------|
| Error rate spike | > 5% for 2 min | Rollback to previous | PagerDuty + Slack |
| Latency degradation | p99 > 2x baseline for 5 min | Rollback to previous | PagerDuty + Slack |
| Health check failures | 3 consecutive failures | Rollback to previous | PagerDuty + Slack |
| Manual trigger | Operator decision | Rollback to specified | Slack |

#### Rollback Steps

1. **Immediate Actions (< 5 min)**
   - [ ] Trigger deployment rollback via CI/CD
   - [ ] Verify previous version deployed
   - [ ] Confirm health checks passing
   - [ ] Notify stakeholders

2. **Data Rollback (if applicable)**
   - [ ] Identify affected data
   - [ ] Restore from backup if needed
   - [ ] Validate data integrity
   - [ ] Document data state

3. **Post-Rollback**
   - [ ] Create incident ticket
   - [ ] Preserve logs and artifacts
   - [ ] Schedule post-mortem
   - [ ] Update deployment blockers

### 14.4 Feature Flags

| Flag Name | Purpose | Default | Kill Switch |
|-----------|---------|---------|-------------|
| [flag_name] | [What it controls] | [on/off] | [Yes/No] |

**Feature Flag Rules:**
- All new features SHOULD be behind feature flags
- Feature flags MUST have kill switch capability
- Flags MUST be removed within 30 days of full rollout

---

## 15. Risk & Assumptions

### 15.1 Technical Risks (FMEA)

| Risk ID | Failure Mode | Cause | Effect | S | P | D | RPN | Mitigation | Owner |
|---------|--------------|-------|--------|---|---|---|-----|------------|-------|
| R-001 | [Failure mode] | [Root cause] | [Impact] | [1-10] | [1-10] | [1-10] | [S×P×D] | [Action] | [Name] |
| R-002 | Database unavailable | Network partition | No writes | 9 | 3 | 8 | 216 | Retry + local cache | [Name] |
| R-003 | Memory exhaustion | Memory leak | Crash | 10 | 5 | 6 | 300 | Limits + monitoring | [Name] |

**FMEA Scoring**:
- **S (Severity)**: 1=negligible, 10=catastrophic
- **P (Probability)**: 1=rare, 10=frequent
- **D (Detection)**: 1=always detected, 10=never detected
- **RPN (Risk Priority Number)**: S × P × D (prioritize >100)

### 15.2 Assumptions

| ID | Assumption | Validation Method | If Wrong |
|----|------------|-------------------|----------|
| A-001 | [What we assume is true] | [How to verify] | [Impact and plan B] |
| A-002 | Network latency < 10ms within region | Measure during testing | Add caching layer |
| A-003 | Database supports 10K connections | Load test | Add connection pooling |

### 15.3 Dependencies Risk

| Dependency | Type | Risk Level | Alternative |
|------------|------|------------|-------------|
| [External service] | External API | High | [Fallback approach] |
| [Library] | Open source | Medium | [Alternative library] |

---

## 16. Success Metrics

### 16.1 Development Metrics

| Metric | Target | Measurement |
|--------|--------|-------------|
| Test coverage (line) | >80% | pytest-cov |
| Test coverage (branch) | >70% | pytest-cov |
| Build success rate | >95% | CI/CD stats |
| Deployment success rate | >99% | CI/CD stats |
| Mean time to recovery | <15 min | Incident tracking |

### 16.2 Business Metrics

| Metric | Baseline | Target | Measurement |
|--------|----------|--------|-------------|
| [Usage metric] | [Current] | [Goal] | [How measured] |
| [Performance metric] | [Current] | [Goal] | [How measured] |
| [Reliability metric] | [Current] | [Goal] | [How measured] |

---

## 17. Task Decomposition Guidance

### 17.1 Task Categories

| Category | Description | Expected Tasks |
|----------|-------------|----------------|
| Foundation | Repo, CI/CD, dev environment, testing framework | 2-3 |
| Data Layer | Schema, models, migrations, repositories | 2-4 |
| Business Logic | Services, rules, APIs, background jobs | 5-8 |
| Integration | External APIs, queues, events, webhooks | 1-3 |
| Frontend | UI components, state, API client (if applicable) | 3-5 |
| Testing | Unit, integration, E2E, performance suites | 2-3 |
| Documentation | API docs, architecture, runbooks | 1-2 |
| Operational | Monitoring, alerting, logging, deployment | 2-3 |
| Validation | Integration testing, system validation, staging | 1 |

### 17.2 Task Dependencies

**Sequential** (must happen in order):
1. Database schema → Data models → Services → APIs → Frontend
2. Testing framework setup → Test suites
3. Monitoring infrastructure → Monitoring configuration
4. All feature work → Integration testing → System validation → Deployment

**Parallel** (can happen simultaneously):
- Frontend UI (with mocked APIs)
- Independent service development
- Test suite development
- Documentation

### 17.3 Complexity Expectations

| Complexity | Score | Task Count | Subtask Expansion |
|------------|-------|------------|-------------------|
| High | ≥7 | 5-8 | Required |
| Medium | 4-6 | 7-12 | May need |
| Low | 1-3 | 3-5 | Implement directly |

**Target**: 15-25 top-level tasks per PRD

---

## 18. Future Potential & Evolution

### 18.1 Software Potential Assessment

Evaluate each dimension for current scope and future potential:

| Dimension | Current (v1) | Future Potential | Priority |
|-----------|--------------|------------------|----------|
| **API Extensibility** | | | |
| Public REST/GraphQL API | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| Webhook support | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| Developer SDK | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| API marketplace listing | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| **Extensibility** | | | |
| Plugin/extension system | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| Custom integrations | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| Theming/white-label | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| **Deployment Models** | | | |
| SaaS (hosted) | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| Self-hosted | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| Edge deployment | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| Air-gapped/offline | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| **Multi-Tenancy** | | | |
| Shared infrastructure | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| Data isolation | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| Custom domains | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| **Data Strategy** | | | |
| Analytics/insights | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| Data export | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| ML/AI features | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| Data marketplace | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| **Platform Evolution** | | | |
| App marketplace | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| Partner ecosystem | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |
| Certification program | [Yes/No/Partial] | [Planned/Possible/No] | [P0-P3] |

### 18.2 Extensibility Roadmap

```
v1.0 (MVP)
├── Core functionality
├── [List what's included]
└── [Foundation for future]

v1.x (Near-term)
├── [Planned enhancements]
├── [Based on user feedback]
└── [Low-hanging fruit]

v2.0 (Medium-term)
├── [Major new capabilities]
├── [Platform features]
└── [Ecosystem expansion]

v3.0+ (Long-term Vision)
├── [Ambitious goals]
├── [Market expansion]
└── [Technology evolution]
```

### 18.3 AI/ML Augmentation Opportunities

| Feature | ML Application | Data Required | Feasibility |
|---------|---------------|---------------|-------------|
| [Feature 1] | [How ML could enhance] | [What data needed] | [High/Med/Low] |
| [Feature 2] | [How ML could enhance] | [What data needed] | [High/Med/Low] |

### 18.4 Platform Ecosystem Potential

| Ecosystem Element | Description | Prerequisites | Timeline |
|-------------------|-------------|---------------|----------|
| Developer Portal | API docs, SDKs, sandbox | Stable API | [When] |
| App Marketplace | Third-party extensions | Plugin system | [When] |
| Partner Program | Certified integrators | Market traction | [When] |
| Community | Forums, open source | User base | [When] |

### 18.5 Monetization Evolution

| Model | Current | Future | Considerations |
|-------|---------|--------|----------------|
| Subscription | [Yes/No] | [Planned/Possible] | [Notes] |
| Usage-based | [Yes/No] | [Planned/Possible] | [Notes] |
| Marketplace cut | [Yes/No] | [Planned/Possible] | [Notes] |
| Enterprise licensing | [Yes/No] | [Planned/Possible] | [Notes] |
| Data/insights | [Yes/No] | [Planned/Possible] | [Notes] |

---

## 19. Compliance & Standards

> **IMPORTANT:** This section is populated during Stage 2.5.5 (Compliance & Standards Discovery).
> All requirements here drive validation throughout the pipeline.

### 19.1 Regulatory Frameworks

#### Primary Framework: [FRAMEWORK NAME]

| Attribute | Value |
|-----------|-------|
| Framework | [NIST 800-53 / CMMC 2.0 / FedRAMP / RMF / HIPAA / SOC2 / PCI-DSS / Other] |
| Level/Baseline | [e.g., CMMC Level 2, FedRAMP Moderate, NIST 800-53 Moderate] |
| Mandate Source | [Contract clause, regulation citation, customer requirement] |
| Authorization Boundary | [System boundary description] |
| Timeline | [ATO date, audit schedule, certification deadline] |

**Applicable Controls:**

| Control ID | Control Name | Implementation Requirement | Verification Approach | Phase |
|------------|--------------|---------------------------|----------------------|-------|
| [e.g., AC.L2-3.1.1] | [Limit System Access] | [RBAC with role definitions per Section 7.2] | [Access control matrix review] | Phase 8 |
| [e.g., AU.L2-3.3.1] | [Create Audit Logs] | [Structured logging per Section 12.4] | [Log completeness audit] | Phase 10 |
| [e.g., SC.L2-3.13.1] | [Boundary Protection] | [Network segmentation per architecture] | [Penetration test] | Phase 10 |

#### Secondary Framework: [FRAMEWORK NAME] (if applicable)

[Repeat structure above]

### 19.2 Customer Tooling Requirements

#### SAST Tools

**Primary SAST: [TOOL NAME]**

| Attribute | Value |
|-----------|-------|
| Tool | [SonarQube / CodeQL / Fortify / Checkmarx / Veracode / Semgrep] |
| Server URL | [URL or `${ENV_VAR}`] |
| Project Key | [project-key] |
| Quality Gate Profile | [profile-name] |
| Integration Point | Phase 8 Code Review Gate |

**Blocking Criteria:**

| Finding Type | Threshold | Action |
|--------------|-----------|--------|
| Critical | 0 | Block deployment |
| High | 0 | Block deployment |
| Medium | [N] | Warning |
| Technical Debt | [N hours] | Warning |

**Custom Rules:** [Yes/No - if yes, location: `path/to/rules`]

**Secondary SAST: [TOOL NAME]** (if applicable)

[Repeat structure above]

#### SCA (Software Composition Analysis)

| Attribute | Value |
|-----------|-------|
| Tool | [Snyk / Dependabot / Black Duck / WhiteSource] |
| Vulnerability Threshold | [Severity that blocks: Critical / High] |
| License Policy | [Allowed licenses / Denied licenses] |
| Integration Point | Phase 8 + CI/CD |

#### DAST (Dynamic Application Security Testing)

| Attribute | Value |
|-----------|-------|
| Tool | [OWASP ZAP / Burp Suite / Qualys] |
| Scan Frequency | [Per PR / Nightly / Pre-deployment] |
| Blocking Findings | [Severity that blocks] |
| Integration Point | Phase 10 |

### 19.3 Security Architecture Mandates

#### [ARCHITECTURE PATTERN]

| Attribute | Value |
|-----------|-------|
| Pattern | [Zero Trust / Defense in Depth / Air-Gapped / Container Isolation] |
| Standard Reference | [e.g., NIST SP 800-207 for Zero Trust] |
| Mandate Source | [Where this requirement comes from] |

**Key Requirements:**

- [ ] [Requirement 1 - e.g., "All access requires authentication, no implicit trust"]
- [ ] [Requirement 2 - e.g., "Micro-segmentation between components"]
- [ ] [Requirement 3 - e.g., "Continuous verification of access"]

**Implementation Pattern:**

```
[Describe how this pattern will be implemented in this system]
```

**Verification Approach:** [How compliance will be verified - e.g., penetration test, architecture review]

#### Encryption Requirements

| Context | Standard | Algorithm | Key Length | Key Management |
|---------|----------|-----------|------------|----------------|
| At-rest | [FIPS 140-2 / CNSA Suite] | [AES-256-GCM] | [256-bit] | [AWS KMS / HashiCorp Vault] |
| In-transit | [TLS 1.3] | [ECDHE + AES-GCM] | [256-bit] | [Certificate management approach] |

#### Authentication Architecture

| Attribute | Value |
|-----------|-------|
| Method | [MFA / CAC/PIV / SAML / OIDC / mTLS] |
| Identity Provider | [Provider name or self-hosted] |
| Session Management | [Approach] |
| Special Requirements | [e.g., "CAC/PIV required for all administrative access"] |

#### Container Security (if applicable)

| Attribute | Value |
|-----------|-------|
| Runtime | [gVisor / Kata Containers / standard runc] |
| Policy Enforcement | [OPA/Gatekeeper / Kyverno / None] |
| Runtime Monitoring | [Falco / Sysdig / None] |
| Image Security | [Trivy / Anchore / signed images required] |
| Registry | [Private registry URL] |

### 19.4 Architecture Standards

#### [STANDARD NAME]

| Attribute | Value |
|-----------|-------|
| Standard | [MOSA / FACE / AUTOSAR / IEC 62443 / Custom] |
| Reference | [e.g., DoD Instruction 5000.88 for MOSA] |
| Mandate Source | [Contract, regulation, or requirement] |
| Conformance Level | [If applicable - e.g., FACE Level 2] |

**Key Requirements:**

- [ ] [Requirement 1 - e.g., "All interfaces must use open standards"]
- [ ] [Requirement 2 - e.g., "No vendor-proprietary protocols for inter-component communication"]
- [ ] [Requirement 3 - e.g., "Components must be substitutable without system redesign"]

**Interface Standards:**

| Interface Type | Standard | Format | Documentation |
|----------------|----------|--------|---------------|
| REST API | [OpenAPI 3.1] | [JSON] | [Location] |
| Async API | [AsyncAPI 2.6] | [JSON] | [Location] |
| Data Exchange | [JSON Schema / FACE Data Model / XML Schema] | [Format] | [Location] |
| Documentation | [MIL-STD-31000 / IEEE 830] | [Format] | [Location] |

**Prohibited Technologies:**

| Technology/Vendor | Reason | Alternative |
|-------------------|--------|-------------|
| [Prohibited item] | [Why prohibited] | [What to use instead] |

**Verification Approach:** [Architecture review, interface audit, substitutability analysis]

### 19.5 Safety/Assurance Levels

#### [STANDARD]

| Attribute | Value |
|-----------|-------|
| Standard | [DO-178C / ISO 26262 / IEC 61508 / Common Criteria / Custom] |
| Level | [DAL-A through E / ASIL-A through D / SIL 1-4 / EAL 1-7] |
| Applicable Scope | [Which components require this level] |
| Certification Body | [If third-party certification required] |

**Applicable Objectives:**

| Objective ID | Description | Verification Method |
|--------------|-------------|---------------------|
| [e.g., Table A-4 #1] | [Objective description] | [Analysis / Review / Test] |

**Traceability Requirements:**

| From | To | Tool/Method |
|------|------|-------------|
| Requirements | Design | [Tool or manual] |
| Requirements | Tests | [Tool or manual] |
| Requirements | Code | [Tool or manual] |
| Tests | Results | [Tool or manual] |

**Independence Requirements:**

| Activity | Independence Level |
|----------|-------------------|
| Verification | [Same team / Different team / Third party] |
| Testing | [Same team / Different team / Third party] |
| Certification | [Self-certification / Third party required] |

### 19.6 Compliance Summary

| Category | Framework/Standard | Level | Key Controls | Verification Phase |
|----------|-------------------|-------|--------------|-------------------|
| Regulatory | [Name] | [Level] | [Count] controls | Phase 10, 11 |
| SAST | [Tool] | [Gate profile] | N/A | Phase 8 |
| SCA | [Tool] | [Threshold] | N/A | Phase 8 |
| Security Architecture | [Pattern] | N/A | [Count] requirements | Phase 4, 10 |
| Architecture Standard | [Standard] | [Level] | [Count] requirements | Phase 4, 6 |
| Safety/Assurance | [Standard] | [Level] | [Count] objectives | All phases |

### 19.7 Downstream Pipeline Impact

Based on the compliance requirements above, the following pipeline phases are affected:

| Phase | Gate | Compliance Impact |
|-------|------|-------------------|
| Phase 3 | PRD Validation | Verify Section 19 completeness |
| Phase 4 | PRD Audit | Audit compliance claims for testability |
| Phase 5 | Task Decomposition | Generate compliance verification tasks |
| Phase 6 | Specification | Include compliance acceptance criteria in OpenSpecs |
| Phase 8 | Code Review | Run [SAST tools], enforce [quality gate], block on [criteria] |
| Phase 10 | E2E Validation | Collect compliance evidence, run [DAST if required], [penetration test if required] |
| Phase 11 | Deployment | Verify all compliance artifacts, [certification if required] |

### 19.8 Compliance Evidence Artifacts

| Artifact | Location | Generated By | Required For |
|----------|----------|--------------|--------------|
| SAST Report | `.claude/reports/sast-*.sarif` | Phase 8 | [Framework] |
| SCA Report | `.claude/reports/sca-*.json` | Phase 8 | [Framework] |
| Test Results | `.claude/reports/test-*.xml` | Phase 10 | [Framework] |
| Penetration Test | `docs/compliance/pentest-*.pdf` | Phase 10 | [Framework] |
| Traceability Matrix | `docs/compliance/traceability.md` | Phase 5-10 | [Framework] |
| System Security Plan | `docs/compliance/ssp.md` | Phase 11 | [Framework] |

---

## 20. Research References & Discovery Artifacts

> **IMPORTANT:** This section documents all research conducted during Phase 2 Discovery.
> The PRD MUST reference and incorporate findings from these artifacts.

### 20.1 Discovery Artifact Locations

| Artifact Type | Location | Status |
|--------------|----------|--------|
| Technology Stack Research | `docs/discovery/research/technology-stack.md` | [Complete/In Progress/Pending] |
| Competitor Analysis | `docs/discovery/research/competitor-analysis.md` | [Complete/In Progress/Pending] |
| Best Practices | `docs/discovery/research/best-practices.md` | [Complete/In Progress/Pending] |
| All Research Sources | `docs/discovery/research/sources.md` | [Complete/In Progress/Pending] |
| Context Diagram (C4 L1) | `docs/discovery/diagrams/context.mmd` | [Complete/Approved] |
| Container Diagram (C4 L2) | `docs/discovery/diagrams/container.mmd` | [Complete/Approved] |
| Data Flow Diagram | `docs/discovery/diagrams/dataflow.mmd` | [Complete/Approved] |
| Deployment Diagram | `docs/discovery/diagrams/deployment.mmd` | [Complete/Approved] |
| Architecture Decisions | `docs/discovery/decisions/ADR-*.md` | [N] ADRs created |
| Approval Log | `docs/discovery/agreements/approval-log.md` | [Complete/Pending] |

### 20.2 Research Summary

**Technology Stack Decisions (from research):**

| Technology | Choice | Source | Rationale |
|------------|--------|--------|-----------|
| [Category] | [Technology] | [URL] | [Why chosen] |
| [Category] | [Technology] | [URL] | [Why chosen] |

**Competitor/Market Insights Incorporated:**

| Insight | Source | How Applied |
|---------|--------|-------------|
| [Key finding] | [Competitor name/URL] | [Where in PRD/design] |
| [Key finding] | [Competitor name/URL] | [Where in PRD/design] |

**Best Practices Adopted:**

| Practice | Source | Implementation |
|----------|--------|----------------|
| [Best practice] | [URL] | [How implemented] |
| [Best practice] | [URL] | [How implemented] |

### 20.3 Architecture Approval Record

| Diagram | Approved By | Date | Notes |
|---------|-------------|------|-------|
| Context | [Human name] | [YYYY-MM-DD] | [Any notes] |
| Container | [Human name] | [YYYY-MM-DD] | [Any notes] |
| Data Flow | [Human name] | [YYYY-MM-DD] | [Any notes] |
| Deployment | [Human name] | [YYYY-MM-DD] | [Any notes] |

**Architecture Approval Statement:**
> [Human name] approved the architecture on [date] with the statement:
> "[Approval statement]"

### 20.4 Key ADRs Impacting This PRD

| ADR | Title | Decision | Impact |
|-----|-------|----------|--------|
| ADR-001 | [Title] | [Decision made] | [How it affects this PRD] |
| ADR-002 | [Title] | [Decision made] | [How it affects this PRD] |

---

## Appendix A: Glossary

| Term | Definition |
|------|------------|
| [Term 1] | [Definition] |
| [Term 2] | [Definition] |
| EARS | Easy Approach to Requirements Syntax |
| FMEA | Failure Mode and Effects Analysis |
| RPN | Risk Priority Number (Severity × Probability × Detection) |
| RTO | Recovery Time Objective |
| RPO | Recovery Point Objective |
| SLA | Service Level Agreement |

---

## Appendix B: References

| Reference | URL/Path |
|-----------|----------|
| Architecture diagrams | [Link] |
| Design mockups | [Link] |
| Related PRDs | PRD-[XXX], PRD-[YYY] |
| External documentation | [Links] |
| OpenAPI specification | `docs/api/openapi.yaml` |

---

## Appendix C: Change History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 0.1.0 | [YYYY-MM-DD] | [Name] | Initial draft |
| 0.2.0 | [YYYY-MM-DD] | [Name] | Added [section], refined [requirements] |
| 1.0.0 | [YYYY-MM-DD] | [Name] | Approved for implementation |

**Change Types**:
- MAJOR (X.0.0): Breaking changes to requirements
- MINOR (0.X.0): New requirements added
- PATCH (0.0.X): Clarifications, typo fixes

---

## Appendix D: AI Task Generation Instructions

When generating tasks.json from this PRD:

1. Create one top-level task per feature (Feature [ID])
2. Create one top-level task for "Testing Infrastructure Setup"
3. Create one top-level task for "Integration & System Validation" (maps to Section 7)
4. Create one top-level task for "Operational Readiness" (maps to Section 9)
5. Each task should have:
   - Clear title matching PRD section
   - Description extracted from PRD
   - Dependencies extracted from PRD
   - Test strategy extracted from PRD
   - Acceptance criteria matching PRD
6. DO NOT create subtasks in initial generation - let TaskMaster analyze complexity
7. Include production-grade criteria in task details field

### TaskMaster Integration

After initial tasks.json generation:
1. Run `task-master analyze-complexity --research` on all tasks
2. Identify high-complexity tasks (≥7)
3. Run `task-master expand --id=<X> --research` on each high-complexity task
4. Verify expanded subtasks cover all acceptance criteria from PRD

### OpenSpec Integration

When creating OpenSpec proposals:
1. Use PRD section references in proposal motivation
2. Map OpenSpec requirements to PRD functional requirements (FR-[ID].N)
3. Map OpenSpec scenarios to PRD acceptance criteria
4. Include test strategy from PRD in OpenSpec proposal
5. Cross-reference TaskMaster task IDs in OpenSpec proposals

---

## Appendix E: Audit Checklist (Quick Self-Review)

Before submitting this PRD for review, verify:

### Structure (20 Main Sections + Appendices)
- [ ] Section 0: Vision & Problem Statement (vision, personas, value prop)
- [ ] Section 1: Architectural Layer Assignment (L0-L5 assigned)
- [ ] Section 2: Dependency Declaration (IMPORTS table complete)
- [ ] Section 3: Interface Contract Summary (YAML EXPORTS/IMPORTS)
- [ ] Section 4: Executive Summary with Production-Ready Definition
- [ ] Section 5: System Architecture with diagrams
- [ ] Section 6: Feature Requirements with EARS syntax + Anti-Requirements
- [ ] Section 7: Non-Functional Requirements (Performance, Security, Reliability, Scalability)
- [ ] Section 8: Code Structure
- [ ] Section 9: TDD Implementation (RED/GREEN/REFACTOR/VERIFY)
- [ ] Section 10: Integration Testing (with Contract Testing)
- [ ] Section 11: Documentation Requirements
- [ ] Section 12: Operational Readiness (Monitoring, Alerting, Health Checks)
- [ ] Section 13: Compliance & Audit
- [ ] Section 14: Migration & Rollback (with Feature Flags)
- [ ] Section 15: Risk & Assumptions (FMEA table)
- [ ] Section 16: Success Metrics
- [ ] Section 17: Task Decomposition Guidance
- [ ] Section 18: Future Potential & Evolution
- [ ] Section 19: Compliance & Standards (MANDATORY if compliance applies - Stage 2.5.5 output)
- [ ] Section 20: Research References & Discovery Artifacts (MANDATORY - links to docs/discovery/)
- [ ] Appendices A-E complete

### Vision & Problem (Section 0)
- [ ] Vision statement describes future state, not features
- [ ] Problem statement has all 5 dimensions
- [ ] At least 2 personas defined with pain points
- [ ] Value proposition statement complete
- [ ] Success metrics include non-technical measures
- [ ] MVP scope explicitly defined

### Layer Validation
- [ ] Component layer (L0-L5) explicitly assigned
- [ ] All IMPORTS from lower layers only (no upward dependencies)
- [ ] L0 components have zero external dependencies
- [ ] Same-layer dependencies documented with justification

### Interface Contracts
- [ ] EXPORTS YAML complete with versions and stability
- [ ] IMPORTS YAML complete with version constraints
- [ ] All imports have matching exports in referenced PRDs
- [ ] Interface compatibility matrix filled

### Requirements Quality
- [ ] All FRs use EARS syntax (WHEN/WHILE/WHERE/IF patterns)
- [ ] RFC 2119 keywords used correctly (SHALL/SHOULD/MAY)
- [ ] Keyword distribution reasonable (not 100% SHALL)
- [ ] No ambiguous terms (fast, good, adequate, etc.)
- [ ] All acceptance criteria testable

### Technical
- [ ] Architecture diagram included
- [ ] Technology stack versioned
- [ ] All interfaces documented
- [ ] Dependencies listed with fallbacks

### TDD
- [ ] RED/GREEN/REFACTOR/VERIFY phases defined
- [ ] Test skeletons provided
- [ ] Coverage targets specified

### Operational
- [ ] Monitoring metrics defined
- [ ] Alerting thresholds set
- [ ] Health check endpoints specified
- [ ] Runbook sections listed

### Risk
- [ ] FMEA table populated
- [ ] RPN calculated for each risk
- [ ] High-RPN risks have mitigations
- [ ] Assumptions documented with fallbacks
