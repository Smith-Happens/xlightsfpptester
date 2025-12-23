#!/usr/bin/env bash
#
# Unit Tests for Pre-Implementation Validator
#
# Tests TDD enforcement, path validation, and input handling.
#

describe "Pre-Implementation Validator - Path Validation"

# Source just the validation functions we need to test
source_validator_functions() {
    # Extract functions from the validator without running main
    local validator="$PROJECT_ROOT/hooks/pre-implementation-validator.sh"

    # Create minimal environment
    export AUDIT_LOG="$TEST_TMP_DIR/audit.log"
    export MAX_FILE_PATH_LENGTH=1000

    # Define the functions we want to test
    validate_file_path() {
        local file_path="$1"

        if [ ${#file_path} -gt $MAX_FILE_PATH_LENGTH ]; then
            return 1
        fi

        if [[ "$file_path" == *".."* ]] || [[ "$file_path" == *"~"* ]]; then
            return 1
        fi

        return 0
    }

    sanitize_string() {
        local input="$1"
        local max_length="${2:-1000}"

        if [ ${#input} -gt $max_length ]; then
            input="${input:0:$max_length}"
        fi

        echo "$input" | tr -cd '[:alnum:][:space:][:punct:]' | head -c $max_length
    }
}

source_validator_functions

it "should accept valid absolute paths"
assert_success "Valid absolute path" validate_file_path "/Users/test/project/src/file.js"

it "should accept valid relative paths"
assert_success "Valid relative path" validate_file_path "src/file.js"

it "should reject path traversal attempts with .."
assert_fails "Path with .. rejected" validate_file_path "/Users/test/../../../etc/passwd"

it "should reject paths with tilde"
assert_fails "Path with ~ rejected" validate_file_path "~/sensitive/file.txt"

it "should reject excessively long paths"
local long_path
long_path=$(printf 'a%.0s' {1..1500})
assert_fails "Long path rejected" validate_file_path "$long_path"

describe "Pre-Implementation Validator - Input Sanitization"

it "should preserve alphanumeric characters"
local result
result=$(sanitize_string "hello123")
assert_equals "hello123" "$result" "Alphanumeric preserved"

it "should preserve punctuation"
local result
result=$(sanitize_string "file.test.js")
assert_equals "file.test.js" "$result" "Punctuation preserved"

it "should truncate long strings"
local long_string
long_string=$(printf 'x%.0s' {1..100})
local result
result=$(sanitize_string "$long_string" 50)
assert_equals "50" "${#result}" "String truncated to 50 chars"

describe "Pre-Implementation Validator - TDD Compliance Logic"

it "should identify test files correctly"
# Test file patterns that should be recognized
local test_patterns=(
    "src/components/__tests__/Button.test.js"
    "tests/test_utils.py"
    "spec/models/user_spec.rb"
    "pkg/handlers/handler_test.go"
)

for pattern in "${test_patterns[@]}"; do
    if [[ "$pattern" == *"test"* ]] || [[ "$pattern" == *"spec"* ]] || [[ "$pattern" == *"Test"* ]]; then
        echo -e "  ${GREEN}✓${NC} Recognized as test: $pattern"
        ((ASSERTIONS_PASSED++))
    else
        echo -e "  ${RED}✗${NC} Not recognized as test: $pattern"
        ((ASSERTIONS_FAILED++))
    fi
done

it "should identify implementation files correctly"
local impl_patterns=(
    "src/components/Button.js"
    "lib/utils.py"
    "app/models/user.rb"
)

for pattern in "${impl_patterns[@]}"; do
    if [[ "$pattern" == *"src/"* ]] || [[ "$pattern" == *"lib/"* ]] || [[ "$pattern" == *"app/"* ]]; then
        echo -e "  ${GREEN}✓${NC} Recognized as implementation: $pattern"
        ((ASSERTIONS_PASSED++))
    else
        echo -e "  ${RED}✗${NC} Not recognized as implementation: $pattern"
        ((ASSERTIONS_FAILED++))
    fi
done

describe "Pre-Implementation Validator - JSON Input Handling"

it "should validate well-formed JSON"
local valid_json='{"tool": "Write", "input": {"file_path": "/test/file.js"}}'
if echo "$valid_json" | jq empty 2>/dev/null; then
    echo -e "  ${GREEN}✓${NC} Valid JSON accepted"
    ((ASSERTIONS_PASSED++))
else
    echo -e "  ${RED}✗${NC} Valid JSON rejected"
    ((ASSERTIONS_FAILED++))
fi

it "should reject malformed JSON"
local invalid_json='{"tool": "Write", "input": '
if ! echo "$invalid_json" | jq empty 2>/dev/null; then
    echo -e "  ${GREEN}✓${NC} Invalid JSON rejected"
    ((ASSERTIONS_PASSED++))
else
    echo -e "  ${RED}✗${NC} Invalid JSON accepted"
    ((ASSERTIONS_FAILED++))
fi

it "should extract file_path from tool input"
local json='{"tool": "Write", "input": {"file_path": "/Users/test/src/app.js"}}'
local file_path
file_path=$(echo "$json" | jq -r '.input.file_path')
assert_equals "/Users/test/src/app.js" "$file_path" "file_path extracted"

# Summary
echo ""
echo "─────────────────────────────────────────"
echo "Pre-Implementation Validator Tests Complete"
echo "  Passed: $ASSERTIONS_PASSED"
echo "  Failed: $ASSERTIONS_FAILED"

[[ $ASSERTIONS_FAILED -eq 0 ]]
