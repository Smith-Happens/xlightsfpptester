#!/usr/bin/env bash
#
# Pipeline Recovery - Automatic and guided recovery from pipeline failures
#
# Provides:
# - Automatic retry with exponential backoff
# - Checkpoint-based recovery
# - Guided manual recovery suggestions
# - Pipeline state repair
#

set -euo pipefail

# Configuration
readonly STATE_FILE="${CLAUDE_STATE_FILE:-.claude/.workflow-state.json}"
readonly SIGNAL_DIR="${CLAUDE_SIGNAL_DIR:-.claude/.signals}"
readonly CHECKPOINT_DIR="${CLAUDE_CHECKPOINT_DIR:-.claude/.checkpoints}"
readonly RECOVERY_LOG="${RECOVERY_LOG:-/tmp/claude-pipeline-recovery.log}"
readonly MAX_RETRIES="${MAX_RETRIES:-3}"
readonly BASE_DELAY="${BASE_DELAY:-5}"

# Colors
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[0;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m'

#######################################
# Log with timestamp
#######################################
log() {
    local level="$1"
    local message="$2"
    local timestamp
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    echo "[$timestamp] [$level] $message" >> "$RECOVERY_LOG"
    echo -e "[$level] $message"
}

#######################################
# Create a checkpoint of current state
#######################################
create_checkpoint() {
    local checkpoint_name="${1:-auto}"
    local checkpoint_path="$CHECKPOINT_DIR/${checkpoint_name}-$(date +%s).json"

    mkdir -p "$CHECKPOINT_DIR"

    # Gather current state
    local state="{}"
    if [[ -f "$STATE_FILE" ]]; then
        state=$(cat "$STATE_FILE")
    fi

    # Gather current signals
    local signals="[]"
    if [[ -d "$SIGNAL_DIR" ]]; then
        signals=$(find "$SIGNAL_DIR" -name "*.json" -exec basename {} .json \; 2>/dev/null | jq -R -s 'split("\n") | map(select(length > 0))')
    fi

    # Create checkpoint
    jq -n \
        --argjson state "$state" \
        --argjson signals "$signals" \
        --arg timestamp "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" \
        --arg name "$checkpoint_name" \
        '{
            name: $name,
            timestamp: $timestamp,
            state: $state,
            signals: $signals
        }' > "$checkpoint_path"

    log "INFO" "Checkpoint created: $checkpoint_path"
    echo "$checkpoint_path"
}

