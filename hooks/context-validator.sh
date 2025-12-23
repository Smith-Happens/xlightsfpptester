#!/bin/bash
# context-validator.sh - Validates .context/ mandatory artifacts before Phase 3+
# Hook Type: PreToolUse (before skill activation for phases 3+)
#
# This hook ensures that modular development has the required parent system
# context before proceeding with PRD generation and beyond.

set -euo pipefail

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="${SCRIPT_DIR}/.."
CONTEXT_DIR=".context"
MANDATORY_DIR="${CONTEXT_DIR}/mandatory"
MANIFEST_FILE="${CONTEXT_DIR}/context-manifest.json"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging
log_info() { echo -e "${BLUE}[CONTEXT]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[CONTEXT]${NC} $1"; }
log_error() { echo -e "${RED}[CONTEXT]${NC} $1"; }
log_success() { echo -e "${GREEN}[CONTEXT]${NC} $1"; }

# Help text
show_help() {
    cat << 'EOF'
Context Validator Hook
======================

Validates that required .context/ artifacts are present before
proceeding with Phase 3+ operations.

Usage:
  ./hooks/context-validator.sh [command] [options]

Commands:
  check           Check if context is valid (default)
  status          Show current context status
  init            Initialize .context/ structure
  help            Show this help

Options:
  --phase N       Specify phase number (default: detect from worktree)
  --strict        Fail on any missing artifact
  --warn-only     Only warn, don't fail

Environment Variables:
  CLAUDE_CURRENT_PHASE     Current pipeline phase
  CONTEXT_VALIDATION_MODE  strict|warn|skip

Exit Codes:
  0 - Valid context or validation skipped
  1 - Missing mandatory artifacts (in strict mode)
  2 - Missing manifest file
  3 - Invalid manifest format
EOF
}

# Detect current phase from worktree or environment
detect_phase() {
    # Check environment variable first
    if [[ -n "${CLAUDE_CURRENT_PHASE:-}" ]]; then
        echo "${CLAUDE_CURRENT_PHASE}"
        return
    fi

    # Try to detect from current worktree branch
    local branch
    branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")

    if [[ "$branch" =~ ^phase-([0-9]+) ]]; then
        echo "${BASH_REMATCH[1]}"
        return
    fi

    # Default to phase 0 (pre-pipeline)
    echo "0"
}

# Check if context validation is required for this phase
requires_context_validation() {
    local phase="$1"

    # Phase 3+ requires context validation for modular development
    # Phase 1-2 are ideation/discovery and may not have context yet
    [[ "$phase" -ge 3 ]]
}

# Check if .context/ directory exists
check_context_dir() {
    if [[ ! -d "$CONTEXT_DIR" ]]; then
        return 1
    fi
    return 0
}

# Check if context manifest exists and is valid JSON
check_manifest() {
    if [[ ! -f "$MANIFEST_FILE" ]]; then
        return 1
    fi

    # Validate JSON
    if ! python3 -c "import json; json.load(open('$MANIFEST_FILE'))" 2>/dev/null; then
        return 2
    fi

    return 0
}

# Get required artifacts from manifest
get_required_artifacts() {
    if [[ ! -f "$MANIFEST_FILE" ]]; then
        echo ""
        return
    fi

    python3 << 'PYTHON' "$MANIFEST_FILE"
import json
import sys

try:
    with open(sys.argv[1]) as f:
        manifest = json.load(f)

    mandatory = manifest.get('mandatory', {})
    artifacts = []

    # Collect all required artifacts
    for category in ['architecture', 'interfaces', 'constraints', 'data_models']:
        for item in mandatory.get(category, []):
            artifacts.append(item.get('path', item.get('file', '')))

    print('\n'.join(filter(None, artifacts)))
except:
    pass
PYTHON
}

