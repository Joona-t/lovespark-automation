#!/usr/bin/env bash
# session-context.sh — Project-aware context loader for SessionStart hook
# Detects project type from cwd and outputs relevant context summaries.
# Replaces manual "read known-issues.md" step at session start.

set -euo pipefail

CWD=$(pwd)
MEMORY_DIR="$HOME/.claude/docs/memory"
LS_ROOT="$HOME/Claude x LoveSpark"
POSTMORTEM_FLAG="$HOME/.claude/.pending-postmortem"

# ── Detect project type ─────────────────────────────────────────────────

PROJECT_TYPE="unknown"

# Check if we're in a LoveSpark extension
if [[ "$CWD" == *"Extensions/"* || "$CWD" == *"lovespark-"* ]]; then
  PROJECT_TYPE="extension"
  if [[ -f "$CWD/manifest.json" ]]; then
    PROJECT_TYPE="extension-root"
  fi
elif [[ -f "$CWD/Cargo.toml" ]]; then
  PROJECT_TYPE="rust"
elif [[ -f "$CWD/package.json" ]]; then
  PROJECT_TYPE="node"
elif [[ -f "$CWD/pyproject.toml" || -f "$CWD/setup.py" ]]; then
  PROJECT_TYPE="python"
fi

# ── Output context based on project type ────────────────────────────────

echo ""
echo "┌─ Session Context ────────────────────────────────────────────"

# Extension-specific context
if [[ "$PROJECT_TYPE" == "extension"* ]]; then
  KI_FILE="$MEMORY_DIR/known-issues.md"
  if [[ -f "$KI_FILE" ]]; then
    KI_COUNT=$(grep -c '^## KI-' "$KI_FILE" 2>/dev/null || echo "0")
    CRITICAL_COUNT=$(grep -c 'Critical' "$KI_FILE" 2>/dev/null || echo "0")
    echo "│ Project type: LoveSpark Extension"
    echo "│ Known issues: $KI_COUNT total, $CRITICAL_COUNT critical"
    echo "│ ⚡ Auto-lint is active on Edit/Write (post-edit-lint.sh)"
    echo "│ ⚡ Pre-commit quality gate is active (ls-check --pre-commit)"

    # Show most recent KIs (last 3 added)
    RECENT_KIS=$(grep '^## KI-' "$KI_FILE" | tail -3 | sed 's/## //' 2>/dev/null || echo "")
    if [[ -n "$RECENT_KIS" ]]; then
      echo "│"
      echo "│ Recent known issues:"
      echo "$RECENT_KIS" | while IFS= read -r ki; do
        echo "│   · $ki"
      done
    fi
  fi

  # Check if manifest.json exists and show version
  if [[ -f "$CWD/manifest.json" ]]; then
    VERSION=$(python3 -c "import json; print(json.load(open('$CWD/manifest.json')).get('version','?'))" 2>/dev/null || echo "?")
    NAME=$(python3 -c "import json; print(json.load(open('$CWD/manifest.json')).get('name','?'))" 2>/dev/null || echo "?")
    echo "│ Extension: $NAME v$VERSION"
  fi
fi

# Rust-specific context
if [[ "$PROJECT_TYPE" == "rust" ]]; then
  echo "│ Project type: Rust"
  if command -v cargo &>/dev/null; then
    CLIPPY_STATUS=$(cargo clippy --message-format=short 2>&1 | grep -c 'warning\|error' || echo "0")
    echo "│ Clippy warnings/errors: $CLIPPY_STATUS"
  fi
fi

# ── Pending postmortem check ────────────────────────────────────────────

if [[ -f "$POSTMORTEM_FLAG" ]]; then
  LAST_SESSION=$(cat "$POSTMORTEM_FLAG" 2>/dev/null || echo "unknown")
  echo "│"
  echo "│ 📋 Pending postmortem from: $LAST_SESSION"
  echo "│    Run /postmortem to capture learnings before starting new work."
fi

# ── Generic reminders ───────────────────────────────────────────────────

if [[ "$PROJECT_TYPE" == "extension"* ]]; then
  echo "│"
  echo "│ Reminders:"
  echo "│   · Bump manifest.json version before zipping"
  echo "│   · Run build-zips.sh for Chrome + Firefox zips"
  echo "│   · Test in both browsers before submission"
fi

echo "└──────────────────────────────────────────────────────────────"
echo ""

exit 0
