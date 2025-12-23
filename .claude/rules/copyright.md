# Copyright Policy Rules
# Copyright (c) 2025 James J Ter Beest III. All Rights Reserved.

## Overview

All files in this project must comply with copyright and attribution requirements.

## Mandatory Requirements

### 1. Copyright Header

Every code file MUST include a copyright header:

```
Copyright (c) [YEAR] James J Ter Beest III. All Rights Reserved.
```

### 2. Forbidden Terms

Files MUST NOT contain any references to:

- **Anthropic** (the company)
- **Claude Code** (the tool name)
- **claude-code** (any variant)

This applies to:
- Source code
- Comments
- Documentation
- Configuration files
- Scripts

### 3. File Type Requirements

| File Type | Copyright Format |
|-----------|-----------------|
| Shell scripts | `# Copyright (c) YEAR James J Ter Beest III. All Rights Reserved.` |
| JavaScript/TypeScript | `// Copyright (c) YEAR James J Ter Beest III. All Rights Reserved.` or block comment |
| Python | `# Copyright (c) YEAR James J Ter Beest III. All Rights Reserved.` |
| Go/Rust/C/C++ | `// Copyright (c) YEAR James J Ter Beest III. All Rights Reserved.` |
| CSS/SCSS | `/* Copyright (c) YEAR James J Ter Beest III. All Rights Reserved. */` |
| HTML/XML | `<!-- Copyright (c) YEAR James J Ter Beest III. All Rights Reserved. -->` |
| YAML/TOML | `# Copyright (c) YEAR James J Ter Beest III. All Rights Reserved.` |
| Markdown | At document top or in frontmatter |

### 4. Examples

#### Shell Script
```bash
#!/bin/bash
# =============================================================================
# Script Name
# Copyright (c) 2025 James J Ter Beest III. All Rights Reserved.
# =============================================================================
```

#### JavaScript/TypeScript
```javascript
// =============================================================================
// Module Name
// Copyright (c) 2025 James J Ter Beest III. All Rights Reserved.
// =============================================================================
```

#### Python
```python
# =============================================================================
# Module Name
# Copyright (c) 2025 James J Ter Beest III. All Rights Reserved.
# =============================================================================
```

## Enforcement

The `hooks/copyright-enforcer.sh` PreToolUse hook enforces these rules:

1. **Blocks Write** operations if:
   - Content contains forbidden terms
   - Code files missing copyright header

2. **Blocks Edit** operations if:
   - New content introduces forbidden terms

3. **Warns** for config files without copyright headers

## Exceptions

Files that do NOT require copyright headers:

- Binary files (images, fonts, archives)
- Lock files (package-lock.json, yarn.lock, etc.)
- Generated files in dist/build directories
- Third-party vendored code (should retain original license)
- JSON files without comment support

## Configuration

To enable this enforcement, add to your hooks configuration:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write|Edit",
        "command": "./hooks/copyright-enforcer.sh"
      }
    ]
  }
}
```
