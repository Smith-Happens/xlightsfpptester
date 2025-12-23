#!/usr/bin/env bash
#
# Web Researcher Helper
# Generates research prompts and manages findings during Ideation/Discovery
#

set -euo pipefail

# Configuration
readonly RESEARCH_DIR="${CLAUDE_RESEARCH_DIR:-.research}"
readonly RESEARCH_CONFIG="${CLAUDE_RESEARCH_CONFIG:-.claude/research-config.json}"
readonly FINDINGS_FILE="${RESEARCH_DIR}/findings.json"

# Colors
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly CYAN='\033[0;36m'
readonly NC='\033[0m'

#######################################
# Initialize research directory
#######################################
init_research() {
    mkdir -p "$RESEARCH_DIR"

    if [[ ! -f "$FINDINGS_FILE" ]]; then
        cat > "$FINDINGS_FILE" <<EOF
{
  "version": "1.0",
  "created_at": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "research_sessions": [],
  "prd_integration": {}
}
EOF
    fi

    echo -e "${GREEN}✓${NC} Research directory initialized"
}

#######################################
# Check if web research is available
# (Always available via built-in tools)
#######################################
check_web_research() {
    # Web research uses Claude Code's built-in WebSearch/WebFetch
    # Always available - no external API required
    return 0
}

#######################################
# Generate research prompt for WebSearch
# Arguments:
#   $1 - Research type (competitor, technical, market)
#   $2 - Query/topic
#   $3 - Number of results (default: 5)
#######################################
generate_prompt() {
    local research_type="$1"
    local query="$2"
    local num_results="${3:-5}"

    case "$research_type" in
        competitor)
            cat <<EOF
Find ${num_results} products/services similar to "${query}".
For each, extract:
- Product name and URL
- Pricing (free tier, paid plans)
- Key features (top 5)
- Target audience
- Main differentiator

Also synthesize:
- Common features across all
- Gaps/opportunities
- Pricing range
EOF
            ;;
        technical)
            cat <<EOF
Find technical approaches and patterns for "${query}".
For each approach, extract:
- Pattern/approach name
- Who uses it (real examples)
- Pros and cons
- Implementation complexity
- Recommended libraries/tools

Provide a recommendation for a new project.
EOF
            ;;
        market)
            cat <<EOF
Find market data for "${query}" industry/domain.
Extract:
- Market size (current and projected)
- Growth rate
- Key players
- Current trends
- Underserved segments or opportunities

Focus on actionable insights for a new entrant.
EOF
            ;;
        *)
            echo "Unknown research type: $research_type" >&2
            return 1
            ;;
    esac
}

#######################################
# Save research session
# Arguments:
#   $1 - Research type
#   $2 - Query
#   $3 - Findings (JSON)
#######################################
save_research() {
    local research_type="$1"
    local query="$2"
    local findings="$3"

    local session_id="r-$(date +%s)"
    local timestamp
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    # Add session to findings file
    local session
    session=$(cat <<EOF
{
  "id": "$session_id",
  "type": "$research_type",
  "query": "$query",
  "timestamp": "$timestamp",
  "findings": $findings
}
EOF
)

    local updated
    updated=$(jq --argjson session "$session" \
        '.research_sessions += [$session]' "$FINDINGS_FILE")
    echo "$updated" > "$FINDINGS_FILE"

    echo -e "${GREEN}✓${NC} Research saved: $session_id"
    echo "$session_id"
}

#######################################
# Generate markdown summary from findings
# Arguments:
#   $1 - Research type
#######################################
generate_summary() {
    local research_type="$1"
    local output_file="${RESEARCH_DIR}/${research_type}-summary.md"

    local sessions
    sessions=$(jq -r ".research_sessions | map(select(.type == \"$research_type\"))" "$FINDINGS_FILE")

    if [[ "$sessions" == "[]" ]]; then
        echo "No ${research_type} research found."
        return
    fi

    {
        echo "# ${research_type^} Research Summary"
        echo ""
        echo "Generated: $(date -u +"%Y-%m-%d %H:%M UTC")"
        echo ""
        echo "---"
        echo ""
        echo "$sessions" | jq -r '.[] | "## Session: \(.id)\n\nQuery: \(.query)\n\nTimestamp: \(.timestamp)\n\n```json\n\(.findings | tojson)\n```\n"'
    } > "$output_file"

    echo -e "${GREEN}✓${NC} Summary generated: $output_file"
}

