#!/usr/bin/env bash
#
# Signal Manager - Authenticated signal file management
#
# Provides HMAC-authenticated signal files with expiration to prevent:
# - Manual signal creation to skip phases
# - Stale signals triggering wrong phases
# - Signal tampering
#

set -euo pipefail

# Configuration
readonly SIGNAL_DIR="${CLAUDE_SIGNAL_DIR:-.claude/.signals}"
readonly SIGNAL_SECRET_FILE="${CLAUDE_SIGNAL_SECRET:-.claude/.signal-secret}"
readonly SIGNAL_EXPIRATION_HOURS="${SIGNAL_EXPIRATION_HOURS:-24}"
readonly SIGNAL_LOG="${SIGNAL_LOG:-/tmp/claude-signal-audit.log}"
readonly ENFORCE_SIGNAL_CHAIN="${ENFORCE_SIGNAL_CHAIN:-true}"

# Signal chain dependencies - each signal requires its predecessors
# Format: SIGNAL_NAME requires [PREDECESSOR1, PREDECESSOR2, ...]
declare -A SIGNAL_CHAIN=(
    # Phase 2 requires Phase 1 (Ideation) or pipeline start
    ["PHASE2_COMPLETE"]="PIPELINE_STARTED"
    # Phase 3 requires Phase 2
    ["PRD_VALIDATED"]="PHASE2_COMPLETE"
    # Phase 4 requires Phase 3
    ["PRD_AUDIT_COMPLETE"]="PRD_VALIDATED"
    # Phase 5 requires Phase 4
    ["PHASE5_START"]="PRD_AUDIT_COMPLETE|PRD_SKIPPED"
    # Phase 5 completion (can follow PHASE5_START or skip to COUPLING_ANALYZED via use-existing-tasks)
    ["PHASE5_COMPLETE"]="PHASE5_START|COUPLING_ANALYZED"
    # Phase 5.1 (Task Review) requires Phase 5
    ["TASKS_APPROVED"]="PHASE5_COMPLETE"
    # Phase 5.2 (Coupling Analysis) requires Phase 5.1
    ["COUPLING_ANALYZED"]="TASKS_APPROVED"
    # Phase 6 requires Phase 5.2
    ["PHASE6_SPECS_CREATED"]="COUPLING_ANALYZED"
    # Phase 7 requires Phase 6
    ["PHASE7_COMPLETE"]="PHASE6_SPECS_CREATED"
    # Code review requires Phase 7
    ["CODE_REVIEW_APPROVED"]="PHASE7_COMPLETE"
    # Phase 9 requires code review
    ["PHASE9_COMPLETE"]="CODE_REVIEW_APPROVED"
    # Phase 10 requires Phase 9
    ["PHASE10_COMPLETE"]="PHASE9_COMPLETE"
    # Phase 11 requires Phase 10
    ["PHASE11_COMPLETE"]="PHASE10_COMPLETE"
    # Deployment success/failure require Phase 10 complete
    ["DEPLOYED_TO_PRODUCTION"]="PHASE10_COMPLETE"
    ["DEPLOYMENT_FAILED"]="PHASE10_COMPLETE"

    # Error signals with recovery paths
    ["PRD_VALIDATION_FAILED"]="PHASE2_COMPLETE"
    ["PRD_AUDIT_BLOCKED"]="PRD_VALIDATED"
    ["CODE_REVIEW_REJECTED"]="PHASE7_COMPLETE"
    # GUARDIAN_HALT has no predecessor - can trigger during any phase 6-9
    ["GUARDIAN_HALT"]=""
)

# Colors for output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[0;33m'
readonly NC='\033[0m'

#######################################
# Initialize signal infrastructure
# Creates signal directory and secret if not exists
#######################################
init_signals() {
    mkdir -p "$SIGNAL_DIR"

    # Generate secret if not exists
    if [[ ! -f "$SIGNAL_SECRET_FILE" ]]; then
        # Generate 32-byte random secret
        if command -v openssl &> /dev/null; then
            openssl rand -hex 32 > "$SIGNAL_SECRET_FILE"
        else
            # Fallback to /dev/urandom
            head -c 32 /dev/urandom | xxd -p > "$SIGNAL_SECRET_FILE"
        fi
        chmod 600 "$SIGNAL_SECRET_FILE"
        log_signal "INFO" "Signal secret initialized"
    fi
}

