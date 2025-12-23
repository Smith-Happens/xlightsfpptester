#!/usr/bin/env bash
#
# Common Functions Library for Claude Dev System
#
# Provides shared utilities, colors, and logging functions
# that can be sourced by all hooks and scripts.
#
# Usage in other scripts:
#   source "${SCRIPT_DIR}/../lib/common.sh"
#   # or
#   source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
#

# Prevent double-sourcing
[[ -n "${_CLAUDE_COMMON_LOADED:-}" ]] && return 0
readonly _CLAUDE_COMMON_LOADED=1

#######################################
# Colors (exported for subshells)
#######################################
export RED='\033[0;31m'
export GREEN='\033[0;32m'
export YELLOW='\033[0;33m'
export BLUE='\033[0;34m'
export PURPLE='\033[0;35m'
export CYAN='\033[0;36m'
export WHITE='\033[0;37m'
export BOLD='\033[1m'
export DIM='\033[2m'
export UNDERLINE='\033[4m'
export NC='\033[0m'  # No Color / Reset

#######################################
# Project paths
#######################################
# Allow override, but default to detecting from script location
if [[ -z "${PROJECT_ROOT:-}" ]]; then
    # Try to find project root by looking for .claude directory
    _find_project_root() {
        local dir="${1:-$(pwd)}"
        while [[ "$dir" != "/" ]]; do
            if [[ -d "$dir/.claude" ]] || [[ -f "$dir/.claude-project" ]]; then
                echo "$dir"
                return 0
            fi
            dir=$(dirname "$dir")
        done
        # Fallback to current directory
        echo "$(pwd)"
    }
    export PROJECT_ROOT="$(_find_project_root)"
fi

export CLAUDE_DIR="${PROJECT_ROOT}/.claude"
export HOOKS_DIR="${CLAUDE_DIR}/hooks"
export LIB_DIR="${PROJECT_ROOT}/lib"
export CONFIG_DIR="${PROJECT_ROOT}/config"
export REPORTS_DIR="${CLAUDE_DIR}/reports"
export SIGNALS_DIR="${CLAUDE_DIR}/.signals"

#######################################
# Logging functions
#######################################
_log_timestamp() {
    date -u +"%Y-%m-%dT%H:%M:%SZ"
}

log_debug() {
    [[ "${DEBUG:-false}" == "true" ]] && echo -e "${DIM}[DEBUG]${NC} $*"
}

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
    echo -e "${RED}✗${NC} $*" >&2
}

log_fatal() {
    echo -e "${RED}${BOLD}FATAL:${NC} $*" >&2
    exit 1
}

# Log to file with timestamp
log_to_file() {
    local log_file="$1"
    local level="$2"
    shift 2
    local message="$*"
    echo "[$(_log_timestamp)] [$level] $message" >> "$log_file"
}

#######################################
# Audit logging
#######################################
AUDIT_LOG="${CLAUDE_DIR}/audit.log"

audit_log() {
    local level="$1"
    local message="$2"
    local script_name="${SCRIPT_NAME:-$(basename "$0")}"
    log_to_file "$AUDIT_LOG" "$level" "$script_name: $message"
}

#######################################
# Banner functions
#######################################
print_banner() {
    local title="$1"
    local width="${2:-60}"
    local line
    line=$(printf '═%.0s' $(seq 1 $width))
    echo -e "${BOLD}╔${line}╗${NC}"
    printf "${BOLD}║${NC} %-$((width-2))s ${BOLD}║${NC}\n" "$title"
    echo -e "${BOLD}╚${line}╝${NC}"
}

print_section() {
    local title="$1"
    echo ""
    echo -e "${BOLD}═══ $title ═══${NC}"
}

print_subsection() {
    local title="$1"
    echo -e "${BLUE}─── $title ───${NC}"
}

#######################################
# JSON utilities
#######################################
json_get() {
    local json="$1"
    local path="$2"
    echo "$json" | jq -r "$path" 2>/dev/null
}

