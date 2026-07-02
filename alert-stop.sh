#!/bin/bash
# Stop the beep loop for ONE session. $1 = session_id (must match the id passed
# to alert-start.sh). Per-session keying so one session's stop hook never kills
# another session's beep.
sid="${1:-global}"
PID="/tmp/claude-alert-$sid.pid"
STOP="/tmp/claude-alert-stop-$sid"

touch "$STOP"
[ -f "$PID" ] && kill $(cat "$PID") 2>/dev/null
rm -f "$PID" "$STOP"
