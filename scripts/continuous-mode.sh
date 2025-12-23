#!/usr/bin/env bash
#
# Continuous Pipeline Mode
#
# Runs the pipeline with reduced human intervention by:
# - Auto-approving low-risk phases
# - Batching approval requests
# - Providing sensible defaults
#
# This enables true "vibe coding" where Claude drives the entire
# development lifecycle autonomously.
#
# Usage:
#   ./scripts/continuous-mode.sh start          # Start continuous mode
#   ./scripts/continuous-mode.sh stop           # Stop and require approvals
#   ./scripts/continuous-mode.sh status         # Show current mode
#   ./scripts/continuous-mode.sh run <command>  # Run pipeline in continuous mode
#

set -euo pipefail

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
readonly CONFIG_FILE="${PROJECT_ROOT}/.claude/continuous-mode.json"
readonly STATE_FILE="${PROJECT_ROOT}/.claude/pipeline-state.json"

# Source common functions
source "${PROJECT_ROOT}/lib/common.sh" 2>/dev/null || {
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[0;33m'
    NC='\033[0m'
}

#######################################
# Default continuous mode configuration
#######################################
DEFAULT_CONFIG='{
    "enabled": false,
    "auto_approve": {
        "prd_validation": false,
        "prd_audit": false,
        "task_breakdown": false,
        "code_review": false,
        "e2e_testing": false,
        "deployment": false
    },
    "thresholds": {
        "max_auto_approve_complexity": 10,
        "max_auto_approve_files": 5,
        "max_auto_approve_lines": 200,
        "security_review_always": true
    },
    "notifications": {
        "on_phase_complete": true,
        "on_approval_needed": true,
        "on_error": true
    },
    "timeouts": {
        "phase_timeout_minutes": 30,
        "total_timeout_minutes": 480
    }
}'

#######################################
# Initialize continuous mode config
#######################################
init_config() {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        ensure_dir "$(dirname "$CONFIG_FILE")"
        echo "$DEFAULT_CONFIG" > "$CONFIG_FILE"
        log_info "Created continuous mode config at $CONFIG_FILE"
    fi
}

#######################################
# Get config value
#######################################
get_config() {
    local path="$1"
    jq -r "$path" "$CONFIG_FILE" 2>/dev/null || echo "null"
}

#######################################
# Set config value
#######################################
set_config() {
    local path="$1"
    local value="$2"
    local temp
    temp=$(mktemp)
    jq "$path = $value" "$CONFIG_FILE" > "$temp"
    mv "$temp" "$CONFIG_FILE"
}

#######################################
# Enable continuous mode
#######################################
enable_continuous_mode() {
    local mode="${1:-default}"

    init_config

    case "$mode" in
        full)
            # Full auto-approve (use with caution!)
            log_warning "Enabling FULL continuous mode - minimal human intervention"
            set_config ".enabled" "true"
            set_config ".auto_approve.prd_validation" "true"
            set_config ".auto_approve.prd_audit" "true"
            set_config ".auto_approve.task_breakdown" "true"
            set_config ".auto_approve.code_review" "true"
            set_config ".auto_approve.e2e_testing" "true"
            set_config ".auto_approve.deployment" "false"  # Always require deployment approval
            ;;
        safe)
            # Safe auto-approve (recommended)
            log_info "Enabling SAFE continuous mode - auto-approve low-risk phases"
            set_config ".enabled" "true"
            set_config ".auto_approve.prd_validation" "true"
            set_config ".auto_approve.prd_audit" "true"
            set_config ".auto_approve.task_breakdown" "false"
            set_config ".auto_approve.code_review" "false"
            set_config ".auto_approve.e2e_testing" "false"
            set_config ".auto_approve.deployment" "false"
            ;;
        development)
            # Development mode - fast iteration
            log_info "Enabling DEVELOPMENT continuous mode - fast iteration"
            set_config ".enabled" "true"
            set_config ".auto_approve.prd_validation" "true"
            set_config ".auto_approve.prd_audit" "true"
            set_config ".auto_approve.task_breakdown" "true"
            set_config ".auto_approve.code_review" "false"
            set_config ".auto_approve.e2e_testing" "true"
            set_config ".auto_approve.deployment" "false"
            set_config ".thresholds.security_review_always" "true"
            ;;
        *)
            # Default - balanced
            log_info "Enabling DEFAULT continuous mode"
            set_config ".enabled" "true"
            ;;
    esac

    log_success "Continuous mode enabled ($mode)"
    show_status
}

