#!/bin/bash
# =============================================================================
# Sync Agents Script
# =============================================================================
# Copies agents from the local agents/ directory to .claude/agents/ for use.
# Agents are now bundled in this repository (previously pulled from external repo).
#
# Usage:
#   ./scripts/pull-agents.sh                    # Use default config
#   ./scripts/pull-agents.sh --config path.json # Use specific config
#   ./scripts/pull-agents.sh --all              # Sync all agents
#   ./scripts/pull-agents.sh --list             # List available agents
#
# Note: Upstream reference: https://github.com/turbobeest/agents
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
AGENTS_SOURCE="${PROJECT_ROOT}/agents"
AGENTS_DEST="${PROJECT_ROOT}/.claude/agents"
CONFIG_FILE="${PROJECT_ROOT}/.claude/agent-config.json"

# Upstream reference (for contribution, not pulling)
UPSTREAM_REPO="https://github.com/turbobeest/agents"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Parse arguments
MODE="config"
while [[ $# -gt 0 ]]; do
    case $1 in
        --config)
            CONFIG_FILE="$2"
            shift 2
            ;;
        --all)
            MODE="all"
            shift
            ;;
        --list)
            MODE="list"
            shift
            ;;
        --help)
            echo "Usage: $0 [--config path.json] [--all] [--list]"
            echo ""
            echo "Options:"
            echo "  --config FILE  Use specific agent config file"
            echo "  --all          Sync all agents from local agents/ directory"
            echo "  --list         List available agents"
            echo ""
            echo "Agents are now bundled locally in agents/."
            echo "Upstream reference: $UPSTREAM_REPO"
            exit 0
            ;;
        *)
            log_error "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Check agents source exists
if [ ! -d "$AGENTS_SOURCE" ]; then
    log_error "Agents source directory not found: $AGENTS_SOURCE"
    exit 1
fi

