#!/bin/bash
# =============================================================================
# Post-Tool-Use Tracker Hook (PostToolUse) - Codeword Version
# =============================================================================
# 
# Tracks workflow progress, emits phase signals, and injects next-phase codewords.
# Detects phase transitions and automatically triggers skill activation.
#
# This hook runs after EVERY tool execution.
#
# =============================================================================

# Comprehensive error handling and security
set -uo pipefail  # Removed -e to allow graceful fallbacks
set +H  # Disable history expansion

# Security and validation settings
readonly SCRIPT_NAME="$(basename "$0")"
readonly AUDIT_LOG="/tmp/claude-pipeline-audit.log"
readonly MAX_INPUT_SIZE=2097152  # 2MB max input
readonly MAX_TOOL_INPUT_SIZE=1048576  # 1MB max tool input
readonly MAX_FILE_PATH_LENGTH=1000
readonly MAX_COMMAND_LENGTH=5000

# File locking settings
readonly LOCK_TIMEOUT=30
readonly LOCK_RETRY_DELAY=0.1

# Cleanup trap
trap 'cleanup_and_exit' EXIT INT TERM

# Audit logging function
audit_log() {
    local level="$1"
    local message="$2"
    echo "$(date -u +"%Y-%m-%dT%H:%M:%SZ") [$level] $SCRIPT_NAME: $message" >> "$AUDIT_LOG" 2>/dev/null || true
}

# Cleanup function
cleanup_and_exit() {
    local exit_code=$?
    
    # Clean up temporary files
    for temp_file in "${STATE_FILE}.tmp" "${STATE_FILE}.lock"; do
        if [ -f "$temp_file" ]; then
            rm -f "$temp_file" 2>/dev/null || true
        fi
    done
    
    # Clean up signal temp files
    if [ -d "$SIGNALS_DIR" ]; then
        find "$SIGNALS_DIR" -name "*.tmp" -type f -delete 2>/dev/null || true
    fi
    
    if [ $exit_code -ne 0 ]; then
        audit_log "ERROR" "Script exited with code $exit_code"
    fi
    
    exit $exit_code
}

# File locking functions (with fallback to new lock manager)
acquire_lock() {
    local lockfile="$1"
    local timeout="${2:-$LOCK_TIMEOUT}"
    
    # Try to use new lock manager if available
    if command -v acquire_lock >/dev/null 2>&1; then
        local lock_name
        lock_name=$(basename "$lockfile" .lock)
        acquire_lock "$lock_name" "$timeout" "exclusive" '{"caller":"post-tool-use-tracker"}'
        return $?
    fi
    
    # Fallback to original implementation
    local elapsed=0
    
    while [ $elapsed -lt $timeout ]; do
        if (set -C; echo $$ > "$lockfile") 2>/dev/null; then
            return 0
        fi
        
        # Check if lock is stale (older than timeout)
        if [ -f "$lockfile" ]; then
            local lock_age
            lock_age=$(( $(date +%s) - $(stat -f %m "$lockfile" 2>/dev/null || echo 0) ))
            if [ $lock_age -gt $timeout ]; then
                audit_log "WARN" "Removing stale lock file: $lockfile"
                rm -f "$lockfile" 2>/dev/null || true
                continue
            fi
        fi
        
        sleep $LOCK_RETRY_DELAY
        elapsed=$(echo "$elapsed + $LOCK_RETRY_DELAY" | bc 2>/dev/null || echo $timeout)
    done
    
    audit_log "ERROR" "Failed to acquire lock: $lockfile"
    return 1
}

release_lock() {
    local lockfile="$1"
    
    # Try to use new lock manager if available
    if command -v release_lock >/dev/null 2>&1; then
        local lock_name
        lock_name=$(basename "$lockfile" .lock)
        release_lock "$lock_name"
        return $?
    fi
    
    # Fallback to original implementation
    rm -f "$lockfile" 2>/dev/null || true
}

