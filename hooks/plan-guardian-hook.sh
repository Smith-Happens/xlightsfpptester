#!/usr/bin/env bash
#
# Plan Guardian Hook
# Samples work-in-progress and triggers guardian assessment
#
# This hook fires on significant actions (file writes, major commands)
# and sends samples to the Plan Guardian for drift detection.
#

set -euo pipefail

# Configuration
readonly GUARDIAN_CONFIG="${CLAUDE_GUARDIAN_CONFIG:-.claude/guardian-config.json}"
readonly PLAN_DIGEST="${CLAUDE_PLAN_DIGEST:-.claude/plan-digest.json}"
readonly GUARDIAN_LOG="${CLAUDE_GUARDIAN_LOG:-.claude/guardian-log.jsonl}"
readonly SAMPLE_QUEUE="${CLAUDE_SAMPLE_QUEUE:-.claude/.guardian-queue.json}"
readonly ACTION_COUNTER="${CLAUDE_ACTION_COUNTER:-.claude/.guardian-action-count}"

# Colors
readonly RED='\033[0;31m'
readonly YELLOW='\033[1;33m'
readonly CYAN='\033[0;36m'
readonly NC='\033[0m'

#######################################
# Check if guardian is enabled
#######################################
guardian_enabled() {
    if [[ ! -f "$GUARDIAN_CONFIG" ]]; then
        return 1
    fi

    local enabled
    enabled=$(jq -r '.enabled // true' "$GUARDIAN_CONFIG" 2>/dev/null)
    [[ "$enabled" == "true" ]]
}

#######################################
# Get current sampling rate based on phase
#######################################
get_sampling_rate() {
    local current_phase="${1:-0}"

    if [[ ! -f "$GUARDIAN_CONFIG" ]]; then
        echo "5"  # Default
        return
    fi

    # Check for phase override
    local override
    override=$(jq -r ".sampling_rate.phase_overrides[\"$current_phase\"] // null" "$GUARDIAN_CONFIG" 2>/dev/null)

    if [[ "$override" != "null" && -n "$override" ]]; then
        echo "$override"
    else
        jq -r '.sampling_rate.default // 5' "$GUARDIAN_CONFIG" 2>/dev/null
    fi
}

#######################################
# Increment action counter and check if sample needed
#######################################
should_sample() {
    local sampling_rate="$1"

    # Initialize counter if not exists
    if [[ ! -f "$ACTION_COUNTER" ]]; then
        echo "0" > "$ACTION_COUNTER"
    fi

    local count
    count=$(cat "$ACTION_COUNTER")
    count=$((count + 1))

    if [[ $count -ge $sampling_rate ]]; then
        echo "0" > "$ACTION_COUNTER"
        return 0  # Yes, sample now
    else
        echo "$count" > "$ACTION_COUNTER"
        return 1  # Not yet
    fi
}

#######################################
# Extract summary from file content change
#######################################
summarize_change() {
    local file_path="$1"
    local action_type="$2"

    case "$action_type" in
        file_write|file_edit)
            # Get first meaningful line or function/class definition
            if [[ -f "$file_path" ]]; then
                local ext="${file_path##*.}"
                case "$ext" in
                    ts|js|tsx|jsx)
                        grep -m1 -E "^(export |async |function |class |const |interface )" "$file_path" 2>/dev/null | head -c 100 || echo "Code changes"
                        ;;
                    py)
                        grep -m1 -E "^(def |class |async def )" "$file_path" 2>/dev/null | head -c 100 || echo "Python changes"
                        ;;
                    md)
                        head -1 "$file_path" 2>/dev/null | head -c 100 || echo "Documentation changes"
                        ;;
                    *)
                        echo "File modified"
                        ;;
                esac
            else
                echo "New file created"
            fi
            ;;
        command)
            echo "Command executed"
            ;;
        *)
            echo "Action performed"
            ;;
    esac
}

#######################################
# Create sample payload
#######################################
create_sample() {
    local action_type="$1"
    local target="$2"
    local phase="${3:-0}"
    local skill="${4:-unknown}"

    local timestamp
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    local summary
    summary=$(summarize_change "$target" "$action_type")

    local lines_changed=0
    if [[ -f "$target" ]]; then
        lines_changed=$(wc -l < "$target" 2>/dev/null | tr -d ' ' || echo "0")
    fi

    cat <<EOF
{
  "timestamp": "$timestamp",
  "phase": $phase,
  "skill": "$skill",
  "action": {
    "type": "$action_type",
    "path": "$target",
    "summary": "$summary",
    "lines_changed": $lines_changed
  }
}
EOF
}

