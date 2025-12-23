#!/bin/bash
# agent-creation-validator.sh - Validates new agent files and enforces curation workflow
#
# This hook detects when agent files are created or modified in the agents/ directory
# and ensures they go through proper curation via the -01-agent-formatting standards.
#
# Hook Type: PostToolUse (Write, Edit)
# Trigger: File operations on agents/-03-agents/**/*.md
#
# Enforcement Levels:
#   WARN  - Log warning, allow operation to continue
#   BLOCK - Reject the operation, require curation first
#   QUEUE - Allow operation but add to curation queue

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="${SCRIPT_DIR}/.."

# Configuration
ENFORCEMENT_LEVEL="${AGENT_CURATION_ENFORCEMENT:-WARN}"  # WARN | BLOCK | QUEUE
CURATION_QUEUE="${PROJECT_ROOT}/.claude/curation-queue.json"
CURATION_STANDARDS="${PROJECT_ROOT}/agents/-01-agent-formatting"

# Colors for output
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Logging functions
log_info() { echo -e "${BLUE}[AGENT-VALIDATOR]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[AGENT-VALIDATOR]${NC} ⚠️  $1"; }
log_error() { echo -e "${RED}[AGENT-VALIDATOR]${NC} ❌ $1"; }
log_success() { echo -e "${GREEN}[AGENT-VALIDATOR]${NC} ✅ $1"; }

# Check if file is an agent definition
is_agent_file() {
    local file="$1"

    # Must be in agents/-03-agents/ directory
    if [[ ! "$file" =~ agents/-03-agents/.*\.md$ ]]; then
        return 1
    fi

    # Must have agent frontmatter
    if [[ -f "$file" ]] && head -20 "$file" | grep -q "^name:"; then
        return 0
    fi

    return 1
}

# Check if agent has been curated (has curation record)
has_curation_record() {
    local agent_file="$1"
    local agent_name=$(basename "$agent_file" .md)
    local curation_log="${PROJECT_ROOT}/.claude/curation-logs/${agent_name}.json"

    [[ -f "$curation_log" ]]
}

# Check if agent is in curation queue
is_in_curation_queue() {
    local agent_file="$1"

    if [[ ! -f "$CURATION_QUEUE" ]]; then
        return 1
    fi

    grep -q "\"$agent_file\"" "$CURATION_QUEUE"
}

# Add agent to curation queue
add_to_curation_queue() {
    local agent_file="$1"
    local agent_name=$(basename "$agent_file" .md)
    local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    mkdir -p "$(dirname "$CURATION_QUEUE")"

    if [[ ! -f "$CURATION_QUEUE" ]]; then
        echo '{"pending": [], "completed": []}' > "$CURATION_QUEUE"
    fi

    # Add to pending queue using jq if available, otherwise simple append
    if command -v jq &> /dev/null; then
        local entry="{\"file\": \"$agent_file\", \"name\": \"$agent_name\", \"added\": \"$timestamp\", \"status\": \"pending\"}"
        jq --argjson entry "$entry" '.pending += [$entry]' "$CURATION_QUEUE" > "${CURATION_QUEUE}.tmp"
        mv "${CURATION_QUEUE}.tmp" "$CURATION_QUEUE"
    else
        log_warn "jq not available, using simple queue format"
        echo "$timestamp|$agent_file|pending" >> "${CURATION_QUEUE}.simple"
    fi
}

