#!/usr/bin/env bash
#
# Plan Digest Generator
# Creates a lightweight plan digest from PRD and ideation documents
# for use by the Plan Guardian agent.
#

set -euo pipefail

# Configuration
readonly DIGEST_FILE="${CLAUDE_PLAN_DIGEST:-.claude/plan-digest.json}"
readonly PRD_FILE="${PRD_PATH:-PRD.md}"
readonly IDEATION_FILE="${IDEATION_PATH:-.ideation/ideation-summary.md}"

# Colors
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly CYAN='\033[0;36m'
readonly NC='\033[0m'

#######################################
# Extract section from markdown file
# Arguments:
#   $1 - File path
#   $2 - Section header to find
#   $3 - Max lines to extract (default: 20)
#######################################
extract_section() {
    local file="$1"
    local header="$2"
    local max_lines="${3:-20}"

    if [[ ! -f "$file" ]]; then
        echo ""
        return
    fi

    # Find section and extract content until next header
    awk -v header="$header" -v max="$max_lines" '
        BEGIN { found=0; count=0 }
        /^#/ { if (found) exit; if (index($0, header)) found=1; next }
        found && NF { print; count++; if (count >= max) exit }
    ' "$file"
}

#######################################
# Extract bullet points from section
#######################################
extract_bullets() {
    local content="$1"

    echo "$content" | grep -E "^[[:space:]]*[-*]" | sed 's/^[[:space:]]*[-*][[:space:]]*//' | head -10
}

#######################################
# Generate JSON array from newline-separated items
#######################################
to_json_array() {
    local items="$1"

    if [[ -z "$items" ]]; then
        echo "[]"
        return
    fi

    echo "$items" | jq -R -s 'split("\n") | map(select(length > 0))'
}

#######################################
# Extract core problem statement from PRD
#######################################
extract_core_problem() {
    local prd_file="$1"

    # Try Section 1 (Executive Summary) or Section 2 (Problem)
    local exec_summary
    exec_summary=$(extract_section "$prd_file" "Executive Summary" 5)

    if [[ -n "$exec_summary" ]]; then
        echo "$exec_summary" | head -1
    else
        local problem
        problem=$(extract_section "$prd_file" "Problem" 5)
        echo "$problem" | head -1
    fi
}

#######################################
# Extract scope boundaries from PRD
#######################################
extract_scope() {
    local prd_file="$1"

    # Look for scope section
    local scope_section
    scope_section=$(extract_section "$prd_file" "Scope" 30)

    # In-scope items
    local in_scope=""
    if echo "$scope_section" | grep -qi "in.scope\|included\|will include"; then
        in_scope=$(echo "$scope_section" | awk '/[Ii]n.?[Ss]cope|[Ii]ncluded/,/[Oo]ut.?[Ss]cope|[Ee]xcluded|^#/' | extract_bullets "$(cat)")
    fi

    # Out-of-scope items
    local out_scope=""
    if echo "$scope_section" | grep -qi "out.scope\|excluded\|not included\|deferred"; then
        out_scope=$(echo "$scope_section" | awk '/[Oo]ut.?[Ss]cope|[Ee]xcluded|[Dd]eferred/,/^#/' | grep -E "^[[:space:]]*[-*]" | sed 's/^[[:space:]]*[-*][[:space:]]*//' | head -10)
    fi

    echo "IN_SCOPE:$in_scope"
    echo "OUT_SCOPE:$out_scope"
}

#######################################
# Extract architecture decisions from PRD
#######################################
extract_architecture() {
    local prd_file="$1"

    local arch_section
    arch_section=$(extract_section "$prd_file" "Architecture\|Technical" 40)

    # Patterns/approaches
    local patterns
    patterns=$(echo "$arch_section" | grep -iE "pattern|approach|architecture|design" | head -5)

    # Technology stack
    local stack
    stack=$(echo "$arch_section" | grep -iE "stack|technology|framework|language" | head -5)

    echo "PATTERNS:$patterns"
    echo "STACK:$stack"
}

#######################################
# Extract constraints from PRD
#######################################
extract_constraints() {
    local prd_file="$1"

    local constraints_section
    constraints_section=$(extract_section "$prd_file" "Constraints\|Requirements\|Non-Functional" 20)

    extract_bullets "$constraints_section"
}

#######################################
# Extract key decisions from ideation
#######################################
extract_decisions() {
    local ideation_file="$1"

    if [[ ! -f "$ideation_file" ]]; then
        echo ""
        return
    fi

    local decisions_section
    decisions_section=$(extract_section "$ideation_file" "Decisions\|Choices\|Direction" 20)

    extract_bullets "$decisions_section"
}

