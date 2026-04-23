#!/bin/bash
# =============================================================================
# Service Watchdog
# Checks if critical Docker containers are running, restarts if stopped
# Usage: ./service-watchdog.sh
# Crontab: */5 * * * * /path/to/service-watchdog.sh >> /var/log/watchdog.log 2>&1
# =============================================================================

set -euo pipefail

CRITICAL_CONTAINERS=(
    "prometheus"
    "grafana"
    "uptime-kuma"
    "loki"
    "alloy"
    "pihole"
    "cloudflared"
    "nginx-proxy-manager"
)

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
RESTART_COUNT=0

for container in "${CRITICAL_CONTAINERS[@]}"; do
    status=$(docker inspect -f '{{.State.Running}}' "$container" 2>/dev/null || echo "not_found")
    if [ "$status" = "true" ]; then
        echo "[${TIMESTAMP}] [OK]    ${container} is running"
    elif [ "$status" = "not_found" ]; then
        echo "[${TIMESTAMP}] [WARN]  ${container} not found - skipping"
    else
        echo "[${TIMESTAMP}] [ALERT] ${container} is stopped - restarting..."
        docker start "$container"
        if [ $? -eq 0 ]; then
            echo "[${TIMESTAMP}] [OK]    ${container} restarted successfully"
        else
            echo "[${TIMESTAMP}] [FAIL]  ${container} failed to restart"
        fi
        RESTART_COUNT=$((RESTART_COUNT + 1))
    fi
done

if [ "$RESTART_COUNT" -gt 0 ]; then
    echo "[${TIMESTAMP}] Watchdog restarted ${RESTART_COUNT} container(s)"
fi
