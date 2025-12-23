# Documentation Link Audit Report

**Generated:** 2025-12-23
**Files Scanned:** 321 markdown files
**Total Links Found:** 32 issues requiring attention

---

## Executive Summary

Comprehensive audit of all markdown documentation cross-references and links identified **14 CRITICAL broken links** across the codebase. The issues fall into three main categories:

1. **Command References** (7 links) - docs/COMMANDS.md using incorrect relative paths
2. **Documentation Cross-References** (4 links) - Incorrect .claude/docs/ paths in QUICK-START.md
3. **Template/Example Paths** (3 links) - Non-existent example directories and missing workflow state file

---

## CRITICAL Issues - Broken Links

### Category 1: Command References (7 broken links)

**Location:** `/Users/terbeest/dev/claude-dev-system/docs/COMMANDS.md`

**Problem:** Links reference `commands/` as relative path from `docs/` directory, but should be `../commands/`

**Broken Links:**
1. Line 41: `[commands/orchestrate.md](commands/orchestrate.md)`
   - Should be: `[commands/orchestrate.md](../commands/orchestrate.md)`

2. Line 72: `[commands/parse-prd.md](commands/parse-prd.md)`
   - Should be: `[commands/parse-prd.md](../commands/parse-prd.md)`

3. Line 104: `[commands/generate-specs.md](commands/generate-specs.md)`
   - Should be: `[commands/generate-specs.md](../commands/generate-specs.md)`

4. Line 136: `[commands/implement-tdd.md](commands/implement-tdd.md)`
   - Should be: `[commands/implement-tdd.md](../commands/implement-tdd.md)`

5. Line 168: `[commands/validate-integration.md](commands/validate-integration.md)`
   - Should be: `[commands/validate-integration.md](../commands/validate-integration.md)`

6. Line 202: `[commands/validate-e2e.md](commands/validate-e2e.md)`
   - Should be: `[commands/validate-e2e.md](../commands/validate-e2e.md)`

7. Line 239: `[commands/deploy.md](commands/deploy.md)`
   - Should be: `[commands/deploy.md](../commands/deploy.md)`

**Fix:** Edit `/Users/terbeest/dev/claude-dev-system/docs/COMMANDS.md` to add `../` prefix to all command references.

---

### Category 2: Documentation Cross-References (4 broken links)

**Location:** `/Users/terbeest/dev/claude-dev-system/docs/QUICK-START.md`

**Problem:** References `.claude/docs/` directory which doesn't exist. Files are in `docs/` (one level up).

**Broken Links:**
1. Line 267: `[Architecture Overview](.claude/docs/ARCHITECTURE.md)`
   - Should be: `[Architecture Overview](ARCHITECTURE.md)` or `[Architecture Overview](./ARCHITECTURE.md)`
   - File exists at: `docs/ARCHITECTURE.md`

2. Line 268: `[Large File Reader](.claude/docs/LARGE-FILE-READER.md)`
   - Should be: `[Large File Reader](LARGE-FILE-READER.md)`
   - File exists at: `docs/LARGE-FILE-READER.md`

3. Line 269: `[Troubleshooting](.claude/docs/TROUBLESHOOTING.md)`
   - Should be: `[Troubleshooting](TROUBLESHOOTING.md)`
   - File exists at: `docs/TROUBLESHOOTING.md`

**Location:** `/Users/terbeest/dev/claude-dev-system/docs/MANUAL-MODE.md`

**Broken Link:**
4. Line 304: `[COMMANDS.md](../COMMANDS.md)`
   - Should be: `[COMMANDS.md](COMMANDS.md)` (same directory)
   - File exists at: `docs/COMMANDS.md`

**Fix:** Edit these files to use correct relative paths (remove `.claude/` prefix and fix `../` references).

---

### Category 3: Workflow State & Example Paths (3 broken links)

**Location:** `/Users/terbeest/dev/claude-dev-system/hooks/SKILL-ACTIVATION-HOOK.md`

**Broken Link:**
1. Line 331: `[Workflow State Schema](../.claude/.workflow-state.json)`
   - File doesn't exist: `.claude/.workflow-state.json`
   - **Action Required:** Either create this template file or update documentation to reference correct state file path

**Location:** `/Users/terbeest/dev/claude-dev-system/agents/-02-pipeline-agents/-pipeline-core/closeout/codebase-curator.md`

