#!/bin/bash
# =============================================================================
# Metrics Library
# Copyright (c) 2025 James J Ter Beest III. All Rights Reserved.
# =============================================================================
# Provides metrics tracking functions for pipeline phases and tasks.
# This library is optional - scripts should handle its absence gracefully.

set -euo pipefail

# Get the directory where this script is located
SCRIPT_DIR="${BASH_SOURCE[0]%/*}"

# Source dependencies if available
source "$SCRIPT_DIR/common.sh" 2>/dev/null || true

# =============================================================================
# Configuration
# =============================================================================

METRICS_DIR="${METRICS_DIR:-${PROJECT_ROOT:-.}/.claude/metrics}"
METRICS_ENABLED="${METRICS_ENABLED:-true}"

# =============================================================================
# Core Functions
# =============================================================================

# Track the start of a pipeline phase
# Usage: metrics_track_phase_start <phase_number> [phase_name]
metrics_track_phase_start() {
    [[ "$METRICS_ENABLED" != "true" ]] && return 0

    local phase_number="${1:-}"
    local phase_name="${2:-Phase $phase_number}"
    local timestamp
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    mkdir -p "$METRICS_DIR"

    cat >> "$METRICS_DIR/phase-metrics.jsonl" << EOF
{"event":"phase_start","phase":$phase_number,"name":"$phase_name","timestamp":"$timestamp"}
EOF
}

# Track the end of a pipeline phase
# Usage: metrics_track_phase_end <phase_number> [status]
metrics_track_phase_end() {
    [[ "$METRICS_ENABLED" != "true" ]] && return 0

    local phase_number="${1:-}"
    local status="${2:-completed}"
    local timestamp
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    mkdir -p "$METRICS_DIR"

    cat >> "$METRICS_DIR/phase-metrics.jsonl" << EOF
{"event":"phase_end","phase":$phase_number,"status":"$status","timestamp":"$timestamp"}
EOF
}

# Track task outcomes
# Usage: metrics_track_task_outcome <task_id> <outcome> [details]
metrics_track_task_outcome() {
    [[ "$METRICS_ENABLED" != "true" ]] && return 0

    local task_id="${1:-}"
    local outcome="${2:-}"
    local details="${3:-}"
    local timestamp
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    mkdir -p "$METRICS_DIR"

    cat >> "$METRICS_DIR/task-metrics.jsonl" << EOF
{"event":"task_outcome","task_id":"$task_id","outcome":"$outcome","details":"$details","timestamp":"$timestamp"}
EOF
}

# Track agent activations
# Usage: metrics_track_agent_activation <agent_name> <phase> [role]
metrics_track_agent_activation() {
    [[ "$METRICS_ENABLED" != "true" ]] && return 0

    local agent_name="${1:-}"
    local phase="${2:-}"
    local role="${3:-executor}"
    local timestamp
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    mkdir -p "$METRICS_DIR"

    cat >> "$METRICS_DIR/agent-metrics.jsonl" << EOF
{"event":"agent_activation","agent":"$agent_name","phase":$phase,"role":"$role","timestamp":"$timestamp"}
EOF
}

# Get metrics summary
# Usage: metrics_summary [phase]
metrics_summary() {
    local phase="${1:-}"

    if [[ ! -d "$METRICS_DIR" ]]; then
        echo "No metrics collected yet."
        return 0
    fi

    echo "=== Pipeline Metrics Summary ==="

    if [[ -f "$METRICS_DIR/phase-metrics.jsonl" ]]; then
        local phases_started phases_completed
        phases_started=$(grep -c '"event":"phase_start"' "$METRICS_DIR/phase-metrics.jsonl" 2>/dev/null || echo 0)
        phases_completed=$(grep -c '"event":"phase_end"' "$METRICS_DIR/phase-metrics.jsonl" 2>/dev/null || echo 0)
        echo "Phases started: $phases_started"
        echo "Phases completed: $phases_completed"
    fi

    if [[ -f "$METRICS_DIR/task-metrics.jsonl" ]]; then
        local tasks_total
        tasks_total=$(wc -l < "$METRICS_DIR/task-metrics.jsonl" 2>/dev/null || echo 0)
        echo "Task outcomes recorded: $tasks_total"
    fi

    if [[ -f "$METRICS_DIR/agent-metrics.jsonl" ]]; then
        local agents_activated
        agents_activated=$(wc -l < "$METRICS_DIR/agent-metrics.jsonl" 2>/dev/null || echo 0)
        echo "Agent activations: $agents_activated"
    fi
}

# =============================================================================
# Export Functions
# =============================================================================

export -f metrics_track_phase_start 2>/dev/null || true
export -f metrics_track_phase_end 2>/dev/null || true
export -f metrics_track_task_outcome 2>/dev/null || true
export -f metrics_track_agent_activation 2>/dev/null || true
export -f metrics_summary 2>/dev/null || true