#######################################
# Generate plan digest
#######################################
generate_digest() {
    echo -e "${CYAN}Generating plan digest...${NC}"

    # Ensure .claude directory exists
    mkdir -p "$(dirname "$DIGEST_FILE")"

    # Extract components
    local core_problem
    core_problem=$(extract_core_problem "$PRD_FILE")

    local scope_data
    scope_data=$(extract_scope "$PRD_FILE")

    local in_scope
    in_scope=$(echo "$scope_data" | grep "^IN_SCOPE:" | sed 's/^IN_SCOPE://')

    local out_scope
    out_scope=$(echo "$scope_data" | grep "^OUT_SCOPE:" | sed 's/^OUT_SCOPE://')

    local arch_data
    arch_data=$(extract_architecture "$PRD_FILE")

    local patterns
    patterns=$(echo "$arch_data" | grep "^PATTERNS:" | sed 's/^PATTERNS://')

    local stack
    stack=$(echo "$arch_data" | grep "^STACK:" | sed 's/^STACK://')

    local constraints
    constraints=$(extract_constraints "$PRD_FILE")

    local decisions
    decisions=$(extract_decisions "$IDEATION_FILE")

    # Build JSON
    local timestamp
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    local sources='["PRD.md"]'
    if [[ -f "$IDEATION_FILE" ]]; then
        sources='["PRD.md", ".ideation/ideation-summary.md"]'
    fi

    cat > "$DIGEST_FILE" <<EOF
{
  "version": "1.0",
  "created_at": "$timestamp",
  "source_documents": $sources,

  "core_problem": {
    "statement": $(echo "$core_problem" | jq -R .),
    "not_solving": []
  },

  "boundaries": {
    "must_have": $(to_json_array "$in_scope"),
    "must_not_have": [],
    "constraints": $(to_json_array "$constraints")
  },

  "architecture": {
    "patterns": $(to_json_array "$patterns"),
    "stack": $(to_json_array "$stack"),
    "anti_patterns": []
  },

  "scope_markers": {
    "in_scope": $(to_json_array "$in_scope"),
    "out_of_scope": $(to_json_array "$out_scope"),
    "scope_creep_indicators": [
      "while we're at it",
      "might as well",
      "quick addition",
      "nice to have",
      "future-proof"
    ]
  },

  "key_decisions": []
}
EOF

    echo -e "${GREEN}✓${NC} Plan digest created: $DIGEST_FILE"

    # Show summary
    echo ""
    echo "Digest Summary:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo -e "${CYAN}Core Problem:${NC} $(echo "$core_problem" | head -c 80)..."
    echo -e "${CYAN}In Scope:${NC} $(echo "$in_scope" | wc -l | tr -d ' ') items"
    echo -e "${CYAN}Out of Scope:${NC} $(echo "$out_scope" | wc -l | tr -d ' ') items"
    echo -e "${CYAN}Constraints:${NC} $(echo "$constraints" | wc -l | tr -d ' ') items"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
}

#######################################
# Update existing digest with new information
#######################################
update_digest() {
    local field="$1"
    local value="$2"

    if [[ ! -f "$DIGEST_FILE" ]]; then
        echo -e "${YELLOW}⚠${NC} No digest exists. Run 'generate' first."
        exit 1
    fi

    local updated
    updated=$(jq --arg field "$field" --arg value "$value" \
        'if $field | contains(".") then
            setpath($field | split("."); $value)
        else
            .[$field] = $value
        end' "$DIGEST_FILE")

    echo "$updated" > "$DIGEST_FILE"
    echo -e "${GREEN}✓${NC} Updated digest: $field"
}

#######################################
# Add item to array field in digest
#######################################
add_to_digest() {
    local field="$1"
    local value="$2"

    if [[ ! -f "$DIGEST_FILE" ]]; then
        echo -e "${YELLOW}⚠${NC} No digest exists. Run 'generate' first."
        exit 1
    fi

    local updated
    updated=$(jq --arg field "$field" --arg value "$value" \
        'getpath($field | split(".")) += [$value]' "$DIGEST_FILE")

    echo "$updated" > "$DIGEST_FILE"
    echo -e "${GREEN}✓${NC} Added to digest: $field += $value"
}

#######################################
# Show current digest
#######################################
show_digest() {
    if [[ ! -f "$DIGEST_FILE" ]]; then
        echo -e "${YELLOW}⚠${NC} No digest exists. Run 'generate' first."
        exit 1
    fi

    echo -e "${CYAN}Plan Digest:${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    cat "$DIGEST_FILE" | jq .
}

#######################################
# Main entry point
#######################################
main() {
    local command="${1:-generate}"
    shift || true

    case "$command" in
        generate)
            generate_digest
            ;;
        update)
            if [[ $# -lt 2 ]]; then
                echo "Usage: $0 update <field> <value>"
                exit 1
            fi
            update_digest "$1" "$2"
            ;;
        add)
            if [[ $# -lt 2 ]]; then
                echo "Usage: $0 add <field> <value>"
                exit 1
            fi
            add_to_digest "$1" "$2"
            ;;
        show)
            show_digest
            ;;
        help|--help|-h)
            cat <<EOF
Plan Digest Generator - Creates lightweight plan digest for Plan Guardian

Usage: $0 <command> [arguments]

Commands:
  generate              Create new digest from PRD and ideation docs
  update <field> <val>  Update a field in existing digest
  add <field> <value>   Add item to array field in digest
  show                  Display current digest

Environment Variables:
  CLAUDE_PLAN_DIGEST    Digest file path (default: .claude/plan-digest.json)
  PRD_PATH              PRD file path (default: PRD.md)
  IDEATION_PATH         Ideation file path (default: .ideation/ideation-summary.md)

Examples:
  $0 generate
  $0 add "boundaries.must_not_have" "No payment processing"
  $0 add "architecture.anti_patterns" "Synchronous file I/O"
  $0 show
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
