#!/usr/bin/env bash
#
# Test Runner for Claude Dev System Pipeline
#
# Runs all unit and integration tests for the pipeline infrastructure.
# Uses BATS-compatible test format for shell script testing.
#
# Usage:
#   ./tests/run-tests.sh           # Run all tests
#   ./tests/run-tests.sh unit      # Run unit tests only
#   ./tests/run-tests.sh integration # Run integration tests only
#   ./tests/run-tests.sh <file>    # Run specific test file
#

set -euo pipefail

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Colors
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[0;33m'
readonly BLUE='\033[0;34m'
readonly BOLD='\033[1m'
readonly NC='\033[0m'

# Counters
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_SKIPPED=0

#######################################
# Log functions
#######################################
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_pass() { echo -e "${GREEN}[PASS]${NC} $1"; ((TESTS_PASSED++)); }
log_fail() { echo -e "${RED}[FAIL]${NC} $1"; ((TESTS_FAILED++)); }
log_skip() { echo -e "${YELLOW}[SKIP]${NC} $1"; ((TESTS_SKIPPED++)); }

#######################################
# Run a single test file
#######################################
run_test_file() {
    local test_file="$1"
    local test_name
    test_name=$(basename "$test_file" .sh)

    echo ""
    echo -e "${BOLD}Running: $test_name${NC}"
    echo "─────────────────────────────────────────"

    if [[ ! -x "$test_file" ]]; then
        chmod +x "$test_file"
    fi

    # Source the test file in a subshell to isolate failures
    if (
        # Set up test environment
        export TEST_MODE=true
        export PROJECT_ROOT="$PROJECT_ROOT"
        export TEST_TMP_DIR=$(mktemp -d)
        trap "rm -rf '$TEST_TMP_DIR'" EXIT

        # Source common test utilities
        if [[ -f "$SCRIPT_DIR/test-utils.sh" ]]; then
            source "$SCRIPT_DIR/test-utils.sh"
        fi

        # Run the test file
        source "$test_file"
    ); then
        return 0
    else
        return 1
    fi
}

#######################################
# Run all tests in a directory
#######################################
run_tests_in_dir() {
    local dir="$1"
    local label="$2"

    if [[ ! -d "$dir" ]]; then
        log_skip "Directory not found: $dir"
        return
    fi

    local test_files=("$dir"/test_*.sh)
    if [[ ! -e "${test_files[0]}" ]]; then
        log_skip "No tests found in $dir"
        return
    fi

    echo ""
    echo -e "${BOLD}════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}  $label${NC}"
    echo -e "${BOLD}════════════════════════════════════════════════════════${NC}"

    for test_file in "${test_files[@]}"; do
        [[ -f "$test_file" ]] || continue
        ((TESTS_RUN++))
        if run_test_file "$test_file"; then
            :  # Counts handled within test file
        fi
    done
}

#######################################
# Main
#######################################
main() {
    local mode="${1:-all}"

    echo ""
    echo -e "${BOLD}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BOLD}║   CLAUDE DEV SYSTEM - TEST SUITE                         ║${NC}"
    echo -e "${BOLD}╚══════════════════════════════════════════════════════════╝${NC}"

    cd "$PROJECT_ROOT"

    case "$mode" in
        unit)
            run_tests_in_dir "$SCRIPT_DIR/unit" "UNIT TESTS"
            ;;
        integration)
            run_tests_in_dir "$SCRIPT_DIR/integration" "INTEGRATION TESTS"
            ;;
        all)
            run_tests_in_dir "$SCRIPT_DIR/unit" "UNIT TESTS"
            run_tests_in_dir "$SCRIPT_DIR/integration" "INTEGRATION TESTS"
            ;;
        *)
            # Run specific test file
            if [[ -f "$mode" ]]; then
                ((TESTS_RUN++))
                run_test_file "$mode"
            elif [[ -f "$SCRIPT_DIR/$mode" ]]; then
                ((TESTS_RUN++))
                run_test_file "$SCRIPT_DIR/$mode"
            else
                echo "Unknown test mode or file: $mode"
                echo "Usage: $0 [unit|integration|all|<test-file>]"
                exit 1
            fi
            ;;
    esac

    # Summary
    echo ""
    echo -e "${BOLD}════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}  TEST SUMMARY${NC}"
    echo -e "${BOLD}════════════════════════════════════════════════════════${NC}"
    echo ""
    echo "  Test files run: $TESTS_RUN"
    echo -e "  ${GREEN}Passed:${NC}  $TESTS_PASSED"
    echo -e "  ${RED}Failed:${NC}  $TESTS_FAILED"
    echo -e "  ${YELLOW}Skipped:${NC} $TESTS_SKIPPED"
    echo ""

    if [[ $TESTS_FAILED -gt 0 ]]; then
        echo -e "${RED}${BOLD}TESTS FAILED${NC}"
        exit 1
    elif [[ $TESTS_PASSED -eq 0 ]]; then
        echo -e "${YELLOW}${BOLD}NO TESTS RUN${NC}"
        exit 0
    else
        echo -e "${GREEN}${BOLD}ALL TESTS PASSED${NC}"
        exit 0
    fi
}

main "$@"
