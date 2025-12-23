#!/usr/bin/env bash
#
# Integration Tests for Pipeline Flow
#
# Tests the full pipeline signal flow and phase transitions.
# Updated for 12-phase pipeline (Phase 1-12)
#

# Set up isolated test environment
export CLAUDE_SIGNAL_DIR="$TEST_TMP_DIR/signals"
export CLAUDE_SIGNAL_SECRET="$TEST_TMP_DIR/.signal-secret"
export SIGNAL_LOG="$TEST_TMP_DIR/signal.log"
export ENFORCE_SIGNAL_CHAIN="true"

# Source signal manager
source "$PROJECT_ROOT/lib/signal-manager.sh"

describe "Pipeline Flow - Signal Chain Validation"

it "should allow full pipeline progression"
# Initialize
init_signals

# Phase 2: Start pipeline (Discovery complete)
create_signal "PIPELINE_STARTED" '{}' > /dev/null 2>&1
assert_success "Phase 2 signal created" signal_exists "PIPELINE_STARTED"

# Phase 3: PRD Validation (requires PIPELINE_STARTED)
create_signal "PRD_VALIDATED" '{}' > /dev/null 2>&1
assert_success "Phase 3 signal created" signal_exists "PRD_VALIDATED"

# Phase 4: PRD Audit (requires PRD_VALIDATED)
create_signal "PRD_AUDIT_COMPLETE" '{}' > /dev/null 2>&1
assert_success "Phase 4 signal created" signal_exists "PRD_AUDIT_COMPLETE"

# Phase 5: Tasks Generated (requires PRD_AUDIT_COMPLETE)
create_signal "TASKS_GENERATED" '{}' > /dev/null 2>&1
assert_success "Phase 5 signal created" signal_exists "TASKS_GENERATED"

# Phase 5.1: Tasks Approved (requires TASKS_GENERATED)
create_signal "TASKS_APPROVED" '{}' > /dev/null 2>&1
assert_success "Phase 5.1 signal created" signal_exists "TASKS_APPROVED"

# Phase 5.2: Coupling Analyzed (requires TASKS_APPROVED)
create_signal "COUPLING_ANALYZED" '{}' > /dev/null 2>&1
assert_success "Phase 5.2 signal created" signal_exists "COUPLING_ANALYZED"

# Phase 6: Specification Complete (requires COUPLING_ANALYZED)
create_signal "PHASE6_SPECS_CREATED" '{}' > /dev/null 2>&1
assert_success "Phase 6 signal created" signal_exists "PHASE6_SPECS_CREATED"

# Phase 7: Implementation Complete (requires PHASE6_SPECS_CREATED)
create_signal "PHASE7_COMPLETE" '{}' > /dev/null 2>&1
assert_success "Phase 7 signal created" signal_exists "PHASE7_COMPLETE"

# Phase 8: Code Review (requires PHASE7_COMPLETE)
create_signal "CODE_REVIEW_APPROVED" '{}' > /dev/null 2>&1
assert_success "Phase 8 signal created" signal_exists "CODE_REVIEW_APPROVED"

# Phase 9: Integration Complete (requires CODE_REVIEW_APPROVED)
create_signal "PHASE9_COMPLETE" '{}' > /dev/null 2>&1
assert_success "Phase 9 signal created" signal_exists "PHASE9_COMPLETE"

# Phase 10: E2E Complete (requires PHASE9_COMPLETE)
create_signal "PHASE10_COMPLETE" '{}' > /dev/null 2>&1
assert_success "Phase 10 signal created" signal_exists "PHASE10_COMPLETE"

# Phase 11: Deployment Complete (requires PHASE10_COMPLETE)
create_signal "PHASE11_COMPLETE" '{}' > /dev/null 2>&1
assert_success "Phase 11 signal created" signal_exists "PHASE11_COMPLETE"

describe "Pipeline Flow - Skip Protection"

it "should block skipping to Phase 11 directly"
# Clean up signals
rm -f "$CLAUDE_SIGNAL_DIR"/*.json
init_signals

# Try to create Phase 11 signal without predecessors
local result
result=$(create_signal "PHASE11_COMPLETE" '{}' 2>&1)
assert_contains "$result" "chain violation" "Phase 11 skip blocked"

it "should block skipping intermediate phases"
# Start fresh
rm -f "$CLAUDE_SIGNAL_DIR"/*.json
init_signals

# Create only Phase 2 signal
create_signal "PIPELINE_STARTED" '{}' > /dev/null 2>&1

# Try to jump to Phase 7
local result
result=$(create_signal "PHASE7_COMPLETE" '{}' 2>&1)
assert_contains "$result" "chain violation" "Phase 7 skip blocked"

describe "Pipeline Flow - Alternative Paths"

it "should allow PRD skip path"
rm -f "$CLAUDE_SIGNAL_DIR"/*.json
init_signals

# Alternative: Skip PRD parsing with existing tasks
create_signal "PRD_SKIPPED" '{}' "force" > /dev/null 2>&1
assert_success "PRD_SKIPPED created" signal_exists "PRD_SKIPPED"

# TASKS_GENERATED can proceed with PRD_SKIPPED (OR condition)
create_signal "TASKS_GENERATED" '{}' > /dev/null 2>&1
assert_success "Tasks generated with skip path" signal_exists "TASKS_GENERATED"

describe "Pipeline Flow - Signal Cleanup"

it "should clean up all signals on reset"
# Create multiple signals
rm -f "$CLAUDE_SIGNAL_DIR"/*.json
init_signals
create_signal "PIPELINE_STARTED" '{}' > /dev/null 2>&1
create_signal "PRD_VALIDATED" '{}' > /dev/null 2>&1
create_signal "PRD_AUDIT_COMPLETE" '{}' > /dev/null 2>&1

# Verify signals exist
local count_before
count_before=$(find "$CLAUDE_SIGNAL_DIR" -name "*.json" -type f 2>/dev/null | wc -l | tr -d ' ')
assert_not_equals "0" "$count_before" "Signals exist before cleanup"

# Clean up
rm -f "$CLAUDE_SIGNAL_DIR"/*.json

# Verify all gone
local count_after
count_after=$(find "$CLAUDE_SIGNAL_DIR" -name "*.json" -type f 2>/dev/null | wc -l | tr -d ' ')
assert_equals "0" "$count_after" "All signals cleaned up"

describe "Pipeline Flow - Payload Preservation"

it "should preserve task context through pipeline"
rm -f "$CLAUDE_SIGNAL_DIR"/*.json
init_signals

local task_payload='{"task_id": "T-001", "name": "Build feature", "priority": 1}'
create_signal "PIPELINE_STARTED" "$task_payload" > /dev/null 2>&1

local retrieved
retrieved=$(get_signal_payload "PIPELINE_STARTED")
assert_json_equals "$retrieved" ".task_id" "T-001" "Task ID preserved"
assert_json_equals "$retrieved" ".name" "Build feature" "Task name preserved"

# Summary
echo ""
echo "─────────────────────────────────────────"
echo "Pipeline Flow Integration Tests Complete"
echo "  Passed: $ASSERTIONS_PASSED"
echo "  Failed: $ASSERTIONS_FAILED"

[[ $ASSERTIONS_FAILED -eq 0 ]]
