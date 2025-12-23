---
paths:
  - hooks/*
  - .claude/hooks/*
---
# Hooks Development Rules

## Hook Types

| Event | Purpose | Example |
|-------|---------|---------|
| UserPromptSubmit | Intercept user input | Skill activation |
| PreToolUse | Before tool execution | Validation |
| PostToolUse | After tool execution | State tracking |
| Stop | Session end | Cleanup |

## Hook Structure

```bash
#!/bin/bash
set -euo pipefail

# Read input from stdin
INPUT=$(cat)

# Parse with jq
TOOL=$(echo "$INPUT" | jq -r '.tool')
FILE_PATH=$(echo "$INPUT" | jq -r '.input.file_path // ""')

# Process...

# Output JSON (for UserPromptSubmit)
echo '{"injectedText": "[ACTIVATE:SKILL_CODE]"}'
```

## Best Practices

1. **Error handling**: Use `set -euo pipefail`
2. **Timeouts**: Use `timeout` for external calls
3. **Logging**: Write to `/tmp/` or `.claude/logs/`
4. **Atomic writes**: Use temp files + mv
5. **Lock files**: Prevent race conditions

## Security

- Validate all input sizes
- Check for path traversal
- Sanitize strings before use
- Never trust tool input blindly

## Output Format

For UserPromptSubmit (inject text):
```json
{"injectedText": "Additional context..."}
```

For other hooks (block/allow):
```json
{"blocked": true, "reason": "Validation failed"}
```

## Testing Hooks

```bash
echo '{"tool":"Read","input":{"file_path":"test.txt"}}' | ./hooks/my-hook.sh
```

## Context Budget

Hooks should output minimal text:
- Max 500 tokens per tool use
- Avoid echoing long checklists
- Reference CLAUDE.md or rules/ instead