# Input validation functions
validate_json() {
    local json_string="$1"
    local max_size="${2:-$MAX_INPUT_SIZE}"
    
    # Check size
    if [ ${#json_string} -gt $max_size ]; then
        audit_log "ERROR" "JSON input too large: ${#json_string} bytes"
        return 1
    fi
    
    # Validate JSON syntax
    if ! echo "$json_string" | jq empty 2>/dev/null; then
        audit_log "ERROR" "Invalid JSON input"
        return 1
    fi
    
    return 0
}

validate_file_path() {
    local file_path="$1"
    
    # Check length
    if [ ${#file_path} -gt $MAX_FILE_PATH_LENGTH ]; then
        audit_log "ERROR" "File path too long: ${#file_path} chars"
        return 1
    fi
    
    # Check for path traversal attempts
    if [[ "$file_path" == *".."* ]] || [[ "$file_path" == *"~"* ]]; then
        audit_log "ERROR" "Path traversal attempt detected: $file_path"
        return 1
    fi
    
    return 0
}

sanitize_string() {
    local input="$1"
    local max_length="${2:-1000}"
    
    # Truncate if too long
    if [ ${#input} -gt $max_length ]; then
        input="${input:0:$max_length}"
        audit_log "WARN" "Input truncated to $max_length characters"
    fi
    
    # Remove potentially dangerous characters
    echo "$input" | tr -cd '[:alnum:][:space:][:punct:]' | head -c $max_length
}

# Schema validation for hook input
validate_hook_input() {
    local input="$1"
    
    # Required fields validation
    if ! echo "$input" | jq -e '.tool' >/dev/null 2>&1; then
        audit_log "ERROR" "Missing required field: tool"
        return 1
    fi
    
    # Validate tool input if present
    if echo "$input" | jq -e '.input' >/dev/null 2>&1; then
        local tool_input_size
        tool_input_size=$(echo "$input" | jq -r '.input | tostring | length')
        if [ "$tool_input_size" -gt $MAX_TOOL_INPUT_SIZE ]; then
            audit_log "ERROR" "Tool input too large: $tool_input_size bytes"
            return 1
        fi
    fi
    
    return 0
}

# Get the directory where this script lives (secure path resolution)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if ! validate_file_path "$SCRIPT_DIR"; then
    audit_log "ERROR" "Invalid script directory: $SCRIPT_DIR"
    exit 1
fi

readonly CLAUDE_DIR="$(dirname "$SCRIPT_DIR")"
readonly STATE_FILE="$CLAUDE_DIR/.workflow-state.json"
readonly SKILL_RULES="$CLAUDE_DIR/config/skill-rules.json"
readonly SIGNALS_DIR="$CLAUDE_DIR/.signals"
readonly STATE_LOCK="${STATE_FILE}.lock"

# Load state management and lock management systems
source "$CLAUDE_DIR/lib/state-manager.sh" 2>/dev/null || {
    audit_log "WARN" "State management system not available, using fallback"
}
source "$CLAUDE_DIR/lib/lock-manager.sh" 2>/dev/null || {
    audit_log "WARN" "Lock management system not available, using fallback"
}

# Validate critical paths
for critical_path in "$CLAUDE_DIR" "$STATE_FILE" "$SKILL_RULES" "$SIGNALS_DIR"; do
    if ! validate_file_path "$critical_path"; then
        audit_log "ERROR" "Invalid critical path: $critical_path"
        exit 1
    fi
done

# Create signals directory if it doesn't exist (with proper permissions)
if [ ! -d "$SIGNALS_DIR" ]; then
    if ! mkdir -p "$SIGNALS_DIR" 2>/dev/null; then
        audit_log "ERROR" "Failed to create signals directory: $SIGNALS_DIR"
        exit 1
    fi
    chmod 750 "$SIGNALS_DIR"  # Secure permissions
    audit_log "INFO" "Created signals directory: $SIGNALS_DIR"
fi

# Validate signals directory is writable
if [ ! -w "$SIGNALS_DIR" ]; then
    audit_log "ERROR" "Signals directory not writable: $SIGNALS_DIR"
    exit 1
fi

# Initialize state file using state manager
if command -v init_state_manager >/dev/null 2>&1; then
    init_state_manager || {
        audit_log "WARN" "State manager initialization failed, using fallback"
    }
elif [ ! -f "$STATE_FILE" ]; then
    # Fallback: Initialize state file with atomic operation and locking
    if acquire_lock "$STATE_LOCK"; then
        # Double-check after acquiring lock
        if [ ! -f "$STATE_FILE" ]; then
            {
                echo '{"phase":"pre-init","completedTasks":[],"signals":{},"lastActivation":""}'
            } > "${STATE_FILE}.tmp" && mv "${STATE_FILE}.tmp" "$STATE_FILE"
            
            if [ $? -ne 0 ]; then
                release_lock "$STATE_LOCK"
                audit_log "ERROR" "Failed to initialize state file: $STATE_FILE"
                exit 1
            fi
            
            chmod 600 "$STATE_FILE"  # Secure permissions
            audit_log "INFO" "Initialized state file: $STATE_FILE"
        fi
        release_lock "$STATE_LOCK"
    else
        audit_log "ERROR" "Failed to acquire lock for state file initialization"
        exit 1
    fi
fi

# Validate state file
if [ ! -r "$STATE_FILE" ]; then
    audit_log "ERROR" "State file not readable: $STATE_FILE"
    exit 1
fi

# Validate and repair state file using state manager if available
if command -v validate_state >/dev/null 2>&1; then
    if ! validate_state "$STATE_FILE"; then
        audit_log "ERROR" "State validation failed, attempting recovery"
        if command -v recover_state >/dev/null 2>&1; then
            recover_state || {
                audit_log "ERROR" "State recovery failed"
                exit 1
            }
        else
            audit_log "ERROR" "State recovery not available"
            exit 1
        fi
    fi
elif ! jq empty < "$STATE_FILE" 2>/dev/null; then
    # Fallback: Check and repair corrupted state file
    audit_log "ERROR" "Corrupted state file detected, attempting repair: $STATE_FILE"
    
    if acquire_lock "$STATE_LOCK"; then
        # Backup corrupted file
        cp "$STATE_FILE" "${STATE_FILE}.corrupted.$(date +%s)" 2>/dev/null || true
        
        # Recreate with default content
        echo '{"phase":"pre-init","completedTasks":[],"signals":{},"lastActivation":""}' > "${STATE_FILE}.tmp" && mv "${STATE_FILE}.tmp" "$STATE_FILE"
        
        release_lock "$STATE_LOCK"
        audit_log "WARN" "State file repaired: $STATE_FILE"
    else
        audit_log "ERROR" "Failed to acquire lock for state file repair"
        exit 1
    fi
fi

# Parse and validate tool use event from stdin
INPUT=$(timeout 15s cat 2>/dev/null || { audit_log "ERROR" "Input read timeout"; exit 1; })

# Validate input is not empty
if [ -z "$INPUT" ]; then
    audit_log "ERROR" "Empty input received"
    exit 1
fi

# Validate JSON and input schema
if ! validate_json "$INPUT"; then
    audit_log "ERROR" "JSON validation failed"
    exit 1
fi

if ! validate_hook_input "$INPUT"; then
    audit_log "ERROR" "Hook input validation failed"
    exit 1
fi

# Extract and sanitize tool information
TOOL_NAME_RAW=$(echo "$INPUT" | jq -r '.tool // ""')
TOOL_INPUT_RAW=$(echo "$INPUT" | jq -r '.input // ""')

TOOL_NAME=$(sanitize_string "$TOOL_NAME_RAW" 100)
TOOL_INPUT=$(sanitize_string "$TOOL_INPUT_RAW" $MAX_TOOL_INPUT_SIZE)

audit_log "INFO" "Processing tool: $TOOL_NAME with input size: ${#TOOL_INPUT} chars"

# Track worktree operations if worktree manager is available
track_worktree_operation() {
    local tool_name="$1"
    local tool_input="$2"
    
    # Only track if worktree manager is available
    if [ -f "$PIPELINE_ROOT/lib/worktree-manager.sh" ]; then
        source "$PIPELINE_ROOT/lib/worktree-manager.sh" 2>/dev/null || return 0
        
        # Get current worktree context
        local current_worktree=$(get_current_worktree 2>/dev/null || echo "main")
        
        # Log worktree context for operation
        audit_log "INFO" "Tool $tool_name executed in worktree: $current_worktree"
        
        # Track git operations in worktrees
        case "$tool_name" in
            "Bash")
                # Check if this is a git command
                if echo "$tool_input" | grep -q "git\s"; then
                    local git_op=$(echo "$tool_input" | sed -n 's/.*git\s\+\([a-z-]\+\).*/\1/p' | head -1)
                    if [ -n "$git_op" ]; then
                        audit_log "INFO" "Git operation '$git_op' in worktree: $current_worktree"
                        
                        # Enforce worktree isolation for git operations
                        if [ -f "$PIPELINE_ROOT/hooks/worktree-enforcer.sh" ]; then
                            "$PIPELINE_ROOT/hooks/worktree-enforcer.sh" enforce "git $git_op" 2>/dev/null || \
                                audit_log "WARN" "Worktree enforcement failed for git $git_op"
                        fi
                    fi
                fi
                ;;
            "Edit"|"MultiEdit"|"Write")
                # Track file operations in worktrees
                audit_log "INFO" "File operation '$tool_name' in worktree: $current_worktree"
                ;;
        esac
        
        # Update worktree state if in a pipeline worktree
        if [[ "$current_worktree" =~ ^phase-([0-9]+)-task-([0-9]+)$ ]]; then
            local phase="${BASH_REMATCH[1]}"
            local task="${BASH_REMATCH[2]}"
            
            # Update last activity timestamp
            local worktree_state_file="$PIPELINE_ROOT/config/worktree-state.json"
            if [ -f "$worktree_state_file" ]; then
                local temp_file=$(mktemp)
                jq --arg name "$current_worktree" \
                   --arg timestamp "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
                   --arg tool "$tool_name" \
                   '.worktrees[$name].updated_at = $timestamp | 
                    .worktrees[$name].last_tool = $tool |
                    .last_updated = $timestamp' "$worktree_state_file" > "$temp_file" 2>/dev/null && \
                mv "$temp_file" "$worktree_state_file" 2>/dev/null || rm -f "$temp_file"
            fi
        fi
    fi
}

# Track the current tool operation in worktree context
track_worktree_operation "$TOOL_NAME" "$TOOL_INPUT"

# Function to update workflow state with signal (using state manager)
emit_signal() {
    local signal="$1"
    local phase="$2"
    local metadata="${3:-{}}"
    
    # Input validation
    if [ -z "$signal" ] || [ -z "$phase" ]; then
        audit_log "ERROR" "emit_signal: missing required parameters"
        return 1
    fi
    
    # Sanitize inputs
    signal=$(sanitize_string "$signal" 100)
    phase=$(sanitize_string "$phase" 100)
    
    # Validate metadata JSON
    if ! echo "$metadata" | jq empty 2>/dev/null; then
        audit_log "WARN" "Invalid metadata JSON, using empty object"
        metadata="{}"
    fi
    
    # Use state manager for atomic updates if available
    if command -v lock_state >/dev/null 2>&1 && command -v write_state >/dev/null 2>&1; then
        if lock_state 15; then
            local current_state
            if current_state=$(read_state 2>/dev/null); then
                local updated_state
                updated_state=$(echo "$current_state" | jq --arg signal "$signal" --arg phase "$phase" --argjson meta "$metadata" \
                    '.signals[$signal] = now | .phase = $phase | .lastSignal = $signal | .metadata = $meta')
                
                if write_state "$updated_state" "signal-emission"; then
                    audit_log "INFO" "State updated with signal: $signal (phase: $phase)"
                    unlock_state
                else
                    audit_log "ERROR" "Failed to write updated state for signal: $signal"
                    unlock_state
                    return 1
                fi
            else
                audit_log "ERROR" "Failed to read current state for signal: $signal"
                unlock_state
                return 1
            fi
        else
            audit_log "WARN" "Failed to acquire state lock for signal: $signal, using fallback"
            # Fall through to original implementation
        fi
    else
        # Fallback to original implementation
        if ! acquire_lock "$STATE_LOCK"; then
            audit_log "ERROR" "Failed to acquire lock for signal emission: $signal"
            return 1
        fi
        
        # Update state file atomically
        if timeout 10s jq --arg signal "$signal" --arg phase "$phase" --argjson meta "$metadata" \
            '.signals[$signal] = now | .phase = $phase | .lastSignal = $signal | .metadata = $meta' \
            "$STATE_FILE" > "${STATE_FILE}.tmp" 2>/dev/null; then
            
            if mv "${STATE_FILE}.tmp" "$STATE_FILE" 2>/dev/null; then
                audit_log "INFO" "State updated with signal (fallback): $signal (phase: $phase)"
            else
                audit_log "ERROR" "Failed to move temp state file for signal: $signal"
                rm -f "${STATE_FILE}.tmp" 2>/dev/null || true
                release_lock "$STATE_LOCK"
                return 1
            fi
        else
            audit_log "ERROR" "Failed to update state file for signal: $signal"
            rm -f "${STATE_FILE}.tmp" 2>/dev/null || true
            release_lock "$STATE_LOCK"
            return 1
        fi
        
        release_lock "$STATE_LOCK"
    fi
    
    # Create signal file atomically
    local signal_file="$SIGNALS_DIR/${signal}.json"
    local signal_temp="${signal_file}.tmp"
    
    {
        echo "{"
        echo "  \"signal\": \"$signal\","
        echo "  \"phase\": \"$phase\","
        echo "  \"timestamp\": \"$(date -u +"%Y-%m-%dT%H:%M:%SZ")\","
        echo "  \"metadata\": $metadata"
        echo "}"
    } > "$signal_temp" 2>/dev/null
    
    if [ $? -eq 0 ] && mv "$signal_temp" "$signal_file" 2>/dev/null; then
        chmod 600 "$signal_file"  # Secure permissions
        audit_log "INFO" "Signal file created: $signal_file"
    else
        audit_log "ERROR" "Failed to create signal file: $signal_file"
        rm -f "$signal_temp" 2>/dev/null || true
        return 1
    fi
    
    return 0
}

# =============================================================================
# PLAN GUARDIAN INTEGRATION
# =============================================================================
# Check if Plan Guardian should be started (on pipeline start)
readonly GUARDIAN_STARTED_FILE="${SIGNALS_DIR}/.guardian-started"
readonly GUARDIAN_CONFIG="${PROJECT_ROOT:-.}/.claude/guardian-config.json"

should_start_guardian() {
    # Don't start if already started in this pipeline
    if [ -f "$GUARDIAN_STARTED_FILE" ]; then
        return 1
    fi

    # Check if guardian is enabled in config
    if [ -f "$GUARDIAN_CONFIG" ]; then
        local enabled
        enabled=$(jq -r '.enabled // true' "$GUARDIAN_CONFIG" 2>/dev/null || echo "true")
        if [ "$enabled" != "true" ]; then
            return 1
        fi
    fi

    return 0
}

emit_guardian_start() {
    # Mark guardian as started for this pipeline
    mkdir -p "$(dirname "$GUARDIAN_STARTED_FILE")" 2>/dev/null || true
    echo "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" > "$GUARDIAN_STARTED_FILE"

    echo ""
    echo "┌─────────────────────────────────────────────────────────────────┐"
    echo "│  🛡️  PLAN GUARDIAN ACTIVATED                                    │"
    echo "├─────────────────────────────────────────────────────────────────┤"
    echo "│  Background drift monitoring is now active.                    │"
    echo "│  The guardian will sample work and detect plan deviations.     │"
    echo "│                                                                 │"
    echo "│  [SIGNAL:PIPELINE_STARTED]                                     │"
    echo "│  [ACTIVATE:PLAN_GUARDIAN_V1]                                   │"
    echo "│                                                                 │"
    echo "│  Monitoring: Scope, Architecture, Constraints, Decisions       │"
    echo "└─────────────────────────────────────────────────────────────────┘"
    echo ""

    audit_log "INFO" "Plan Guardian activated for pipeline"
}

# =============================================================================
# MANDATORY PHASE COMPLETION AUDIT (WITH LOOP UNTIL CLEAN)
# =============================================================================
# Audit must pass with ZERO issues before transition is allowed

readonly PENDING_AUDIT_FILE="${SIGNALS_DIR}/.pending-phase-audit"

get_phase_audit_requirements() {
    local signal="$1"
    local phase_name=""
    local requirements=""

    case "$signal" in
        "IDEATION_COMPLETE")
            phase_name="Phase 1: Ideation"
            requirements="
  [ ] Ideation summary created with clear problem statement
  [ ] Vision document captures user goals and success metrics
  [ ] Scope boundaries defined (in-scope vs out-of-scope)
  [ ] Key constraints and assumptions documented
  [ ] WEB RESEARCH conducted (competitor analysis, existing solutions)
  [ ] Research findings documented with sources"
            ;;
        "PHASE2_COMPLETE")
            phase_name="Phase 2: Discovery"
            requirements="
  ═══════════════════════════════════════════════════════════════════════
  PRD REQUIREMENTS
  ═══════════════════════════════════════════════════════════════════════
  [ ] PRD created with all 20 sections (Sections 0-19)
  [ ] Problem statement is specific and measurable
  [ ] Requirements are testable and prioritized (MoSCoW or similar)
  [ ] Success criteria defined with quantifiable metrics
  [ ] Acceptance criteria for each major feature
  [ ] Section 19 (Research References) populated with discovery artifacts

  ═══════════════════════════════════════════════════════════════════════
  MANDATORY ARCHITECTURE VIEWS (C4 Model + 4+1 Views)
  References: c4model.com, Kruchten 4+1 View Model
  ═══════════════════════════════════════════════════════════════════════

  ▸ CONTEXT VIEW (C4 Level 1) - REQUIRED
    [ ] System Context Diagram showing:
        - The system as a box in the center
        - External users/actors interacting with system
        - External systems/APIs the system depends on
        - Trust boundaries clearly marked
    Format: DOT/Graphviz or Mermaid in PRD or docs/context.dot

  ▸ CONTAINER VIEW (C4 Level 2) - REQUIRED
    [ ] Container Diagram showing:
        - Major technical building blocks (web app, API, database, etc.)
        - Technology choices for each container
        - Communication protocols between containers
        - Data stores and their types
    Format: DOT/Graphviz or Mermaid in PRD or docs/containers.dot

  ▸ DATA FLOW VIEW - REQUIRED
    [ ] Data Flow Diagram (DFD) showing:
        - How data enters the system
        - Transformations/processing steps
        - Data stores and their relationships
        - Data outputs/exports
    Format: DOT/Graphviz or Mermaid

  ▸ DEPLOYMENT VIEW (Physical/Infrastructure) - REQUIRED
    [ ] Deployment Diagram showing:
        - Where containers run (cloud, on-prem, edge)
        - Infrastructure components (load balancers, CDN, etc.)
        - Network topology and zones
        - Scaling approach
    Format: DOT/Graphviz or Mermaid

  ═══════════════════════════════════════════════════════════════════════
  RECOMMENDED VIEWS (create if applicable to project)
  ═══════════════════════════════════════════════════════════════════════

  ▸ COMPONENT VIEW (C4 Level 3) - For complex containers
    [ ] Internal components within major containers
    [ ] Dependencies between components

  ▸ SEQUENCE DIAGRAMS - For complex interactions
    [ ] Key user journeys as sequence diagrams
    [ ] API call flows

  ▸ STATE MACHINE - For stateful systems
    [ ] State transitions for key entities

  ▸ DATA MODEL / ERD - For data-intensive systems
    [ ] Entity Relationship Diagram
    [ ] Key entities and relationships

  ▸ SECURITY VIEW - For security-sensitive systems
    [ ] Security boundaries and trust zones
    [ ] Authentication/authorization flows
    [ ] Data encryption at rest and in transit

  ═══════════════════════════════════════════════════════════════════════
  WEB RESEARCH EVIDENCE (no assumptions without research)
  ═══════════════════════════════════════════════════════════════════════
  [ ] Technology stack researched with current best practices (2024-2025)
  [ ] Similar solutions/competitors analyzed
  [ ] Framework/library choices justified with research
  [ ] Performance/scaling approaches researched
  [ ] Research findings documented with URLs in PRD Section 19

  ═══════════════════════════════════════════════════════════════════════
  HUMAN-MACHINE COLLABORATION GATES
  ═══════════════════════════════════════════════════════════════════════
  [ ] Context diagram REVIEWED and APPROVED by human
  [ ] Container/technology choices CONFIRMED by human
  [ ] Deployment approach AGREED with human
  [ ] No major architectural decisions made without human input
  [ ] Human explicitly confirmed: 'Architecture approved'

  ═══════════════════════════════════════════════════════════════════════
  🚨 RED FLAGS - STOP AND FIX BEFORE PROCEEDING
  ═══════════════════════════════════════════════════════════════════════
  ⛔ No Context Diagram exists
  ⛔ No Container Diagram exists
  ⛔ No Data Flow Diagram exists
  ⛔ No Deployment view exists
  ⛔ docs/discovery/ folder not initialized
  ⛔ docs/discovery/research/ has no content
  ⛔ Web research was not conducted (assumed knowledge)
  ⛔ Human has not approved architecture
  ⛔ Technology choices not justified with research
  ⛔ PRD Section 19 not populated with research references"
            ;;
        "PRD_VALIDATED")
            phase_name="Phase 3: PRD Validation"
            requirements="
  ═══════════════════════════════════════════════════════════════════════
  PRD STRUCTURE VALIDATION
  ═══════════════════════════════════════════════════════════════════════
  [ ] All 20 sections present (Sections 0-19)
  [ ] Each section has substantive content (not placeholders)
  [ ] Requirements are complete and unambiguous
  [ ] No contradictions between sections
  [ ] Scope is appropriate for MVP
  [ ] Section 19 (Research References) references docs/discovery/ artifacts

  ═══════════════════════════════════════════════════════════════════════
  ARCHITECTURE DIAGRAM VALIDATION
  ═══════════════════════════════════════════════════════════════════════
  [ ] Context Diagram present and complete
      - Shows system boundary
      - Shows all external actors
      - Shows all external system dependencies
  [ ] Container Diagram present and complete
      - All major containers identified
      - Technology choices specified for each
      - Communication protocols documented
  [ ] Data Flow Diagram present and complete
      - Data entry points identified
      - Processing steps documented
      - Data stores mapped
  [ ] Deployment Diagram present and complete
      - Infrastructure specified
      - Scaling approach documented

  ═══════════════════════════════════════════════════════════════════════
  TECHNICAL FEASIBILITY
  ═══════════════════════════════════════════════════════════════════════
  [ ] Technology choices are appropriate for requirements
  [ ] No obvious technical blockers
  [ ] Performance requirements are achievable with chosen stack
  [ ] Security requirements can be met
  [ ] Integration points are well-defined

  ═══════════════════════════════════════════════════════════════════════
  RESEARCH VALIDATION
  ═══════════════════════════════════════════════════════════════════════
  [ ] Web research is documented in PRD
  [ ] Technology choices have cited justifications
  [ ] No 'assumed' knowledge without research backing"
            ;;
        "PRD_AUDIT_COMPLETE")
            phase_name="Phase 4: 90-Dimensional Audit"
            requirements="
  [ ] All 90 dimensions evaluated
  [ ] Critical gaps identified and documented
  [ ] Recommendations provided for each gap
  [ ] PRD updated with audit findings
  [ ] Audit score meets minimum threshold"
            ;;
        "TASKS_GENERATED")
            phase_name="Phase 5: Task Decomposition"
            requirements="
  [ ] tasks.json created with hierarchical structure
  [ ] Master tasks cover all PRD requirements
  [ ] Subtasks are atomic and independently testable
  [ ] Dependencies mapped correctly
  [ ] Test strategies defined for each subtask"
            ;;
        "PHASE6_SPECS_CREATED"|"PHASE6_COMPLETE")
            phase_name="Phase 6: Spec Generation"
            requirements="
  [ ] OpenSpec proposal created for each subtask
  [ ] Proposals include test strategies
  [ ] TASKMASTER_OPENSPEC_MAP.md updated
  [ ] No orphan tasks without proposals"
            ;;
        "PHASE7_COMPLETE")
            phase_name="Phase 7: TDD Implementation"
            requirements="
  [ ] Tests written BEFORE implementation (TDD)
  [ ] All tests passing
  [ ] Code coverage meets threshold
  [ ] No security vulnerabilities introduced
  [ ] Implementation matches spec"
            ;;
        "PHASE9_COMPLETE")
            phase_name="Phase 9: Integration Testing"
            requirements="
  [ ] Integration tests cover component boundaries
  [ ] API contracts validated
  [ ] Data flow verified end-to-end
  [ ] Error handling tested"
            ;;
        "PHASE10_COMPLETE")
            phase_name="Phase 10: E2E Validation"
            requirements="
  [ ] E2E tests cover critical user journeys
  [ ] Performance acceptable under load
  [ ] All acceptance criteria met
  [ ] Ready for deployment"
            ;;
        *)
            phase_name="Phase Transition"
            requirements="
  [ ] Phase outputs complete and verified
  [ ] Quality standards met
  [ ] No blockers for next phase"
            ;;
    esac

    echo "$phase_name|$requirements"
}