**Broken Links (Example Paths):**
2. `[Login Spec](../../phase-work/phase-06/login.openspec.md)`
   - Example/placeholder path - directory doesn't exist
   - **Action:** Mark as example in documentation OR create stub directory structure

3. `[Login Spec](../../specs/auth/SPEC-001-login.md)`
   - Example/placeholder path - directory doesn't exist
   - **Action:** Mark as example in documentation OR create stub directory structure

---

## INFO - Template Placeholders (Not Broken)

The following files contain template placeholder links like `[text](url)`, `[link](self)`, etc. These are **intentional examples** and not broken:

- `templates/PRD-template.md` (6 placeholders)
- `templates/discovery-structure.md` (6 placeholders)
- `agents/-02-pipeline-agents/-dev-system/10-testing/e2e-testing-gate.md` (1 variable placeholder: `{id}`)

**No action required** - these are correctly documenting template syntax.

---

## INFO - External Links (Not Verified)

Found 8 external HTTP/HTTPS links. These were not verified but appear valid:

- Links to GitHub repositories
- Links to official documentation sites
- Links to cloud provider documentation

**Recommendation:** Consider periodic automated checking of external links for availability.

---

## Recommendations

### High Priority Fixes

1. **Fix docs/COMMANDS.md** (7 broken links)
   ```bash
   # Add '../' prefix to all command/ references
   sed -i.bak 's|\](commands/|\](../commands/|g' docs/COMMANDS.md
   ```

2. **Fix docs/QUICK-START.md** (3 broken links)
   ```bash
   # Remove .claude/docs/ prefix
   sed -i.bak 's|\.claude/docs/||g' docs/QUICK-START.md
   ```

3. **Fix docs/MANUAL-MODE.md** (1 broken link)
   ```bash
   # Change ../COMMANDS.md to COMMANDS.md
   sed -i.bak 's|\.\./COMMANDS\.md|COMMANDS.md|g' docs/MANUAL-MODE.md
   ```

### Medium Priority Fixes

4. **Create workflow state template**
   ```bash
   # Create missing workflow-state.json template
   cat > .claude/.workflow-state.json << 'EOF'
   {
     "phase": "0",
     "lastActivation": null,
     "context": {
       "activeSkills": []
     },
     "metadata": {
       "lastUpdated": null
     }
   }
   EOF
   ```

5. **Document example paths**
   - Add note to `agents/-02-pipeline-agents/-pipeline-core/closeout/codebase-curator.md`
   - Clarify that `phase-work/` and `specs/` are example directory structures

---

## Validation

To verify fixes:

```bash
# Re-run the link checker
python3 /tmp/comprehensive_link_audit.py

# Manual verification
ls -la docs/COMMANDS.md
ls -la docs/QUICK-START.md
ls -la docs/MANUAL-MODE.md
ls -la .claude/.workflow-state.json
```

---

## Statistics

| Metric | Count |
|--------|-------|
| Markdown files scanned | 321 |
| Total links analyzed | 1,000+ |
| Broken links found | 14 |
| Template placeholders | 10 |
| External links | 8 |
| Anchor links (unverified) | 0 |

---

## Files Requiring Edits

Priority order:

1. `/Users/terbeest/dev/claude-dev-system/docs/COMMANDS.md` (7 fixes)
2. `/Users/terbeest/dev/claude-dev-system/docs/QUICK-START.md` (3 fixes)
3. `/Users/terbeest/dev/claude-dev-system/docs/MANUAL-MODE.md` (1 fix)
4. `/Users/terbeest/dev/claude-dev-system/hooks/SKILL-ACTIVATION-HOOK.md` (1 fix - update or create file)
5. `/Users/terbeest/dev/claude-dev-system/agents/-02-pipeline-agents/-pipeline-core/closeout/codebase-curator.md` (2 fixes - mark as examples)

---

## Conclusion

All broken links are fixable with simple path corrections. No architectural changes required. Estimated fix time: **15 minutes** for all critical issues.

**Next Steps:**
1. Apply sed commands for quick fixes
2. Create workflow-state.json template
3. Add "Example" markers to placeholder paths
4. Re-run audit to verify
5. Consider adding automated link checking to CI/CD pipeline
