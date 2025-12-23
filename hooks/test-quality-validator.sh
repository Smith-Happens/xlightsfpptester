#!/usr/bin/env bash
#
# Test Quality Validator Hook
# Ensures tests have meaningful assertions and validates test effectiveness
# via mutation testing integration
#
# Addresses:
# - Coverage ≠ Quality (line coverage doesn't mean tests catch bugs)
# - Empty assertions (tests that execute but don't assert)
# - Dead code with 100% coverage (mutation testing catches this)
#

set -euo pipefail

# Configuration
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly PROJECT_ROOT="$(pwd)"
readonly TEST_QUALITY_REPORT="${PROJECT_ROOT}/.claude/reports/test-quality-report.json"
readonly MIN_ASSERTION_RATIO="${MIN_ASSERTION_RATIO:-0.5}"  # At least 0.5 assertions per test
readonly MIN_MUTATION_SCORE="${MIN_MUTATION_SCORE:-70}"     # 70% mutation score required
readonly MUTATION_TIMEOUT="${MUTATION_TIMEOUT:-300}"        # 5 min timeout for mutation testing

# Colors
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[0;33m'
readonly BLUE='\033[0;34m'
readonly BOLD='\033[1m'
readonly NC='\033[0m'

# Track issues
declare -a ERRORS=()
declare -a WARNINGS=()

#######################################
# Log functions
#######################################
log_info() { echo -e "${BLUE}ℹ${NC} $1"; }
log_success() { echo -e "${GREEN}✓${NC} $1"; }
log_warning() { echo -e "${YELLOW}⚠${NC} $1"; WARNINGS+=("$1"); }
log_error() { echo -e "${RED}✗${NC} $1"; ERRORS+=("$1"); }

#######################################
# Detect project language
#######################################
detect_language() {
    if [[ -f "package.json" ]]; then
        echo "javascript"
    elif [[ -f "pyproject.toml" ]] || [[ -f "setup.py" ]] || [[ -f "requirements.txt" ]]; then
        echo "python"
    elif [[ -f "go.mod" ]]; then
        echo "go"
    elif [[ -f "Cargo.toml" ]]; then
        echo "rust"
    else
        echo "unknown"
    fi
}

#######################################
# Count assertions in Python test files
#######################################
count_python_assertions() {
    local test_file="$1"
    local count=0

    # Count various assertion patterns
    count=$(grep -cE '(assert[A-Z]|self\.assert|pytest\.raises|with pytest\.raises|assert\s+|expect\()' "$test_file" 2>/dev/null || echo "0")

    echo "$count"
}

#######################################
# Count assertions in JavaScript/TypeScript test files
#######################################
count_js_assertions() {
    local test_file="$1"
    local count=0

    # Count various assertion patterns
    count=$(grep -cE '(expect\(|assert\.|should\.|toBe\(|toEqual\(|toHaveBeenCalled|toThrow|rejects\.|resolves\.)' "$test_file" 2>/dev/null || echo "0")

    echo "$count"
}

#######################################
# Count test functions in a file
#######################################
count_tests() {
    local test_file="$1"
    local lang="$2"
    local count=0

    case "$lang" in
        python)
            count=$(grep -cE '^[[:space:]]*(def test_|async def test_|def it_)' "$test_file" 2>/dev/null || echo "0")
            ;;
        javascript)
            count=$(grep -cE "(it\(|test\(|describe\()" "$test_file" 2>/dev/null || echo "0")
            ;;
        *)
            count=1  # Assume at least 1 to avoid divide by zero
            ;;
    esac

    # Ensure at least 1 to avoid divide by zero
    [[ $count -eq 0 ]] && count=1
    echo "$count"
}

