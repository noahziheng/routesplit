#!/bin/bash
# routesplit tunnel health check
# Monitors tunnel reachability and disables/enables BIRD route export.
#
# Usage: health-check.sh [TARGET_IP] [FAIL_THRESHOLD]

set -euo pipefail

TARGET="${1:-1.1.1.1}"
THRESHOLD="${2:-3}"
STATE_FILE="/tmp/routesplit_state"
FAIL_FILE="/tmp/routesplit_fail_count"

log() { logger -t routesplit "$@"; }

if ping -c 2 -W 3 "$TARGET" &>/dev/null; then
    echo 0 > "$FAIL_FILE"
    if [ "$(cat "$STATE_FILE" 2>/dev/null)" != "up" ]; then
        birdc enable routes_v4 2>/dev/null || true
        birdc enable routes_v6 2>/dev/null || true
        echo "up" > "$STATE_FILE"
        log "Tunnel reachable ($TARGET), routes ENABLED"
    fi
else
    count=$(( $(cat "$FAIL_FILE" 2>/dev/null || echo 0) + 1 ))
    echo "$count" > "$FAIL_FILE"
    if [ "$count" -ge "$THRESHOLD" ] && [ "$(cat "$STATE_FILE" 2>/dev/null)" != "down" ]; then
        birdc disable routes_v4 2>/dev/null || true
        birdc disable routes_v6 2>/dev/null || true
        echo "down" > "$STATE_FILE"
        log "Tunnel unreachable ($TARGET), routes DISABLED after $count failures"
    fi
fi