#######################################
# Queue sample for guardian assessment
#######################################
queue_sample() {
    local sample="$1"

    # Ensure queue file exists
    if [[ ! -f "$SAMPLE_QUEUE" ]]; then
        echo "[]" > "$SAMPLE_QUEUE"
    fi

    # Append to queue
    local updated
    updated=$(jq --argjson sample "$sample" '. += [$sample]' "$SAMPLE_QUEUE")
    echo "$updated" > "$SAMPLE_QUEUE"
}

#######################################
# Trigger guardian assessment
# Returns: Assessment result with level and concern
#######################################
trigger_guardian() {
    local sample="$1"

    # Check if plan digest exists
    if [[ ! -f "$PLAN_DIGEST" ]]; then
        echo '{"level": "OK", "message": "No plan digest - skipping assessment"}'
        return
    fi

    # Load plan digest
    local digest
    digest=$(cat "$PLAN_DIGEST")

    # Extract key boundaries for quick check
    local must_not_have
    must_not_have=$(echo "$digest" | jq -r '.boundaries.must_not_have[]? // empty' 2>/dev/null)

    local out_of_scope
    out_of_scope=$(echo "$digest" | jq -r '.scope_markers.out_of_scope[]? // empty' 2>/dev/null)

    local anti_patterns
    anti_patterns=$(echo "$digest" | jq -r '.architecture.anti_patterns[]? // empty' 2>/dev/null)

    # Get action details
    local action_path
    action_path=$(echo "$sample" | jq -r '.action.path')

    local action_summary
    action_summary=$(echo "$sample" | jq -r '.action.summary')

    # Simple keyword-based drift detection
    # (In production, this would call an LLM for nuanced assessment)
    local drift_detected=false
    local concern=""
    local level="OK"
    local score=1.0

    # Check against must_not_have
    while IFS= read -r forbidden; do
        if [[ -n "$forbidden" ]] && echo "$action_summary $action_path" | grep -qi "$forbidden"; then
            drift_detected=true
            concern="Action may violate boundary: $forbidden"
            score=0.35
            level="DRIFT"
            break
        fi
    done <<< "$must_not_have"

    # Check against out_of_scope
    if [[ "$drift_detected" == "false" ]]; then
        while IFS= read -r excluded; do
            if [[ -n "$excluded" ]] && echo "$action_summary $action_path" | grep -qi "$excluded"; then
                drift_detected=true
                concern="Action may be out of scope: $excluded"
                score=0.50
                level="WARN"
                break
            fi
        done <<< "$out_of_scope"
    fi

    # Check against anti_patterns
    if [[ "$drift_detected" == "false" ]]; then
        while IFS= read -r anti; do
            if [[ -n "$anti" ]] && echo "$action_summary $action_path" | grep -qi "$anti"; then
                drift_detected=true
                concern="Action may use anti-pattern: $anti"
                score=0.40
                level="WARN"
                break
            fi
        done <<< "$anti_patterns"
    fi

    # Output result
    cat <<EOF
{
  "level": "$level",
  "score": $score,
  "concern": "$concern",
  "action_path": "$action_path",
  "action_summary": "$action_summary"
}
EOF
}

#######################################
# Log assessment result
#######################################
log_assessment() {
    local sample="$1"
    local result="$2"

    local timestamp
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    local phase
    phase=$(echo "$sample" | jq -r '.phase')

    local action_type
    action_type=$(echo "$sample" | jq -r '.action.type')

    local action_path
    action_path=$(echo "$sample" | jq -r '.action.path')

    local score
    score=$(echo "$result" | jq -r '.score')

    local level
    level=$(echo "$result" | jq -r '.level')

    local concern
    concern=$(echo "$result" | jq -r '.concern')

    # Append to log (JSON Lines format)
    echo "{\"ts\":\"$timestamp\",\"phase\":$phase,\"action\":\"$action_type\",\"path\":\"$action_path\",\"score\":$score,\"level\":\"$level\",\"concern\":\"$concern\"}" >> "$GUARDIAN_LOG"
}

