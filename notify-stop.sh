#!/bin/bash
# Stop/StopFailure notifier: title = project dir name, message = what Claude
# actually just said, so parallel-session notifications are distinguishable
# instead of all reading "Claude Code / Task finished".
#
# Portability: the "Show" click opens the project folder via an editor URL
# scheme. Override EDITOR_URL_SCHEME for a different editor, e.g.:
#   VS Code   -> vscode   (default)
#   Cursor    -> cursor
#   VSCodium  -> vscodium
#   Windsurf  -> windsurf
# Set it in the environment (e.g. in ~/.claude/settings.json "env"), or edit
# the default below.
EDITOR_URL_SCHEME="${EDITOR_URL_SCHEME:-vscode}"

sound="${1:-Glass}"
default_msg="${2:-Task finished}"

input=$(cat)
cwd=$(printf '%s' "$input" | jq -r '.cwd // ""')
proj=$(printf '%s' "$cwd" | awk -F/ '{print $NF}')
[ -z "$proj" ] && proj="Claude Code"
msg=$(printf '%s' "$input" | jq -r --arg d "$default_msg" '(.last_assistant_message // $d)' | tr '\n' ' ' | cut -c1-150)
[ -z "$msg" ] && msg="$default_msg"

# Clicking "Show" opens/focuses the VS Code window for this session's project
# folder. We use -open with the vscode:// URL scheme (handled by macOS) instead
# of -execute, because -execute only runs while the terminal-notifier process is
# still alive — and it exits immediately, so clicks later would do nothing.
if [ -n "$cwd" ]; then
  # URL-encode spaces in the path so the URL stays valid.
  enc_cwd=$(printf '%s' "$cwd" | sed 's/ /%20/g')
  terminal-notifier -title "$proj" -message "$msg" -sound "$sound" -open "${EDITOR_URL_SCHEME}://file$enc_cwd"
else
  terminal-notifier -title "$proj" -message "$msg" -sound "$sound"
fi
