#!/bin/bash
# =============================================================================
# Code Quality Validator Hook (PreToolUse)
# =============================================================================
#
# Enforces code quality standards to prevent slop:
# - Linting (ESLint, Black, Ruff, etc.)
# - Complexity limits (max cyclomatic complexity)
# - Documentation requirements (docstrings/JSDoc)
# - File size limits
# - Dead code detection
#
# This hook runs BEFORE Write/Edit operations on source files.
#
# =============================================================================

set -euo pipefail

# Configuration
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly PROJECT_ROOT="$(pwd)"
readonly QUALITY_REPORT="${PROJECT_ROOT}/.claude/reports/code-quality.json"
readonly LOG_FILE="${PROJECT_ROOT}/.claude/logs/code-quality.log"

# Quality thresholds (can be overridden in .claude/config/quality-rules.json)
MAX_FUNCTION_LINES="${MAX_FUNCTION_LINES:-50}"
MAX_FILE_LINES="${MAX_FILE_LINES:-500}"
MAX_CYCLOMATIC_COMPLEXITY="${MAX_CYCLOMATIC_COMPLEXITY:-10}"
MIN_DOCSTRING_COVERAGE="${MIN_DOCSTRING_COVERAGE:-80}"
MAX_LINE_LENGTH="${MAX_LINE_LENGTH:-120}"

# Colors
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly BOLD='\033[1m'
readonly NC='\033[0m'

# Counters
TOTAL_CHECKS=0
PASSED_CHECKS=0
FAILED_CHECKS=0
WARNINGS=0

# Ensure directories exist
mkdir -p "$(dirname "$QUALITY_REPORT")" 2>/dev/null || true
mkdir -p "$(dirname "$LOG_FILE")" 2>/dev/null || true

# Logging
log() {
    local level="$1"
    shift
    local message="$*"
    echo "$(date -u +"%Y-%m-%dT%H:%M:%SZ") [$level] $message" >> "$LOG_FILE" 2>/dev/null || true

    case "$level" in
        ERROR)
            echo -e "${RED}❌ $message${NC}"
            FAILED_CHECKS=$((FAILED_CHECKS + 1))
            ;;
        WARN)
            echo -e "${YELLOW}⚠️  $message${NC}"
            WARNINGS=$((WARNINGS + 1))
            ;;
        SUCCESS)
            echo -e "${GREEN}✅ $message${NC}"
            PASSED_CHECKS=$((PASSED_CHECKS + 1))
            ;;
        INFO)
            echo -e "${BLUE}ℹ️  $message${NC}"
            ;;
    esac
}

# Load custom quality rules if they exist
load_custom_rules() {
    local rules_file="${PROJECT_ROOT}/.claude/config/quality-rules.json"
    if [ -f "$rules_file" ]; then
        MAX_FUNCTION_LINES=$(jq -r '.max_function_lines // 50' "$rules_file" 2>/dev/null || echo "$MAX_FUNCTION_LINES")
        MAX_FILE_LINES=$(jq -r '.max_file_lines // 500' "$rules_file" 2>/dev/null || echo "$MAX_FILE_LINES")
        MAX_CYCLOMATIC_COMPLEXITY=$(jq -r '.max_cyclomatic_complexity // 10' "$rules_file" 2>/dev/null || echo "$MAX_CYCLOMATIC_COMPLEXITY")
        MIN_DOCSTRING_COVERAGE=$(jq -r '.min_docstring_coverage // 80' "$rules_file" 2>/dev/null || echo "$MIN_DOCSTRING_COVERAGE")
        MAX_LINE_LENGTH=$(jq -r '.max_line_length // 120' "$rules_file" 2>/dev/null || echo "$MAX_LINE_LENGTH")
        log INFO "Loaded custom quality rules from $rules_file"
    fi
}

# =============================================================================
# Linting Checks
# =============================================================================

check_javascript_lint() {
    local file="$1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

    # Check if ESLint is available
    if command -v npx &> /dev/null && [ -f "${PROJECT_ROOT}/package.json" ]; then
        if npx eslint --no-error-on-unmatched-pattern "$file" 2>/dev/null; then
            log SUCCESS "ESLint: $file passed"
            return 0
        else
            log ERROR "ESLint: $file has linting errors"
            echo ""
            echo "Run 'npx eslint --fix $file' to auto-fix issues"
            return 1
        fi
    else
        log WARN "ESLint not available - skipping JS lint check"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
        return 0
    fi
}

