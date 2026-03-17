#!/usr/bin/env bash
# post-edit-lint.sh — Fast KI violation grep on just-edited files
# Runs in <0.5s. Outputs warnings inline so Claude sees them immediately.
# Called by Claude Code PostToolUse hook on Edit/Write.

set -euo pipefail

# Read file path from tool input JSON via stdin
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('file_path',''))" 2>/dev/null || echo "")

if [[ -z "$FILE_PATH" || ! -f "$FILE_PATH" ]]; then
  exit 0
fi

FILENAME=$(basename "$FILE_PATH")
EXT="${FILENAME##*.}"
WARNINGS=""

# Only lint CSS, HTML, JS files
case "$EXT" in
  css|html|js|jsx|ts|tsx) ;;
  *) exit 0 ;;
esac

# ── CSS checks ──────────────────────────────────────────────────────────

if [[ "$EXT" == "css" ]]; then
  # KI-001: --ls-pink-accent used as background for white text
  if grep -n 'background.*--ls-pink-accent' "$FILE_PATH" 2>/dev/null | head -5 | grep -q .; then
    WARNINGS+="⚠ KI-001: Found --ls-pink-accent as background. Use --ls-pink-deep for white text backgrounds.\n"
  fi

  # KI-006: outline: none without :focus-visible
  if grep -qn 'outline:\s*none' "$FILE_PATH" 2>/dev/null; then
    if ! grep -q ':focus-visible' "$FILE_PATH" 2>/dev/null; then
      WARNINGS+="⚠ KI-006: Found 'outline: none' without any :focus-visible rules. Add focus indicators.\n"
    fi
  fi

  # KI-008: transition/animation without prefers-reduced-motion
  if grep -qnE '(transition|animation)\s*:' "$FILE_PATH" 2>/dev/null; then
    if ! grep -q 'prefers-reduced-motion' "$FILE_PATH" 2>/dev/null; then
      WARNINGS+="⚠ KI-008: Found transition/animation without @media (prefers-reduced-motion). Add reduced-motion block.\n"
    fi
  fi
fi

# ── HTML checks ─────────────────────────────────────────────────────────

if [[ "$EXT" == "html" ]]; then
  # KI-005: popup missing role="dialog"
  if grep -q 'popup' "$FILENAME" 2>/dev/null; then
    if ! grep -q 'role="dialog"' "$FILE_PATH" 2>/dev/null; then
      WARNINGS+="⚠ KI-005: Popup HTML missing role=\"dialog\" on container. Add role=\"dialog\" with aria-labelledby.\n"
    fi
  fi

  # KI-026: External CDN links
  if grep -qnE 'href="https://(fonts\.googleapis|cdnjs\.cloudflare|gstatic)' "$FILE_PATH" 2>/dev/null; then
    WARNINGS+="⚠ KI-026: External CDN link found. Bundle fonts/resources locally in lib/.\n"
  fi

  # KI-027: Missing CSP in manifest check (only if manifest.json exists nearby)
  MANIFEST_DIR=$(dirname "$FILE_PATH")
  if [[ -f "$MANIFEST_DIR/manifest.json" ]]; then
    if ! grep -q 'content_security_policy' "$MANIFEST_DIR/manifest.json" 2>/dev/null; then
      WARNINGS+="⚠ KI-027: manifest.json missing content_security_policy. Add CSP block.\n"
    fi
  fi
fi

# ── JS checks ──────────────────────────────────────────────────────────

if [[ "$EXT" == "js" || "$EXT" == "ts" ]]; then
  # KI-011: innerHTML usage
  if grep -qn 'innerHTML' "$FILE_PATH" 2>/dev/null; then
    WARNINGS+="⚠ KI-011: innerHTML usage found. Use textContent or createElement instead (XSS risk).\n"
  fi

  # KI-020: setTimeout in service worker for storage writes
  if echo "$FILENAME" | grep -qiE '(background|service.worker|sw)'; then
    if grep -qn 'setTimeout' "$FILE_PATH" 2>/dev/null; then
      WARNINGS+="⚠ KI-020: setTimeout in service worker. MV3 workers can terminate — write to storage immediately.\n"
    fi
  fi

  # KI-021: Silent catch blocks
  if grep -qnE 'catch\s*\([^)]*\)\s*\{\s*\}' "$FILE_PATH" 2>/dev/null; then
    WARNINGS+="⚠ KI-021: Empty catch block found. Log errors with console.warn including context.\n"
  fi

  # KI-029: setInterval in content scripts
  if echo "$FILENAME" | grep -qiE '(content|inject)'; then
    if grep -qn 'setInterval' "$FILE_PATH" 2>/dev/null; then
      WARNINGS+="⚠ KI-029: setInterval in content script. Use MutationObserver or event-based detection.\n"
    fi
  fi
fi

# ── Output ──────────────────────────────────────────────────────────────

if [[ -n "$WARNINGS" ]]; then
  echo ""
  echo "┌─ post-edit-lint: $(basename "$FILE_PATH") ─────────────────"
  echo -e "$WARNINGS" | while IFS= read -r line; do
    [[ -n "$line" ]] && echo "│ $line"
  done
  echo "└────────────────────────────────────────────────────────────"
  echo ""
fi

exit 0
