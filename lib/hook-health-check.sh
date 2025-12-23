#!/usr/bin/env bash
#
# Hook Health Check - Validates all pipeline hooks are functional
#
# Run at pipeline start to ensure hooks are:
# - Present and executable
# - Have valid syntax (shellcheck if available)
# - Have required dependencies
# - Not corrupted (checksum verification)
#

set -euo pipefail

# Configuration
readonly HOOK_DIR="${CLAUDE_HOOK_DIR:-.claude/hooks}"
readonly CHECKSUM_FILE="${HOOK_DIR}/.hook-checksums"
readonly HEALTH_REPORT="${CLAUDE_HEALTH_REPORT:-.claude/reports/hook-health.json}"

# Colors
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[0;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m'

# Required hooks for pipeline operation
readonly REQUIRED_HOOKS=(
    "skill-activation-prompt.sh"
    "post-tool-use-tracker.sh"
    "pre-implementation-validator.sh"
    "anti-mock-enforcer.sh"
    "security-validator.sh"
    "worktree-enforcer.sh"
    "code-quality-validator.sh"
    "test-quality-validator.sh"
)

# Optional but recommended hooks
readonly RECOMMENDED_HOOKS=(
    "performance-validator.sh"
    "load-test-validator.sh"
    "version-checker.sh"
)

# Track issues
declare -a ERRORS=()
declare -a WARNINGS=()
declare -i HOOKS_CHECKED=0
declare -i HOOKS_PASSED=0

#######################################
# Log with formatting
#######################################
log_info() { echo -e "${BLUE}ℹ${NC} $1"; }
log_success() { echo -e "${GREEN}✓${NC} $1"; }
log_warning() { echo -e "${YELLOW}⚠${NC} $1"; WARNINGS+=("$1"); }
log_error() { echo -e "${RED}✗${NC} $1"; ERRORS+=("$1"); }

#######################################
# Check if hook file exists and is executable
#######################################
check_hook_exists() {
    local hook="$1"
    local hook_path="$HOOK_DIR/$hook"

    if [[ ! -f "$hook_path" ]]; then
        return 1
    fi

    if [[ ! -x "$hook_path" ]]; then
        chmod +x "$hook_path" 2>/dev/null || return 2
    fi

    return 0
}

#######################################
# Validate hook syntax with shellcheck
#######################################
check_hook_syntax() {
    local hook="$1"
    local hook_path="$HOOK_DIR/$hook"

    if command -v shellcheck &> /dev/null; then
        if ! shellcheck -S error "$hook_path" 2>/dev/null; then
            return 1
        fi
    fi

    # Basic bash syntax check
    if ! bash -n "$hook_path" 2>/dev/null; then
        return 2
    fi

    return 0
}

#######################################
# Check hook dependencies
#######################################
check_hook_dependencies() {
    local hook="$1"
    local hook_path="$HOOK_DIR/$hook"
    local missing_deps=()

    # Extract common dependencies from hook
    if grep -q "jq " "$hook_path" 2>/dev/null; then
        command -v jq &> /dev/null || missing_deps+=("jq")
    fi

    if grep -q "git " "$hook_path" 2>/dev/null; then
        command -v git &> /dev/null || missing_deps+=("git")
    fi

    if grep -q "npm " "$hook_path" 2>/dev/null; then
        command -v npm &> /dev/null || missing_deps+=("npm")
    fi

    if grep -q "python" "$hook_path" 2>/dev/null; then
        command -v python3 &> /dev/null || command -v python &> /dev/null || missing_deps+=("python")
    fi

    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        echo "${missing_deps[*]}"
        return 1
    fi

    return 0
}

#######################################
# Compute checksum for integrity verification
#######################################
compute_checksum() {
    local file="$1"

    if command -v sha256sum &> /dev/null; then
        sha256sum "$file" | awk '{print $1}'
    elif command -v shasum &> /dev/null; then
        shasum -a 256 "$file" | awk '{print $1}'
    else
        # Fallback to md5
        md5sum "$file" 2>/dev/null | awk '{print $1}' || md5 -q "$file" 2>/dev/null
    fi
}

#######################################
# Verify hook integrity against stored checksum
#######################################
verify_hook_integrity() {
    local hook="$1"
    local hook_path="$HOOK_DIR/$hook"

    if [[ ! -f "$CHECKSUM_FILE" ]]; then
        # First run, no checksums stored yet
        return 0
    fi

    local stored_checksum
    stored_checksum=$(grep "^$hook:" "$CHECKSUM_FILE" 2>/dev/null | cut -d: -f2)

    if [[ -z "$stored_checksum" ]]; then
        # Hook not in checksum file (new hook)
        return 0
    fi

    local current_checksum
    current_checksum=$(compute_checksum "$hook_path")

    if [[ "$stored_checksum" != "$current_checksum" ]]; then
        return 1
    fi

    return 0
}

#######################################
# Update stored checksums
#######################################
update_checksums() {
    echo "# Hook checksums - generated $(date -u +"%Y-%m-%dT%H:%M:%SZ")" > "$CHECKSUM_FILE"

    for hook_file in "$HOOK_DIR"/*.sh; do
        [[ -f "$hook_file" ]] || continue
        local hook
        hook=$(basename "$hook_file")
        local checksum
        checksum=$(compute_checksum "$hook_file")
        echo "$hook:$checksum" >> "$CHECKSUM_FILE"
    done

    chmod 600 "$CHECKSUM_FILE"
    log_success "Hook checksums updated"
}

#######################################
# Check a single hook
#######################################
check_hook() {
    local hook="$1"
    local required="${2:-false}"
    local hook_path="$HOOK_DIR/$hook"

    ((HOOKS_CHECKED++))

    echo -e "\nChecking: $hook"

    # Existence check
    if ! check_hook_exists "$hook"; then
        if [[ "$required" == "true" ]]; then
            log_error "MISSING (required): $hook"
            return 1
        else
            log_warning "Missing (optional): $hook"
            return 0
        fi
    fi

    # Syntax check
    local syntax_result
    if ! syntax_result=$(check_hook_syntax "$hook"); then
        log_error "Syntax error in $hook"
        return 1
    fi
    log_success "Syntax valid"

    # Dependency check
    local missing_deps
    if missing_deps=$(check_hook_dependencies "$hook"); then
        log_success "Dependencies satisfied"
    else
        log_warning "Missing dependencies for $hook: $missing_deps"
    fi

    # Integrity check
    if ! verify_hook_integrity "$hook"; then
        log_warning "Hook modified since last check: $hook"
    else
        log_success "Integrity verified"
    fi

    ((HOOKS_PASSED++))
    return 0
}

#######################################
# Check Claude Code version compatibility
#######################################
check_claude_version() {
    echo -e "\n${BLUE}Checking Claude Code version...${NC}"

    if ! command -v claude &> /dev/null; then
        log_error "Claude Code CLI not found"
        return 1
    fi

    local version
    version=$(claude --version 2>/dev/null | head -1 || echo "unknown")

    # Known problematic versions for hooks
    local problematic_versions=("2.0.26" "2.0.27" "2.0.28" "2.0.29" "2.0.30" "2.0.31" "2.0.32")

    for bad_version in "${problematic_versions[@]}"; do
        if [[ "$version" == *"$bad_version"* ]]; then
            log_warning "Claude Code version $bad_version has known hook reliability issues"
            log_warning "Consider upgrading to latest version"
            return 0
        fi
    done

    log_success "Claude Code version: $version"
    return 0
}

#######################################
# Generate health report
#######################################
generate_report() {
    local status="healthy"
    [[ ${#ERRORS[@]} -gt 0 ]] && status="unhealthy"
    [[ ${#WARNINGS[@]} -gt 0 && "$status" == "healthy" ]] && status="degraded"

    mkdir -p "$(dirname "$HEALTH_REPORT")"

    cat > "$HEALTH_REPORT" <<EOF
{
  "timestamp": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "status": "$status",
  "hooks_checked": $HOOKS_CHECKED,
  "hooks_passed": $HOOKS_PASSED,
  "errors": $(printf '%s\n' "${ERRORS[@]:-}" | jq -R -s 'split("\n") | map(select(length > 0))'),
  "warnings": $(printf '%s\n' "${WARNINGS[@]:-}" | jq -R -s 'split("\n") | map(select(length > 0))'),
  "claude_version": "$(claude --version 2>/dev/null | head -1 || echo "unknown")"
}
EOF

    echo -e "\nReport saved to: $HEALTH_REPORT"
}

#######################################
# Main health check
#######################################
main() {
    local update_checksums_flag=false
    local verbose=false

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --update-checksums)
                update_checksums_flag=true
                shift
                ;;
            --verbose|-v)
                verbose=true
                shift
                ;;
            --help|-h)
                cat <<EOF
Hook Health Check - Validate pipeline hooks

Usage: $0 [options]

Options:
  --update-checksums  Update stored checksums (after intentional changes)
  --verbose, -v       Show detailed output
  --help, -h          Show this help

The health check validates:
  - Required hooks are present and executable
  - Hook syntax is valid (bash -n, shellcheck)
  - Hook dependencies are available
  - Hooks haven't been tampered with (checksum)
  - Claude Code version is compatible

Exit codes:
  0 - All checks passed
  1 - Critical errors found (required hooks missing/broken)
  2 - Warnings only (optional hooks, outdated version)
EOF
                exit 0
                ;;
            *)
                echo "Unknown option: $1"
                exit 1
                ;;
        esac
    done

    echo "═══════════════════════════════════════════════════════════════"
    echo "  HOOK HEALTH CHECK"
    echo "═══════════════════════════════════════════════════════════════"

    # Check hook directory exists
    if [[ ! -d "$HOOK_DIR" ]]; then
        log_error "Hook directory not found: $HOOK_DIR"
        echo "Run the installer first: bash install.sh"
        exit 1
    fi

    # Check Claude Code version
    check_claude_version

    # Check required hooks
    echo -e "\n${BLUE}Checking required hooks...${NC}"
    for hook in "${REQUIRED_HOOKS[@]}"; do
        check_hook "$hook" "true"
    done

    # Check recommended hooks
    echo -e "\n${BLUE}Checking recommended hooks...${NC}"
    for hook in "${RECOMMENDED_HOOKS[@]}"; do
        check_hook "$hook" "false"
    done

    # Update checksums if requested
    if [[ "$update_checksums_flag" == "true" ]]; then
        echo ""
        update_checksums
    fi

    # Generate report
    generate_report

    # Summary
    echo ""
    echo "═══════════════════════════════════════════════════════════════"
    echo "  SUMMARY"
    echo "═══════════════════════════════════════════════════════════════"
    echo "Hooks checked: $HOOKS_CHECKED"
    echo "Hooks passed:  $HOOKS_PASSED"
    echo "Errors:        ${#ERRORS[@]}"
    echo "Warnings:      ${#WARNINGS[@]}"

    if [[ ${#ERRORS[@]} -gt 0 ]]; then
        echo -e "\n${RED}HEALTH CHECK FAILED${NC}"
        echo "Critical issues must be resolved before running pipeline."
        exit 1
    elif [[ ${#WARNINGS[@]} -gt 0 ]]; then
        echo -e "\n${YELLOW}HEALTH CHECK PASSED WITH WARNINGS${NC}"
        echo "Pipeline can run but some features may be degraded."
        exit 2
    else
        echo -e "\n${GREEN}HEALTH CHECK PASSED${NC}"
        echo "All hooks are healthy. Pipeline is ready."
        exit 0
    fi
}

# Run if executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
