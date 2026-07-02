#!/bin/bash
# Installs the notifier scripts into ~/.claude and helps you wire the hooks.
set -e

SRC="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/.claude"

echo "==> Checking dependencies"
missing=0
for dep in terminal-notifier jq; do
  if ! command -v "$dep" >/dev/null 2>&1; then
    echo "    MISSING: $dep   (install with: brew install $dep)"
    missing=1
  fi
done
[ "$missing" = 1 ] && { echo "Install the missing dependencies, then re-run."; exit 1; }

echo "==> Installing scripts into $DEST"
mkdir -p "$DEST"
for f in notify-stop.sh alert-start.sh alert-stop.sh; do
  cp "$SRC/$f" "$DEST/$f"
  chmod +x "$DEST/$f"
  echo "    $f"
done

echo
echo "==> Almost done. Merge the hooks below into $DEST/settings.json"
echo "    (add the keys under an existing \"hooks\": { ... } block, or add the"
echo "     whole \"hooks\" block if you don't have one). This installer does NOT"
echo "     edit settings.json so it can't clobber your existing config."
echo
if command -v jq >/dev/null 2>&1; then
  jq '.hooks' "$SRC/hooks.json"
else
  cat "$SRC/hooks.json"
fi
echo
echo "Then open /hooks in Claude Code once (or restart) so it reloads the config."