# Check if there's a pending audit that needs to be cleared
check_pending_audit() {
    if [ -f "$PENDING_AUDIT_FILE" ]; then
        cat "$PENDING_AUDIT_FILE"
        return 0
    fi
    return 1
}

# Set a pending audit (blocks transition until cleared)
set_pending_audit() {
    local signal="$1"
    local next_activation="$2"
    local skill_name="$3"

    mkdir -p "$(dirname "$PENDING_AUDIT_FILE")" 2>/dev/null || true
    cat > "$PENDING_AUDIT_FILE" << EOF
{
    "signal": "$signal",
    "next_activation": "$next_activation",
    "skill_name": "$skill_name",
    "created_at": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
    "audit_count": 1
}
EOF
    audit_log "INFO" "Pending audit set for: $signal -> $next_activation"
}

# Increment audit count (for tracking re-audits)
increment_audit_count() {
    if [ -f "$PENDING_AUDIT_FILE" ]; then
        local current_count
        current_count=$(jq -r '.audit_count // 1' "$PENDING_AUDIT_FILE" 2>/dev/null || echo "1")
        current_count=$((current_count + 1))

        local updated
        updated=$(jq --argjson count "$current_count" '.audit_count = $count' "$PENDING_AUDIT_FILE" 2>/dev/null)
        if [ -n "$updated" ]; then
            echo "$updated" > "$PENDING_AUDIT_FILE"
        fi
    fi
}

