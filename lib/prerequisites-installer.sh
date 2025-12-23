#!/bin/bash
# =============================================================================
# Claude Dev Pipeline - Prerequisites Checker & Auto-Installer
# =============================================================================
#
# Verifies and installs prerequisites for the pipeline:
# - Claude Code
# - Git
# - Bash 3.2+
# - jq
# - TaskMaster
# - OpenSpec
#
# Usage:
#   ./lib/prerequisites-installer.sh
#   ./lib/prerequisites-installer.sh --check-only
#   ./lib/prerequisites-installer.sh --install <tool>
#   ./lib/prerequisites-installer.sh --fix-all
#
# =============================================================================

set -eo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Ensure we're in the project root
if [[ -z "${PROJECT_ROOT:-}" ]]; then
    PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fi

# Configuration
CHECK_ONLY=false
INSTALL_TOOL=""
FIX_ALL=false
VERBOSE=false

# Status tracking
ISSUES_FOUND=0
ISSUES_FIXED=0

# =============================================================================
# Helper Functions
# =============================================================================

log_info() {
    echo -e "${BLUE}ℹ${NC} $*"
}

log_success() {
    echo -e "${GREEN}✓${NC} $*"
}

log_warning() {
    echo -e "${YELLOW}⚠${NC} $*"
}

log_error() {
    echo -e "${RED}✗${NC} $*"
}

log_step() {
    echo -e "\n${BLUE}==>${NC} $*"
}

# =============================================================================
# Version Comparison
# =============================================================================

version_gt() {
    test "$(printf '%s\n' "$@" | sort -V | head -n 1)" != "$1"
}

version_ge() {
    test "$(printf '%s\n' "$@" | sort -V | head -n 1)" = "$2"
}

# =============================================================================
# Claude Code Verification
# =============================================================================