check_python_lint() {
    local file="$1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

    # Try ruff first (faster), fall back to black + flake8
    if command -v ruff &> /dev/null; then
        if ruff check "$file" 2>/dev/null; then
            log SUCCESS "Ruff: $file passed"
            return 0
        else
            log ERROR "Ruff: $file has linting errors"
            echo ""
            echo "Run 'ruff check --fix $file' to auto-fix issues"
            return 1
        fi
    elif command -v black &> /dev/null; then
        if black --check --quiet "$file" 2>/dev/null; then
            log SUCCESS "Black: $file is properly formatted"
            return 0
        else
            log ERROR "Black: $file needs formatting"
            echo ""
            echo "Run 'black $file' to format"
            return 1
        fi
    else
        log WARN "No Python linter available (install ruff or black)"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
        return 0
    fi
}

check_go_lint() {
    local file="$1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

    if command -v gofmt &> /dev/null; then
        local diff=$(gofmt -d "$file" 2>/dev/null)
        if [ -z "$diff" ]; then
            log SUCCESS "gofmt: $file is properly formatted"
            return 0
        else
            log ERROR "gofmt: $file needs formatting"
            echo ""
            echo "Run 'gofmt -w $file' to format"
            return 1
        fi
    else
        log WARN "gofmt not available"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
        return 0
    fi
}

# =============================================================================
# Complexity Checks
# =============================================================================

check_function_length() {
    local file="$1"
    local extension="${file##*.}"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

    local long_functions=()
    local line_count=0
    local in_function=false
    local function_name=""
    local function_start=0

    case "$extension" in
        py)
            # Python function detection
            while IFS= read -r line || [ -n "$line" ]; do
                line_count=$((line_count + 1))
                if [[ "$line" =~ ^[[:space:]]*(async[[:space:]]+)?def[[:space:]]+([a-zA-Z_][a-zA-Z0-9_]*) ]]; then
                    if [ "$in_function" = true ] && [ $((line_count - function_start)) -gt "$MAX_FUNCTION_LINES" ]; then
                        long_functions+=("$function_name (${function_start}): $((line_count - function_start)) lines")
                    fi
                    function_name="${BASH_REMATCH[2]}"
                    function_start=$line_count
                    in_function=true
                fi
            done < "$file"
            # Check last function
            if [ "$in_function" = true ] && [ $((line_count - function_start)) -gt "$MAX_FUNCTION_LINES" ]; then
                long_functions+=("$function_name (${function_start}): $((line_count - function_start)) lines")
            fi
            ;;
        js|ts|jsx|tsx)
            # JavaScript/TypeScript function detection (simplified)
            while IFS= read -r line || [ -n "$line" ]; do
                line_count=$((line_count + 1))
                if [[ "$line" =~ (function[[:space:]]+([a-zA-Z_][a-zA-Z0-9_]*)|([a-zA-Z_][a-zA-Z0-9_]*)[[:space:]]*[=:][[:space:]]*(async[[:space:]]*)?\([^\)]*\)[[:space:]]*=\>|([a-zA-Z_][a-zA-Z0-9_]*)\([^\)]*\)[[:space:]]*\{) ]]; then
                    if [ "$in_function" = true ] && [ $((line_count - function_start)) -gt "$MAX_FUNCTION_LINES" ]; then
                        long_functions+=("$function_name (${function_start}): $((line_count - function_start)) lines")
                    fi
                    function_name="${BASH_REMATCH[2]:-${BASH_REMATCH[3]:-${BASH_REMATCH[5]:-anonymous}}}"
                    function_start=$line_count
                    in_function=true
                fi
            done < "$file"
            ;;
    esac

    if [ ${#long_functions[@]} -gt 0 ]; then
        log ERROR "Functions exceeding $MAX_FUNCTION_LINES lines in $file:"
        for func in "${long_functions[@]}"; do
            echo "  - $func"
        done
        echo ""
        echo "Break long functions into smaller, focused units"
        return 1
    else
        log SUCCESS "Function length: All functions under $MAX_FUNCTION_LINES lines"
        return 0
    fi
}

check_file_length() {
    local file="$1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

    local lines=$(wc -l < "$file" 2>/dev/null | tr -d ' ')

    if [ "$lines" -gt "$MAX_FILE_LINES" ]; then
        log ERROR "File too long: $file has $lines lines (max: $MAX_FILE_LINES)"
        echo ""
        echo "Consider splitting into multiple modules"
        return 1
    else
        log SUCCESS "File length: $lines lines (max: $MAX_FILE_LINES)"
        return 0
    fi
}

check_cyclomatic_complexity() {
    local file="$1"
    local extension="${file##*.}"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

    case "$extension" in
        py)
            if command -v radon &> /dev/null; then
                local complex=$(radon cc -s -a "$file" 2>/dev/null | grep -E "^\s+[A-F]" | grep -E "[C-F]" || true)
                if [ -n "$complex" ]; then
                    log ERROR "High cyclomatic complexity in $file:"
                    echo "$complex"
                    echo ""
                    echo "Refactor complex functions (aim for A or B grade)"
                    return 1
                else
                    log SUCCESS "Cyclomatic complexity: All functions acceptable"
                    return 0
                fi
            else
                log WARN "radon not installed - skipping complexity check (pip install radon)"
                PASSED_CHECKS=$((PASSED_CHECKS + 1))
                return 0
            fi
            ;;
        js|ts|jsx|tsx)
            if command -v npx &> /dev/null; then
                # Try eslint with complexity rule
                local result=$(npx eslint --rule 'complexity: ["error", '"$MAX_CYCLOMATIC_COMPLEXITY"']' "$file" 2>/dev/null || true)
                if echo "$result" | grep -q "complexity"; then
                    log ERROR "High cyclomatic complexity in $file"
                    echo "$result" | grep "complexity"
                    return 1
                else
                    log SUCCESS "Cyclomatic complexity: Acceptable"
                    return 0
                fi
            else
                log WARN "ESLint not available for complexity check"
                PASSED_CHECKS=$((PASSED_CHECKS + 1))
                return 0
            fi
            ;;
        *)
            log INFO "Complexity check not supported for .$extension files"
            PASSED_CHECKS=$((PASSED_CHECKS + 1))
            return 0
            ;;
    esac
}