#######################################
# Extract PRD-ready content from research
# Arguments:
#   $1 - Target PRD section (3, 5, 8)
#######################################
extract_for_prd() {
    local section="$1"

    case "$section" in
        3)
            # Market Context section
            jq -r '
                .research_sessions
                | map(select(.type == "competitor" or .type == "market"))
                | if length > 0 then
                    "### Market Context (from research)\n\n" +
                    (map(
                        if .type == "competitor" then
                            "**Competitive Landscape:**\n" +
                            (.findings | if type == "array" then
                                map("- " + .name + ": " + (.differentiator // "N/A")) | join("\n")
                            else
                                "See findings.json for details"
                            end)
                        else
                            "**Market Data:**\n" +
                            (.findings | tostring)
                        end
                    ) | join("\n\n"))
                else
                    "No market research available."
                end
            ' "$FINDINGS_FILE"
            ;;
        5)
            # Anti-Requirements section
            jq -r '
                .research_sessions
                | map(select(.type == "competitor"))
                | if length > 0 then
                    "### Anti-Requirements (from competitor research)\n\n" +
                    "Based on competitor analysis, we will NOT:\n" +
                    (map(.findings) | flatten |
                        map(select(.gap != null)) |
                        map("- Build " + .gap + " (covered by " + .name + ")") |
                        join("\n") // "- (Review competitor gaps in findings.json)")
                else
                    "No competitor research for anti-requirements."
                end
            ' "$FINDINGS_FILE"
            ;;
        8)
            # Architecture section
            jq -r '
                .research_sessions
                | map(select(.type == "technical"))
                | if length > 0 then
                    "### Technical Patterns (from research)\n\n" +
                    (map(
                        "**Query:** " + .query + "\n" +
                        (.findings | if type == "array" then
                            map("- " + .pattern + ": " + (.recommendation // "See details")) | join("\n")
                        else
                            "See findings.json for details"
                        end)
                    ) | join("\n\n"))
                else
                    "No technical research available."
                end
            ' "$FINDINGS_FILE"
            ;;
        *)
            echo "Unknown PRD section: $section"
            return 1
            ;;
    esac
}

#######################################
# Show research status
#######################################
show_status() {
    if [[ ! -f "$FINDINGS_FILE" ]]; then
        echo "No research conducted yet."
        return
    fi

    echo -e "${CYAN}Research Status${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    local competitor_count
    competitor_count=$(jq '[.research_sessions[] | select(.type == "competitor")] | length' "$FINDINGS_FILE")

    local technical_count
    technical_count=$(jq '[.research_sessions[] | select(.type == "technical")] | length' "$FINDINGS_FILE")

    local market_count
    market_count=$(jq '[.research_sessions[] | select(.type == "market")] | length' "$FINDINGS_FILE")

    echo "Competitor research sessions: $competitor_count"
    echo "Technical research sessions:  $technical_count"
    echo "Market research sessions:     $market_count"
    echo ""
    echo "Findings file: $FINDINGS_FILE"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
}

#######################################
# Main entry point
#######################################
main() {
    local command="${1:-help}"
    shift || true

    case "$command" in
        init)
            init_research
            ;;
        prompt)
            if [[ $# -lt 2 ]]; then
                echo "Usage: $0 prompt <type> <query>"
                exit 1
            fi
            generate_prompt "$1" "$2" "${3:-5}"
            ;;
        save)
            if [[ $# -lt 3 ]]; then
                echo "Usage: $0 save <type> <query> <findings_json>"
                exit 1
            fi
            save_research "$1" "$2" "$3"
            ;;
        summary)
            if [[ $# -lt 1 ]]; then
                echo "Usage: $0 summary <type>"
                exit 1
            fi
            generate_summary "$1"
            ;;
        prd)
            if [[ $# -lt 1 ]]; then
                echo "Usage: $0 prd <section_number>"
                exit 1
            fi
            extract_for_prd "$1"
            ;;
        status)
            show_status
            ;;
        help|--help|-h)
            cat <<EOF
Web Researcher Helper - Orchestrates research for Ideation/Discovery

Usage: $0 <command> [arguments]

Commands:
  init                          Initialize research directory
  prompt <type> <query>         Generate research prompt
  save <type> <query> <json>    Save research findings
  summary <type>                Generate markdown summary
  prd <section>                 Extract PRD-ready content
  status                        Show research status

Research Types:
  competitor   Find similar products, pricing, features
  technical    Find architecture patterns, libraries
  market       Find market size, trends, players

Examples:
  $0 init
  $0 prompt competitor "scheduling apps"
  $0 prompt technical "real-time collaboration"
  $0 prd 3     # Market context for PRD Section 3
  $0 status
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