#######################################
# Log signal operations for audit trail
# Arguments:
#   $1 - Log level (INFO, WARN, ERROR, SECURITY)
#   $2 - Message
#######################################
log_signal() {
    local level="$1"
    local message="$2"
    local timestamp
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    echo "[$timestamp] [$level] $message" >> "$SIGNAL_LOG"
}

#######################################
# Compute HMAC signature for signal content
# Arguments:
#   $1 - Signal content to sign
# Returns:
#   HMAC-SHA256 signature
#######################################
compute_signature() {
    local content="$1"
    local secret

    if [[ ! -f "$SIGNAL_SECRET_FILE" ]]; then
        init_signals
    fi

    secret=$(cat "$SIGNAL_SECRET_FILE")

    if command -v openssl &> /dev/null; then
        echo -n "$content" | openssl dgst -sha256 -hmac "$secret" -hex | awk '{print $2}'
    else
        # Fallback warning
        log_signal "WARN" "OpenSSL not available, using weak signature"
        echo -n "$content$secret" | sha256sum | awk '{print $1}'
    fi
}

#######################################
# Check if required predecessor signals exist
# Arguments:
#   $1 - Signal name to check predecessors for
# Returns:
#   0 if predecessors satisfied (or none required), 1 if missing
#######################################
check_signal_predecessors() {
    local signal_name="$1"
    local required_preds="${SIGNAL_CHAIN[$signal_name]:-}"

    # No predecessors required
    if [[ -z "$required_preds" ]]; then
        return 0
    fi

    # Split by | (OR logic - any one predecessor is sufficient)
    IFS='|' read -ra pred_options <<< "$required_preds"

    for pred in "${pred_options[@]}"; do
        if signal_exists "$pred" 2>/dev/null; then
            log_signal "INFO" "Predecessor satisfied: $pred for $signal_name"
            return 0
        fi
    done

    # None of the required predecessors exist
    log_signal "SECURITY" "CHAIN VIOLATION: $signal_name requires one of: $required_preds"
    echo -e "${RED}✗${NC} Signal chain violation: $signal_name"
    echo "  Required predecessor(s): $required_preds"
    echo "  None of these signals exist or are valid."
    return 1
}

#######################################
# Create an authenticated signal file
# Arguments:
#   $1 - Signal name (e.g., "PHASE5_COMPLETE")
#   $2 - Optional JSON payload
#   $3 - Optional: "force" to bypass chain validation (use with caution)
# Creates:
#   .claude/.signals/<signal-name>.json
#######################################
create_signal() {
    local signal_name="$1"
    local payload="${2:-{}}"
    local force="${3:-}"
    local signal_file="$SIGNAL_DIR/${signal_name}.json"
    local timestamp
    local expiration
    local signature
    local content

    init_signals

    # Enforce signal chain unless bypassed
    if [[ "$ENFORCE_SIGNAL_CHAIN" == "true" && "$force" != "force" ]]; then
        if ! check_signal_predecessors "$signal_name"; then
            log_signal "ERROR" "Signal creation blocked due to chain violation: $signal_name"
            echo -e "${RED}✗${NC} Cannot create signal: chain validation failed"
            echo "  Use 'force' as third parameter to bypass (NOT RECOMMENDED)"
            return 1
        fi
    elif [[ "$force" == "force" ]]; then
        log_signal "WARN" "Signal chain validation bypassed for: $signal_name"
        echo -e "${YELLOW}⚠${NC} Chain validation bypassed (forced)"
    fi

    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    expiration=$(date -u -v+${SIGNAL_EXPIRATION_HOURS}H +"%Y-%m-%dT%H:%M:%SZ" 2>/dev/null || \
                 date -u -d "+${SIGNAL_EXPIRATION_HOURS} hours" +"%Y-%m-%dT%H:%M:%SZ")

    # Build content for signing (deterministic order)
    content=$(cat <<EOF
{
  "signal": "$signal_name",
  "created_at": "$timestamp",
  "expires_at": "$expiration",
  "payload": $payload
}
EOF
)

    signature=$(compute_signature "$content")

    # Write authenticated signal
    cat > "$signal_file" <<EOF
{
  "signal": "$signal_name",
  "created_at": "$timestamp",
  "expires_at": "$expiration",
  "payload": $payload,
  "signature": "$signature"
}
EOF

    log_signal "INFO" "Signal created: $signal_name (expires: $expiration)"
    echo -e "${GREEN}✓${NC} Signal created: $signal_name"
}