# Validate agent against formatting standards
validate_agent_structure() {
    local agent_file="$1"
    local issues=()

    if [[ ! -f "$agent_file" ]]; then
        issues+=("File does not exist")
        echo "${issues[*]}"
        return 1
    fi

    local content=$(cat "$agent_file")

    # Check for required frontmatter fields
    if ! echo "$content" | head -50 | grep -q "^name:"; then
        issues+=("Missing 'name' field in frontmatter")
    fi

    if ! echo "$content" | head -50 | grep -q "^tier:"; then
        issues+=("Missing 'tier' field (focused|expert|phd)")
    fi

    if ! echo "$content" | head -50 | grep -q "^model:"; then
        issues+=("Missing 'model' field (haiku|sonnet|opus)")
    fi

    if ! echo "$content" | head -100 | grep -q "^tools:"; then
        issues+=("Missing 'tools' configuration")
    fi

    if ! echo "$content" | head -100 | grep -q "^cognitive_modes:"; then
        issues+=("Missing 'cognitive_modes' definition")
    fi

    if ! echo "$content" | head -100 | grep -q "^ensemble_roles:"; then
        issues+=("Missing 'ensemble_roles' definition")
    fi

    if ! echo "$content" | head -100 | grep -q "^escalation:"; then
        issues+=("Missing 'escalation' configuration")
    fi

    # Check for Identity section
    if ! echo "$content" | grep -q "^## Identity"; then
        issues+=("Missing '## Identity' section")
    fi

    # Check for Instructions section
    if ! echo "$content" | grep -q "^## Instructions"; then
        issues+=("Missing '## Instructions' section")
    fi

    # Check for Never section
    if ! echo "$content" | grep -q "^## Never"; then
        issues+=("Missing '## Never' section (explicit anti-patterns)")
    fi

    # Check for Specializations section
    if ! echo "$content" | grep -q "^## Specializations"; then
        issues+=("Missing '## Specializations' section")
    fi

    # Check for Knowledge Sources section
    if ! echo "$content" | grep -q "^## Knowledge Sources"; then
        issues+=("Missing '## Knowledge Sources' section")
    fi

    # Check for Output Format section
    if ! echo "$content" | grep -q "^## Output Format"; then
        issues+=("Missing '## Output Format' section")
    fi

    if [[ ${#issues[@]} -gt 0 ]]; then
        printf '%s\n' "${issues[@]}"
        return 1
    fi

    return 0
}

# Check knowledge sources quality
check_knowledge_sources() {
    local agent_file="$1"
    local warnings=()

    local content=$(cat "$agent_file")

    # Extract knowledge sources section
    local ks_section=$(echo "$content" | sed -n '/^## Knowledge Sources/,/^## /p' | head -n -1)

    # Check for authoritative references
    if ! echo "$ks_section" | grep -qE "(https?://|References:)"; then
        warnings+=("No external references in Knowledge Sources")
    fi

    # Check for MCP servers
    if ! echo "$content" | grep -q "mcp_servers:"; then
        warnings+=("No MCP servers configured")
    fi

    # Check for local knowledge paths
    if ! echo "$ks_section" | grep -qE "(Local:|./mcp/|-04-knowledge/)"; then
        warnings+=("No local knowledge paths defined")
    fi

    if [[ ${#warnings[@]} -gt 0 ]]; then
        printf '%s\n' "${warnings[@]}"
    fi
}

# Main validation function
validate_agent() {
    local agent_file="$1"
    local is_new="${2:-false}"

    echo ""
    echo "╔═══════════════════════════════════════════════════════════════════════╗"
    echo "║              AGENT CREATION VALIDATOR                                  ║"
    echo "╠═══════════════════════════════════════════════════════════════════════╣"
    printf "║  File: %-62s ║\n" "$(basename "$agent_file")"
    printf "║  Path: %-62s ║\n" "${agent_file#$PROJECT_ROOT/}"
    echo "╚═══════════════════════════════════════════════════════════════════════╝"
    echo ""

    # Check structure
    log_info "Validating agent structure..."
    local structure_issues=$(validate_agent_structure "$agent_file" 2>&1)
    local structure_result=$?

    if [[ $structure_result -ne 0 ]]; then
        log_warn "Structure issues found:"
        echo "$structure_issues" | while read -r issue; do
            echo "    • $issue"
        done
        echo ""
    else
        log_success "Structure validation passed"
    fi

    # Check knowledge sources
    log_info "Checking knowledge sources..."
    local ks_warnings=$(check_knowledge_sources "$agent_file" 2>&1)

    if [[ -n "$ks_warnings" ]]; then
        log_warn "Knowledge source concerns:"
        echo "$ks_warnings" | while read -r warning; do
            echo "    • $warning"
        done
        echo ""
    else
        log_success "Knowledge sources look good"
    fi

    # Check curation status
    if has_curation_record "$agent_file"; then
        log_success "Agent has been curated"
    else
        log_warn "Agent has NOT been curated through -01-agent-formatting standards"
        echo ""
        echo "╔═══════════════════════════════════════════════════════════════════════╗"
        echo "║              CURATION REQUIRED                                         ║"
        echo "╠═══════════════════════════════════════════════════════════════════════╣"
        echo "║                                                                        ║"
        echo "║  New agents MUST be curated using the agent-curator skill:            ║"
        echo "║                                                                        ║"
        echo "║    /agent-curator agent=$(basename "$agent_file")                      ║"
        echo "║                                                                        ║"
        echo "║  This ensures alignment with:                                          ║"
        echo "║    • AGENT-CREATION-GUIDE.md                                          ║"
        echo "║    • CURATION-CHECKLIST.md                                            ║"
        echo "║    • KNOWLEDGE-SOURCES.md                                             ║"
        echo "║    • TIER-CLASSIFICATION.md                                           ║"
        echo "║    • MCP-INTEGRATION.md                                               ║"
        echo "║                                                                        ║"
        echo "╚═══════════════════════════════════════════════════════════════════════╝"
        echo ""

        case "$ENFORCEMENT_LEVEL" in
            BLOCK)
                log_error "BLOCKING: Agent creation requires curation first"
                log_error "Set AGENT_CURATION_ENFORCEMENT=WARN to allow uncurated agents"
                return 1
                ;;
            QUEUE)
                log_warn "Adding agent to curation queue"
                add_to_curation_queue "$agent_file"
                log_info "View queue: cat .claude/curation-queue.json"
                return 0
                ;;
            WARN)
                log_warn "Agent created without curation (enforcement=WARN)"
                log_info "Please run curation before using in production"
                return 0
                ;;
        esac
    fi

    return 0
}

# Show curation queue
show_queue() {
    if [[ ! -f "$CURATION_QUEUE" ]]; then
        log_info "No agents in curation queue"
        return 0
    fi

    echo ""
    echo "╔═══════════════════════════════════════════════════════════════════════╗"
    echo "║              CURATION QUEUE                                            ║"
    echo "╠═══════════════════════════════════════════════════════════════════════╣"

    if command -v jq &> /dev/null; then
        jq -r '.pending[] | "║  • \(.name) - added \(.added)"' "$CURATION_QUEUE" 2>/dev/null || echo "║  (empty)"
    else
        cat "${CURATION_QUEUE}.simple" 2>/dev/null | while read -r line; do
            echo "║  • $line"
        done
    fi

    echo "╚═══════════════════════════════════════════════════════════════════════╝"
    echo ""
}

# Usage
usage() {
    cat << 'EOF'
Agent Creation Validator
========================

Validates new agent files against -01-agent-formatting standards and
enforces the curation workflow.

USAGE:
  ./hooks/agent-creation-validator.sh <command> [options]

COMMANDS:
  validate <agent-file>    Validate a specific agent file
  queue                    Show agents pending curation
  check-all               Check all agents in -03-agents/

ENVIRONMENT:
  AGENT_CURATION_ENFORCEMENT    WARN | BLOCK | QUEUE (default: WARN)
    WARN  - Log warning but allow uncurated agents
    BLOCK - Reject operations on uncurated agents
    QUEUE - Allow but add to curation queue

INTEGRATION:
  This hook is designed to be called by post-tool-use hooks when
  Write or Edit operations target agents/-03-agents/**/*.md files.

EXAMPLES:
  # Validate a specific agent
  ./hooks/agent-creation-validator.sh validate agents/-03-agents/network/wifi-expert.md

  # Show curation queue
  ./hooks/agent-creation-validator.sh queue

  # Block mode - require curation before agent creation
  AGENT_CURATION_ENFORCEMENT=BLOCK ./hooks/agent-creation-validator.sh validate ...
EOF
}

# Main entry point
main() {
    local command="${1:-}"

    case "$command" in
        validate)
            local agent_file="${2:-}"
            if [[ -z "$agent_file" ]]; then
                log_error "Missing agent file path"
                usage
                exit 1
            fi
            validate_agent "$agent_file" true
            ;;
        queue)
            show_queue
            ;;
        check-all)
            log_info "Checking all agents in -03-agents/..."
            find "${PROJECT_ROOT}/agents/-03-agents" -name "*.md" -type f | while read -r agent; do
                validate_agent "$agent" false
            done
            ;;
        --help|-h)
            usage
            ;;
        *)
            # Called as hook - check if file is agent
            local target_file="${1:-}"
            if is_agent_file "$target_file"; then
                validate_agent "$target_file" true
            fi
            ;;
    esac
}

main "$@"
