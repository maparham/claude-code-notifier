# claude-code-notifier

Better macOS desktop notifications for [Claude Code](https://claude.com/claude-code),
built on [`terminal-notifier`](https://github.com/julienXX/terminal-notifier) and Claude Code hooks.

Out of the box, every session pings you with an identical **"Claude Code / Task finished"** —
useless when you run several sessions at once. This setup makes each notification:

- **Titled with the project folder** (e.g. `auto_trader`, `my-api`) so you know *which* session fired it.
- **Bodied with what Claude actually just said** (its last message, truncated) instead of a generic string.
- **Clickable** — the "Show" button opens that session's project folder in your editor (VS Code by default).
- **Per-session beep loop** while a session waits for your input, so a session needing attention keeps nudging you (auto-stops after 3 pings). Concurrent sessions never cancel each other's beep.

## Requirements

- macOS
- [`terminal-notifier`](https://github.com/julienXX/terminal-notifier): `brew install terminal-notifier`
- [`jq`](https://jqlang.github.io/jq/): `brew install jq`
- An editor that registers a `://file/` URL scheme (VS Code, Cursor, VSCodium, Windsurf — all do)

## Install

```sh
git clone https://github.com/<you>/claude-code-notifier.git
cd claude-code-notifier
./install.sh
```

`install.sh` copies the three scripts into `~/.claude/` and prints the hook config
to merge into your `~/.claude/settings.json`. It does **not** overwrite your settings.

## Configuration

### Editor

Clicking "Show" opens the project folder via an editor URL scheme. Default is VS Code.
To use a different editor, set `EDITOR_URL_SCHEME`:

| Editor   | Scheme     |
|----------|------------|
| VS Code  | `vscode`   |
| Cursor   | `cursor`   |
| VSCodium | `vscodium` |
| Windsurf | `windsurf` |

Set it in your `~/.claude/settings.json`:

```json
{ "env": { "EDITOR_URL_SCHEME": "cursor" } }
```

or edit the default at the top of `notify-stop.sh`.

## Files

| File             | Role                                                                 |
|------------------|----------------------------------------------------------------------|
| `notify-stop.sh` | Fires the rich notification on `Stop` / `StopFailure`.               |
| `alert-start.sh` | Starts the per-session "waiting for input" beep loop.               |
| `alert-stop.sh`  | Stops that session's beep loop (on prompt submit, tool use, etc.).  |
| `hooks.json`     | The Claude Code hook config that wires it all together.             |

## How it works

Claude Code fires [hooks](https://docs.claude.com/en/docs/claude-code/hooks) at lifecycle
events. Each hook receives a JSON payload on stdin (`cwd`, `session_id`,
`last_assistant_message`, …). The scripts read that payload to build the notification
and to key the beep loop per session.

The "Show" button uses `terminal-notifier -open "vscode://file<path>"` rather than
`-execute`, because `-execute` only runs while the terminal-notifier process is still
alive — and it exits immediately, so a later click would do nothing. `-open` hands the
URL to macOS, which routes it to your editor regardless.

## License

MIT