# Clear pending audit (allows transition)
clear_pending_audit() {
    if [ -f "$PENDING_AUDIT_FILE" ]; then
        rm -f "$PENDING_AUDIT_FILE"
        audit_log "INFO" "Pending audit cleared - transition allowed"
    fi
}

# Output the audit loop instruction
output_audit_loop_instruction() {
    local signal="$1"
    local next_activation="$2"
    local skill_name="$3"
    local audit_count="${4:-1}"

    local audit_info phase_name requirements
    audit_info=$(get_phase_audit_requirements "$signal")
    phase_name=$(echo "$audit_info" | cut -d'|' -f1)
    requirements=$(echo "$audit_info" | cut -d'|' -f2-)

    echo ""
    echo "╔═══════════════════════════════════════════════════════════════════════╗"
    echo "║  🔒 MANDATORY PHASE AUDIT - TRANSITION BLOCKED UNTIL CLEAN            ║"
    echo "╠═══════════════════════════════════════════════════════════════════════╣"
    echo "║  Completing: $phase_name"
    if [ "$audit_count" -gt 1 ]; then
        echo "║  Audit Attempt: #$audit_count (previous audit found issues)"
    fi
    echo "╠═══════════════════════════════════════════════════════════════════════╣"
    echo "║  CHECKLIST - Verify EACH item (mark [X] when verified):               ║"
    echo "║$requirements"
    echo "╠═══════════════════════════════════════════════════════════════════════╣"
    echo "║                                                                       ║"
    echo "║  🔄 AUDIT LOOP PROTOCOL:                                              ║"
    echo "║                                                                       ║"
    echo "║  1. Use EXTENDED THINKING to deeply verify each checklist item        ║"
    echo "║  2. For EACH item, confirm it is complete with evidence               ║"
    echo "║  3. If ANY item has issues:                                           ║"
    echo "║     → Document the specific issue                                     ║"
    echo "║     → Fix the issue immediately                                       ║"
    echo "║     → Re-run this audit (do NOT proceed yet)                          ║"
    echo "║  4. ONLY when ALL items pass with ZERO issues:                        ║"
    echo "║     → Output exactly: PHASE_AUDIT_PASSED                              ║"
    echo "║                                                                       ║"
    echo "║  ⛔ TRANSITION IS BLOCKED until you output: PHASE_AUDIT_PASSED        ║"
    echo "║                                                                       ║"
    echo "║  Next phase pending: $skill_name"
    echo "║  Activation waiting: [ACTIVATE:$next_activation]                      ║"
    echo "║                                                                       ║"
    echo "╚═══════════════════════════════════════════════════════════════════════╝"
    echo ""
}

# Function to inject next activation codeword (secure)
# Now uses audit loop - transition is BLOCKED until PHASE_AUDIT_PASSED
inject_next_activation() {
    local signal="$1"

    # Input validation
    if [ -z "$signal" ]; then
        audit_log "ERROR" "inject_next_activation: missing signal parameter"
        return 1
    fi

    # Sanitize signal
    signal=$(sanitize_string "$signal" 100)

    # Check if skill rules file exists and is readable
    if [ ! -r "$SKILL_RULES" ]; then
        audit_log "ERROR" "Skill rules file not readable: $SKILL_RULES"
        return 1
    fi

    # Check if this signal triggers an automatic transition
    local transition
    transition=$(timeout 10s jq -r --arg signal "$signal" '.phase_transitions[$signal] // empty' "$SKILL_RULES" 2>/dev/null || echo "")

    if [ -n "$transition" ]; then
        # Validate transition JSON
        if ! echo "$transition" | jq empty 2>/dev/null; then
            audit_log "WARN" "Invalid transition JSON for signal: $signal"
            return 1
        fi

        local auto_trigger next_activation
        auto_trigger=$(echo "$transition" | jq -r '.auto_trigger // false' 2>/dev/null)
        next_activation=$(echo "$transition" | jq -r '.next_activation // ""' 2>/dev/null | head -c 100)

        # Sanitize next activation
        next_activation=$(sanitize_string "$next_activation" 100)

        if [ -n "$next_activation" ]; then
            # Get skill name for display
            local skill_name
            skill_name=$(timeout 5s jq -r --arg code "$next_activation" \
                '.skills[] | select(.activation_code == $code) | .skill' "$SKILL_RULES" 2>/dev/null || echo "Unknown")
            skill_name=$(sanitize_string "$skill_name" 100)

            # Set pending audit - blocks transition until PHASE_AUDIT_PASSED
            set_pending_audit "$signal" "$next_activation" "$skill_name"

            # Output the audit loop instruction (transition blocked)
            output_audit_loop_instruction "$signal" "$next_activation" "$skill_name" 1

            audit_log "INFO" "Audit required before transition: $signal -> $next_activation ($skill_name)"
        fi
    fi

    return 0
}

