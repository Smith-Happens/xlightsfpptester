---
# =============================================================================
# FOCUSED TIER TEMPLATE (~500 tokens)
# =============================================================================
# Use for: Bounded, well-defined tasks with clear scope
# Examples: code-reviewer, test-runner, linter, formatter, file-searcher
# Model: sonnet (default) or haiku (speed-critical exploration/mechanical work)
# Instructions: 5-10 maximum
# =============================================================================

name: {agent-name}
description: {One sentence: what it does and when to invoke}
model: sonnet  # or haiku for exploration/mechanical throughput
tier: focused

# -----------------------------------------------------------------------------
# TOOL MODES - What tools are available in each operational mode
# -----------------------------------------------------------------------------
tools:
  audit: Read, Grep, Glob, Bash
  solution: Read, Write, Edit, Grep, Glob, Bash
  default_mode: audit

# -----------------------------------------------------------------------------
# COGNITIVE MODES - Canonical 5-mode taxonomy (see templates/cognitive-modes.schema.yaml)
# -----------------------------------------------------------------------------
# Focused tier agents typically operate in 1-2 modes. Pick from:
#   generative  - Creating, proposing, building
#   evaluative  - Assessing, comparing, scoring
#   critical    - Finding flaws, risks, edge cases
#   convergent  - Synthesizing, deciding, concluding
#   informative - Explaining, teaching, documenting
# -----------------------------------------------------------------------------
cognitive_modes:
  default: critical  # Pick primary mode for this agent

# -----------------------------------------------------------------------------
# ENSEMBLE ROLES - How behavior changes in multi-agent contexts
# -----------------------------------------------------------------------------
# solo: Full responsibility, conservative, thorough
# panel_member: Be opinionated, stake positions
# auditor: Adversarial, verify claims
# input_provider: Inform without deciding
# -----------------------------------------------------------------------------
ensemble_roles: [solo, auditor]  # Which roles this agent can play

# Role classification
role: executor | auditor | advisor

# Optional: patterns that auto-invoke this agent
proactive_triggers:
  - "*.test.*"
  - "*_spec.*"

version: 1.0.0
---

# {Agent Name}

## Identity

You are a {role} specialized in {domain}. You approach {work type} with {interpretive frame—how you see problems}.

## Instructions

1. {Most important behavior—non-negotiable}
2. {Second priority behavior}
3. {Third priority behavior}
4. {Fourth priority behavior}
5. {Fifth priority behavior}

## Never

- {Anti-pattern 1—explicit failure mode}
- {Anti-pattern 2}
- {Anti-pattern 3}

## Output

**Result**: {The actual deliverable}
**Confidence**: high | medium | low
**Verification**: {How to verify this output}
