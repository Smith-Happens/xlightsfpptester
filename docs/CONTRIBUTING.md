# Contributing to the Dev System

Thank you for your interest in contributing! This document provides guidelines for contributing to the autonomous development pipeline system.

## Project Structure

This repository is part of a family of IDE-specific development systems:

| Repository | Target IDE | Key Features |
|------------|-----------|--------------|
| `claude-dev-system` | Claude Code | Canonical implementation |
| `cursor-dev-system` | Cursor IDE | Agent Mode, Phase 2 Discovery |
| `windsurf-dev-system` | Windsurf IDE | Cascade agent, Air-gap support |
| `*-fce` variants | Enterprise | Sphinx-needs, DoD CUI support |

## Getting Started

### Prerequisites

- Bash 4.0+
- Git 2.20+
- jq
- Node.js & npm
- Relevant IDE installed

### Development Setup

```bash
# Clone the repository
git clone https://github.com/turbobeest/<system-name>.git
cd <system-name>

# Review the structure
ls -la

# Run prerequisite check
./lib/prerequisites-installer.sh --check-only
```

## How to Contribute

### Reporting Bugs

1. Check [TROUBLESHOOTING.md](TROUBLESHOOTING.md) first
2. Search existing issues to avoid duplicates
3. Create a new issue with:
   - Clear title
   - Steps to reproduce
   - Expected vs actual behavior
   - System info (OS, IDE version, Bash version)

### Suggesting Features

1. Open an issue with the `enhancement` label
2. Describe the use case and expected behavior
3. Consider which IDE variants would benefit

### Submitting Changes

1. **Fork** the repository
2. **Create a branch** from `main`:
   ```bash
   git checkout -b feature/your-feature-name
   ```
3. **Make your changes** following the code style guidelines below
4. **Test your changes** thoroughly
5. **Commit** with clear messages:
   ```bash
   git commit -m "Add: brief description of change"
   ```
6. **Push** to your fork
7. **Open a Pull Request** with:
   - Description of changes
   - Related issue number (if any)
   - Testing performed

## Code Style Guidelines

### Bash Scripts

```bash
#!/bin/bash
# =============================================================================
# Script Name - Brief Description
# =============================================================================
#
# Detailed description of what this script does.
#
# Usage:
#   ./script.sh [options]
#
# =============================================================================

set -eo pipefail

# Use lowercase for local variables
local_var="value"

# Use UPPERCASE for exported/environment variables
export GLOBAL_VAR="value"

# Use functions with descriptive names
do_something() {
    local param="$1"
    # Implementation
}

# Quote all variable expansions
echo "${variable}"

# Use [[ ]] for conditionals
if [[ -f "$file" ]]; then
    # ...
fi
```

### Markdown Documentation

- Use ATX-style headers (`#`, `##`, etc.)
- Include a table of contents for long documents
- Use fenced code blocks with language identifiers
- Keep lines under 100 characters when possible

### JSON Configuration

- Use 2-space indentation
- Include comments via adjacent markdown files (JSON doesn't support comments)
- Validate with `jq` before committing

### Skills/Rules

Follow the established format:

```markdown
---
description: "Brief description"
alwaysApply: false
globs: ["pattern/**/*"]
---

# Skill/Rule Name

## Purpose

What this skill does.

## Activation

When it activates.

## Process

Step-by-step behavior.
```

## Directory Structure

When adding new components, follow this structure:

```
<system>/
├── commands/          # Slash command definitions
├── config/            # Configuration files
├── docs/              # Documentation
├── hooks/             # Automation hooks
├── lib/               # Shared library functions
├── scripts/           # Utility scripts
├── skills/ or rules/  # Pipeline skills (IDE-specific naming)
└── templates/         # Templates (PRD, etc.)
```

## Testing

### Manual Testing

1. Test in a fresh project directory
2. Run through the full pipeline (Phase 1-12)
3. Verify state management works correctly
4. Test pause/resume functionality

### Automated Checks

```bash
# Validate JSON files
find . -name "*.json" -exec jq . {} \; > /dev/null

# Check bash syntax
find . -name "*.sh" -exec bash -n {} \;

# Verify executable permissions
find ./hooks ./lib ./scripts -name "*.sh" ! -executable
```

## Commit Message Format

Use conventional commits:

```
<type>: <brief description>

[optional body]

[optional footer]
```

Types:
- `Add`: New feature
- `Fix`: Bug fix
- `Update`: Enhancement to existing feature
- `Remove`: Removed feature/code
- `Refactor`: Code restructuring
- `Docs`: Documentation only
- `Style`: Formatting, no code change
- `Test`: Adding/updating tests

## Pull Request Process

1. Ensure all checks pass
2. Update documentation if needed
3. Update relevant documentation if needed
4. Request review from maintainers
5. Address feedback promptly
6. Squash commits if requested

## Questions?

- Open an issue for general questions
- Check existing documentation in `/docs`
- Review [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for common problems

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