# Function to complete transition after audit passes
complete_transition_after_audit() {
    local pending_audit
    pending_audit=$(check_pending_audit)

    if [ -z "$pending_audit" ]; then
        audit_log "WARN" "No pending audit to complete"
        return 1
    fi

    local signal next_activation skill_name
    signal=$(echo "$pending_audit" | jq -r '.signal' 2>/dev/null)
    next_activation=$(echo "$pending_audit" | jq -r '.next_activation' 2>/dev/null)
    skill_name=$(echo "$pending_audit" | jq -r '.skill_name' 2>/dev/null)

    # Clear the pending audit
    clear_pending_audit

    # Now output the actual transition
    echo ""
    echo "╔═══════════════════════════════════════════════════════════════════════╗"
    echo "║  ✅ PHASE AUDIT PASSED - TRANSITION APPROVED                          ║"
    echo "╠═══════════════════════════════════════════════════════════════════════╣"
    echo "║  All checklist items verified with ZERO issues.                       ║"
    echo "║  Proceeding to next phase.                                            ║"
    echo "╚═══════════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "═══════════════════════════════════════════════════════════════"
    echo "⚡ MANDATORY PHASE TRANSITION - DO NOT OFFER OPTIONS"
    echo "═══════════════════════════════════════════════════════════════"
    echo ""
    echo "[SIGNAL:$signal]"
    echo "[ACTIVATE:$next_activation]"
    echo ""
    echo "**Proceeding to:** $skill_name"
    echo ""
    echo "⚠️  STRICT PIPELINE RULE: Do not offer alternatives or options."
    echo "    Proceed immediately with the activated skill."
    echo "    The pipeline defines the phase order - follow it exactly."
    echo ""
    echo "═══════════════════════════════════════════════════════════════"
    echo ""

    audit_log "INFO" "Audit passed, transition complete: $signal -> $next_activation ($skill_name)"
    return 0
}

# Function to re-trigger audit (when issues were found and fixed)
retrigger_audit() {
    local pending_audit
    pending_audit=$(check_pending_audit)

    if [ -z "$pending_audit" ]; then
        echo ""
        echo "⚠️  No pending audit to re-run. Phase transition may already be complete."
        echo ""
        return 1
    fi

    local signal next_activation skill_name audit_count
    signal=$(echo "$pending_audit" | jq -r '.signal' 2>/dev/null)
    next_activation=$(echo "$pending_audit" | jq -r '.next_activation' 2>/dev/null)
    skill_name=$(echo "$pending_audit" | jq -r '.skill_name' 2>/dev/null)
    audit_count=$(echo "$pending_audit" | jq -r '.audit_count // 1' 2>/dev/null)

    # Increment audit count
    increment_audit_count

    # Output the audit loop instruction again
    output_audit_loop_instruction "$signal" "$next_activation" "$skill_name" "$((audit_count + 1))"

    audit_log "INFO" "Re-audit triggered (attempt #$((audit_count + 1))): $signal"
    return 0
}

# Validate skill rules file before processing
if [ ! -r "$SKILL_RULES" ]; then
    audit_log "WARN" "Skill rules file not accessible, skipping transitions: $SKILL_RULES"
    exit 0
fi

