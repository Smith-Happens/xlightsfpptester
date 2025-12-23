#!/usr/bin/env bash
#
# Test Utilities for Claude Dev System Tests
#
# Provides common functions for writing tests.
# Sourced automatically by run-tests.sh
#

# Assertion counters (shared with run-tests.sh)
declare -g ASSERTIONS_PASSED=0
declare -g ASSERTIONS_FAILED=0

#######################################
# Assert equality
# Arguments:
#   $1 - Expected value
#   $2 - Actual value
#   $3 - Optional message
#######################################
assert_equals() {
    local expected="$1"
    local actual="$2"
    local message="${3:-Values should be equal}"

    if [[ "$expected" == "$actual" ]]; then
        echo -e "  ${GREEN}✓${NC} $message"
        ((ASSERTIONS_PASSED++))
        return 0
    else
        echo -e "  ${RED}✗${NC} $message"
        echo "    Expected: $expected"
        echo "    Actual:   $actual"
        ((ASSERTIONS_FAILED++))
        return 1
    fi
}

#######################################
# Assert not equal
#######################################
assert_not_equals() {
    local unexpected="$1"
    local actual="$2"
    local message="${3:-Values should not be equal}"

    if [[ "$unexpected" != "$actual" ]]; then
        echo -e "  ${GREEN}✓${NC} $message"
        ((ASSERTIONS_PASSED++))
        return 0
    else
        echo -e "  ${RED}✗${NC} $message"
        echo "    Should not be: $unexpected"
        ((ASSERTIONS_FAILED++))
        return 1
    fi
}

#######################################
# Assert command succeeds (exit code 0)
#######################################
assert_success() {
    local message="${1:-Command should succeed}"
    shift
    local cmd="$@"

    if eval "$cmd" >/dev/null 2>&1; then
        echo -e "  ${GREEN}✓${NC} $message"
        ((ASSERTIONS_PASSED++))
        return 0
    else
        echo -e "  ${RED}✗${NC} $message"
        echo "    Command: $cmd"
        ((ASSERTIONS_FAILED++))
        return 1
    fi
}

#######################################
# Assert command fails (non-zero exit)
#######################################
assert_fails() {
    local message="${1:-Command should fail}"
    shift
    local cmd="$@"

    if ! eval "$cmd" >/dev/null 2>&1; then
        echo -e "  ${GREEN}✓${NC} $message"
        ((ASSERTIONS_PASSED++))
        return 0
    else
        echo -e "  ${RED}✗${NC} $message"
        echo "    Command succeeded but should have failed: $cmd"
        ((ASSERTIONS_FAILED++))
        return 1
    fi
}

#######################################
# Assert file exists
#######################################
assert_file_exists() {
    local file="$1"
    local message="${2:-File should exist: $file}"

    if [[ -f "$file" ]]; then
        echo -e "  ${GREEN}✓${NC} $message"
        ((ASSERTIONS_PASSED++))
        return 0
    else
        echo -e "  ${RED}✗${NC} $message"
        ((ASSERTIONS_FAILED++))
        return 1
    fi
}

#######################################
# Assert file does not exist
#######################################
assert_file_not_exists() {
    local file="$1"
    local message="${2:-File should not exist: $file}"

    if [[ ! -f "$file" ]]; then
        echo -e "  ${GREEN}✓${NC} $message"
        ((ASSERTIONS_PASSED++))
        return 0
    else
        echo -e "  ${RED}✗${NC} $message"
        ((ASSERTIONS_FAILED++))
        return 1
    fi
}

#######################################
# Assert string contains substring
#######################################
assert_contains() {
    local haystack="$1"
    local needle="$2"
    local message="${3:-String should contain: $needle}"

    if [[ "$haystack" == *"$needle"* ]]; then
        echo -e "  ${GREEN}✓${NC} $message"
        ((ASSERTIONS_PASSED++))
        return 0
    else
        echo -e "  ${RED}✗${NC} $message"
        echo "    String: $haystack"
        echo "    Missing: $needle"
        ((ASSERTIONS_FAILED++))
        return 1
    fi
}

#######################################
# Assert string does not contain substring
#######################################
assert_not_contains() {
    local haystack="$1"
    local needle="$2"
    local message="${3:-String should not contain: $needle}"

    if [[ "$haystack" != *"$needle"* ]]; then
        echo -e "  ${GREEN}✓${NC} $message"
        ((ASSERTIONS_PASSED++))
        return 0
    else
        echo -e "  ${RED}✗${NC} $message"
        ((ASSERTIONS_FAILED++))
        return 1
    fi
}

#######################################
# Assert JSON field equals value
#######################################
assert_json_equals() {
    local json="$1"
    local field="$2"
    local expected="$3"
    local message="${4:-JSON field $field should equal $expected}"

    local actual
    actual=$(echo "$json" | jq -r "$field" 2>/dev/null)

    assert_equals "$expected" "$actual" "$message"
}

#######################################
# Assert exit code
#######################################
assert_exit_code() {
    local expected="$1"
    local message="${2:-Exit code should be $expected}"
    shift 2
    local cmd="$@"

    local actual
    eval "$cmd" >/dev/null 2>&1
    actual=$?

    assert_equals "$expected" "$actual" "$message"
}

#######################################
# Skip test with reason
#######################################
skip_test() {
    local reason="${1:-No reason given}"
    echo -e "  ${YELLOW}⊘${NC} SKIPPED: $reason"
    ((TESTS_SKIPPED++))
    return 0
}

#######################################
# Create a test fixture file
#######################################
create_fixture() {
    local filename="$1"
    local content="$2"
    local filepath="$TEST_TMP_DIR/$filename"

    mkdir -p "$(dirname "$filepath")"
    echo "$content" > "$filepath"
    echo "$filepath"
}

#######################################
# Create a test JSON file
#######################################
create_json_fixture() {
    local filename="$1"
    local json="$2"

    create_fixture "$filename" "$json"
}

#######################################
# Run test with description
#######################################
describe() {
    local description="$1"
    echo ""
    echo -e "${BOLD}$description${NC}"
}

it() {
    local description="$1"
    echo -e "  ${BLUE}→${NC} $description"
}

# Export colors for use in test files
export RED='\033[0;31m'
export GREEN='\033[0;32m'
export YELLOW='\033[0;33m'
export BLUE='\033[0;34m'
export BOLD='\033[1m'
export NC='\033[0m'