#######################################
# List available checkpoints
#######################################
list_checkpoints() {
    echo "Available checkpoints:"
    echo "======================"

    if [[ ! -d "$CHECKPOINT_DIR" ]]; then
        echo "  (no checkpoints found)"
        return
    fi

    for checkpoint in "$CHECKPOINT_DIR"/*.json; do
        [[ -f "$checkpoint" ]] || continue
        local name timestamp
        name=$(jq -r '.name' "$checkpoint")
        timestamp=$(jq -r '.timestamp' "$checkpoint")
        echo "  $(basename "$checkpoint" .json): $name @ $timestamp"
    done
}

#######################################
# Restore from checkpoint
#######################################
restore_checkpoint() {
    local checkpoint_id="$1"
    local checkpoint_path

    # Find checkpoint file
    if [[ -f "$CHECKPOINT_DIR/${checkpoint_id}.json" ]]; then
        checkpoint_path="$CHECKPOINT_DIR/${checkpoint_id}.json"
    else
        # Try partial match
        checkpoint_path=$(find "$CHECKPOINT_DIR" -name "${checkpoint_id}*.json" -type f | head -1)
    fi

    if [[ -z "$checkpoint_path" || ! -f "$checkpoint_path" ]]; then
        log "ERROR" "Checkpoint not found: $checkpoint_id"
        return 1
    fi

    log "INFO" "Restoring from checkpoint: $checkpoint_path"

    # Restore state
    local state
    state=$(jq '.state' "$checkpoint_path")
    echo "$state" > "$STATE_FILE"
    log "INFO" "State restored"

    # Note: We don't restore signals as they should be regenerated
    log "WARN" "Signals not restored - will need to re-run from restored phase"

    echo -e "${GREEN}✓${NC} Restored from checkpoint: $(basename "$checkpoint_path" .json)"
}

#######################################
# Diagnose pipeline state
#######################################
diagnose() {
    echo "═══════════════════════════════════════════════════════════════"
    echo "  PIPELINE DIAGNOSIS"
    echo "═══════════════════════════════════════════════════════════════"

    local issues=0

    # Check state file
    echo -e "\n${BLUE}Checking state file...${NC}"
    if [[ -f "$STATE_FILE" ]]; then
        if jq empty "$STATE_FILE" 2>/dev/null; then
            echo -e "${GREEN}✓${NC} State file valid"
            local current_phase
            current_phase=$(jq -r '.current_phase // "unknown"' "$STATE_FILE")
            echo "  Current phase: $current_phase"
        else
            echo -e "${RED}✗${NC} State file corrupted"
            ((issues++))
        fi
    else
        echo -e "${YELLOW}⚠${NC} State file missing"
    fi

    # Check signals
    echo -e "\n${BLUE}Checking signals...${NC}"
    if [[ -d "$SIGNAL_DIR" ]]; then
        local signal_count
        signal_count=$(find "$SIGNAL_DIR" -name "*.json" -type f 2>/dev/null | wc -l | tr -d ' ')
        echo "  Active signals: $signal_count"

        # Check for unsigned signals
        for signal_file in "$SIGNAL_DIR"/*.json; do
            [[ -f "$signal_file" ]] || continue
            if ! jq -e '.signature' "$signal_file" > /dev/null 2>&1; then
                echo -e "${YELLOW}⚠${NC} Unsigned signal: $(basename "$signal_file")"
                ((issues++))
            fi
        done
    else
        echo "  Signal directory not found"
    fi

    # Check for stale locks
    echo -e "\n${BLUE}Checking for stale locks...${NC}"
    local lock_file=".claude/.pipeline.lock"
    if [[ -f "$lock_file" ]]; then
        local lock_age
        lock_age=$(( $(date +%s) - $(stat -f %m "$lock_file" 2>/dev/null || stat -c %Y "$lock_file" 2>/dev/null) ))
        if [[ $lock_age -gt 3600 ]]; then
            echo -e "${YELLOW}⚠${NC} Stale lock detected (age: ${lock_age}s)"
            ((issues++))
        else
            echo "  Active lock (age: ${lock_age}s)"
        fi
    else
        echo -e "${GREEN}✓${NC} No stale locks"
    fi

    # Check hook health
    echo -e "\n${BLUE}Checking hooks...${NC}"
    local hook_dir=".claude/hooks"
    if [[ -d "$hook_dir" ]]; then
        local hook_count broken_hooks
        hook_count=$(find "$hook_dir" -name "*.sh" -type f 2>/dev/null | wc -l | tr -d ' ')
        broken_hooks=0

        for hook in "$hook_dir"/*.sh; do
            [[ -f "$hook" ]] || continue
            if ! bash -n "$hook" 2>/dev/null; then
                echo -e "${RED}✗${NC} Syntax error: $(basename "$hook")"
                ((broken_hooks++))
            fi
        done

        if [[ $broken_hooks -eq 0 ]]; then
            echo -e "${GREEN}✓${NC} All $hook_count hooks have valid syntax"
        else
            echo -e "${RED}✗${NC} $broken_hooks hooks have errors"
            ((issues++))
        fi
    fi

    # Summary
    echo ""
    echo "═══════════════════════════════════════════════════════════════"
    if [[ $issues -eq 0 ]]; then
        echo -e "${GREEN}No issues detected${NC}"
    else
        echo -e "${RED}Found $issues issue(s)${NC}"
        echo ""
        suggest_fixes
    fi
}

#######################################
# Suggest fixes based on common issues
#######################################
suggest_fixes() {
    echo "Suggested fixes:"
    echo "================"
    echo ""
    echo "1. Reset pipeline state:"
    echo "   $0 reset"
    echo ""
    echo "2. Clear stale locks:"
    echo "   rm -f .claude/.pipeline.lock"
    echo ""
    echo "3. Clean up expired signals:"
    echo "   ./lib/signal-manager.sh cleanup"
    echo ""
    echo "4. Restore from checkpoint:"
    echo "   $0 restore <checkpoint-id>"
    echo ""
    echo "5. Run hook health check:"
    echo "   ./lib/hook-health-check.sh"
    echo ""
    echo "6. Re-run failed phase:"
    echo "   Tell Claude: 'Resume from phase X'"
}

#######################################
# Reset pipeline to clean state
#######################################
reset_pipeline() {
    local force="${1:-false}"

    if [[ "$force" != "--force" ]]; then
        echo -e "${YELLOW}This will reset the pipeline to initial state.${NC}"
        echo "All signals and state will be cleared."
        echo ""
        read -p "Continue? (y/N) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo "Aborted."
            return
        fi
    fi

    # Create backup checkpoint first
    log "INFO" "Creating backup before reset..."
    create_checkpoint "pre-reset-backup"

    # Clear state
    if [[ -f "$STATE_FILE" ]]; then
        rm "$STATE_FILE"
        log "INFO" "State file removed"
    fi

    # Clear signals
    if [[ -d "$SIGNAL_DIR" ]]; then
        rm -f "$SIGNAL_DIR"/*.json
        log "INFO" "Signals cleared"
    fi

    # Clear locks
    rm -f .claude/.pipeline.lock

    echo -e "${GREEN}✓${NC} Pipeline reset to clean state"
    echo "You can now start fresh with: 'Begin automated development'"
}

#######################################
# Retry failed operation with exponential backoff
#######################################
retry_with_backoff() {
    local cmd="$1"
    local attempt=1
    local delay=$BASE_DELAY

    while [[ $attempt -le $MAX_RETRIES ]]; do
        log "INFO" "Attempt $attempt of $MAX_RETRIES: $cmd"

        if eval "$cmd"; then
            log "INFO" "Command succeeded on attempt $attempt"
            return 0
        fi

        if [[ $attempt -lt $MAX_RETRIES ]]; then
            log "WARN" "Attempt $attempt failed, retrying in ${delay}s..."
            sleep "$delay"
            delay=$((delay * 2))
        fi

        ((attempt++))
    done

    log "ERROR" "All $MAX_RETRIES attempts failed for: $cmd"
    return 1
}

#######################################
# Resume from specific phase
#######################################
resume_from_phase() {
    local phase="$1"

    log "INFO" "Attempting to resume from phase $phase"

    # Update state to specified phase
    if [[ -f "$STATE_FILE" ]]; then
        local updated_state
        updated_state=$(jq --arg phase "$phase" '.current_phase = $phase' "$STATE_FILE")
        echo "$updated_state" > "$STATE_FILE"
    else
        echo "{\"current_phase\": \"$phase\"}" > "$STATE_FILE"
    fi

    echo -e "${GREEN}✓${NC} State updated to phase $phase"
    echo ""
    echo "Tell Claude: 'Resume pipeline from phase $phase'"
}

#######################################
# Main CLI
#######################################
main() {
    local command="${1:-help}"
    shift || true

    case "$command" in
        diagnose)
            diagnose
            ;;
        checkpoint)
            create_checkpoint "${1:-manual}"
            ;;
        list-checkpoints)
            list_checkpoints
            ;;
        restore)
            if [[ $# -lt 1 ]]; then
                echo "Usage: $0 restore <checkpoint-id>"
                list_checkpoints
                exit 1
            fi
            restore_checkpoint "$1"
            ;;
        reset)
            reset_pipeline "${1:-}"
            ;;
        resume)
            if [[ $# -lt 1 ]]; then
                echo "Usage: $0 resume <phase-number>"
                echo "Example: $0 resume 5"
                exit 1
            fi
            resume_from_phase "$1"
            ;;
        retry)
            if [[ $# -lt 1 ]]; then
                echo "Usage: $0 retry '<command>'"
                exit 1
            fi
            retry_with_backoff "$1"
            ;;
        help|--help|-h)
            cat <<EOF
Pipeline Recovery - Recover from pipeline failures

Usage: $0 <command> [arguments]

Commands:
  diagnose              Analyze pipeline state and identify issues
  checkpoint [name]     Create a checkpoint of current state
  list-checkpoints      List available checkpoints
  restore <id>          Restore from a checkpoint
  reset [--force]       Reset pipeline to clean state
  resume <phase>        Update state to resume from specific phase
  retry '<cmd>'         Retry a command with exponential backoff

Common recovery scenarios:

  Pipeline stuck:
    1. $0 diagnose
    2. $0 reset
    3. Tell Claude: "Begin automated development"

  Failed mid-phase:
    1. $0 checkpoint before-retry
    2. $0 resume <phase>
    3. Tell Claude: "Resume pipeline"

  Corrupted state:
    1. $0 list-checkpoints
    2. $0 restore <checkpoint-id>

Environment variables:
  MAX_RETRIES    Maximum retry attempts (default: 3)
  BASE_DELAY     Initial retry delay in seconds (default: 5)
EOF
            ;;
        *)
            echo "Unknown command: $command"
            echo "Run '$0 help' for usage"
            exit 1
            ;;
    esac
}

# Run if executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