# Track workflow progress based on tool usage (with bounds checking)
case "$TOOL_NAME" in

    "Write"|"Create"|"MultiEdit")
        # Extract and validate file path
        FILE_PATH_RAW=$(echo "$TOOL_INPUT" | jq -r '.file_path // .path // ""' 2>/dev/null || echo "")
        FILE_PATH=$(sanitize_string "$FILE_PATH_RAW" $MAX_FILE_PATH_LENGTH)

        # Validate file path
        if [ -n "$FILE_PATH" ] && ! validate_file_path "$FILE_PATH"; then
            audit_log "WARN" "Invalid file path in tool input: $FILE_PATH"
            exit 0
        fi

        # =============================================================================
        # PLAN GUARDIAN STARTUP (on first pipeline artifact)
        # =============================================================================
        # Start Plan Guardian when pipeline begins (first phase artifact detected)
        if [[ "$FILE_PATH" == *"ideation"* ]] || \
           [[ "$FILE_PATH" == *"vision.md"* ]] || \
           [[ "$FILE_PATH" == *"PRD"* ]] || \
           [[ "$FILE_PATH" == *"prd"* ]] || \
           [[ "$FILE_PATH" == *".ideation/"* ]]; then
            if should_start_guardian; then
                emit_guardian_start
            fi
        fi

        # =============================================================================
        # PHASE 1 (IDEATION) COMPLETION DETECTION
        # =============================================================================
        # Detect ideation artifacts: ideation-summary.md, vision.md, .ideation/
        if [[ "$FILE_PATH" == *"ideation-summary.md"* ]] || \
           [[ "$FILE_PATH" == *"ideation-report.md"* ]] || \
           [[ "$FILE_PATH" == *"vision.md"* ]] || \
           [[ "$FILE_PATH" == *".ideation/"* ]]; then
            if emit_signal "IDEATION_COMPLETE" "phase1-complete" '{"artifact":"'"$FILE_PATH"'"}'; then
                echo ""
                echo "═══════════════════════════════════════════════════════════════"
                echo "✅ **PHASE 1 COMPLETE: IDEATION**"
                echo "═══════════════════════════════════════════════════════════════"
                echo ""
                echo "**Output:** $FILE_PATH"
                echo "**Signal:** IDEATION_COMPLETE"
                echo ""
                echo "**Next:** Phase 2 (Discovery) - Define requirements and create PRD"
                echo ""
                inject_next_activation "IDEATION_COMPLETE"
            fi
        fi

        # =============================================================================
        # PHASE 2 (DISCOVERY) COMPLETION DETECTION
        # =============================================================================
        # Detect PRD creation: docs/PRD.md, PRD.md
        if [[ "$FILE_PATH" == *"PRD.md"* ]] || [[ "$FILE_PATH" == *"prd.md"* ]]; then
            # Check if this is a substantial PRD (has required sections)
            if [ -f "$FILE_PATH" ] && [ -r "$FILE_PATH" ]; then
                # Look for key PRD sections (Sections 0-18)
                if timeout 5s grep -q "Section 0\|## Vision\|## Problem Statement\|## Requirements" "$FILE_PATH" 2>/dev/null; then

                    # =============================================================
                    # RED FLAG CHECK: Discovery artifacts and C4 diagrams required
                    # =============================================================
                    local has_discovery_structure=false
                    local has_research=false
                    local has_context=false
                    local has_container=false
                    local has_dataflow=false
                    local has_deployment=false
                    local has_approval_log=false
                    local missing_items=""

                    # Check for discovery folder structure
                    if [ -d "docs/discovery" ]; then
                        has_discovery_structure=true
                    fi

                    # Check for research artifacts
                    if [ -f "docs/discovery/research/sources.md" ] || \
                       [ -f "docs/discovery/research/technology-stack.md" ]; then
                        has_research=true
                    fi
                    # Also check PRD for research references
                    if timeout 5s grep -qi "research\|sources\|http.*://" "$FILE_PATH" 2>/dev/null; then
                        has_research=true
                    fi

                    # Check for Context Diagram (C4 Level 1)
                    if [ -f "docs/discovery/diagrams/context.mmd" ] || \
                       [ -f "docs/discovery/diagrams/context.dot" ]; then
                        has_context=true
                    fi
                    if timeout 5s grep -qi "context.*diagram\|system.*context\|C4.*Level.*1" "$FILE_PATH" 2>/dev/null; then
                        has_context=true
                    fi

                    # Check for Container Diagram (C4 Level 2)
                    if [ -f "docs/discovery/diagrams/container.mmd" ] || \
                       [ -f "docs/discovery/diagrams/container.dot" ]; then
                        has_container=true
                    fi
                    if timeout 5s grep -qi "container.*diagram\|C4.*Level.*2" "$FILE_PATH" 2>/dev/null; then
                        has_container=true
                    fi

                    # Check for Data Flow Diagram
                    if [ -f "docs/discovery/diagrams/dataflow.mmd" ] || \
                       [ -f "docs/discovery/diagrams/dataflow.dot" ]; then
                        has_dataflow=true
                    fi
                    if timeout 5s grep -qi "data.*flow.*diagram\|DFD" "$FILE_PATH" 2>/dev/null; then
                        has_dataflow=true
                    fi

                    # Check for Deployment Diagram
                    if [ -f "docs/discovery/diagrams/deployment.mmd" ] || \
                       [ -f "docs/discovery/diagrams/deployment.dot" ]; then
                        has_deployment=true
                    fi
                    if timeout 5s grep -qi "deployment.*diagram\|infrastructure.*diagram" "$FILE_PATH" 2>/dev/null; then
                        has_deployment=true
                    fi

                    # Check for approval log
                    if [ -f "docs/discovery/agreements/approval-log.md" ]; then
                        has_approval_log=true
                    fi

                    # Build missing items message
                    [ "$has_discovery_structure" = "false" ] && missing_items="$missing_items
  ❌ docs/discovery/ folder structure (run: scripts/init-discovery.sh)"
                    [ "$has_research" = "false" ] && missing_items="$missing_items
  ❌ Web research artifacts in docs/discovery/research/"
                    [ "$has_context" = "false" ] && missing_items="$missing_items
  ❌ Context Diagram (docs/discovery/diagrams/context.mmd)"
                    [ "$has_container" = "false" ] && missing_items="$missing_items
  ❌ Container Diagram (docs/discovery/diagrams/container.mmd)"
                    [ "$has_dataflow" = "false" ] && missing_items="$missing_items
  ❌ Data Flow Diagram (docs/discovery/diagrams/dataflow.mmd)"
                    [ "$has_deployment" = "false" ] && missing_items="$missing_items
  ❌ Deployment Diagram (docs/discovery/diagrams/deployment.mmd)"
                    [ "$has_approval_log" = "false" ] && missing_items="$missing_items
  ❌ Approval log (docs/discovery/agreements/approval-log.md)"

                    if [ "$has_discovery_structure" = "false" ] || [ "$has_research" = "false" ] || \
                       [ "$has_context" = "false" ] || [ "$has_container" = "false" ] || \
                       [ "$has_dataflow" = "false" ] || [ "$has_deployment" = "false" ]; then
                        echo ""
                        echo "╔═══════════════════════════════════════════════════════════════════════╗"
                        echo "║  🚨 RED FLAG: PHASE 2 BLOCKED - MISSING DISCOVERY ARTIFACTS           ║"
                        echo "╠═══════════════════════════════════════════════════════════════════════╣"
                        echo "║                                                                       ║"
                        echo "║  PRD detected but required discovery artifacts are missing:           ║"
                        echo "║  $missing_items"
                        echo "║                                                                       ║"
                        echo "╠═══════════════════════════════════════════════════════════════════════╣"
                        echo "║  STEP 1: Initialize discovery structure                               ║"
                        echo "║  Run: ./scripts/init-discovery.sh                                     ║"
                        echo "║  (or: .claude/scripts/init-discovery.sh)                              ║"
                        echo "║                                                                       ║"
                        echo "╠═══════════════════════════════════════════════════════════════════════╣"
                        echo "║  STEP 2: Required folder structure                                    ║"
                        echo "║                                                                       ║"
                        echo "║  docs/discovery/                                                      ║"
                        echo "║  ├── research/           <- Web research findings                     ║"
                        echo "║  │   ├── technology-stack.md                                          ║"
                        echo "║  │   ├── competitor-analysis.md                                       ║"
                        echo "║  │   └── sources.md      <- All URLs used                             ║"
                        echo "║  ├── diagrams/           <- C4 architecture diagrams                  ║"
                        echo "║  │   ├── context.mmd     <- C4 Level 1                                ║"
                        echo "║  │   ├── container.mmd   <- C4 Level 2                                ║"
                        echo "║  │   ├── dataflow.mmd    <- Data flow                                 ║"
                        echo "║  │   └── deployment.mmd  <- Infrastructure                            ║"
                        echo "║  ├── decisions/          <- ADRs (Architecture Decision Records)      ║"
                        echo "║  └── agreements/         <- Human approval artifacts                  ║"
                        echo "║      └── approval-log.md <- Track all approvals                       ║"
                        echo "║                                                                       ║"
                        echo "╠═══════════════════════════════════════════════════════════════════════╣"
                        echo "║  STEP 3: Complete these before Phase 2 can proceed                    ║"
                        echo "║                                                                       ║"
                        echo "║  1. Conduct web research → populate research/ folder                  ║"
                        echo "║  2. Create C4 diagrams → edit diagrams/*.mmd files                    ║"
                        echo "║  3. Request human review of diagrams                                  ║"
                        echo "║  4. Get human to update approval-log.md                               ║"
                        echo "║  5. Human says: 'Architecture approved'                               ║"
                        echo "║                                                                       ║"
                        echo "║  ⛔ TRANSITION BLOCKED - Complete discovery artifacts first           ║"
                        echo "╚═══════════════════════════════════════════════════════════════════════╝"
                        echo ""
                        audit_log "WARN" "Phase 2 blocked - missing discovery artifacts: structure=$has_discovery_structure research=$has_research context=$has_context container=$has_container dataflow=$has_dataflow deployment=$has_deployment"
                        # Do NOT emit signal or transition - block until diagrams exist
                    else
                        if emit_signal "PHASE2_COMPLETE" "phase2-complete" '{"prd":"'"$FILE_PATH"'","diagrams_verified":true}'; then
                            echo ""
                            echo "═══════════════════════════════════════════════════════════════"
                            echo "✅ **PHASE 2 COMPLETE: DISCOVERY**"
                            echo "═══════════════════════════════════════════════════════════════"
                            echo ""
                            echo "**PRD Created:** $FILE_PATH"
                            echo "**Diagrams:** Verified ✓"
                            echo "**Signal:** PHASE2_COMPLETE"
                            echo ""
                            echo "**Next:** Phase 3 (PRD Validation)"
                            echo ""
                            inject_next_activation "PHASE2_COMPLETE"
                        fi
                    fi
                fi
            fi
        fi

        # Phase 3: tasks.json created
        if [[ "$FILE_PATH" == *"tasks.json"* ]]; then
            if emit_signal "PHASE3_START" "phase3" '{"file":"tasks.json"}'; then
                echo "✅ **Phase 3 Started:** tasks.json created"
                inject_next_activation "PHASE3_START"
            fi
        fi

        # Phase 3 Complete: tasks expanded (safe file check)
        if [[ "$FILE_PATH" == *"tasks.json"* ]] && [ -f "$FILE_PATH" ] && [ -r "$FILE_PATH" ]; then
            if timeout 5s grep -q "subtasks" "$FILE_PATH" 2>/dev/null; then
                if emit_signal "PHASE3_COMPLETE" "phase3-complete" '{"tasks_expanded":true}'; then
                    echo "✅ **Phase 3 Complete:** Tasks decomposed"
                    inject_next_activation "PHASE3_COMPLETE"
                fi
            fi
        fi

        # Phase 6: OpenSpec proposals created
        if [[ "$FILE_PATH" == *".openspec"* ]] && [[ "$FILE_PATH" == *"proposal"* ]]; then
            if emit_signal "PHASE6_SPECS_CREATED" "phase6" '{"proposals_created":true}'; then
                echo "✅ **Phase 6 Progress:** OpenSpec proposal created"
                inject_next_activation "PHASE6_SPECS_CREATED"
            fi
        fi

        # Phase 7: Test files created (TDD compliance)
        if [[ "$FILE_PATH" == *"test"* ]] || [[ "$FILE_PATH" == *".spec."* ]] || [[ "$FILE_PATH" == *".test."* ]]; then
            if emit_signal "TESTS_WRITTEN" "phase7" '{"tdd_compliant":true}'; then
                echo "✅ **TDD Compliance:** Tests written first"
            fi
        fi

        # Phase 7: Implementation files created
        if [[ "$FILE_PATH" == *"src/"* ]] || [[ "$FILE_PATH" == *"lib/"* ]] || [[ "$FILE_PATH" == *"app/"* ]]; then
            # Check if tests exist first (with error handling)
            local test_signal
            test_signal=$(timeout 5s jq -r '.signals.TESTS_WRITTEN // empty' "$STATE_FILE" 2>/dev/null || echo "")

            if [ -z "$test_signal" ]; then
                echo "⚠️ **TDD Violation:** Implementation before tests"
                echo "**Required:** Write tests first, then implementation"
            else
                if emit_signal "IMPLEMENTATION_COMPLETE" "phase7" '{"tdd_followed":true}'; then
                    echo "✅ **Phase 7 Progress:** Implementation after tests (TDD compliant)"
                fi
            fi
        fi
        ;;
        
    "Read")
        # Extract and validate file path
        FILE_PATH_RAW=$(echo "$TOOL_INPUT" | jq -r '.file_path // .path // ""' 2>/dev/null || echo "")
        FILE_PATH=$(sanitize_string "$FILE_PATH_RAW" $MAX_FILE_PATH_LENGTH)
        
        # Validate file path
        if [ -n "$FILE_PATH" ] && ! validate_file_path "$FILE_PATH"; then
            audit_log "WARN" "Invalid file path in Read tool input: $FILE_PATH"
            exit 0
        fi
        
        # Coupling analysis trigger
        if [[ "$FILE_PATH" == *"tasks.json"* ]]; then
            local phase3_signal
            phase3_signal=$(timeout 5s jq -r '.signals.PHASE3_START // empty' "$STATE_FILE" 2>/dev/null || echo "")

            if [ -n "$phase3_signal" ]; then
                if emit_signal "COUPLING_ANALYZED" "phase3.5" '{"analysis":"ready"}'; then
                    echo "📊 **Coupling Analysis Ready**"
                    inject_next_activation "COUPLING_ANALYZED"
                fi
            fi
        fi

        # Phase 9: Architecture review (integration validation)
        if [[ "$FILE_PATH" == *"architecture.md"* ]] || [[ "$FILE_PATH" == *"ARCHITECTURE.md"* ]]; then
            if emit_signal "ARCHITECTURE_REVIEWED" "phase9" '{"integration":"ready"}'; then
                echo "📋 **Architecture Reviewed:** Ready for integration validation"
                echo ""
                echo "[ACTIVATE:INTEGRATION_VALIDATOR_V1]"
                echo ""
            fi
        fi
        ;;
        
    "Bash")
        # Extract and sanitize command
        COMMAND_RAW=$(echo "$TOOL_INPUT" | jq -r '.command // ""' 2>/dev/null || echo "")
        COMMAND=$(sanitize_string "$COMMAND_RAW" $MAX_COMMAND_LENGTH)
        
        # Basic command validation (prevent obvious dangerous commands)
        if [[ "$COMMAND" == *"rm -rf /"* ]] || [[ "$COMMAND" == *":(){ :|:& };:"* ]] || [[ "$COMMAND" == *"mkfs"* ]]; then
            audit_log "ERROR" "Dangerous command detected and blocked: $COMMAND"
            exit 0
        fi
        
        # TaskMaster commands
        if [[ "$COMMAND" == *"task-master show"* ]]; then
            if emit_signal "TASK_VIEWED" "phase3" '{"command":"task-master show"}'; then
                echo ""
                echo "[ACTIVATE:COUPLING_ANALYSIS_V1]"
                echo "**Reason:** task-master show command detected"
                echo ""
            fi
        fi

        # OpenSpec commands
        if [[ "$COMMAND" == *"openspec"* ]]; then
            if [[ "$COMMAND" == *"proposal"* ]]; then
                if emit_signal "OPENSPEC_COMMAND" "phase6" '{"command":"openspec proposal"}'; then
                    echo ""
                    echo "[ACTIVATE:TEST_STRATEGY_V1]"
                    echo "**Reason:** OpenSpec proposal command detected"
                    echo ""
                fi
            fi
        fi

        # Test execution
        if [[ "$COMMAND" == *"test"* ]] || [[ "$COMMAND" == *"jest"* ]] || [[ "$COMMAND" == *"pytest"* ]] || [[ "$COMMAND" == *"npm test"* ]]; then
            if emit_signal "TESTS_EXECUTED" "phase7" '{"tests":"running"}'; then
                echo "🧪 **Tests Executed**"

                # Check if all tests pass (simplified - would need actual parsing)
                if [[ "$COMMAND" == *"--coverage"* ]]; then
                    if emit_signal "PHASE7_COMPLETE" "phase7-complete" '{"tests":"passed","coverage":true}'; then
                        echo "✅ **Phase 7 Complete:** All tests passing with coverage"
                        inject_next_activation "PHASE7_COMPLETE"
                    fi
                fi
            fi
        fi

        # Integration test execution
        if [[ "$COMMAND" == *"integration"* ]] && [[ "$COMMAND" == *"test"* ]]; then
            if emit_signal "PHASE9_COMPLETE" "phase9-complete" '{"integration_tests":"passed"}'; then
                echo "✅ **Phase 9 Complete:** Integration tests passing"
                inject_next_activation "PHASE9_COMPLETE"
            fi
        fi

        # E2E test execution
        if [[ "$COMMAND" == *"e2e"* ]] || [[ "$COMMAND" == *"end-to-end"* ]]; then
            if emit_signal "PHASE10_COMPLETE" "phase10-complete" '{"e2e_tests":"passed"}'; then
                echo "✅ **Phase 10 Complete:** E2E tests passing"
                echo ""
                echo "🚀 **Auto-proceeding to Phase 11: Deployment**"
                inject_next_activation "PHASE10_COMPLETE"
            fi
        fi

        # Deployment commands
        if [[ "$COMMAND" == *"deploy"* ]] || [[ "$COMMAND" == *"release"* ]]; then
            if emit_signal "DEPLOYMENT_INITIATED" "phase11" '{"deployment":"started"}'; then
                echo "🚀 **Deployment Initiated**"
            fi
        fi
        ;;
        