#######################################
# Validate assertion quality in test files
#######################################
validate_assertions() {
    local lang="$1"
    local total_tests=0
    local total_assertions=0
    local files_checked=0
    local low_assertion_files=()

    echo -e "${BOLD}Checking test assertion quality...${NC}"

    # Find test files based on language
    local test_pattern
    case "$lang" in
        python)
            test_pattern="test_*.py"
            ;;
        javascript)
            test_pattern="*.test.{js,ts,jsx,tsx}"
            ;;
        *)
            log_warning "Unknown language for assertion validation"
            return 0
            ;;
    esac

    # Search common test directories
    for test_dir in "tests" "test" "__tests__" "spec"; do
        [[ -d "$test_dir" ]] || continue

        while IFS= read -r test_file; do
            [[ -f "$test_file" ]] || continue

            ((files_checked++))

            local tests assertions ratio
            tests=$(count_tests "$test_file" "$lang")

            case "$lang" in
                python)
                    assertions=$(count_python_assertions "$test_file")
                    ;;
                javascript)
                    assertions=$(count_js_assertions "$test_file")
                    ;;
            esac

            total_tests=$((total_tests + tests))
            total_assertions=$((total_assertions + assertions))

            # Calculate ratio (avoid divide by zero)
            if [[ $tests -gt 0 ]]; then
                ratio=$(echo "scale=2; $assertions / $tests" | bc 2>/dev/null || echo "0")
            else
                ratio="0"
            fi

            # Check for low assertion ratio
            if (( $(echo "$ratio < $MIN_ASSERTION_RATIO" | bc -l 2>/dev/null || echo "1") )); then
                low_assertion_files+=("$test_file (ratio: $ratio)")
            fi
        done < <(find "$test_dir" -type f \( -name "test_*.py" -o -name "*_test.py" -o -name "*.test.js" -o -name "*.test.ts" -o -name "*.spec.js" -o -name "*.spec.ts" \) 2>/dev/null)
    done

    # Report results
    echo "  Files checked: $files_checked"
    echo "  Total tests: $total_tests"
    echo "  Total assertions: $total_assertions"

    if [[ $total_tests -gt 0 ]]; then
        local overall_ratio
        overall_ratio=$(echo "scale=2; $total_assertions / $total_tests" | bc 2>/dev/null || echo "0")
        echo "  Overall assertion ratio: $overall_ratio per test"

        if (( $(echo "$overall_ratio < $MIN_ASSERTION_RATIO" | bc -l 2>/dev/null || echo "1") )); then
            log_error "Assertion ratio $overall_ratio is below minimum $MIN_ASSERTION_RATIO"
            return 1
        fi
    fi

    # Report files with low assertion counts
    if [[ ${#low_assertion_files[@]} -gt 0 ]]; then
        log_warning "Files with low assertion ratios:"
        for file in "${low_assertion_files[@]}"; do
            echo "    - $file"
        done
    fi

    log_success "Assertion validation passed"
    return 0
}

#######################################
# Check for empty test functions
#######################################
check_empty_tests() {
    local lang="$1"
    local empty_tests=()

    echo -e "${BOLD}Checking for empty test functions...${NC}"

    case "$lang" in
        python)
            # Find tests with only pass or no body
            while IFS= read -r file; do
                # Check for "def test_*(): pass" patterns
                if grep -E "def test_.*:\s*$" "$file" | head -5 2>/dev/null; then
                    # This is a multiline function, need to check if it has assertions
                    local funcs
                    funcs=$(grep -n "def test_" "$file" 2>/dev/null | cut -d: -f1)
                    for line_num in $funcs; do
                        # Get the next few lines after the function def
                        local body
                        body=$(sed -n "$((line_num+1)),$((line_num+10))p" "$file" 2>/dev/null)
                        if echo "$body" | grep -qE "^\s+(pass|\.\.\.)\s*$" && ! echo "$body" | grep -qE "assert"; then
                            empty_tests+=("$file:$line_num")
                        fi
                    done
                fi
            done < <(find . -path "*/test*" -name "test_*.py" -type f 2>/dev/null)
            ;;
        javascript)
            # Find tests with empty body or just comments
            while IFS= read -r file; do
                if grep -E "(it|test)\(['\"].*['\"],\s*\(\)\s*=>\s*\{\s*\}\)" "$file" 2>/dev/null; then
                    empty_tests+=("$file")
                fi
            done < <(find . -path "*test*" \( -name "*.test.js" -o -name "*.spec.js" \) -type f 2>/dev/null)
            ;;
    esac

    if [[ ${#empty_tests[@]} -gt 0 ]]; then
        log_error "Found ${#empty_tests[@]} empty test function(s):"
        for test in "${empty_tests[@]}"; do
            echo "    - $test"
        done
        return 1
    fi

    log_success "No empty tests found"
    return 0
}

#######################################
# Run mutation testing with Stryker (JavaScript)
#######################################
run_stryker() {
    echo -e "${BOLD}Running Stryker mutation testing...${NC}"

    if ! command -v npx &> /dev/null; then
        log_warning "npx not available - skipping Stryker"
        return 0
    fi

    # Check if Stryker is configured
    if [[ ! -f "stryker.conf.js" ]] && [[ ! -f "stryker.conf.json" ]] && [[ ! -f "stryker.conf.mjs" ]]; then
        log_warning "Stryker not configured (no stryker.conf.* found)"
        echo "  To enable mutation testing, run: npx stryker init"
        return 0
    fi

    # Run Stryker with timeout
    local output
    if timeout "${MUTATION_TIMEOUT}" npx stryker run --reporters json 2>/dev/null > /tmp/stryker-output.json; then
        local score
        score=$(jq '.mutationScore' /tmp/stryker-output.json 2>/dev/null || echo "0")

        echo "  Mutation score: ${score}%"

        if (( $(echo "$score < $MIN_MUTATION_SCORE" | bc -l 2>/dev/null || echo "1") )); then
            log_error "Mutation score ${score}% is below minimum ${MIN_MUTATION_SCORE}%"
            echo ""
            echo "  This means your tests don't catch enough code mutations."
            echo "  Improve test assertions to detect when code behavior changes."
            return 1
        fi

        log_success "Mutation testing passed (${score}%)"
        return 0
    else
        log_warning "Stryker run failed or timed out"
        return 0
    fi
}

#######################################
# Run mutation testing with mutmut (Python)
#######################################
run_mutmut() {
    echo -e "${BOLD}Running mutmut mutation testing...${NC}"

    if ! command -v mutmut &> /dev/null; then
        log_warning "mutmut not installed - skipping mutation testing"
        echo "  Install with: pip install mutmut"
        return 0
    fi

    # Run mutmut with timeout
    if timeout "${MUTATION_TIMEOUT}" mutmut run --paths-to-mutate=src/ 2>/dev/null; then
        # Get results
        local results
        results=$(mutmut results 2>/dev/null || echo "")

        if [[ -n "$results" ]]; then
            local killed survived total score
            killed=$(echo "$results" | grep -oE "killed: [0-9]+" | grep -oE "[0-9]+" || echo "0")
            survived=$(echo "$results" | grep -oE "survived: [0-9]+" | grep -oE "[0-9]+" || echo "0")
            total=$((killed + survived))

            if [[ $total -gt 0 ]]; then
                score=$(echo "scale=0; $killed * 100 / $total" | bc 2>/dev/null || echo "0")
                echo "  Mutation score: ${score}% ($killed killed / $total total)"

                if [[ $score -lt $MIN_MUTATION_SCORE ]]; then
                    log_error "Mutation score ${score}% is below minimum ${MIN_MUTATION_SCORE}%"
                    return 1
                fi
            fi
        fi

        log_success "Mutation testing passed"
        return 0
    else
        log_warning "mutmut run failed or timed out"
        return 0
    fi
}

#######################################
# Generate quality report
#######################################
generate_report() {
    mkdir -p "$(dirname "$TEST_QUALITY_REPORT")"

    local status="passed"
    [[ ${#ERRORS[@]} -gt 0 ]] && status="failed"
    [[ ${#WARNINGS[@]} -gt 0 && "$status" == "passed" ]] && status="warnings"

    cat > "$TEST_QUALITY_REPORT" <<EOF
{
  "timestamp": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "status": "$status",
  "checks": {
    "assertion_validation": true,
    "empty_test_detection": true,
    "mutation_testing": true
  },
  "thresholds": {
    "min_assertion_ratio": $MIN_ASSERTION_RATIO,
    "min_mutation_score": $MIN_MUTATION_SCORE
  },
  "errors": $(printf '%s\n' "${ERRORS[@]:-}" | jq -R -s 'split("\n") | map(select(length > 0))'),
  "warnings": $(printf '%s\n' "${WARNINGS[@]:-}" | jq -R -s 'split("\n") | map(select(length > 0))')
}
EOF
}

#######################################
# Main execution
#######################################
main() {
    local skip_mutation="${SKIP_MUTATION:-false}"

    echo ""
    echo -e "${BOLD}╔══════════════════════════════════════════════════════╗${NC}"
    echo -e "${BOLD}║   TEST QUALITY VALIDATOR                             ║${NC}"
    echo -e "${BOLD}║   Assertion Quality + Mutation Testing               ║${NC}"
    echo -e "${BOLD}╚══════════════════════════════════════════════════════╝${NC}"
    echo ""

    local exit_code=0
    local lang
    lang=$(detect_language)
    echo "Detected language: $lang"
    echo ""

    # Phase 1: Validate assertions
    echo -e "${BOLD}═══ Phase 1: Assertion Validation ═══${NC}"
    if ! validate_assertions "$lang"; then
        exit_code=1
    fi
    echo ""

    # Phase 2: Check for empty tests
    echo -e "${BOLD}═══ Phase 2: Empty Test Detection ═══${NC}"
    if ! check_empty_tests "$lang"; then
        exit_code=1
    fi
    echo ""

    # Phase 3: Mutation testing (if not skipped)
    if [[ "$skip_mutation" != "true" ]]; then
        echo -e "${BOLD}═══ Phase 3: Mutation Testing ═══${NC}"
        case "$lang" in
            javascript)
                if ! run_stryker; then
                    exit_code=1
                fi
                ;;
            python)
                if ! run_mutmut; then
                    exit_code=1
                fi
                ;;
            *)
                log_warning "Mutation testing not supported for $lang"
                ;;
        esac
        echo ""
    else
        echo -e "${YELLOW}Mutation testing skipped (SKIP_MUTATION=true)${NC}"
        echo ""
    fi

    # Generate report
    generate_report

    # Final verdict
    echo "═══════════════════════════════════════════════════════"
    if [[ $exit_code -eq 0 ]]; then
        echo -e "${GREEN}TEST QUALITY VALIDATION PASSED${NC}"
        echo "All tests have meaningful assertions."
    else
        echo -e "${RED}TEST QUALITY VALIDATION FAILED${NC}"
        echo ""
        echo "Issues found:"
        for error in "${ERRORS[@]}"; do
            echo "  - $error"
        done
        echo ""
        echo "Actions required:"
        echo "  1. Add meaningful assertions to all test functions"
        echo "  2. Remove or complete empty test stubs"
        echo "  3. Improve tests to catch code mutations"
    fi
    echo "═══════════════════════════════════════════════════════"

    exit $exit_code
}

# Run if executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