check_claude_code() {
    log_step "Checking Claude Code..."

    if command -v claude >/dev/null 2>&1; then
        local version=$(claude --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
        log_success "Claude Code installed: v${version}"
        return 0
    else
        log_error "Claude Code not found"
        ISSUES_FOUND=$((ISSUES_FOUND + 1))
        return 1
    fi
}

install_claude_code() {
    log_warning "Claude Code must be installed manually"
    echo ""
    echo "  Install Claude Code from:"
    echo "  https://claude.ai/download"
    echo ""
    echo "  Or via Homebrew (macOS):"
    echo "  brew install --cask claude"
    echo ""
}

# =============================================================================
# Git Verification
# =============================================================================

check_git() {
    log_step "Checking Git..."

    if command -v git >/dev/null 2>&1; then
        local version=$(git --version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
        log_success "Git installed: v${version}"
        return 0
    else
        log_error "Git not found"
        ISSUES_FOUND=$((ISSUES_FOUND + 1))
        return 1
    fi
}

install_git() {
    log_step "Installing Git..."

    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        if command -v brew >/dev/null 2>&1; then
            log_info "Installing Git via Homebrew..."
            brew install git
            log_success "Git installed successfully"
            ISSUES_FIXED=$((ISSUES_FIXED + 1))
        else
            log_warning "Homebrew not found. Installing via Xcode Command Line Tools..."
            xcode-select --install
            log_info "Please complete the Xcode installation and run this script again"
        fi
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux
        if command -v apt-get >/dev/null 2>&1; then
            log_info "Installing Git via apt..."
            sudo apt-get update && sudo apt-get install -y git
            log_success "Git installed successfully"
            ISSUES_FIXED=$((ISSUES_FIXED + 1))
        elif command -v yum >/dev/null 2>&1; then
            log_info "Installing Git via yum..."
            sudo yum install -y git
            log_success "Git installed successfully"
            ISSUES_FIXED=$((ISSUES_FIXED + 1))
        else
            log_error "Unsupported package manager. Please install Git manually."
        fi
    else
        log_error "Unsupported OS. Please install Git manually."
    fi
}

# =============================================================================
# Bash Verification
# =============================================================================

check_bash() {
    log_step "Checking Bash..."

    local bash_version=$(bash --version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
    local required_version="3.2.0"

    if version_ge "$bash_version" "$required_version"; then
        log_success "Bash installed: v${bash_version} (>= ${required_version})"
        return 0
    else
        log_error "Bash v${bash_version} is too old (need >= ${required_version})"
        ISSUES_FOUND=$((ISSUES_FOUND + 1))
        return 1
    fi
}

install_bash() {
    log_warning "Bash 3.2+ is typically pre-installed on macOS and Linux"

    if [[ "$OSTYPE" == "darwin"* ]]; then
        log_info "macOS ships with Bash 3.2. For a newer version:"
        echo ""
        echo "  brew install bash"
        echo ""
        echo "  Note: The pipeline works fine with Bash 3.2"
    fi
}

# =============================================================================
# jq Verification
# =============================================================================

check_jq() {
    log_step "Checking jq..."

    if command -v jq >/dev/null 2>&1; then
        local version=$(jq --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+' | head -1)
        log_success "jq installed: v${version}"
        return 0
    else
        log_error "jq not found"
        ISSUES_FOUND=$((ISSUES_FOUND + 1))
        return 1
    fi
}

install_jq() {
    log_step "Installing jq..."

    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        if command -v brew >/dev/null 2>&1; then
            log_info "Installing jq via Homebrew..."
            brew install jq
            log_success "jq installed successfully"
            ISSUES_FIXED=$((ISSUES_FIXED + 1))
        else
            log_error "Homebrew not found. Please install Homebrew first:"
            echo "  /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
        fi
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux
        if command -v apt-get >/dev/null 2>&1; then
            log_info "Installing jq via apt..."
            sudo apt-get update && sudo apt-get install -y jq
            log_success "jq installed successfully"
            ISSUES_FIXED=$((ISSUES_FIXED + 1))
        elif command -v yum >/dev/null 2>&1; then
            log_info "Installing jq via yum..."
            sudo yum install -y jq
            log_success "jq installed successfully"
            ISSUES_FIXED=$((ISSUES_FIXED + 1))
        else
            log_error "Unsupported package manager. Please install jq manually."
        fi
    else
        log_error "Unsupported OS. Please install jq manually."
    fi
}

# =============================================================================
# TaskMaster Verification
# =============================================================================

# Get npm global bin directory
get_npm_global_bin() {
    # Try multiple methods to find npm global bin
    local npm_bin=""

    # Method 1: npm bin -g
    if command -v npm >/dev/null 2>&1; then
        npm_bin=$(npm bin -g 2>/dev/null || echo "")
        if [[ -n "$npm_bin" ]] && [[ -d "$npm_bin" ]]; then
            echo "$npm_bin"
            return 0
        fi
    fi

    # Method 2: npm prefix -g + /bin
    if command -v npm >/dev/null 2>&1; then
        local prefix=$(npm prefix -g 2>/dev/null || echo "")
        if [[ -n "$prefix" ]] && [[ -d "${prefix}/bin" ]]; then
            echo "${prefix}/bin"
            return 0
        fi
    fi

    # Method 3: Common locations
    local common_paths=(
        "${HOME}/.npm-global/bin"
        "${HOME}/.nvm/versions/node/$(node -v 2>/dev/null || echo 'v0')/bin"
        "/usr/local/bin"
        "/opt/homebrew/bin"
    )

    for path in "${common_paths[@]}"; do
        if [[ -d "$path" ]]; then
            echo "$path"
            return 0
        fi
    done

    return 1
}

# Add npm global bin to PATH if not present
ensure_npm_in_path() {
    local npm_bin=$(get_npm_global_bin)

    if [[ -n "$npm_bin" ]] && [[ ":$PATH:" != *":${npm_bin}:"* ]]; then
        export PATH="${npm_bin}:$PATH"
        log_info "Added ${npm_bin} to PATH for this session"

        # Also suggest adding to shell config
        local shell_config=""
        if [[ -f "${HOME}/.zshrc" ]]; then
            shell_config="${HOME}/.zshrc"
        elif [[ -f "${HOME}/.bashrc" ]]; then
            shell_config="${HOME}/.bashrc"
        fi

        if [[ -n "$shell_config" ]]; then
            if ! grep -q "npm.*PATH\|PATH.*npm" "$shell_config" 2>/dev/null; then
                log_warning "Consider adding to $shell_config:"
                echo "  export PATH=\"${npm_bin}:\$PATH\""
            fi
        fi
    fi
}

check_taskmaster() {
    log_step "Checking TaskMaster..."

    # First, ensure npm global bin is in PATH
    ensure_npm_in_path

    # Check for task-master command
    if command -v task-master >/dev/null 2>&1; then
        local version=$(task-master --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1 || echo "unknown")
        log_success "TaskMaster installed: v${version}"
        return 0
    fi

    # Check in npm global bin directly
    local npm_bin=$(get_npm_global_bin)
    if [[ -n "$npm_bin" ]] && [[ -x "${npm_bin}/task-master" ]]; then
        local version=$("${npm_bin}/task-master" --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1 || echo "unknown")
        log_success "TaskMaster found at ${npm_bin}/task-master: v${version}"
        log_warning "But it's not in your PATH. Add this to your shell config:"
        echo "  export PATH=\"${npm_bin}:\$PATH\""
        return 0
    fi

    log_error "TaskMaster not found"
    ISSUES_FOUND=$((ISSUES_FOUND + 1))
    return 1
}

install_taskmaster() {
    log_step "Installing TaskMaster..."

    # Check if npm is available
    if ! command -v npm >/dev/null 2>&1; then
        log_error "npm is required to install TaskMaster"
        echo ""
        echo "  Install Node.js/npm first:"
        echo "  - macOS: brew install node"
        echo "  - Linux: apt install nodejs npm"
        echo ""
        return 1
    fi

    log_info "Installing TaskMaster via npm..."

    if npm install -g task-master-ai 2>/dev/null; then
        log_success "TaskMaster installed via npm"
        ISSUES_FIXED=$((ISSUES_FIXED + 1))

        # Ensure it's in PATH
        ensure_npm_in_path

        # Verify installation
        if command -v task-master >/dev/null 2>&1; then
            local version=$(task-master --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1 || echo "unknown")
            log_success "TaskMaster verified: v${version}"
        else
            local npm_bin=$(get_npm_global_bin)
            if [[ -x "${npm_bin}/task-master" ]]; then
                log_success "TaskMaster installed to ${npm_bin}/task-master"
                log_warning "Add to your PATH: export PATH=\"${npm_bin}:\$PATH\""
            else
                log_warning "TaskMaster installed but not in PATH"
            fi
        fi
    else
        log_error "Failed to install TaskMaster via npm"
        echo ""
        echo "  Manual installation:"
        echo "  npm install -g task-master-ai"
        echo ""
        echo "  If you get permission errors:"
        echo "  npm config set prefix ~/.npm-global"
        echo "  export PATH=~/.npm-global/bin:\$PATH"
        echo "  npm install -g task-master-ai"
        echo ""
    fi
}

# =============================================================================
# OpenSpec Verification
# =============================================================================

check_openspec() {
    log_step "Checking OpenSpec..."

    if command -v openspec >/dev/null 2>&1; then
        local version=$(openspec --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1 || echo "unknown")
        log_success "OpenSpec installed: v${version}"
        return 0
    else
        log_error "OpenSpec not found"
        ISSUES_FOUND=$((ISSUES_FOUND + 1))
        return 1
    fi
}

install_openspec() {
    log_step "Installing OpenSpec..."

    local install_dir="${HOME}/.local/bin"

    # Create install directory if it doesn't exist
    mkdir -p "$install_dir"

    # Check if npm is available (OpenSpec might be an npm package)
    if command -v npm >/dev/null 2>&1; then
        log_info "Installing OpenSpec via npm..."
        npm install -g @fission-ai/openspec@latest 2>/dev/null || {
            log_warning "Global npm install failed, trying local installation..."
            npm install --prefix "$HOME/.local" @fission-ai/openspec@latest

            # Create symlink
            ln -sf "${HOME}/.local/node_modules/.bin/openspec" "${install_dir}/openspec"
        }

        log_success "OpenSpec installed successfully"
        ISSUES_FIXED=$((ISSUES_FIXED + 1))
    else
        log_error "npm not found - required for OpenSpec installation"
        echo ""
        echo "  Install Node.js and npm first:"
        echo "  macOS:  brew install node"
        echo "  Linux:  sudo apt-get install nodejs npm"
        echo ""
        echo "  Then run this script again"
        echo ""
    fi
}

# =============================================================================
# Main Verification Function
# =============================================================================

verify_all() {
    echo -e "${BLUE}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC}  Claude Dev Pipeline - Prerequisites Check                    ${BLUE}║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════════════╝${NC}"
    echo ""

    # Run all checks
    check_claude_code || true
    check_git || true
    check_bash || true
    check_jq || true
    check_taskmaster || true
    check_openspec || true

    # Summary
    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC}  Summary                                                       ${BLUE}║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════════════╝${NC}"
    echo ""

    if [[ $ISSUES_FOUND -eq 0 ]]; then
        log_success "All prerequisites are installed and configured correctly!"
        echo ""
        return 0
    else
        log_warning "Found ${ISSUES_FOUND} missing or outdated prerequisite(s)"
        echo ""

        if [[ "$CHECK_ONLY" == "true" ]]; then
            echo "Run without --check-only to auto-install missing prerequisites:"
            echo "  ./lib/prerequisites-installer.sh --fix-all"
        else
            echo "Run with --fix-all to automatically install all missing prerequisites:"
            echo "  ./lib/prerequisites-installer.sh --fix-all"
        fi
        echo ""
        return 1
    fi
}

# =============================================================================
# Auto-Fix Function
# =============================================================================

fix_all() {
    echo -e "${BLUE}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC}  Claude Dev Pipeline - Auto-Fix Prerequisites                  ${BLUE}║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════════════╝${NC}"
    echo ""

    # Check and install each prerequisite
    check_claude_code || install_claude_code
    check_git || install_git
    check_bash || install_bash
    check_jq || install_jq
    check_taskmaster || install_taskmaster
    check_openspec || install_openspec

    # Summary
    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC}  Auto-Fix Summary                                              ${BLUE}║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════════════╝${NC}"
    echo ""

    if [[ $ISSUES_FIXED -gt 0 ]]; then
        log_success "Automatically fixed ${ISSUES_FIXED} issue(s)"
    fi

    if [[ $ISSUES_FOUND -gt $ISSUES_FIXED ]]; then
        log_warning "$((ISSUES_FOUND - ISSUES_FIXED)) issue(s) require manual installation"
    fi

    echo ""
    log_info "Run verification again to check status:"
    echo "  ./lib/prerequisites-installer.sh"
    echo ""
}

# =============================================================================
# Usage Information
# =============================================================================

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Verify and install prerequisites for Claude Dev Pipeline.

Options:
    --check-only        Only check prerequisites, don't install
    --fix-all           Automatically install all missing prerequisites
    --install <tool>    Install specific tool (git, jq, taskmaster, openspec)
    --verbose           Show detailed output
    -h, --help          Show this help message

Examples:
    # Check all prerequisites
    ./lib/prerequisites-installer.sh

    # Check without installing
    ./lib/prerequisites-installer.sh --check-only

    # Auto-install all missing prerequisites
    ./lib/prerequisites-installer.sh --fix-all

    # Install specific tool
    ./lib/prerequisites-installer.sh --install jq

Prerequisites:
    - Claude Code        (manual installation)
    - Git               (auto-install available)
    - Bash 3.2+         (typically pre-installed)
    - jq                (auto-install available)
    - TaskMaster        (auto-install available)
    - OpenSpec          (auto-install available)

EOF
}

# =============================================================================
# Argument Parsing
# =============================================================================

parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --check-only)
                CHECK_ONLY=true
                shift
                ;;
            --fix-all)
                FIX_ALL=true
                shift
                ;;
            --install)
                INSTALL_TOOL="$2"
                shift 2
                ;;
            --verbose)
                VERBOSE=true
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                echo "Unknown option: $1"
                usage
                exit 1
                ;;
        esac
    done
}

# =============================================================================
# Main Entry Point
# =============================================================================

main() {
    parse_args "$@"

    if [[ "$FIX_ALL" == "true" ]]; then
        fix_all
    elif [[ -n "$INSTALL_TOOL" ]]; then
        case "$INSTALL_TOOL" in
            git)
                install_git
                ;;
            jq)
                install_jq
                ;;
            taskmaster)
                install_taskmaster
                ;;
            openspec)
                install_openspec
                ;;
            *)
                log_error "Unknown tool: $INSTALL_TOOL"
                echo "Available tools: git, jq, taskmaster, openspec"
                exit 1
                ;;
        esac
    else
        verify_all
    fi
}

# Execute main if script is run directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
