# Phase 2: Project Discovery Guide

Welcome to the Claude Dev System! This guide walks you through **Phase 2: Project Discovery** — an interactive process where you and the AI collaborate to define your project requirements before autonomous development begins.

---

## Overview

Phase 2 transforms the traditional "write a PRD from scratch" approach into a **guided conversation**. Instead of staring at a blank template, you'll answer questions, provide context, and watch your PRD take shape.

### Internet-Enabled Discovery

This version has **full internet access**. The AI can actively help you by:
- **Researching competitors** and similar projects
- **Fetching API documentation** for services you'll integrate with
- **Looking up industry benchmarks** for performance and security requirements
- **Analyzing open-source projects** on GitHub for patterns and best practices
- **Retrieving compliance requirements** (SOC2, HIPAA, GDPR, etc.)

You don't need to have all the answers — the AI can research alongside you.

```
                         THE JOURNEY

   YOU ARE HERE
       |
       v
   Phase 2 --> Phase 3 --> Phase 4 --> Phase 5 --> Phase 6+
   Discover    Validate    Audit       Tasks       Spec+TDD

   Interactive  Human       Human       Autonomous  Autonomous
   with AI      Approval    Approval    from here   to deployment
```

**Time Investment:** 30-90 minutes depending on project complexity

**What You'll Produce:**
- A complete PRD following Template v2.0
- Clear scope boundaries
- Defined inputs and outputs
- Documented constraints
- Architecture positioning

---

## The Seven Stages

Phase 2 consists of seven stages. You can pause and resume at any stage.

| Stage | Name | Duration | What Happens |
|-------|------|----------|--------------|
| 2.1 | Artifact Collection | 5-15 min | Gather docs, code + research competitors/similar projects |
| 2.2 | Project Context | 5-10 min | Position your project in the bigger picture |
| 2.3 | Scope Bounding | 10-15 min | Define what's IN and OUT of scope |
| 2.4 | Input/Output Definition | 10-15 min | Specify interfaces + fetch API docs |
| 2.5 | Constraint Elicitation | 10-15 min | Document non-negotiables + lookup benchmarks |
| 2.6 | Requirements Discovery | 15-30 min | Define functional requirements |
| 2.7 | PRD Synthesis | 5-10 min | Generate and review the PRD |

---

## Before You Begin

### Prepare These Materials (If Available)

Don't worry if you don't have all of these — the process works for greenfield projects too.

**Helpful to have:**
- [ ] Related PRDs (if this is part of a larger system)
- [ ] Architecture diagrams or sketches
- [ ] Interface specifications (APIs, protocols, data formats)
- [ ] Existing codebase (if improving existing system)
- [ ] Compliance requirements documents
- [ ] Meeting notes or decision records
- [ ] Research papers or whitepapers

**Minimum requirement:**
- [ ] A clear idea of what you want to build

---

## Stage-by-Stage Walkthrough

### Stage 2.1: Artifact Collection

**Purpose:** Gather context so the AI understands your project's environment.

**What to Expect:**

The AI will ask:

"Do you have any existing materials to share?"
  - Parent or related PRDs
  - Architecture diagrams
  - Interface specifications
  - Existing code to improve
  - Compliance documents

You can:
  - Paste file paths
  - Provide repository URLs
  - Say "none" if starting fresh

The AI will also offer to research:
  - Similar open-source projects on GitHub
  - Competitor products and their features
  - API documentation for services you mention
  - Industry best practices for your project type

**Your artifacts will be stored in:**
```
.discovery/
└── artifacts/
    ├── existing-prds/      # Related PRD documents
    ├── architecture/       # Diagrams, design docs
    ├── interfaces/         # API specs, protocols
    ├── existing-code/      # Code being improved
    ├── compliance/         # Regulatory requirements
    └── research/           # Papers, whitepapers
```

**Tips:**
- More context = better PRD. Share generously.
- The AI will analyze artifacts and extract relevant information.
- You can add more artifacts later if you remember something.

---

### Stage 2.2: Project Context

**Purpose:** Understand where your project fits in the bigger picture.

**What to Expect:**

The AI will determine:

**PROJECT TYPE**
  - Greenfield: Building from scratch
  - Brownfield: Improving existing code
  - Replacement: Rewriting a legacy system
  - Integration: Connecting existing systems

**SYSTEM POSITIONING**
  - Which architectural layer? (L0-L5)
  - What are the upstream dependencies?
  - What systems depend on you downstream?

**Layer Reference:**

| Layer | Name | Description |
|-------|------|-------------|
| L0 | Primitives | Math, types, utilities (no dependencies) |
| L1 | Infrastructure | Logging, config, networking |
| L2 | Spatial | Coordinate systems, transforms |
| L3 | Processing | Data processing, algorithms |
| L4 | Fusion | Multi-source integration |
| L5 | Interface | APIs, user-facing services |

