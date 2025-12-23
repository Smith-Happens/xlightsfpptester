#!/usr/bin/env bash
#
# Unit Tests for Signal Manager
#
# Tests signal creation, verification, chain enforcement, and cleanup.
#

# Set up isolated test environment
export CLAUDE_SIGNAL_DIR="$TEST_TMP_DIR/signals"
export CLAUDE_SIGNAL_SECRET="$TEST_TMP_DIR/.signal-secret"
export SIGNAL_LOG="$TEST_TMP_DIR/signal.log"
export ENFORCE_SIGNAL_CHAIN="true"

# Source the signal manager
source "$PROJECT_ROOT/lib/signal-manager.sh"

describe "Signal Manager - Initialization"

it "should create signal directory on init"
init_signals
assert_file_exists "$CLAUDE_SIGNAL_DIR" "Signal directory created"

it "should create signal secret on init"
assert_file_exists "$CLAUDE_SIGNAL_SECRET" "Signal secret created"

it "should set proper permissions on secret file"
local perms
perms=$(stat -f "%Lp" "$CLAUDE_SIGNAL_SECRET" 2>/dev/null || stat -c "%a" "$CLAUDE_SIGNAL_SECRET" 2>/dev/null)
assert_equals "600" "$perms" "Secret file has 600 permissions"

describe "Signal Manager - Signal Creation"

it "should create a basic signal file"
# Create a signal with no predecessors (PIPELINE_STARTED has none)
create_signal "PIPELINE_STARTED" '{"test": true}' > /dev/null 2>&1
assert_file_exists "$CLAUDE_SIGNAL_DIR/PIPELINE_STARTED.json" "Signal file created"

it "should include required fields in signal"
local signal_content
signal_content=$(cat "$CLAUDE_SIGNAL_DIR/PIPELINE_STARTED.json")
assert_json_equals "$signal_content" ".signal" "PIPELINE_STARTED" "Signal name correct"
assert_contains "$signal_content" "signature" "Signal has signature"
assert_contains "$signal_content" "created_at" "Signal has timestamp"
assert_contains "$signal_content" "expires_at" "Signal has expiration"

it "should include custom payload"
assert_json_equals "$signal_content" ".payload.test" "true" "Payload preserved"

describe "Signal Manager - Signal Verification"

it "should verify valid signal"
assert_success "Valid signal verifies" verify_signal "PIPELINE_STARTED"

it "should detect tampered signal"
# Tamper with the signal
echo '{"signal": "PIPELINE_STARTED", "signature": "fake"}' > "$CLAUDE_SIGNAL_DIR/TAMPERED.json"
assert_fails "Tampered signal rejected" verify_signal "TAMPERED"

it "should detect missing signal"
assert_fails "Missing signal detected" verify_signal "DOES_NOT_EXIST"

describe "Signal Manager - Chain Enforcement"

it "should block signal without predecessor"
# PRD_VALIDATED requires PIPELINE_STARTED or PHASE0_COMPLETE
# Delete PIPELINE_STARTED first
rm -f "$CLAUDE_SIGNAL_DIR/PIPELINE_STARTED.json"
local result
result=$(create_signal "PRD_VALIDATED" '{}' 2>&1)
assert_contains "$result" "chain violation" "Chain violation detected"

it "should allow signal with valid predecessor"
# First create the predecessor
create_signal "PIPELINE_STARTED" '{}' "force" > /dev/null 2>&1
# Now PRD_VALIDATED should work
assert_success "Signal with predecessor allowed" create_signal "PRD_VALIDATED" '{}'

it "should allow force bypass of chain"
rm -f "$CLAUDE_SIGNAL_DIR"/*.json
local result
result=$(create_signal "PHASE8_COMPLETE" '{}' "force" 2>&1)
assert_contains "$result" "bypassed" "Force bypass works"
assert_file_exists "$CLAUDE_SIGNAL_DIR/PHASE8_COMPLETE.json" "Signal created with force"

describe "Signal Manager - Signal Cleanup"

it "should list active signals"
create_signal "PIPELINE_STARTED" '{}' "force" > /dev/null 2>&1
create_signal "TEST_SIGNAL" '{}' "force" > /dev/null 2>&1
local output
output=$(list_signals 2>&1)
assert_contains "$output" "PIPELINE_STARTED" "Lists first signal"
assert_contains "$output" "TEST_SIGNAL" "Lists second signal"

it "should delete signals"
delete_signal "TEST_SIGNAL" > /dev/null 2>&1
assert_file_not_exists "$CLAUDE_SIGNAL_DIR/TEST_SIGNAL.json" "Signal deleted"

describe "Signal Manager - Signal Existence Check"

it "should return true for existing valid signal"
create_signal "CHECK_ME" '{}' "force" > /dev/null 2>&1
assert_success "Existing signal found" signal_exists "CHECK_ME"

it "should return false for non-existent signal"
assert_fails "Non-existent signal not found" signal_exists "NOPE"

describe "Signal Manager - Payload Retrieval"

it "should retrieve payload from valid signal"
create_signal "PAYLOAD_TEST" '{"key": "value", "num": 42}' "force" > /dev/null 2>&1
local payload
payload=$(get_signal_payload "PAYLOAD_TEST")
assert_json_equals "$payload" ".key" "value" "Payload key retrieved"
assert_json_equals "$payload" ".num" "42" "Payload number retrieved"

# Summary
echo ""
echo "─────────────────────────────────────────"
echo "Signal Manager Tests Complete"
echo "  Passed: $ASSERTIONS_PASSED"
echo "  Failed: $ASSERTIONS_FAILED"

[[ $ASSERTIONS_FAILED -eq 0 ]]
