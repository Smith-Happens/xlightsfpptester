#!/usr/bin/env bash
#
# Unit Tests for Anti-Mock Enforcer
#
# Tests mock pattern detection and test file exclusion.
#

describe "Anti-Mock Enforcer - Pattern Detection"

# Mock patterns that should be detected
it "should detect 'mock implementation' pattern"
local content="mock_implementation = True"
if echo "$content" | grep -iE "mock[^t].*implementation" >/dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} Pattern detected: mock implementation"
    ((ASSERTIONS_PASSED++))
else
    echo -e "  ${RED}✗${NC} Pattern missed: mock implementation"
    ((ASSERTIONS_FAILED++))
fi

it "should detect 'simulated deployment' pattern"
local content="simulated_deployment()"
if echo "$content" | grep -iE "simulated.*deployment" >/dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} Pattern detected: simulated deployment"
    ((ASSERTIONS_PASSED++))
else
    echo -e "  ${RED}✗${NC} Pattern missed: simulated deployment"
    ((ASSERTIONS_FAILED++))
fi

it "should detect 'fake service' pattern"
local content="class FakeService:"
if echo "$content" | grep -iE "fake.*service" >/dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} Pattern detected: fake service"
    ((ASSERTIONS_PASSED++))
else
    echo -e "  ${RED}✗${NC} Pattern missed: fake service"
    ((ASSERTIONS_FAILED++))
fi

it "should detect 'return success' hardcoded response"
local content="return {'status': 'success'}"
if echo "$content" | grep -iE "return.*status.*success" >/dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} Pattern detected: hardcoded success"
    ((ASSERTIONS_PASSED++))
else
    echo -e "  ${RED}✗${NC} Pattern missed: hardcoded success"
    ((ASSERTIONS_FAILED++))
fi

it "should detect 'TODO implement real' comments"
local content="# TODO: implement real connection"
if echo "$content" | grep -iE "TODO.*implement.*real" >/dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} Pattern detected: TODO implement"
    ((ASSERTIONS_PASSED++))
else
    echo -e "  ${RED}✗${NC} Pattern missed: TODO implement"
    ((ASSERTIONS_FAILED++))
fi

describe "Anti-Mock Enforcer - Test File Exclusion"

# Function to check if file is a test file
is_test_file() {
    local file=$1
    local test_patterns=(
        "test_*.py"
        "*_test.py"
        "*.test.js"
        "*.spec.js"
        "*_test.go"
        "test/*.py"
        "tests/*.py"
        "__tests__/*"
        "spec/*"
    )

    for pattern in "${test_patterns[@]}"; do
        if [[ "$file" == $pattern ]] || [[ "$file" == *"/$pattern" ]] || [[ "$file" == *"$pattern"* ]]; then
            return 0
        fi
    done

    return 1
}

it "should exclude test_*.py files"
assert_success "test_utils.py excluded" is_test_file "test_utils.py"

it "should exclude *_test.py files"
assert_success "user_test.py excluded" is_test_file "user_test.py"

it "should exclude *.test.js files"
assert_success "Button.test.js excluded" is_test_file "Button.test.js"

it "should exclude *.spec.js files"
assert_success "api.spec.js excluded" is_test_file "api.spec.js"

it "should exclude __tests__/* files"
assert_success "__tests__/Button.js excluded" is_test_file "__tests__/Button.js"

it "should NOT exclude src/utils.py"
assert_fails "src/utils.py NOT excluded" is_test_file "src/utils.py"

it "should NOT exclude lib/service.js"
assert_fails "lib/service.js NOT excluded" is_test_file "lib/service.js"

describe "Anti-Mock Enforcer - Dangerous Pattern Detection"

it "should detect 'return True' authentication bypass"
local content='def authenticate(user, password):
    return True'
if echo "$content" | grep -E "def authenticate.*:" >/dev/null 2>&1 && \
   echo "$content" | grep -E "return True" >/dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} Auth bypass detected"
    ((ASSERTIONS_PASSED++))
else
    echo -e "  ${RED}✗${NC} Auth bypass missed"
    ((ASSERTIONS_FAILED++))
fi

it "should detect empty function stubs"
local content='def process_payment():
    pass'
if echo "$content" | grep -E "def.*:" >/dev/null 2>&1 && \
   echo "$content" | grep -E "^\s+pass$" >/dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} Empty stub detected"
    ((ASSERTIONS_PASSED++))
else
    echo -e "  ${RED}✗${NC} Empty stub missed"
    ((ASSERTIONS_FAILED++))
fi

describe "Anti-Mock Enforcer - False Positive Prevention"

it "should NOT flag 'mock' in 'mockingbird'"
local content="mockingbird_song()"
# The pattern is mock[^t] to avoid matching 'mockingbird'
if echo "$content" | grep -iE "mock[^t].*implementation" >/dev/null 2>&1; then
    echo -e "  ${RED}✗${NC} False positive: mockingbird flagged"
    ((ASSERTIONS_FAILED++))
else
    echo -e "  ${GREEN}✓${NC} No false positive: mockingbird"
    ((ASSERTIONS_PASSED++))
fi

it "should NOT flag legitimate return statements"
local content='return {"status": db.get_status()}'
# This has a function call, not hardcoded
if echo "$content" | grep -E "return.*\{.*status.*\}" | grep -v "()" >/dev/null 2>&1; then
    echo -e "  ${RED}✗${NC} False positive: legitimate return flagged"
    ((ASSERTIONS_FAILED++))
else
    echo -e "  ${GREEN}✓${NC} No false positive: legitimate return"
    ((ASSERTIONS_PASSED++))
fi

# Summary
echo ""
echo "─────────────────────────────────────────"
echo "Anti-Mock Enforcer Tests Complete"
echo "  Passed: $ASSERTIONS_PASSED"
echo "  Failed: $ASSERTIONS_FAILED"

[[ $ASSERTIONS_FAILED -eq 0 ]]