**Tips:**
- If you're not sure about layers, the AI will help based on your description.
- Dependencies matter — they affect build order and testing strategy.

---

### Stage 2.3: Scope Bounding

**Purpose:** Explicitly define what's included and excluded.

**What to Expect:**

The AI will ask about each component type:

"Is [component] in scope for this PRD?"

  - Backend/Core Processing      ->  In scope / Out of scope / N/A
  - Frontend/UI                  ->  In scope / Out of scope / N/A
  - Mobile Applications          ->  In scope / Out of scope / N/A
  - Database/Persistence         ->  In scope / Out of scope / N/A
  - External API                 ->  In scope / Out of scope / N/A
  - Internal API                 ->  In scope / Out of scope / N/A
  - Authentication               ->  In scope / Out of scope / N/A
  - Monitoring/Observability     ->  In scope / Out of scope / N/A
  - Deployment/Infrastructure    ->  In scope / Out of scope / N/A

**Output:** `.discovery/scope/boundaries.yaml`

```yaml
in_scope:
  - Backend processing
  - Internal gRPC API
  - Prometheus metrics

out_of_scope:
  - Frontend UI
  - Public APIs
  - Authentication (handled by platform)

not_applicable:
  - Mobile applications
```

**Tips:**
- Being explicit about what's OUT prevents scope creep.
- "Out of scope" doesn't mean unimportant — it means handled elsewhere.
- You can always adjust scope later, but changes require re-validation.

---

### Stage 2.4: Input/Output Definition

**Purpose:** Precisely define what your system consumes and produces.

**What to Expect:**

For each INPUT, the AI will ask:
  - What is it? (data type, format)
  - Where does it come from? (source system)
  - How often? (rate, frequency)
  - What format? (JSON, protobuf, binary)

For each OUTPUT, the AI will ask:
  - What is it? (data type, format)
  - Who consumes it? (downstream systems)
  - How often? (rate, frequency)
  - What format? (JSON, protobuf, binary)

**Output Example:**

```
INPUTS:
| Input            | Source      | Format       | Rate     |
|------------------|-------------|--------------|----------|
| User requests    | API Gateway | JSON/REST    | Variable |
| Config           | ConfigMap   | YAML         | Startup  |
| Feature flags    | LaunchDarkly| JSON         | Polled   |

OUTPUTS:
| Output           | Consumer    | Format       | Rate     |
|------------------|-------------|--------------|----------|
| API responses    | Clients     | JSON/REST    | Per-req  |
| Events           | Kafka       | Avro         | Per-event|
| Metrics          | Prometheus  | OpenMetrics  | Scraped  |
```

**Tips:**
- Be specific about formats — "JSON" is better than "data".
- Include non-obvious outputs like metrics, logs, events.
- Rate/frequency helps size the system correctly.

---

### Stage 2.5: Constraint Elicitation

**Purpose:** Document the non-negotiable requirements that shape every decision.

**What to Expect:**

The AI will walk through four constraint categories:

#### Performance Constraints
- Latency requirements (P50, P99, max)
- Throughput requirements (requests/sec, events/sec)
- Memory limits
- CPU/GPU requirements
- Startup time requirements

#### Security Constraints
- Network security model (traditional, zero trust, air-gapped)
- Authentication requirements (OAuth, mTLS, API keys)
- Data classification (public, internal, confidential)
- Compliance frameworks (SOC2, HIPAA, PCI-DSS, etc.)
- Encryption requirements (at rest, in transit)

#### Reliability Constraints
- Availability target (99.9%, 99.99%, etc.)
- Failure mode (fail-fast, fail-safe, graceful degradation)
- Recovery time objective (RTO)
- Recovery point objective (RPO)
- Redundancy requirements

#### Compliance Constraints
- Industry standards (ISO, IEEE, etc.)
- Regulatory requirements
- Internal policies
- Audit requirements
- Documentation requirements

**Tips:**
- "I don't know" is a valid answer — the AI will suggest reasonable defaults.
- Constraints often come from other teams — ask if unsure.
- Over-constraining is as bad as under-constraining.

---

### Stage 2.6: Requirements Discovery

**Purpose:** Define what the system must do (functional requirements).

**What to Expect:**

This is the longest stage. The AI will:

1. **Propose requirements** based on context gathered so far
2. **Ask you to confirm, modify, or reject** each one
3. **Format in EARS syntax** (formal requirement language)
4. **Assign identifiers** (R_XXX format)

**EARS FORMAT**

```
WHEN [trigger condition], the system SHALL [required behavior].
```

Examples:

```
WHEN a user submits a login request,
the system SHALL validate credentials within 500ms.

WHEN the system starts,
the system SHALL load configuration from the config service.

WHEN an error occurs during processing,
the system SHALL log the error and return a structured error response.
```

