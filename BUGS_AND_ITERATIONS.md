# Bugs & Iterations — lovespark-automation

Running log of every defect found + fix landed. Format: ID, date, problem, root cause, fix.

---

## BUG-001 (2026-10-07) — Absolute home path leaked into public ARCHIVED.md
**Problem:** PR #1's `ARCHIVED.md` referenced the fleet audit by an absolute `/Users/<name>/...` home path. This repo is PUBLIC; absolute home paths leak the owner's local username/layout.
**Root cause:** The archive-prep agent copied the audit doc's local absolute path verbatim instead of the portable `~/` form.
**Fix:** Rewrote the reference as `~/meta_implementation.md`. No other content changed.
**Regression check (no test harness in this docs-only repo):**
```
git grep -nE "/Users/[a-z]+" -- . ; echo "matches: $?"   # expect no output, exit 1
```

## BUG-002 (2026-10-07) — ARCHIVED.md falsely claimed the hooks were never installed
**Problem:** PR #1's `ARCHIVED.md` said the toolkit "was never installed into `~/.claude/settings.json`", gave "Canonical successor: None", and said the behavior is "enforced manually". An independent skeptic showed `~/.claude/settings.json` wires `~/.claude/hooks/post-edit-lint.sh` (PostToolUse) and `~/.claude/hooks/post-session.sh` (SessionEnd); those are later versions of this repo's `hooks/*.sh` (same names, same `POSTMORTEM_FLAG="$HOME/.claude/.pending-postmortem"` line).
**Root cause:** The archive-prep agent inferred "never installed" from this repo having 1 commit and no install trail, without checking the live `~/.claude/` config.
**Fix:** Rewrote `ARCHIVED.md`: names `~/.claude/hooks/` as the canonical successor, states this repo is a stale pre-install snapshot, and drops the "never installed" / "enforced manually" claims. Archive decision unchanged.
**Regression check (no test harness in this docs-only repo):**
```
! grep -qiE "never installed|Canonical successor:\*\* None|enforced manually" ARCHIVED.md && grep -q "~/.claude/hooks/" ARCHIVED.md && echo OK
grep -nE "post-(edit-lint|session)\.sh" ~/.claude/settings.json   # expect both wired (owner machine only)
git grep -nE "/Users/[a-z]+" -- . ; echo "matches: $?"            # expect exit 1
```
