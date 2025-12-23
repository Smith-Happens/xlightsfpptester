#!/bin/bash
# render-diagrams.sh - Render architecture diagrams for different audiences
#
# Usage:
#   ./scripts/render-diagrams.sh [mode] [options]
#
# Modes:
#   technical   - Quick DOT renders for engineering review (default)
#   stakeholder - Polished D2 renders for presentations
#   all         - Generate both formats
#
# Options:
#   --input DIR     Input directory (default: .context/mandatory + docs/diagrams)
#   --output DIR    Output directory (default: docs/diagrams/rendered)
#   --theme ID      D2 theme ID (default: 4 = Cool Classics)
#   --layout ENGINE D2 layout engine: dagre, elk, tala (default: elk)
#   --format FMT    Output format: svg, png, pdf (default: svg)
#   --watch         Watch mode for development
#   --help          Show this help

set -euo pipefail

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="${SCRIPT_DIR}/.."

# Defaults
MODE="technical"
INPUT_DIRS=(".context/mandatory" "docs/diagrams" "docs/discovery/diagrams")
OUTPUT_DIR="docs/diagrams/rendered"
D2_THEME="4"
D2_LAYOUT="elk"
OUTPUT_FORMAT="svg"
WATCH_MODE=false

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[RENDER]${NC} $1"; }
log_success() { echo -e "${GREEN}[RENDER]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[RENDER]${NC} $1"; }
log_error() { echo -e "${RED}[RENDER]${NC} $1"; }

show_help() {
    cat << 'EOF'
Diagram Rendering Pipeline
===========================

Renders architecture diagrams for different audiences.

USAGE:
  ./scripts/render-diagrams.sh [mode] [options]

MODES:
  technical     Quick DOT/Graphviz renders for engineering review (default)
  stakeholder   Polished D2 renders with themes for presentations
  all           Generate both technical and stakeholder versions

OPTIONS:
  --input DIR       Input directory for diagram source files
                    (can specify multiple times)
  --output DIR      Output directory for rendered diagrams
                    (default: docs/diagrams/rendered)
  --theme ID        D2 theme ID for stakeholder mode:
                    0 = Default (light)
                    1 = Neutral Grey
                    3 = Flagship Terrastruct
                    4 = Cool Classics (default)
                    100 = Terminal (dark)
                    300 = Terminal Grayscale
  --layout ENGINE   D2 layout engine:
                    dagre = Fast, basic layouts
                    elk   = Better directed graphs (default)
                    tala  = Best architecture layouts (requires license)
  --format FMT      Output format: svg, png, pdf (default: svg)
  --watch           Watch mode - re-render on file changes
  --help            Show this help

EXAMPLES:
  # Quick technical render of all diagrams
  ./scripts/render-diagrams.sh technical

  # Polished stakeholder presentation
  ./scripts/render-diagrams.sh stakeholder --theme 4 --format png

  # Watch mode for development
  ./scripts/render-diagrams.sh stakeholder --watch

  # Render specific directory
  ./scripts/render-diagrams.sh all --input .context/mandatory

SUPPORTED FORMATS:
  Input:  .dot, .gv (DOT/Graphviz), .d2 (D2), .mmd (Mermaid)
  Output: .svg, .png, .pdf

REQUIREMENTS:
  - graphviz (for DOT): brew install graphviz
  - d2 (for D2):        brew install d2
  - mmdc (for Mermaid): npm install -g @mermaid-js/mermaid-cli

EOF
}

