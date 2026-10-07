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
