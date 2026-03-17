#!/usr/bin/env bash
# setup-ci.sh — Copy GitHub Actions workflows to all extension repos
# One-time setup for CI/CD across the LoveSpark extension fleet.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"
WORKFLOWS_DIR="$BASE_DIR/.github/workflows"

if [[ ! -d "$WORKFLOWS_DIR" ]]; then
  echo "❌ Workflows directory not found: $WORKFLOWS_DIR"
  exit 1
fi

DEPLOYED=0
SKIPPED=0

echo "┌─ Deploying GitHub Actions to Extension Repos ─────────────────"
echo "│ Source: $WORKFLOWS_DIR"
echo "│"

# Find all extension repos with .git directories
find "$BASE_DIR/Extensions" -name ".git" -type d 2>/dev/null | while read -r gitdir; do
  REPO_DIR=$(dirname "$gitdir")
  REPO_NAME=$(basename "$REPO_DIR")
  TARGET_DIR="$REPO_DIR/.github/workflows"

  # Create target directory
  mkdir -p "$TARGET_DIR"

  # Copy workflow files
  COPIED=0
  for workflow in "${WORKFLOWS_DIR}"/*.yml; do
    WF_NAME=$(basename "$workflow")
    TARGET="$TARGET_DIR/$WF_NAME"

    # Skip if identical
    if [[ -f "$TARGET" ]] && diff -q "$workflow" "$TARGET" &>/dev/null; then
      continue
    fi

    cp "$workflow" "$TARGET"
    COPIED=$((COPIED + 1))
  done

  if [[ $COPIED -gt 0 ]]; then
    echo "│ ✅ $REPO_NAME: $COPIED workflow(s) deployed"
    DEPLOYED=$((DEPLOYED + 1))
  else
    echo "│ ✓ $REPO_NAME (up to date)"
    SKIPPED=$((SKIPPED + 1))
  fi
done

echo "│"
echo "│ Done. Updated: $DEPLOYED repos, Already current: $SKIPPED repos"
echo "│"
echo "│ Next steps:"
echo "│   1. cd into each repo and commit the .github/ directory"
echo "│   2. Push to GitHub to activate the workflows"
echo "│   3. Verify Actions tab shows green on GitHub"
echo "└──────────────────────────────────────────────────────────────────"