#######################################
# Format guardian message for injection
#######################################
format_injection() {
    local result="$1"

    local level
    level=$(echo "$result" | jq -r '.level')

    local concern
    concern=$(echo "$result" | jq -r '.concern')

    local score
    score=$(echo "$result" | jq -r '.score')

    local action_path
    action_path=$(echo "$result" | jq -r '.action_path')

    case "$level" in
        WARN)
            cat <<EOF

[GUARDIAN:WARN] Potential drift detected.
Concern: $concern
File: $action_path
Confidence: $score
Action: Review and confirm this is intentional.

EOF
            ;;
        DRIFT)
            cat <<EOF

[GUARDIAN:DRIFT] Significant drift from plan detected.
Concern: $concern
File: $action_path
Confidence: $score
Action: PAUSED. Respond with one of:
  - "Continue anyway: <justification>" - Proceed with deviation
  - "Revert approach" - Return to plan-aligned implementation
  - "Update plan: <change>" - Modify plan to include this

EOF
            ;;
        HALT)
            cat <<EOF

[GUARDIAN:HALT] Critical drift - human review required.
Concern: $concern
File: $action_path
Confidence: $score
Action: BLOCKED. Awaiting human decision.

EOF
            ;;
    esac
}

#######################################
# Main hook entry point
# Called by Claude Code hook system
#######################################
main() {
    local hook_event="${1:-}"
    local tool_name="${2:-}"
    local tool_input="${3:-}"

    # Only process if guardian is enabled
    if ! guardian_enabled; then
        exit 0
    fi

    # Determine action type and target
    local action_type=""
    local target=""

    case "$tool_name" in
        Write)
            action_type="file_write"
            target=$(echo "$tool_input" | jq -r '.file_path // ""' 2>/dev/null)
            ;;
        Edit)
            action_type="file_edit"
            target=$(echo "$tool_input" | jq -r '.file_path // ""' 2>/dev/null)
            ;;
        Bash)
            # Only sample significant commands
            local command
            command=$(echo "$tool_input" | jq -r '.command // ""' 2>/dev/null)
            if echo "$command" | grep -qE "(npm install|yarn add|pip install|docker|git commit)"; then
                action_type="command"
                target="$command"
            else
                exit 0  # Skip minor commands
            fi
            ;;
        *)
            exit 0  # Skip other tools
            ;;
    esac

    # Skip if no valid action
    if [[ -z "$action_type" || -z "$target" ]]; then
        exit 0
    fi

    # Get current phase from environment or signal
    local current_phase="${CLAUDE_CURRENT_PHASE:-0}"
    local current_skill="${CLAUDE_CURRENT_SKILL:-unknown}"

    # Check if we should sample this action
    local sampling_rate
    sampling_rate=$(get_sampling_rate "$current_phase")

    if ! should_sample "$sampling_rate"; then
        exit 0  # Not time to sample yet
    fi

    # Create sample
    local sample
    sample=$(create_sample "$action_type" "$target" "$current_phase" "$current_skill")

    # Queue sample
    queue_sample "$sample"

    # Trigger guardian assessment
    local result
    result=$(trigger_guardian "$sample")

    # Log the assessment
    log_assessment "$sample" "$result"

    # Check if injection needed
    local level
    level=$(echo "$result" | jq -r '.level')

    if [[ "$level" != "OK" ]]; then
        # Output injection message (will be captured by hook system)
        format_injection "$result"

        # Create signal for significant drift
        if [[ "$level" == "DRIFT" || "$level" == "HALT" ]]; then
            if [[ -f "./lib/signal-manager.sh" ]]; then
                source "./lib/signal-manager.sh"
                local concern
                concern=$(echo "$result" | jq -r '.concern')
                create_signal "GUARDIAN_${level}" "{\"concern\": \"$concern\"}" "force" 2>/dev/null || true
            fi
        fi
    fi
}

# Run if executed directly or as hook
if [[ "${BASH_SOURCE[0]}" == "${0}" || -n "${CLAUDE_HOOK_EVENT:-}" ]]; then
    main "${CLAUDE_HOOK_EVENT:-}" "${CLAUDE_TOOL_NAME:-}" "${CLAUDE_TOOL_INPUT:-}"
fi