# Check if all mandatory artifacts exist
check_mandatory_artifacts() {
    local missing=()
    local found=()

    if [[ ! -d "$MANDATORY_DIR" ]]; then
        log_warn "No mandatory directory found at $MANDATORY_DIR"
        return 1
    fi

    # Read required artifacts from manifest
    local required
    required=$(get_required_artifacts)

    if [[ -z "$required" ]]; then
        log_warn "No required artifacts specified in manifest"
        return 0
    fi

    while IFS= read -r artifact; do
        [[ -z "$artifact" ]] && continue

        local full_path="${MANDATORY_DIR}/${artifact}"
        if [[ -f "$full_path" ]]; then
            found+=("$artifact")
        else
            missing+=("$artifact")
        fi
    done <<< "$required"

    # Report findings
    if [[ ${#found[@]} -gt 0 ]]; then
        log_success "Found ${#found[@]} mandatory artifact(s)"
        for f in "${found[@]}"; do
            echo "  ✓ $f"
        done
    fi

    if [[ ${#missing[@]} -gt 0 ]]; then
        log_error "Missing ${#missing[@]} mandatory artifact(s)"
        for m in "${missing[@]}"; do
            echo "  ✗ $m"
        done
        return 1
    fi

    return 0
}

# Check interface contracts
check_interfaces() {
    if [[ ! -f "$MANIFEST_FILE" ]]; then
        return 0
    fi

    python3 << 'PYTHON' "$MANIFEST_FILE" "$MANDATORY_DIR"
import json
import sys
import os

manifest_file = sys.argv[1]
mandatory_dir = sys.argv[2]

try:
    with open(manifest_file) as f:
        manifest = json.load(f)

    interfaces = manifest.get('interfaces', {})
    imports = interfaces.get('imports', [])

    missing = []
    for imp in imports:
        interface_name = imp.get('interface', '')
        # Check if interface definition exists
        interface_file = os.path.join(mandatory_dir, 'interfaces', f"{interface_name.lower()}.json")
        if not os.path.exists(interface_file):
            # Also check for .yaml or .ts
            alt_files = [
                os.path.join(mandatory_dir, 'interfaces', f"{interface_name.lower()}.yaml"),
                os.path.join(mandatory_dir, 'interfaces', f"{interface_name.lower()}.ts"),
            ]
            if not any(os.path.exists(f) for f in alt_files):
                missing.append(interface_name)

    if missing:
        print(f"Missing interface definitions: {', '.join(missing)}")
        sys.exit(1)
except Exception as e:
    # Silently pass if no interface checking needed
    pass
PYTHON
}

# Show context status
show_status() {
    local phase
    phase=$(detect_phase)

    echo "╔═══════════════════════════════════════════════════════════════╗"
    echo "║                    CONTEXT VALIDATION STATUS                   ║"
    echo "╠═══════════════════════════════════════════════════════════════╣"
    printf "║  Current Phase: %-45s ║\n" "$phase"
    printf "║  Validation Required: %-39s ║\n" "$(requires_context_validation "$phase" && echo 'Yes' || echo 'No')"
    echo "╠═══════════════════════════════════════════════════════════════╣"

    # Context directory
    if check_context_dir; then
        echo "║  [✓] .context/ directory exists                               ║"
    else
        echo "║  [✗] .context/ directory missing                               ║"
    fi

    # Manifest
    if check_manifest; then
        echo "║  [✓] context-manifest.json valid                              ║"
    else
        echo "║  [✗] context-manifest.json missing or invalid                 ║"
    fi

    # Mandatory directory
    if [[ -d "$MANDATORY_DIR" ]]; then
        local count
        count=$(find "$MANDATORY_DIR" -type f 2>/dev/null | wc -l | tr -d ' ')
        printf "║  [✓] mandatory/ contains %-37s ║\n" "$count file(s)"
    else
        echo "║  [✗] mandatory/ directory missing                             ║"
    fi

    echo "╚═══════════════════════════════════════════════════════════════╝"
}

# Initialize context structure
init_context() {
    log_info "Initializing .context/ structure..."

    mkdir -p "${CONTEXT_DIR}/mandatory/architecture"
    mkdir -p "${CONTEXT_DIR}/mandatory/interfaces"
    mkdir -p "${CONTEXT_DIR}/mandatory/constraints"
    mkdir -p "${CONTEXT_DIR}/optional/research"
    mkdir -p "${CONTEXT_DIR}/optional/examples"

    # Create template manifest if not exists
    if [[ ! -f "$MANIFEST_FILE" ]]; then
        cat > "$MANIFEST_FILE" << 'JSON'
{
  "$schema": "../templates/context-manifest.schema.json",
  "version": "1.0.0",
  "module": {
    "name": "",
    "prd_id": "",
    "description": ""
  },
  "parent_system": {
    "name": "",
    "prd_id": "",
    "repo": ""
  },
  "mandatory": {
    "architecture": [],
    "interfaces": [],
    "constraints": []
  },
  "optional": {
    "research": [],
    "examples": []
  },
  "interfaces": {
    "imports": [],
    "exports": []
  }
}
JSON
        log_success "Created template context-manifest.json"
    fi

    log_success "Context structure initialized at $CONTEXT_DIR/"
}

# Main validation function
validate_context() {
    local phase="${1:-}"
    local mode="${CONTEXT_VALIDATION_MODE:-warn}"

    # Detect phase if not provided
    if [[ -z "$phase" ]]; then
        phase=$(detect_phase)
    fi

    log_info "Validating context for Phase $phase..."

    # Skip validation for early phases
    if ! requires_context_validation "$phase"; then
        log_info "Context validation not required for Phase $phase"
        return 0
    fi

    # Skip if mode is skip
    if [[ "$mode" == "skip" ]]; then
        log_warn "Context validation skipped (CONTEXT_VALIDATION_MODE=skip)"
        return 0
    fi

    local errors=0

    # Check context directory
    if ! check_context_dir; then
        log_error ".context/ directory not found"
        log_info "Run: ./hooks/context-validator.sh init"
        ((errors++))
    fi

    # Check manifest
    local manifest_status
    if ! check_manifest; then
        manifest_status=$?
        if [[ $manifest_status -eq 1 ]]; then
            log_error "context-manifest.json not found"
        else
            log_error "context-manifest.json is invalid JSON"
        fi
        ((errors++))
    fi

    # Check mandatory artifacts
    if [[ $errors -eq 0 ]]; then
        if ! check_mandatory_artifacts; then
            ((errors++))
        fi
    fi

    # Check interface contracts
    if [[ $errors -eq 0 ]]; then
        if ! check_interfaces; then
            ((errors++))
        fi
    fi

    # Return based on mode
    if [[ $errors -gt 0 ]]; then
        if [[ "$mode" == "strict" ]]; then
            log_error "Context validation FAILED ($errors error(s))"
            echo ""
            echo "To proceed, either:"
            echo "  1. Add missing artifacts to .context/mandatory/"
            echo "  2. Set CONTEXT_VALIDATION_MODE=warn to continue with warnings"
            echo "  3. Set CONTEXT_VALIDATION_MODE=skip to bypass validation"
            return 1
        else
            log_warn "Context validation completed with $errors warning(s)"
            return 0
        fi
    fi

    log_success "Context validation PASSED"
    return 0
}

# Main entry point
main() {
    local command="${1:-check}"
    shift || true

    case "$command" in
        check|validate)
            validate_context "$@"
            ;;
        status)
            show_status
            ;;
        init)
            init_context
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            log_error "Unknown command: $command"
            show_help
            exit 1
            ;;
    esac
}

# Run if executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