# List available agents
list_agents() {
    log_info "Available agents in $AGENTS_SOURCE:"
    echo ""

    # Count agents by category
    local total=0

    for category_dir in "$AGENTS_SOURCE"/*/; do
        if [ -d "$category_dir" ]; then
            local category=$(basename "$category_dir")
            # Skip templates and knowledge directories
            if [[ "$category" == "templates" || "$category" == "knowledge" ]]; then
                continue
            fi

            local count=$(find "$category_dir" -name "*.md" -type f 2>/dev/null | wc -l | tr -d ' ')
            if [ "$count" -gt 0 ]; then
                echo -e "${BLUE}$category${NC}: $count agents"
                find "$category_dir" -name "*.md" -type f -exec basename {} .md \; 2>/dev/null | sort | sed 's/^/  - /'
                total=$((total + count))
                echo ""
            fi
        fi
    done

    echo "=========================================="
    echo "Total: $total agents"
}

# Sync a single agent
sync_agent() {
    local agent_name="$1"
    local dest_category="${2:-}"

    # Find agent in source
    local agent_file=$(find "$AGENTS_SOURCE" -name "${agent_name}.md" -type f | head -1)

    if [ -z "$agent_file" ]; then
        log_warn "Agent not found: $agent_name"
        return 1
    fi

    # Determine destination category
    if [ -z "$dest_category" ]; then
        # Extract category from source path
        local rel_path="${agent_file#$AGENTS_SOURCE/}"
        dest_category=$(dirname "$rel_path")
    fi

    local dest_dir="$AGENTS_DEST/$dest_category"
    local dest_file="$dest_dir/$(basename "$agent_file")"

    # Create destination directory
    mkdir -p "$dest_dir"

    # Copy agent
    cp "$agent_file" "$dest_file"
    log_success "Synced: $agent_name → $dest_category/"
    return 0
}

# Sync agents from config
sync_from_config() {
    if [ ! -f "$CONFIG_FILE" ]; then
        log_error "Config file not found: $CONFIG_FILE"
        log_info "Using default config from templates/agent-config.json"
        CONFIG_FILE="${PROJECT_ROOT}/templates/agent-config.json"

        if [ ! -f "$CONFIG_FILE" ]; then
            log_error "No config file available. Run with --all to sync all agents."
            exit 1
        fi
    fi

    # Check for jq
    if ! command -v jq &> /dev/null; then
        log_error "jq is required for config-based sync"
        exit 1
    fi

    log_info "Reading config: $CONFIG_FILE"

    # Create destination directory
    mkdir -p "$AGENTS_DEST"

    local synced=0
    local failed=0

    # Sync core agents
    log_info "Syncing core agents..."
    for agent_path in $(jq -r '.agents.core.include[]' "$CONFIG_FILE" 2>/dev/null); do
        local agent_name=$(basename "$agent_path")
        if sync_agent "$agent_name" "core"; then
            ((synced++))
        else
            ((failed++))
        fi
    done

    # Sync auditor agents
    log_info "Syncing auditor agents..."
    for agent_path in $(jq -r '.agents.auditors.include[]' "$CONFIG_FILE" 2>/dev/null); do
        local agent_name=$(basename "$agent_path")
        if sync_agent "$agent_name" "auditors"; then
            ((synced++))
        else
            ((failed++))
        fi
    done

    # Sync tech-stack agents
    log_info "Syncing tech-stack agents..."

    # Languages
    for agent in $(jq -r '.agents["tech-stack"].languages[]' "$CONFIG_FILE" 2>/dev/null); do
        if sync_agent "$agent" "languages"; then
            ((synced++))
        else
            ((failed++))
        fi
    done

    # Frameworks
    for agent in $(jq -r '.agents["tech-stack"].frameworks[]' "$CONFIG_FILE" 2>/dev/null); do
        if sync_agent "$agent" "frameworks"; then
            ((synced++))
        else
            ((failed++))
        fi
    done

    # Databases
    for agent in $(jq -r '.agents["tech-stack"].databases[]' "$CONFIG_FILE" 2>/dev/null); do
        if sync_agent "$agent" "databases"; then
            ((synced++))
        else
            ((failed++))
        fi
    done

    # Infrastructure
    for agent in $(jq -r '.agents["tech-stack"].infrastructure[]' "$CONFIG_FILE" 2>/dev/null); do
        if sync_agent "$agent" "infrastructure"; then
            ((synced++))
        else
            ((failed++))
        fi
    done

    # Custom agents (already in .claude/agents/custom, skip)
    log_info "Custom agents remain in .claude/agents/custom/"

    echo ""
    log_success "Agent sync complete: $synced succeeded, $failed failed"

    # Generate index
    generate_index
}

# Sync all agents
sync_all() {
    log_info "Syncing all agents from $AGENTS_SOURCE..."

    mkdir -p "$AGENTS_DEST"

    local synced=0

    # Copy all agent files preserving structure
    find "$AGENTS_SOURCE" -name "*.md" -type f | while read -r agent_file; do
        local rel_path="${agent_file#$AGENTS_SOURCE/}"
        local category=$(dirname "$rel_path")

        # Skip templates and certain files
        if [[ "$category" == "templates"* ]] || [[ $(basename "$agent_file") == "README.md" ]]; then
            continue
        fi

        local dest_dir="$AGENTS_DEST/$category"
        mkdir -p "$dest_dir"
        cp "$agent_file" "$dest_dir/"
        log_success "Synced: $(basename "$agent_file" .md)"
        ((synced++)) || true
    done

    echo ""
    log_success "All agents synced to $AGENTS_DEST"

    generate_index
}

# Generate agents index
generate_index() {
    log_info "Generating agents index..."

    local index_file="$AGENTS_DEST/index.json"

    # Check for jq
    if ! command -v jq &> /dev/null; then
        log_warn "jq not available, skipping index generation"
        return
    fi

    # Build index
    local agents_json='[]'

    while IFS= read -r agent_file; do
        local name=$(basename "$agent_file" .md)
        local rel_path="${agent_file#$AGENTS_DEST/}"

        # Extract description from frontmatter if present
        local description=""
        if head -1 "$agent_file" 2>/dev/null | grep -q "^---"; then
            description=$(sed -n '/^---$/,/^---$/p' "$agent_file" | grep "^description:" | cut -d: -f2- | xargs 2>/dev/null || echo "")
        fi

        agents_json=$(echo "$agents_json" | jq --arg name "$name" --arg path "$rel_path" --arg desc "$description" \
            '. + [{"name": $name, "path": $path, "description": $desc}]')
    done < <(find "$AGENTS_DEST" -name "*.md" -type f 2>/dev/null)

    echo "{\"agents\": $agents_json, \"source\": \"local\", \"generated\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}" | jq '.' > "$index_file"

    log_success "Index created: $index_file"
}

# Main
case $MODE in
    list)
        list_agents
        ;;
    all)
        sync_all
        ;;
    config)
        sync_from_config
        ;;
esac

echo ""
log_info "Agents source: $AGENTS_SOURCE"
log_info "Agents destination: $AGENTS_DEST"
log_info "Upstream reference: $UPSTREAM_REPO"
