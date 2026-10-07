# Archived

**Status:** Prepared for archive (stale March 2026 snapshot of the hooks toolkit).

**Why:** An automation toolkit (hooks + CI workflows) meant to auto-run
`ls-check`/`postmortem`/contrast-audit for the LoveSpark suite instead of
manual invocation. Its hooks DID go live, but they were installed and
evolved outside this repo: `post-edit-lint.sh` (PostToolUse) and
`post-session.sh` (SessionEnd) are wired in `~/.claude/settings.json` and
live in `~/.claude/hooks/`, which has grown well past the copies here
(e.g. `post-session.sh` 32 lines here vs 121 live, `post-edit-lint.sh`
113 vs 201). This repo is a 1-commit scaffold (2026-03-17) that was never
updated after install, so its `hooks/` are out of date and should not be
reinstalled from here. Archive decision from the LoveSpark fleet audit
(`~/meta_implementation.md`, Section 5 "Archive & Consolidation
Candidates").

**Canonical successor:** `~/.claude/hooks/` (the live, installed hooks,
wired via `~/.claude/settings.json`). Treat this repo's `hooks/` and
`workflows/` as a historical design reference only. If the toolkit should
ever be public/shareable again, re-export it from `~/.claude/hooks/`
rather than from this snapshot.

**Next step (Joona's call, not run by this agent):**
```
gh repo archive Joona-t/lovespark-automation
```