#######################################
# Verify a signal file's authenticity and freshness
# Arguments:
#   $1 - Signal name or file path
# Returns:
#   0 if valid, 1 if invalid/expired/tampered
#######################################
verify_signal() {
    local signal_input="$1"
    local signal_file
    local signal_name
    local stored_signature
    local computed_signature
    local expires_at
    local current_time
    local content_without_sig

    # Determine file path
    if [[ -f "$signal_input" ]]; then
        signal_file="$signal_input"
    else
        signal_file="$SIGNAL_DIR/${signal_input}.json"
    fi

    # Check existence
    if [[ ! -f "$signal_file" ]]; then
        log_signal "WARN" "Signal not found: $signal_input"
        return 1
    fi

    signal_name=$(jq -r '.signal' "$signal_file" 2>/dev/null)

    # Check expiration
    expires_at=$(jq -r '.expires_at' "$signal_file" 2>/dev/null)
    if [[ -n "$expires_at" && "$expires_at" != "null" ]]; then
        current_time=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
        if [[ "$current_time" > "$expires_at" ]]; then
            log_signal "SECURITY" "Expired signal detected: $signal_name (expired: $expires_at)"
            echo -e "${RED}✗${NC} Signal expired: $signal_name"
            # Auto-cleanup expired signal
            rm -f "$signal_file"
            return 1
        fi
    fi

    # Verify signature
    stored_signature=$(jq -r '.signature' "$signal_file" 2>/dev/null)
    if [[ -z "$stored_signature" || "$stored_signature" == "null" ]]; then
        log_signal "SECURITY" "Unsigned signal detected: $signal_name"
        echo -e "${RED}✗${NC} Unsigned signal (possible tampering): $signal_name"
        return 1
    fi

    # Reconstruct content for verification
    content_without_sig=$(jq 'del(.signature)' "$signal_file" 2>/dev/null)
    computed_signature=$(compute_signature "$content_without_sig")

    if [[ "$stored_signature" != "$computed_signature" ]]; then
        log_signal "SECURITY" "TAMPERED signal detected: $signal_name"
        echo -e "${RED}✗${NC} Signal tampered: $signal_name (signature mismatch)"
        return 1
    fi

    log_signal "INFO" "Signal verified: $signal_name"
    echo -e "${GREEN}✓${NC} Signal valid: $signal_name"
    return 0
}

#######################################
# Check if a signal exists and is valid
# Arguments:
#   $1 - Signal name
# Returns:
#   0 if exists and valid, 1 otherwise
#######################################
signal_exists() {
    local signal_name="$1"
    local signal_file="$SIGNAL_DIR/${signal_name}.json"

    [[ -f "$signal_file" ]] && verify_signal "$signal_name" > /dev/null 2>&1
}

#######################################
# Get signal payload
# Arguments:
#   $1 - Signal name
# Returns:
#   JSON payload if valid, empty if invalid
#######################################
get_signal_payload() {
    local signal_name="$1"
    local signal_file="$SIGNAL_DIR/${signal_name}.json"

    if verify_signal "$signal_name" > /dev/null 2>&1; then
        jq '.payload' "$signal_file" 2>/dev/null
    fi
}

#######################################
# Delete a signal
# Arguments:
#   $1 - Signal name
#######################################
delete_signal() {
    local signal_name="$1"
    local signal_file="$SIGNAL_DIR/${signal_name}.json"

    if [[ -f "$signal_file" ]]; then
        rm -f "$signal_file"
        log_signal "INFO" "Signal deleted: $signal_name"
        echo -e "${GREEN}✓${NC} Signal deleted: $signal_name"
    fi
}