# Check for required tools
check_dependencies() {
    local missing=()

    if ! command -v dot &> /dev/null; then
        missing+=("graphviz (brew install graphviz)")
    fi

    if [[ "$MODE" == "stakeholder" || "$MODE" == "all" ]]; then
        if ! command -v d2 &> /dev/null; then
            missing+=("d2 (brew install d2)")
        fi
    fi

    if [[ ${#missing[@]} -gt 0 ]]; then
        log_error "Missing required tools:"
        for tool in "${missing[@]}"; do
            echo "  - $tool"
        done
        exit 1
    fi
}

# Find all diagram files
find_diagrams() {
    local diagrams=()

    for dir in "${INPUT_DIRS[@]}"; do
        local full_path="${PROJECT_ROOT}/${dir}"
        if [[ -d "$full_path" ]]; then
            while IFS= read -r -d '' file; do
                diagrams+=("$file")
            done < <(find "$full_path" -type f \( -name "*.dot" -o -name "*.gv" -o -name "*.d2" -o -name "*.mmd" \) -print0 2>/dev/null)
        fi
    done

    printf '%s\n' "${diagrams[@]}"
}

# Render DOT file with Graphviz
render_dot() {
    local input="$1"
    local output="$2"
    local format="${3:-svg}"

    log_info "Rendering DOT: $(basename "$input")"

    if dot -T"$format" "$input" -o "$output" 2>/dev/null; then
        log_success "  → $output"
        return 0
    else
        log_error "  Failed to render: $input"
        return 1
    fi
}

# Render D2 file
render_d2() {
    local input="$1"
    local output="$2"
    local format="${3:-svg}"
    local theme="${4:-4}"
    local layout="${5:-elk}"

    log_info "Rendering D2: $(basename "$input") [theme=$theme, layout=$layout]"

    local args=("--layout=$layout" "--theme=$theme")

    if [[ "$format" == "png" ]]; then
        args+=("--format=png")
    elif [[ "$format" == "pdf" ]]; then
        args+=("--format=pdf")
    fi

    if d2 "${args[@]}" "$input" "$output" 2>/dev/null; then
        log_success "  → $output"
        return 0
    else
        log_error "  Failed to render: $input"
        return 1
    fi
}

# Convert DOT to D2 (basic conversion for stakeholder mode)
convert_dot_to_d2() {
    local input="$1"
    local output="$2"

    log_info "Converting DOT → D2: $(basename "$input")"

    # Create a basic D2 file with theme configuration
    # Note: Full conversion would require parsing DOT AST
    # This creates a placeholder that should be manually refined

    cat > "$output" << EOF
# Auto-converted from $(basename "$input")
# Review and refine for stakeholder presentation

vars: {
  d2-config: {
    layout-engine: elk
    theme-id: ${D2_THEME}
  }
}

# TODO: Manual conversion required
# Original DOT file: $input
#
# See dot-architect agent for DOT → D2 conversion guide:
# agents/-03-agents/documentation-content/architecture-diagrams/dot-architect.md

EOF

    log_warn "  Created template: $output (manual refinement needed)"
}

# Render Mermaid file
render_mermaid() {
    local input="$1"
    local output="$2"
    local format="${3:-svg}"

    if ! command -v mmdc &> /dev/null; then
        log_warn "Skipping Mermaid (mmdc not installed): $(basename "$input")"
        return 0
    fi

    log_info "Rendering Mermaid: $(basename "$input")"

    if mmdc -i "$input" -o "$output" -e "$format" 2>/dev/null; then
        log_success "  → $output"
        return 0
    else
        log_error "  Failed to render: $input"
        return 1
    fi
}

# Main render function
render_diagram() {
    local input="$1"
    local mode="$2"

    local basename="${input##*/}"
    local name="${basename%.*}"
    local ext="${basename##*.}"

    # Create output directory
    local out_dir="${PROJECT_ROOT}/${OUTPUT_DIR}/${mode}"
    mkdir -p "$out_dir"

    case "$ext" in
        dot|gv)
            if [[ "$mode" == "technical" ]]; then
                render_dot "$input" "${out_dir}/${name}.${OUTPUT_FORMAT}" "$OUTPUT_FORMAT"
            elif [[ "$mode" == "stakeholder" ]]; then
                # For stakeholder mode, check if D2 version exists
                local d2_file="${input%.*}.d2"
                if [[ -f "$d2_file" ]]; then
                    render_d2 "$d2_file" "${out_dir}/${name}.${OUTPUT_FORMAT}" "$OUTPUT_FORMAT" "$D2_THEME" "$D2_LAYOUT"
                else
                    # Convert DOT to D2 template
                    local d2_out="${out_dir}/${name}.d2"
                    convert_dot_to_d2 "$input" "$d2_out"
                    # Still render the DOT for now
                    render_dot "$input" "${out_dir}/${name}.${OUTPUT_FORMAT}" "$OUTPUT_FORMAT"
                fi
            fi
            ;;
        d2)
            if [[ "$mode" == "stakeholder" ]]; then
                render_d2 "$input" "${out_dir}/${name}.${OUTPUT_FORMAT}" "$OUTPUT_FORMAT" "$D2_THEME" "$D2_LAYOUT"
            else
                # For technical mode, still render D2 but with minimal theme
                render_d2 "$input" "${out_dir}/${name}.${OUTPUT_FORMAT}" "$OUTPUT_FORMAT" "1" "$D2_LAYOUT"
            fi
            ;;
        mmd)
            render_mermaid "$input" "${out_dir}/${name}.${OUTPUT_FORMAT}" "$OUTPUT_FORMAT"
            ;;
        *)
            log_warn "Unknown format: $ext"
            ;;
    esac
}