#######################################
# Disable continuous mode
#######################################
disable_continuous_mode() {
    init_config
    set_config ".enabled" "false"
    log_success "Continuous mode disabled - all phases require approval"
}

#######################################
# Show current status
#######################################
show_status() {
    init_config

    echo ""
    print_banner "CONTINUOUS MODE STATUS"
    echo ""

    local enabled
    enabled=$(get_config ".enabled")

    if [[ "$enabled" == "true" ]]; then
        echo -e "Mode: ${GREEN}ENABLED${NC}"
    else
        echo -e "Mode: ${YELLOW}DISABLED${NC}"
    fi

    echo ""
    echo "Auto-Approve Settings:"
    echo "─────────────────────────────────"

    local phases=("prd_validation" "prd_audit" "task_breakdown" "code_review" "e2e_testing" "deployment")
    local phase_names=("PRD Validation" "PRD Audit" "Task Breakdown" "Code Review" "E2E Testing" "Deployment")

    for i in "${!phases[@]}"; do
        local phase="${phases[$i]}"
        local name="${phase_names[$i]}"
        local value
        value=$(get_config ".auto_approve.$phase")

        if [[ "$value" == "true" ]]; then
            echo -e "  $name: ${GREEN}Auto${NC}"
        else
            echo -e "  $name: ${YELLOW}Manual${NC}"
        fi
    done

    echo ""
    echo "Thresholds:"
    echo "─────────────────────────────────"
    echo "  Max complexity for auto-approve: $(get_config '.thresholds.max_auto_approve_complexity')"
    echo "  Max files for auto-approve: $(get_config '.thresholds.max_auto_approve_files')"
    echo "  Max lines for auto-approve: $(get_config '.thresholds.max_auto_approve_lines')"
    echo "  Security review always: $(get_config '.thresholds.security_review_always')"

    echo ""
}

#######################################
# Check if phase should auto-approve
#######################################
should_auto_approve() {
    local phase="$1"
    local complexity="${2:-0}"
    local files="${3:-0}"
    local lines="${4:-0}"

    # Check if continuous mode is enabled
    local enabled
    enabled=$(get_config ".enabled")
    [[ "$enabled" != "true" ]] && return 1

    # Check if this specific phase is auto-approve
    local phase_auto
    phase_auto=$(get_config ".auto_approve.$phase")
    [[ "$phase_auto" != "true" ]] && return 1

    # Check thresholds
    local max_complexity max_files max_lines
    max_complexity=$(get_config ".thresholds.max_auto_approve_complexity")
    max_files=$(get_config ".thresholds.max_auto_approve_files")
    max_lines=$(get_config ".thresholds.max_auto_approve_lines")

    [[ $complexity -gt $max_complexity ]] && return 1
    [[ $files -gt $max_files ]] && return 1
    [[ $lines -gt $max_lines ]] && return 1

    return 0
}

#######################################
# Run pipeline in continuous mode
#######################################
run_pipeline() {
    local prd_file="${1:-PRD.md}"

    echo ""
    print_banner "CONTINUOUS PIPELINE EXECUTION"
    echo ""

    # Validate prerequisites
    if [[ ! -f "$prd_file" ]]; then
        log_error "PRD file not found: $prd_file"
        echo "Create a PRD first or specify the path: $0 run path/to/PRD.md"
        exit 1
    fi

    # Check hook health
    log_info "Checking pipeline health..."
    if ! "${PROJECT_ROOT}/lib/hook-health-check.sh" 2>/dev/null; then
        log_warning "Hook health check reported issues"
    fi

    # Initialize signals
    log_info "Initializing signal infrastructure..."
    "${PROJECT_ROOT}/lib/signal-manager.sh" init 2>/dev/null || true
    "${PROJECT_ROOT}/lib/signal-manager.sh" cleanup 2>/dev/null || true

    # Start pipeline
    log_info "Creating pipeline start signal..."
    "${PROJECT_ROOT}/lib/signal-manager.sh" create "PIPELINE_STARTED" "{\"prd\": \"$prd_file\", \"mode\": \"continuous\"}" "force" 2>/dev/null

    echo ""
    log_success "Pipeline initialized in continuous mode"
    echo ""
    echo "To continue, tell Claude:"
    echo ""
    echo "  \"Begin automated development with continuous mode enabled\""
    echo ""
    echo "Or use specific phase commands:"
    echo "  \"Validate the PRD\""
    echo "  \"Generate tasks from PRD\""
    echo "  \"Start TDD implementation\""
    echo ""
}