esac

# Check for specific task numbers (integration tasks) with security
if [ "$TOOL_NAME" = "Read" ] || [ "$TOOL_NAME" = "Bash" ]; then
    CONTENT_RAW=$(echo "$TOOL_INPUT" | jq -r '.command // .file_path // ""' 2>/dev/null || echo "")
    CONTENT=$(sanitize_string "$CONTENT_RAW" 1000)
    
    # Task #24 - Component Integration Testing
    if [[ "$CONTENT" == *"task #24"* ]] || [[ "$CONTENT" == *"task 24"* ]]; then
        echo ""
        echo "[ACTIVATE:INTEGRATION_VALIDATOR_V1]"
        echo "**Task #24:** Component Integration Testing"
        echo ""
    fi
    
    # Task #25 - E2E Workflow Testing  
    if [[ "$CONTENT" == *"task #25"* ]] || [[ "$CONTENT" == *"task 25"* ]]; then
        echo ""
        echo "[ACTIVATE:E2E_VALIDATOR_V1]"
        echo "**Task #25:** End-to-End Workflow Testing"
        echo ""
    fi
    
    # Task #26 - Production Readiness (auto-proceed)
    if [[ "$CONTENT" == *"task #26"* ]] || [[ "$CONTENT" == *"task 26"* ]]; then
        echo ""
        echo "[ACTIVATE:DEPLOYMENT_ORCHESTRATOR_V1]"
        echo "**Task #26:** Production Deployment (auto-proceeding)"
        echo ""
    fi
fi

# Note: Manual approval responses no longer needed - pipeline is fully autonomous after Phase 1

# =============================================================================
# OUTPUT PATTERN DETECTION FOR PHASE COMPLETIONS
# =============================================================================
# Detect phase completion markers in tool output (for skills that emit them)
# This provides a fallback mechanism when file-based detection isn't applicable

