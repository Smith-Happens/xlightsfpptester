# IDE Dev System Selection Guide

Choose the right autonomous development system for your environment and needs.

## Quick Selection

| I need... | Use this system |
|-----------|-----------------|
| Standard development with Claude Code CLI | [claude-dev-system](#claude-dev-system) |
| Cursor IDE with Agent Mode | [cursor-dev-system](#cursor-dev-system) |
| Windsurf IDE with Cascade | [windsurf-dev-system](#windsurf-dev-system) |
| Enterprise compliance (Cursor + sphinx-needs) | [cursor-dev-system-fce](#cursor-dev-system-fce) |
| Air-gapped enterprise (Windsurf + Bedrock) | [windsurf-dev-system-fce](#windsurf-dev-system-fce) |

---

## Decision Tree

```
Do you need formal requirements traceability (sphinx-needs)?
├── YES → Do you need air-gap / Bedrock support?
│         ├── YES → windsurf-dev-system-fce
│         └── NO  → cursor-dev-system-fce
└── NO  → Which IDE do you use?
          ├── Claude Code CLI → claude-dev-system
          ├── Cursor IDE      → cursor-dev-system
          └── Windsurf IDE    → windsurf-dev-system
```

---

## System Comparison

| Feature | claude-dev-system | cursor-dev-system | windsurf-dev-system | cursor-fce | windsurf-fce |
|---------|-------------------|-------------------|---------------------|------------|--------------|
| **IDE** | Claude Code CLI | Cursor IDE | Windsurf IDE | Cursor IDE | Windsurf IDE |
| **Config Dir** | `.claude/` | `.cursor/` | `.windsurf/` | `.cursor/` | `.windsurf/` |
| **Phase 2 Discovery** | Yes | Yes | Planned | Yes | Planned |
| **Auto Mode** | `--dangerously-skip-permissions` | YOLO Mode | Turbo Mode | YOLO Mode | Turbo Mode |
| **LLM Backend** | Anthropic API | Anthropic API | Anthropic API or Bedrock | Anthropic API | **Bedrock** |
| **Air-Gap Native** | No | No | Partial | No | **Yes** |
| **sphinx-needs** | No | No | No | **Yes** | **Yes** |
| **DoD CUI Ready** | No | No | Partial | **Yes** | **Yes** |
| **Traceability** | Manual | Manual | Manual | Automated | Automated |
| **Compliance Reports** | No | No | No | RTM, Gap Analysis | RTM, Gap Analysis |

---

## Detailed Profiles

### claude-dev-system

**Best for:** Developers using Claude Code CLI who want the canonical implementation.

**Key Features:**
- 8-phase autonomous development pipeline
- Phase 2: Interactive PRD Discovery
- PRD Template v2.0 with EARS requirements
- L0-L5 architectural layer validation
- TDD with RED-GREEN-REFACTOR-VERIFY cycle

**Prerequisites:**
- Claude Code CLI installed
- Anthropic API key
- Internet access

**Installation:**
```bash
git clone https://github.com/turbobeest/claude-dev-system.git
cd your-project
bash /path/to/claude-dev-system/install.sh
```

---

### cursor-dev-system

**Best for:** Teams using Cursor IDE with Agent Mode who want interactive PRD discovery.

**Key Features:**
- All claude-dev-system features
- Phase 2 with internet-enabled discovery (web research, API docs, benchmarks)
- Cursor Rules in nested `rules/*/RULE.md` format
- Cursor Hooks via `hooks.json`
- YOLO Mode for autonomous operation

**Prerequisites:**
- Cursor IDE (latest with Agent Mode)
- Anthropic API key
- Internet access

**Installation:**
```bash
git clone https://github.com/turbobeest/cursor-dev-system.git
cd your-project
cp -r /path/to/cursor-dev-system/.cursor .
chmod +x .cursor/hooks/*.sh
```

---

### windsurf-dev-system

**Best for:** Teams using Windsurf IDE, especially those who may need air-gap support later.

**Key Features:**
- All claude-dev-system features
- Windsurf Rules as flat markdown files
- Cascade agent integration
- Turbo Mode for autonomous operation
- Amazon Bedrock support (optional)
- Memories for persistent context

**Prerequisites:**
- Windsurf IDE (latest with Cascade)
- Anthropic API key OR Bedrock endpoint
- Internet optional (with Bedrock)

**Installation:**
```bash
git clone https://github.com/turbobeest/windsurf-dev-system.git
cd your-project
cp -r /path/to/windsurf-dev-system/.windsurf .
```

---

### cursor-dev-system-fce

**Best for:** Enterprise teams needing formal requirements traceability with Cursor IDE.

**FCE = Federal/Compliance/Enterprise**

**Key Features:**
- All cursor-dev-system features
- **sphinx-needs integration** for formal traceability
- Requirements Traceability Matrix (RTM) generation
- DoD CUI compliance ready
- Audit trail logging
- Gap analysis reports

**Prerequisites:**
- Cursor IDE (latest with Agent Mode)
- Python 3.8+ with sphinx and sphinx-needs
- Anthropic API key
- Internet access

**Installation:**
```bash
git clone https://github.com/turbobeest/cursor-dev-system-fce.git
cd your-project
cp -r /path/to/cursor-dev-system-fce/.cursor .
chmod +x .cursor/hooks/*.sh
pip install sphinx sphinx-needs
.cursor/scripts/init-sphinx-docs.sh
```

---

### windsurf-dev-system-fce

**Best for:** Air-gapped enterprise environments needing full compliance with no internet.

**FCE = Federal/Compliance/Enterprise**

**Key Features:**
- All windsurf-dev-system features
- **sphinx-needs integration** for formal traceability
- **Native Amazon Bedrock support** for air-gapped LLM
- Requirements Traceability Matrix (RTM) generation
- DoD CUI compliance ready
- Full audit trail logging
- No external API calls during execution

**Prerequisites:**
- Windsurf IDE (latest with Cascade)
- Python 3.8+ with sphinx and sphinx-needs
- Amazon Bedrock endpoint (local or network)
- All dependencies pre-installed before air-gap

**Installation:**
```bash
# Before air-gap:
git clone https://github.com/turbobeest/windsurf-dev-system-fce.git
pip install sphinx sphinx-needs
npm install -g task-master-cli openspec-cli

# In air-gapped environment:
cd your-project
cp -r /path/to/windsurf-dev-system-fce/.windsurf .
.windsurf/scripts/init-sphinx-docs.sh
```

---

## Migration Paths

### Standard → FCE

If you start with a standard system and later need compliance:

```
cursor-dev-system → cursor-dev-system-fce
windsurf-dev-system → windsurf-dev-system-fce
```

Migration steps:
1. Install sphinx-needs: `pip install sphinx sphinx-needs`
2. Copy FCE configuration files
3. Initialize sphinx documentation
4. Add requirement IDs to existing PRDs

### IDE Switch

You can switch IDEs while keeping your PRD and artifacts:

```
claude-dev-system ↔ cursor-dev-system ↔ windsurf-dev-system
```

The PRD format is compatible across all systems.

---

## Environment Requirements Summary

| System | Internet | API Key | Bedrock | Python | sphinx-needs |
|--------|----------|---------|---------|--------|--------------|
| claude-dev-system | Required | Anthropic | No | No | No |
| cursor-dev-system | Required | Anthropic | No | No | No |
| windsurf-dev-system | Optional | Anthropic or Bedrock | Optional | No | No |
| cursor-dev-system-fce | Required | Anthropic | No | 3.8+ | Required |
| windsurf-dev-system-fce | **Not Required** | Bedrock | Required | 3.8+ | Required |

---

## Questions?

- Check each system's README for detailed documentation
- Review CONTRIBUTING.md for contribution guidelines
- See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for common problems and solutions
