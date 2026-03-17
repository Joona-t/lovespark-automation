#!/usr/bin/env bash
# install-hooks.sh — Symlink git pre-commit hooks into all LoveSpark extension repos
# One-time setup. Catches quality issues even outside Claude Code.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"
HOOK_SCRIPT="$SCRIPT_DIR/pre-commit-lint.sh"

# Verify the pre-commit script exists
if [[ ! -f "$HOOK_SCRIPT" ]]; then
  echo "❌ pre-commit-lint.sh not found at $HOOK_SCRIPT"
  exit 1
fi

chmod +x "$HOOK_SCRIPT"

INSTALLED=0
SKIPPED=0
FAILED=0

echo "┌─ Installing Git Pre-Commit Hooks ─────────────────────────────"
echo "│ Hook script: $HOOK_SCRIPT"
echo "│"

# Find all git repos under Extensions/
find "$BASE_DIR/Extensions" -name ".git" -type d 2>/dev/null | while read -r gitdir; do
  REPO_DIR=$(dirname "$gitdir")
  REPO_NAME=$(basename "$REPO_DIR")
  HOOKS_DIR="$gitdir/hooks"

  # Create hooks dir if needed
  mkdir -p "$HOOKS_DIR"

  TARGET="$HOOKS_DIR/pre-commit"

  # Skip if already correctly linked
  if [[ -L "$TARGET" && "$(readlink "$TARGET")" == "$HOOK_SCRIPT" ]]; then
    echo "│ ✓ $REPO_NAME (already linked)"
    SKIPPED=$((SKIPPED + 1))
    continue
  fi

  # Back up existing hook if present
  if [[ -f "$TARGET" && ! -L "$TARGET" ]]; then
    cp "$TARGET" "$TARGET.backup"
    echo "│ 📦 $REPO_NAME: existing pre-commit backed up to pre-commit.backup"
  fi

  # Create symlink
  ln -sf "$HOOK_SCRIPT" "$TARGET"
  if [[ $? -eq 0 ]]; then
    echo "│ ✅ $REPO_NAME: hook installed"
    INSTALLED=$((INSTALLED + 1))
  else
    echo "│ ❌ $REPO_NAME: failed to install"
    FAILED=$((FAILED + 1))
  fi
done

echo "│"
echo "│ Done. Installed: $INSTALLED, Already linked: $SKIPPED, Failed: $FAILED"
echo "└──────────────────────────────────────────────────────────────────"