#######################################
# Cleanup all expired signals
# Should be run periodically or at pipeline start
#######################################
cleanup_expired_signals() {
    local count=0
    local current_time
    current_time=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    for signal_file in "$SIGNAL_DIR"/*.json; do
        [[ -f "$signal_file" ]] || continue

        local expires_at
        expires_at=$(jq -r '.expires_at' "$signal_file" 2>/dev/null)

        if [[ -n "$expires_at" && "$expires_at" != "null" && "$current_time" > "$expires_at" ]]; then
            local signal_name
            signal_name=$(jq -r '.signal' "$signal_file")
            rm -f "$signal_file"
            log_signal "INFO" "Expired signal cleaned up: $signal_name"
            ((count++))
        fi
    done

    if [[ $count -gt 0 ]]; then
        echo -e "${YELLOW}⚠${NC} Cleaned up $count expired signal(s)"
    fi
}

#######################################
# List all current signals with status
#######################################
list_signals() {
    local current_time
    current_time=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    echo "Current Signals:"
    echo "================"

    for signal_file in "$SIGNAL_DIR"/*.json; do
        [[ -f "$signal_file" ]] || continue

        local signal_name expires_at status
        signal_name=$(jq -r '.signal' "$signal_file" 2>/dev/null)
        expires_at=$(jq -r '.expires_at' "$signal_file" 2>/dev/null)

        if verify_signal "$signal_name" > /dev/null 2>&1; then
            status="${GREEN}VALID${NC}"
        elif [[ "$current_time" > "$expires_at" ]]; then
            status="${RED}EXPIRED${NC}"
        else
            status="${RED}INVALID${NC}"
        fi

        echo -e "  $signal_name: $status (expires: $expires_at)"
    done
}

#######################################
# Validate signal chain for phase transitions
# Ensures proper phase ordering
# Arguments:
#   $1 - Current phase signal to create
#   $2... - Required predecessor signals
#######################################
validate_signal_chain() {
    local new_signal="$1"
    shift
    local predecessors=("$@")

    for pred in "${predecessors[@]}"; do
        if ! signal_exists "$pred"; then
            log_signal "ERROR" "Signal chain violation: $pred required before $new_signal"
            echo -e "${RED}✗${NC} Cannot create $new_signal: missing prerequisite $pred"
            return 1
        fi
    done

    return 0
}

#######################################
# Main CLI interface
#######################################
main() {
    local command="${1:-help}"
    shift || true

    case "$command" in
        init)
            init_signals
            echo -e "${GREEN}✓${NC} Signal infrastructure initialized"
            ;;
        create)
            if [[ $# -lt 1 ]]; then
                echo "Usage: $0 create <signal-name> [json-payload] [force]"
                exit 1
            fi
            create_signal "$1" "${2:-{}}" "${3:-}"
            ;;
        verify)
            if [[ $# -lt 1 ]]; then
                echo "Usage: $0 verify <signal-name>"
                exit 1
            fi
            verify_signal "$1"
            ;;
        exists)
            if [[ $# -lt 1 ]]; then
                echo "Usage: $0 exists <signal-name>"
                exit 1
            fi
            signal_exists "$1"
            ;;
        payload)
            if [[ $# -lt 1 ]]; then
                echo "Usage: $0 payload <signal-name>"
                exit 1
            fi
            get_signal_payload "$1"
            ;;
        delete)
            if [[ $# -lt 1 ]]; then
                echo "Usage: $0 delete <signal-name>"
                exit 1
            fi
            delete_signal "$1"
            ;;
        cleanup)
            cleanup_expired_signals
            ;;
        list)
            list_signals
            ;;
        chain)
            if [[ $# -lt 2 ]]; then
                echo "Usage: $0 chain <new-signal> <predecessor1> [predecessor2...]"
                exit 1
            fi
            validate_signal_chain "$@"
            ;;
        help|--help|-h)
            cat <<EOF
Signal Manager - Authenticated signal file management

Usage: $0 <command> [arguments]

Commands:
  init                           Initialize signal infrastructure
  create <name> [payload] [force] Create an authenticated signal (chain validated)
  verify <name>                  Verify signal authenticity and freshness
  exists <name>                  Check if signal exists and is valid
  payload <name>                 Get signal payload (if valid)
  delete <name>                  Delete a signal
  cleanup                        Remove all expired signals
  list                           List all signals with status
  chain <new> <pred...>          Validate signal chain before creation

Signal Chain Enforcement:
  Signals are validated against a dependency chain to prevent phase skipping.
  For example, PHASE11_COMPLETE requires PHASE10_COMPLETE to exist first.
  Use 'force' parameter to bypass (NOT RECOMMENDED for production).

Environment Variables:
  CLAUDE_SIGNAL_DIR        Signal directory (default: .claude/.signals)
  CLAUDE_SIGNAL_SECRET     Secret file path (default: .claude/.signal-secret)
  SIGNAL_EXPIRATION_HOURS  Signal TTL in hours (default: 24)
  SIGNAL_LOG               Audit log path (default: /tmp/claude-signal-audit.log)
  ENFORCE_SIGNAL_CHAIN     Enable chain validation (default: true)

Examples:
  $0 create PIPELINE_STARTED '{}'         # Start pipeline (no predecessor)
  $0 create PHASE7_COMPLETE '{"task": 1}' # Requires PHASE6_SPECS_CREATED
  $0 create PHASE11_COMPLETE '{}' force   # Bypass chain (dangerous!)
  $0 verify PHASE7_COMPLETE
  $0 cleanup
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
