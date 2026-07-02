#!/bin/bash
# Start the "waiting for input" beep loop for ONE session.
# $1 = title (project), $2 = message, $3 = session_id (keeps state per-session
# so concurrent Claude sessions don't kill each other's beep — see alert-stop.sh).
sid="${3:-global}"
PID="/tmp/claude-alert-$sid.pid"
STOP="/tmp/claude-alert-stop-$sid"

# Kill any existing loop for THIS session immediately
touch "$STOP"
[ -f "$PID" ] && kill $(cat "$PID") 2>/dev/null
sleep 0.1
rm -f "$STOP" "$PID"

# Send the initial notification
terminal-notifier -title "${1:-Claude Code}" -message "${2:-Waiting for your input}" -sound Ping

# Loop: ping every 20s, auto-stop after 3 pings
(secs=0; pings=0
while [ ! -f "$STOP" ] && [ $pings -lt 3 ]; do
  sleep 1
  secs=$((secs + 1))
  if [ $secs -ge 20 ] && [ ! -f "$STOP" ]; then
    afplay /System/Library/Sounds/Ping.aiff
    secs=0
    pings=$((pings + 1))
  fi
done) &
echo $! > "$PID"