# =============================================================================
# Documentation Checks
# =============================================================================

check_docstrings() {
    local file="$1"
    local extension="${file##*.}"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

    case "$extension" in
        py)
            if command -v pydocstyle &> /dev/null; then
                local errors=$(pydocstyle "$file" 2>/dev/null | wc -l | tr -d ' ')
                if [ "$errors" -gt 5 ]; then
                    log WARN "Documentation: $file has $errors docstring issues"
                    echo "Run 'pydocstyle $file' for details"
                else
                    log SUCCESS "Documentation: Adequate docstring coverage"
                fi
                return 0  # Warning only, not blocking
            else
                # Manual check for def without docstring
                local funcs=$(grep -c "^\s*def " "$file" 2>/dev/null || echo "0")
                local docs=$(grep -c '"""' "$file" 2>/dev/null || echo "0")
                docs=$((docs / 2))  # Each docstring has open and close

                if [ "$funcs" -gt 0 ]; then
                    local coverage=$((docs * 100 / funcs))
                    if [ "$coverage" -lt "$MIN_DOCSTRING_COVERAGE" ]; then
                        log WARN "Documentation: ~$coverage% coverage (target: $MIN_DOCSTRING_COVERAGE%)"
                    else
                        log SUCCESS "Documentation: ~$coverage% coverage"
                    fi
                else
                    log SUCCESS "Documentation: No functions to document"
                fi
                return 0
            fi
            ;;
        js|ts|jsx|tsx)
            # Check for JSDoc comments before functions
            local funcs=$(grep -cE "(function |=> |^\s*(async\s+)?[a-zA-Z_]+\s*\()" "$file" 2>/dev/null || echo "0")
            local docs=$(grep -c "/\*\*" "$file" 2>/dev/null || echo "0")

            if [ "$funcs" -gt 0 ]; then
                local coverage=$((docs * 100 / funcs))
                if [ "$coverage" -lt "$MIN_DOCSTRING_COVERAGE" ]; then
                    log WARN "Documentation: ~$coverage% JSDoc coverage (target: $MIN_DOCSTRING_COVERAGE%)"
                else
                    log SUCCESS "Documentation: ~$coverage% JSDoc coverage"
                fi
            else
                log SUCCESS "Documentation: Adequate"
            fi
            return 0
            ;;
        *)
            log INFO "Documentation check not supported for .$extension"
            PASSED_CHECKS=$((PASSED_CHECKS + 1))
            return 0
            ;;
    esac
}

# =============================================================================
# Line Length Check
# =============================================================================

check_line_length() {
    local file="$1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

    local long_lines=$(awk -v max="$MAX_LINE_LENGTH" 'length > max {print NR": "length" chars"}' "$file" 2>/dev/null | head -5)

    if [ -n "$long_lines" ]; then
        log WARN "Lines exceeding $MAX_LINE_LENGTH characters in $file:"
        echo "$long_lines"
        # Warning only, not blocking
        return 0
    else
        log SUCCESS "Line length: All lines under $MAX_LINE_LENGTH characters"
        return 0
    fi
}

# =============================================================================
# Dead Code Detection
# =============================================================================