# Parse arguments
parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            technical|stakeholder|all)
                MODE="$1"
                shift
                ;;
            --input)
                INPUT_DIRS+=("$2")
                shift 2
                ;;
            --output)
                OUTPUT_DIR="$2"
                shift 2
                ;;
            --theme)
                D2_THEME="$2"
                shift 2
                ;;
            --layout)
                D2_LAYOUT="$2"
                shift 2
                ;;
            --format)
                OUTPUT_FORMAT="$2"
                shift 2
                ;;
            --watch)
                WATCH_MODE=true
                shift
                ;;
            --help|-h)
                show_help
                exit 0
                ;;
            *)
                log_error "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done
}

# Watch mode
watch_diagrams() {
    log_info "Watching for changes... (Ctrl+C to stop)"

    if command -v fswatch &> /dev/null; then
        fswatch -o "${INPUT_DIRS[@]/#/${PROJECT_ROOT}/}" | while read -r; do
            log_info "Change detected, re-rendering..."
            render_all
        done
    elif command -v inotifywait &> /dev/null; then
        while inotifywait -r -e modify,create,delete "${INPUT_DIRS[@]/#/${PROJECT_ROOT}/}" 2>/dev/null; do
            log_info "Change detected, re-rendering..."
            render_all
        done
    else
        log_error "Watch mode requires fswatch (macOS) or inotify-tools (Linux)"
        log_info "Install with: brew install fswatch"
        exit 1
    fi
}

# Render all diagrams
render_all() {
    local diagrams
    diagrams=$(find_diagrams)

    if [[ -z "$diagrams" ]]; then
        log_warn "No diagram files found in: ${INPUT_DIRS[*]}"
        return 0
    fi

    local count=0
    while IFS= read -r diagram; do
        [[ -z "$diagram" ]] && continue

        if [[ "$MODE" == "all" ]]; then
            render_diagram "$diagram" "technical"
            render_diagram "$diagram" "stakeholder"
        else
            render_diagram "$diagram" "$MODE"
        fi
        ((count++))
    done <<< "$diagrams"

    echo ""
    log_success "Rendered $count diagram(s) to ${OUTPUT_DIR}/"
}

# Main
main() {
    parse_args "$@"

    cd "$PROJECT_ROOT"

    echo ""
    echo "╔═══════════════════════════════════════════════════════════════╗"
    echo "║              DIAGRAM RENDERING PIPELINE                       ║"
    echo "╠═══════════════════════════════════════════════════════════════╣"
    printf "║  Mode:   %-52s ║\n" "$MODE"
    printf "║  Theme:  %-52s ║\n" "$D2_THEME"
    printf "║  Layout: %-52s ║\n" "$D2_LAYOUT"
    printf "║  Format: %-52s ║\n" "$OUTPUT_FORMAT"
    echo "╚═══════════════════════════════════════════════════════════════╝"
    echo ""

    check_dependencies

    if [[ "$WATCH_MODE" == true ]]; then
        render_all
        watch_diagrams
    else
        render_all
    fi
}

main "$@"