json_valid() {
    local json="$1"
    echo "$json" | jq empty 2>/dev/null
}

#######################################
# File utilities
#######################################
ensure_dir() {
    local dir="$1"
    [[ -d "$dir" ]] || mkdir -p "$dir"
}

file_exists() {
    [[ -f "$1" ]]
}

is_executable() {
    [[ -x "$1" ]]
}

# Safe file write using temp file + rename (atomic)
safe_write() {
    local target="$1"
    local content="$2"
    local temp
    temp=$(mktemp)
    echo "$content" > "$temp"
    mv "$temp" "$target"
}

#######################################
# Validation utilities
#######################################
validate_file_path() {
    local file_path="$1"
    local max_length="${2:-1000}"

    # Check length
    if [[ ${#file_path} -gt $max_length ]]; then
        return 1
    fi

    # Check for path traversal
    if [[ "$file_path" == *".."* ]] || [[ "$file_path" == *"~"* ]]; then
        return 1
    fi

    return 0
}

sanitize_string() {
    local input="$1"
    local max_length="${2:-1000}"

    if [[ ${#input} -gt $max_length ]]; then
        input="${input:0:$max_length}"
    fi

    echo "$input" | tr -cd '[:alnum:][:space:][:punct:]'
}

#######################################
# Exit handlers
#######################################
_exit_handlers=()

add_exit_handler() {
    _exit_handlers+=("$1")
}

_run_exit_handlers() {
    local exit_code=$?
    for handler in "${_exit_handlers[@]}"; do
        $handler $exit_code || true
    done
}

# Set up trap only if not already set
if [[ -z "${_CLAUDE_TRAP_SET:-}" ]]; then
    trap _run_exit_handlers EXIT
    export _CLAUDE_TRAP_SET=1
fi

#######################################
# Command utilities
#######################################
command_exists() {
    command -v "$1" &> /dev/null
}

require_command() {
    local cmd="$1"
    local install_hint="${2:-}"
    if ! command_exists "$cmd"; then
        log_error "Required command not found: $cmd"
        [[ -n "$install_hint" ]] && log_info "Install with: $install_hint"
        return 1
    fi
    return 0
}

#######################################
# Timeout wrapper
#######################################
with_timeout() {
    local seconds="$1"
    shift
    timeout "$seconds" "$@"
}

#######################################
# Retry with exponential backoff
#######################################
retry() {
    local max_attempts="${1:-3}"
    local delay="${2:-5}"
    shift 2
    local cmd="$*"
    local attempt=1

    while [[ $attempt -le $max_attempts ]]; do
        if eval "$cmd"; then
            return 0
        fi

        if [[ $attempt -lt $max_attempts ]]; then
            log_warning "Attempt $attempt failed, retrying in ${delay}s..."
            sleep "$delay"
            delay=$((delay * 2))
        fi

        ((attempt++))
    done

    log_error "All $max_attempts attempts failed"
    return 1
}

#######################################
# Test mode detection
#######################################
is_test_mode() {
    [[ "${TEST_MODE:-false}" == "true" ]]
}

#######################################
# Interactive prompts (when not in test mode)
#######################################
confirm() {
    local prompt="${1:-Continue?}"

    if is_test_mode; then
        return 0  # Auto-confirm in test mode
    fi

    read -p "$prompt (y/N) " -n 1 -r
    echo
    [[ $REPLY =~ ^[Yy]$ ]]
}

prompt_input() {
    local prompt="$1"
    local default="${2:-}"
    local result

    if is_test_mode && [[ -n "$default" ]]; then
        echo "$default"
        return 0
    fi

    read -p "$prompt " result
    echo "${result:-$default}"
}

#######################################
# Debug helpers
#######################################
dump_vars() {
    local prefix="${1:-}"
    echo "=== Variable Dump $(date) ==="
    if [[ -n "$prefix" ]]; then
        env | grep "^$prefix" | sort
    else
        env | sort
    fi
    echo "=== End Dump ==="
}

trace_on() {
    set -x
}

trace_off() {
    set +x
}