#######################################
# Export environment for Claude
#######################################
export_env() {
    init_config

    local enabled
    enabled=$(get_config ".enabled")

    if [[ "$enabled" == "true" ]]; then
        export CLAUDE_CONTINUOUS_MODE=true
        export CLAUDE_AUTO_APPROVE_PRD=$(get_config ".auto_approve.prd_validation")
        export CLAUDE_AUTO_APPROVE_AUDIT=$(get_config ".auto_approve.prd_audit")
        export CLAUDE_AUTO_APPROVE_TASKS=$(get_config ".auto_approve.task_breakdown")
        export CLAUDE_AUTO_APPROVE_REVIEW=$(get_config ".auto_approve.code_review")
        export CLAUDE_AUTO_APPROVE_E2E=$(get_config ".auto_approve.e2e_testing")
        export CLAUDE_AUTO_APPROVE_DEPLOY=$(get_config ".auto_approve.deployment")

        echo "Continuous mode environment exported"
        echo "Run 'claude' in this shell for auto-approve behavior"
    else
        unset CLAUDE_CONTINUOUS_MODE
        echo "Continuous mode not enabled"
    fi
}

#######################################
# Main CLI
#######################################
main() {
    local command="${1:-help}"
    shift || true

    case "$command" in
        start|enable)
            enable_continuous_mode "${1:-default}"
            ;;
        stop|disable)
            disable_continuous_mode
            ;;
        status)
            show_status
            ;;
        run)
            enable_continuous_mode "safe"
            run_pipeline "$@"
            ;;
        full)
            enable_continuous_mode "full"
            ;;
        safe)
            enable_continuous_mode "safe"
            ;;
        dev|development)
            enable_continuous_mode "development"
            ;;
        env|export)
            export_env
            ;;
        check)
            local phase="${1:-prd_validation}"
            if should_auto_approve "$phase"; then
                echo "Phase '$phase' will auto-approve"
            else
                echo "Phase '$phase' requires manual approval"
            fi
            ;;
        help|--help|-h)
            cat <<EOF
Continuous Pipeline Mode - Autonomous Development Control

Usage: $0 <command> [options]

Commands:
  start [mode]    Enable continuous mode (modes: default, safe, full, development)
  stop            Disable continuous mode (require all approvals)
  status          Show current continuous mode settings
  run [prd]       Start pipeline run in continuous mode
  env             Export environment variables for Claude
  check <phase>   Check if a phase will auto-approve

Modes:
  default         Balanced settings
  safe            Only auto-approve low-risk phases (PRD validation/audit)
  development     Fast iteration, skip non-critical reviews
  full            Maximum automation (caution: skips most reviews!)

Examples:
  $0 start safe              # Enable safe continuous mode
  $0 run PRD.md              # Run pipeline on PRD
  $0 check code_review       # Check if code review auto-approves
  $0 status                  # Show current settings

Environment Variables (after 'env' command):
  CLAUDE_CONTINUOUS_MODE     Set to 'true' when enabled
  CLAUDE_AUTO_APPROVE_*      Per-phase auto-approve settings

Phases that can auto-approve:
  prd_validation   PRD schema and format validation
  prd_audit        90-dimension quality audit
  task_breakdown   Task decomposition review
  code_review      Human code review gate
  e2e_testing      E2E and visual test approval
  deployment       Production deployment (always manual by default)
EOF
            ;;
        *)
            echo "Unknown command: $command"
            echo "Run '$0 help' for usage"
            exit 1
            ;;
    esac
}

main "$@"