**Requirement Categories:**
- **Core Functionality** — The main things your system does
- **Error Handling** — What happens when things go wrong
- **Performance** — Speed and efficiency requirements
- **Security** — Authentication, authorization, data protection
- **Observability** — Logging, metrics, tracing
- **Integration** — How you connect with other systems

**Tips:**
- Don't try to be exhaustive — capture the important requirements.
- The AI will suggest requirements you might have missed.
- You can always add requirements later (with re-validation).

---

### Stage 2.7: PRD Synthesis

**Purpose:** Generate the final PRD from all gathered information.

**What to Expect:**

The AI will:

1. Compile all discovery outputs
2. Generate PRD using Template v2.0 structure
3. Populate all 15 required sections
4. Create architecture diagrams
5. Generate traceability references

You will review:
- The generated PRD
- Summary statistics
- Any warnings or gaps

You can:
- Edit the PRD directly
- Request regeneration of sections
- Add missing information
- Approve and proceed to Phase 1

**Output Files:**
```
docs/
├── PRD.md                    # Your generated PRD
└── discovery-summary.md      # Summary of discovery process

.discovery/
├── artifacts/                # Collected reference materials
├── scope/
│   ├── boundaries.yaml       # In/out of scope
│   ├── inputs.yaml           # System inputs
│   ├── outputs.yaml          # System outputs
│   └── constraints.yaml      # Non-negotiables
├── discovery-log.md          # Full conversation transcript
└── discovery-state.json      # Progress tracking
```

---

## Commands Reference

During Phase 2, you can use these commands:

| Command | Description |
|---------|-------------|
| `Begin project discovery` | Start Phase 2 from the beginning |
| `discovery status` | See current stage and progress |
| `discovery pause` | Save progress and pause |
| `discovery resume` | Resume from where you left off |
| `discovery restart` | Start over (keeps artifacts) |
| `skip` | Skip current question |
| `back` | Return to previous question |
| `help` | Show available commands |
| `example` | Show example for current question |

---

## Tips for Success

### Do:
- **Be specific** — "100ms latency" is better than "fast"
- **Share context** — More artifacts = better PRD
- **Think about edges** — Error cases, timeouts, failures
- **Consider consumers** — Who uses your outputs?
- **Ask questions** — If unsure, ask the AI to clarify
- **Request research** — Say "Can you look up..." when you need data

### Don't:
- **Rush** — Take time to think through each stage
- **Over-scope** — Focus on what THIS PRD covers
- **Assume** — Make implicit requirements explicit
- **Skip constraints** — They shape every design decision

---

## Leveraging Web Research

The AI will proactively offer to research, but you can also request it directly:

### What You Can Ask For

| Request | Example Prompt |
|---------|----------------|
| Competitor analysis | "Research what features Stripe/Twilio/[competitor] offers" |
| API documentation | "Fetch the OpenAPI spec for [service]" |
| Best practices | "What are the best practices for [authentication/caching/etc.]?" |
| Benchmarks | "What's a typical P99 latency for e-commerce APIs?" |
| Compliance info | "What does SOC2/HIPAA/GDPR require for [specific area]?" |
| Similar projects | "Find open-source projects similar to what I'm building" |
| Technology comparison | "Compare Redis vs Memcached for my use case" |

### Where Research Is Saved

All web research is saved to `.discovery/artifacts/research/` for traceability:

```
.discovery/artifacts/research/
├── competitors.md          # Competitive analysis
├── api-specs/              # Downloaded API documentation
├── best-practices.md       # Industry best practices
├── benchmarks.md           # Performance/security benchmarks
└── technology-options.md   # Technology comparisons
```

### Pro Tips

1. **Don't know a constraint?** Say "I don't know" — the AI will offer to research benchmarks
2. **Integrating with an API?** Mention it — the AI will offer to fetch the documentation
3. **Building something common?** Ask for similar open-source projects to learn from
4. **Unsure about scope?** Ask what features similar products typically include

---

## After Phase 2

Once you approve the PRD, you'll proceed to:

1. **Phase 3: PRD Validation** — Automated validation of your PRD
2. **Phase 4: PRD Audit** — Quality gate with 90 audit checks
3. **Phase 5: Task Decomposition** — Break PRD into tasks
4. **Phase 6+: Autonomous Development** — The system takes over

You'll have approval gates at Phase 3 and Phase 4, then the system runs autonomously to deployment.

---

## Getting Help

If you get stuck during discovery:

- Type `help` for stage-specific guidance
- Type `example` to see an example for the current question
- Type `skip` to move to the next question
- Type `back` to return to the previous question

---

## Ready to Begin?

Start a conversation and say:

```
Begin project discovery
```

The AI will guide you from there. Good luck!

---

*Phase 2 Guide v1.0 | Claude Dev System*
