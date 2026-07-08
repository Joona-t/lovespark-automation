# Archived

**Status:** Prepared for archive (never-installed hooks toolkit).

**Why:** An automation toolkit (hooks + CI workflows) meant to auto-run
`ls-check`/`postmortem`/contrast-audit for the LoveSpark suite instead of
manual invocation — but it was never installed into `~/.claude/settings.json`
or wired into any repo. 1-commit scaffold with no iteration history.
Confirmed via the LoveSpark fleet audit
(`/Users/darkfire/meta_implementation.md`, Section 5 "Archive & Consolidation
Candidates").

**Canonical successor:** None — the equivalent behavior (pre/post-build
protocol: `ls-check`, `audit-contrast.py --history`, `/postmortem`) is
already enforced manually per CLAUDE.md's "Pre-Build / Post-Build Protocol"
section rather than via installed hooks. If automated hooks are revived,
treat this repo's `hooks/`/`workflows/` as a design reference, not a
drop-in install — verify the hook contracts against the current
`~/.claude/settings.json` schema before installing.

**Next step (Joona's call, not run by this agent):**
```
gh repo archive Joona-t/lovespark-automation
```
