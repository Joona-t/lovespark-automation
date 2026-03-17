#!/usr/bin/env bash
# post-session.sh — Post-session postmortem reminder
# Flags that a postmortem is pending so the next session reminds you.
# Called by Claude Code PostStopSession hook.

set -euo pipefail

POSTMORTEM_FLAG="$HOME/.claude/.pending-postmortem"
CWD=$(pwd)

# Check if any files were modified in this session (git-tracked changes)
HAS_CHANGES=false
if git rev-parse --is-inside-work-tree &>/dev/null; then
  CHANGED=$(git diff --name-only HEAD 2>/dev/null | wc -l | tr -d ' ')
  STAGED=$(git diff --cached --name-only 2>/dev/null | wc -l | tr -d ' ')
  if [[ "$CHANGED" -gt 0 || "$STAGED" -gt 0 ]]; then
    HAS_CHANGES=true
  fi
fi

# Only flag postmortem if meaningful work was done
if [[ "$HAS_CHANGES" == "true" ]]; then
  echo "$(date '+%Y-%m-%d %H:%M') — $CWD" > "$POSTMORTEM_FLAG"
  echo ""
  echo "┌─ Session End ───────────────────────────────────────────────"
  echo "│ 📋 Postmortem flagged — run /postmortem next session"
  echo "│ Changes detected in: $(basename "$CWD")"
  echo "└────────────────────────────────────────────────────────────"
  echo ""
fi

exit 0