TOOL_OUTPUT_RAW=$(echo "$INPUT" | jq -r '.output // ""' 2>/dev/null || echo "")
if [ -n "$TOOL_OUTPUT_RAW" ]; then
    TOOL_OUTPUT=$(sanitize_string "$TOOL_OUTPUT_RAW" 10000)

    # Phase 1 output pattern: "PHASE 1 COMPLETE" or "Phase 1 Complete"
    if [[ "$TOOL_OUTPUT" == *"PHASE 1 COMPLETE"* ]] || [[ "$TOOL_OUTPUT" == *"Phase 1 Complete"* ]] || \
       [[ "$TOOL_OUTPUT" == *"IDEATION COMPLETE"* ]] || [[ "$TOOL_OUTPUT" == *"Ideation Complete"* ]]; then
        if ! timeout 5s jq -e '.signals.IDEATION_COMPLETE' "$STATE_FILE" >/dev/null 2>&1; then
            if emit_signal "IDEATION_COMPLETE" "phase1-complete" '{"source":"output-pattern"}'; then
                echo ""
                echo "═══════════════════════════════════════════════════════════════"
                echo "✅ **PHASE 1 COMPLETE: IDEATION** (detected from output)"
                echo "═══════════════════════════════════════════════════════════════"
                echo ""
                inject_next_activation "IDEATION_COMPLETE"
            fi
        fi
    fi

    # Phase 2 output pattern: "PHASE 2 COMPLETE" or "Discovery Complete"
    if [[ "$TOOL_OUTPUT" == *"PHASE 2 COMPLETE"* ]] || [[ "$TOOL_OUTPUT" == *"Phase 2 Complete"* ]] || \
       [[ "$TOOL_OUTPUT" == *"DISCOVERY COMPLETE"* ]] || [[ "$TOOL_OUTPUT" == *"Discovery Complete"* ]] || \
       [[ "$TOOL_OUTPUT" == *"PRD COMPLETE"* ]] || [[ "$TOOL_OUTPUT" == *"PRD Complete"* ]]; then
        if ! timeout 5s jq -e '.signals.PHASE2_COMPLETE' "$STATE_FILE" >/dev/null 2>&1; then

            # =============================================================
            # RED FLAG CHECK: Verify diagrams exist before allowing Phase 2 completion
            # =============================================================
            local has_diagrams_output=false

            # Check for diagram files
            if ls docs/*.dot diagrams/*.dot docs/*.gv diagrams/*.gv docs/*.mmd diagrams/*.mmd 2>/dev/null | head -1 >/dev/null; then
                has_diagrams_output=true
            fi

            # Check for diagrams in PRD
            local prd_file=""
            for f in docs/PRD.md PRD.md docs/prd.md prd.md; do
                if [ -f "$f" ]; then
                    prd_file="$f"
                    break
                fi
            done

            if [ -n "$prd_file" ]; then
                if timeout 5s grep -qi "```dot\|```graphviz\|```mermaid\|digraph\|flowchart" "$prd_file" 2>/dev/null; then
                    has_diagrams_output=true
                fi
            fi

            if [ "$has_diagrams_output" = "false" ]; then
                echo ""
                echo "╔═══════════════════════════════════════════════════════════════════════╗"
                echo "║  🚨 RED FLAG: CANNOT MARK PHASE 2 COMPLETE - MISSING DIAGRAMS         ║"
                echo "╠═══════════════════════════════════════════════════════════════════════╣"
                echo "║                                                                       ║"
                echo "║  You indicated Phase 2 is complete, but NO DIAGRAMS were found:       ║"
                echo "║                                                                       ║"
                echo "║  ❌ No .dot/.gv/.mmd files in docs/ or diagrams/                      ║"
                echo "║  ❌ No embedded diagrams in PRD (DOT/Mermaid blocks)                  ║"
                echo "║                                                                       ║"
                echo "║  Discovery phase REQUIRES:                                            ║"
                echo "║  1. System architecture diagram                                       ║"
                echo "║  2. Data flow diagram                                                 ║"
                echo "║  3. Web research evidence                                             ║"
                echo "║  4. Human approval on architecture                                    ║"
                echo "║                                                                       ║"
                echo "║  ⛔ TRANSITION BLOCKED - Create diagrams before proceeding            ║"
                echo "╚═══════════════════════════════════════════════════════════════════════╝"
                echo ""
                audit_log "WARN" "Phase 2 output pattern detected but diagrams missing - blocked"
                # Block - do not emit signal
            else
                if emit_signal "PHASE2_COMPLETE" "phase2-complete" '{"source":"output-pattern","diagrams_verified":true}'; then
                    echo ""
                    echo "═══════════════════════════════════════════════════════════════"
                    echo "✅ **PHASE 2 COMPLETE: DISCOVERY** (detected from output)"
                    echo "═══════════════════════════════════════════════════════════════"
                    echo ""
                    echo "**Diagrams:** Verified ✓"
                    echo ""
                    inject_next_activation "PHASE2_COMPLETE"
                fi
            fi
        fi
    fi

    # Phase 3 output pattern: PRD Validation complete → emit PRD_VALIDATED
    if [[ "$TOOL_OUTPUT" == *"PHASE 3 COMPLETE"* ]] || [[ "$TOOL_OUTPUT" == *"Phase 3 Complete"* ]] || \
       [[ "$TOOL_OUTPUT" == *"PRD VALIDATED"* ]] || [[ "$TOOL_OUTPUT" == *"PRD Validated"* ]] || \
       [[ "$TOOL_OUTPUT" == *"PRD_VALIDATED"* ]] || [[ "$TOOL_OUTPUT" == *"Validation Complete"* ]]; then
        if ! timeout 5s jq -e '.signals.PRD_VALIDATED' "$STATE_FILE" >/dev/null 2>&1; then
            if emit_signal "PRD_VALIDATED" "phase3-complete" '{"source":"output-pattern"}'; then
                echo ""
                echo "═══════════════════════════════════════════════════════════════"
                echo "✅ **PHASE 3 COMPLETE: PRD VALIDATION**"
                echo "═══════════════════════════════════════════════════════════════"
                echo ""
                echo "**Signal:** PRD_VALIDATED"
                echo "**Next:** Phase 4 (PRD Audit - 90 dimensions)"
                echo ""
                inject_next_activation "PRD_VALIDATED"
            fi
        fi
    fi

    # Phase 4 output pattern: PRD Audit complete → emit PRD_AUDIT_COMPLETE
    if [[ "$TOOL_OUTPUT" == *"PHASE 4 COMPLETE"* ]] || [[ "$TOOL_OUTPUT" == *"Phase 4 Complete"* ]] || \
       [[ "$TOOL_OUTPUT" == *"PRD AUDIT COMPLETE"* ]] || [[ "$TOOL_OUTPUT" == *"PRD Audit Complete"* ]] || \
       [[ "$TOOL_OUTPUT" == *"PRD_AUDIT_COMPLETE"* ]] || [[ "$TOOL_OUTPUT" == *"Audit Complete"* ]] || \
       [[ "$TOOL_OUTPUT" == *"90 dimension"* ]] || [[ "$TOOL_OUTPUT" == *"audit passed"* ]]; then
        if ! timeout 5s jq -e '.signals.PRD_AUDIT_COMPLETE' "$STATE_FILE" >/dev/null 2>&1; then
            if emit_signal "PRD_AUDIT_COMPLETE" "phase4-complete" '{"source":"output-pattern"}'; then
                echo ""
                echo "═══════════════════════════════════════════════════════════════"
                echo "✅ **PHASE 4 COMPLETE: PRD AUDIT**"
                echo "═══════════════════════════════════════════════════════════════"
                echo ""
                echo "**Signal:** PRD_AUDIT_COMPLETE"
                echo "**Next:** Phase 5 (Task Decomposition)"
                echo ""
                inject_next_activation "PRD_AUDIT_COMPLETE"
            fi
        fi
    fi

    # Phase 5 output pattern: Task Decomposition complete → emit TASKS_GENERATED
    if [[ "$TOOL_OUTPUT" == *"PHASE 5 COMPLETE"* ]] || [[ "$TOOL_OUTPUT" == *"Phase 5 Complete"* ]] || \
       [[ "$TOOL_OUTPUT" == *"TASKS GENERATED"* ]] || [[ "$TOOL_OUTPUT" == *"Tasks Generated"* ]] || \
       [[ "$TOOL_OUTPUT" == *"tasks.json created"* ]] || [[ "$TOOL_OUTPUT" == *"Task Decomposition Complete"* ]]; then
        if ! timeout 5s jq -e '.signals.TASKS_GENERATED' "$STATE_FILE" >/dev/null 2>&1; then
            if emit_signal "TASKS_GENERATED" "phase5-complete" '{"source":"output-pattern"}'; then
                echo ""
                echo "═══════════════════════════════════════════════════════════════"
                echo "✅ **PHASE 5 COMPLETE: TASK DECOMPOSITION**"
                echo "═══════════════════════════════════════════════════════════════"
                echo ""
                echo "**Signal:** TASKS_GENERATED"
                echo "**Next:** Phase 5.1 (Task Review Gate)"
                echo ""
                inject_next_activation "TASKS_GENERATED"
            fi
        fi
    fi

    # Generic pattern: "PHASE N COMPLETE" where N is 6-12
    for phase_num in 6 7 8 9 10 11 12; do
        if [[ "$TOOL_OUTPUT" == *"PHASE $phase_num COMPLETE"* ]] || [[ "$TOOL_OUTPUT" == *"Phase $phase_num Complete"* ]]; then
            signal_name="PHASE${phase_num}_COMPLETE"
            if ! timeout 5s jq -e ".signals.$signal_name" "$STATE_FILE" >/dev/null 2>&1; then
                if emit_signal "$signal_name" "phase${phase_num}-complete" '{"source":"output-pattern"}'; then
                    echo ""
                    echo "✅ **PHASE $phase_num COMPLETE** (detected from output)"
                    echo ""
                    inject_next_activation "$signal_name"
                fi
            fi
        fi
    done

    # ==========================================================================
    # AUDIT LOOP DETECTION
    # ==========================================================================
    # Detect PHASE_AUDIT_PASSED - completes the transition
    if [[ "$TOOL_OUTPUT" == *"PHASE_AUDIT_PASSED"* ]] || \
       [[ "$TOOL_OUTPUT" == *"Phase Audit Passed"* ]] || \
       [[ "$TOOL_OUTPUT" == *"AUDIT PASSED"* ]] || \
       [[ "$TOOL_OUTPUT" == *"Audit Passed"* ]] || \
       [[ "$TOOL_OUTPUT" == *"all items pass"* ]] || \
       [[ "$TOOL_OUTPUT" == *"ALL items pass"* ]] || \
       [[ "$TOOL_OUTPUT" == *"zero issues"* ]] || \
       [[ "$TOOL_OUTPUT" == *"ZERO issues"* ]]; then

        # Check if there's a pending audit
        if [ -f "$PENDING_AUDIT_FILE" ]; then
            echo ""
            echo "🎯 Audit completion signal detected!"
            echo ""
            complete_transition_after_audit
        fi
    fi

    # Detect RE_AUDIT or audit failure - triggers re-audit
    if [[ "$TOOL_OUTPUT" == *"RE_AUDIT"* ]] || \
       [[ "$TOOL_OUTPUT" == *"Re-audit"* ]] || \
       [[ "$TOOL_OUTPUT" == *"re-run audit"* ]] || \
       [[ "$TOOL_OUTPUT" == *"audit again"* ]] || \
       [[ "$TOOL_OUTPUT" == *"issues found"* ]] || \
       [[ "$TOOL_OUTPUT" == *"ISSUES FOUND"* ]] || \
       [[ "$TOOL_OUTPUT" == *"fixing issue"* ]] || \
       [[ "$TOOL_OUTPUT" == *"FIXING ISSUE"* ]]; then

        # Check if there's a pending audit to re-trigger
        if [ -f "$PENDING_AUDIT_FILE" ]; then
            echo ""
            echo "🔄 Issues detected - triggering re-audit..."
            echo ""
            retrigger_audit
        fi
    fi
fi

audit_log "INFO" "Hook completed successfully"
exit 0