check_dead_code() {
    local file="$1"
    local extension="${file##*.}"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

    case "$extension" in
        py)
            if command -v vulture &> /dev/null; then
                local dead=$(vulture "$file" --min-confidence 80 2>/dev/null | head -5)
                if [ -n "$dead" ]; then
                    log WARN "Potential dead code in $file:"
                    echo "$dead"
                    # Warning only
                fi
                log SUCCESS "Dead code check completed"
                return 0
            else
                log INFO "vulture not installed - skipping dead code check"
                PASSED_CHECKS=$((PASSED_CHECKS + 1))
                return 0
            fi
            ;;
        js|ts|jsx|tsx)
            # Check for unused imports (basic pattern)
            local unused=$(grep -E "^import .* from" "$file" 2>/dev/null | while read -r import_line; do
                local imported=$(echo "$import_line" | sed -E 's/import \{?([^}]+)\}? from.*/\1/' | tr ',' '\n' | sed 's/[[:space:]]//g' | grep -v "^$")
                for item in $imported; do
                    # Skip if used elsewhere in file
                    local count=$(grep -c "\b$item\b" "$file" 2>/dev/null || echo "0")
                    if [ "$count" -le 1 ]; then
                        echo "Possibly unused: $item"
                    fi
                done
            done | head -5)

            if [ -n "$unused" ]; then
                log WARN "Potential unused imports in $file:"
                echo "$unused"
            else
                log SUCCESS "No obvious dead code detected"
            fi
            return 0
            ;;
        *)
            log INFO "Dead code check not supported for .$extension"
            PASSED_CHECKS=$((PASSED_CHECKS + 1))
            return 0
            ;;
    esac
}

# =============================================================================
# Main Validation
# =============================================================================

validate_file() {
    local file="$1"
    local extension="${file##*.}"

    echo ""
    echo -e "${BOLD}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}  CODE QUALITY VALIDATION: $(basename "$file")${NC}"
    echo -e "${BOLD}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    local exit_code=0

    # Run checks based on file type
    case "$extension" in
        py)
            check_python_lint "$file" || exit_code=1
            check_function_length "$file" || exit_code=1
            check_file_length "$file" || exit_code=1
            check_cyclomatic_complexity "$file" || exit_code=1
            check_docstrings "$file"
            check_line_length "$file"
            check_dead_code "$file"
            ;;
        js|jsx|ts|tsx)
            check_javascript_lint "$file" || exit_code=1
            check_function_length "$file" || exit_code=1
            check_file_length "$file" || exit_code=1
            check_cyclomatic_complexity "$file" || exit_code=1
            check_docstrings "$file"
            check_line_length "$file"
            check_dead_code "$file"
            ;;
        go)
            check_go_lint "$file" || exit_code=1
            check_file_length "$file" || exit_code=1
            check_line_length "$file"
            ;;
        *)
            check_file_length "$file" || exit_code=1
            check_line_length "$file"
            ;;
    esac

    return $exit_code
}

# =============================================================================
# Hook Entry Point
# =============================================================================

main() {
    # Load custom rules
    load_custom_rules

    # Parse hook input (JSON from stdin)
    local input
    input=$(cat 2>/dev/null || echo "{}")

    # Extract file path
    local file_path=""
    if echo "$input" | jq -e '.input.file_path' >/dev/null 2>&1; then
        file_path=$(echo "$input" | jq -r '.input.file_path')
    elif echo "$input" | jq -e '.input.path' >/dev/null 2>&1; then
        file_path=$(echo "$input" | jq -r '.input.path')
    fi

    # If no file path from stdin, check command line args
    if [ -z "$file_path" ] && [ $# -gt 0 ]; then
        file_path="$1"
    fi

    # Exit if no file to validate or file is not a source file
    if [ -z "$file_path" ]; then
        exit 0
    fi

    # Skip non-source files
    local extension="${file_path##*.}"
    case "$extension" in
        py|js|jsx|ts|tsx|go|java|rb|rs|c|cpp|cc|cxx|h|hpp)
            # Continue with validation
            ;;
        *)
            # Skip validation for non-source files
            exit 0
            ;;
    esac

    # Skip test files (they have different standards)
    if [[ "$file_path" == *"test"* ]] || [[ "$file_path" == *"spec"* ]] || [[ "$file_path" == *"__tests__"* ]]; then
        exit 0
    fi

    # Skip if file doesn't exist yet (new file)
    if [ ! -f "$file_path" ]; then
        exit 0
    fi

    # Run validation
    if validate_file "$file_path"; then
        echo ""
        echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
        echo -e "${GREEN}  CODE QUALITY: PASSED${NC}"
        echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
        echo ""
        echo "Checks: $TOTAL_CHECKS | Passed: $PASSED_CHECKS | Warnings: $WARNINGS"
        exit 0
    else
        echo ""
        echo -e "${RED}═══════════════════════════════════════════════════════════════${NC}"
        echo -e "${RED}  CODE QUALITY: FAILED${NC}"
        echo -e "${RED}═══════════════════════════════════════════════════════════════${NC}"
        echo ""
        echo "Checks: $TOTAL_CHECKS | Passed: $PASSED_CHECKS | Failed: $FAILED_CHECKS | Warnings: $WARNINGS"
        echo ""
        echo "Fix the errors above before proceeding."
        exit 1
    fi
}

# Run if executed directly or as hook
main "$@"
