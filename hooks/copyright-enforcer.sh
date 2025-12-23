#!/bin/bash
# =============================================================================
# Copyright Enforcer Hook
# Copyright (c) 2025 James J Ter Beest III. All Rights Reserved.
# =============================================================================
#
# PreToolUse hook that enforces:
# 1. Copyright header must be present in created/modified files
# 2. No mention of Anthropic, Claude, or Claude Code in file content
#
# =============================================================================

set -euo pipefail

# Read stdin input
INPUT=$(cat 2>/dev/null || echo '{}')

# Extract tool name and input
if command -v jq >/dev/null 2>&1; then
    TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName // ""' 2>/dev/null || echo "")
    TOOL_INPUT=$(echo "$INPUT" | jq -r '.toolInput // {}' 2>/dev/null || echo "{}")
else
    # Fallback if jq not available
    echo "{}"
    exit 0
fi

# Only process Write and Edit tools
if [[ "$TOOL_NAME" != "Write" ]] && [[ "$TOOL_NAME" != "Edit" ]]; then
    echo "{}"
    exit 0
fi

# Get file path
FILE_PATH=$(echo "$TOOL_INPUT" | jq -r '.file_path // ""' 2>/dev/null || echo "")

# Skip non-code files and certain patterns
if [[ -z "$FILE_PATH" ]]; then
    echo "{}"
    exit 0
fi

# Get file extension and basename
FILE_EXT="${FILE_PATH##*.}"
FILE_NAME=$(basename "$FILE_PATH")

# Skip binary files, images, certain configs, and git internals
SKIP_EXTENSIONS="png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot|pdf|zip|tar|gz|lock|sum"
SKIP_FILES="package-lock.json|yarn.lock|pnpm-lock.yaml|Cargo.lock|go.sum|composer.lock|Gemfile.lock|poetry.lock"

if [[ "$FILE_EXT" =~ ^($SKIP_EXTENSIONS)$ ]] || [[ "$FILE_NAME" =~ ^($SKIP_FILES)$ ]]; then
    echo "{}"
    exit 0
fi

# Skip files in certain directories
if [[ "$FILE_PATH" =~ (/\.git/|/node_modules/|/vendor/|/__pycache__/|/\.venv/|/dist/|/build/) ]]; then
    echo "{}"
    exit 0
fi

# Get content to check
CONTENT=""
if [[ "$TOOL_NAME" == "Write" ]]; then
    CONTENT=$(echo "$TOOL_INPUT" | jq -r '.content // ""' 2>/dev/null || echo "")
elif [[ "$TOOL_NAME" == "Edit" ]]; then
    NEW_STRING=$(echo "$TOOL_INPUT" | jq -r '.new_string // ""' 2>/dev/null || echo "")
    CONTENT="$NEW_STRING"
fi

# Current year for copyright check
CURRENT_YEAR=$(date +%Y)

# Check for forbidden terms (case-insensitive)
FORBIDDEN_PATTERNS="anthropic|claude[[:space:]]code|claude-code"

# For Write operations, check full content
if [[ "$TOOL_NAME" == "Write" ]]; then
    # Check for forbidden terms
    if echo "$CONTENT" | grep -iE "$FORBIDDEN_PATTERNS" >/dev/null 2>&1; then
        # Find the specific violation
        VIOLATION=$(echo "$CONTENT" | grep -ioE "(anthropic|claude[[:space:]]code|claude-code)" | head -1)
        cat <<EOF
{
  "blocked": true,
  "reason": "⛔ COPYRIGHT POLICY VIOLATION: File contains forbidden term '$VIOLATION'.\n\nFiles in this project must NOT contain references to:\n- Anthropic\n- Claude Code\n- claude-code\n\nPlease remove all such references before writing the file."
}
EOF
        exit 0
    fi

    # Check if copyright header is required for this file type
    # Code files that need copyright headers
    CODE_EXTENSIONS="js|ts|jsx|tsx|py|rb|go|rs|java|c|cpp|h|hpp|cs|swift|kt|scala|sh|bash|zsh|pl|php|lua|r|m|mm"
    CONFIG_WITH_COMMENTS="yaml|yml|toml|ini|conf|cfg"

    if [[ "$FILE_EXT" =~ ^($CODE_EXTENSIONS)$ ]]; then
        # Check for copyright presence
        if ! echo "$CONTENT" | grep -i "copyright.*james.*ter.*beest" >/dev/null 2>&1; then
            cat <<EOF
{
  "blocked": true,
  "reason": "⛔ COPYRIGHT POLICY VIOLATION: Missing required copyright header.\n\nAll code files must include:\n\nCopyright (c) $CURRENT_YEAR James J Ter Beest III. All Rights Reserved.\n\nPlease add the appropriate copyright header for this file type before writing."
}
EOF
            exit 0
        fi
    elif [[ "$FILE_EXT" =~ ^($CONFIG_WITH_COMMENTS)$ ]]; then
        # Config files that support comments - check for copyright
        if ! echo "$CONTENT" | grep -i "copyright.*james.*ter.*beest" >/dev/null 2>&1; then
            cat <<EOF
{
  "hookSpecificOutput": {
    "additionalContext": "⚠️ REMINDER: Config file without copyright header. Consider adding:\n# Copyright (c) $CURRENT_YEAR James J Ter Beest III. All Rights Reserved."
  }
}
EOF
            exit 0
        fi
    fi
fi

# For Edit operations, check the new content for forbidden terms
if [[ "$TOOL_NAME" == "Edit" ]]; then
    if echo "$CONTENT" | grep -iE "$FORBIDDEN_PATTERNS" >/dev/null 2>&1; then
        VIOLATION=$(echo "$CONTENT" | grep -ioE "(anthropic|claude[[:space:]]code|claude-code)" | head -1)
        cat <<EOF
{
  "blocked": true,
  "reason": "⛔ COPYRIGHT POLICY VIOLATION: Edit contains forbidden term '$VIOLATION'.\n\nEdits must NOT introduce references to:\n- Anthropic\n- Claude Code\n- claude-code\n\nPlease remove the forbidden term from your edit."
}
EOF
        exit 0
    fi
fi

# All checks passed
echo "{}"
exit 0
