#!/bin/bash
# =============================================================================
# Disk Usage Alert
# Monitors disk usage and reports when partitions exceed threshold
# Usage: ./disk-usage-alert.sh [threshold_percent]
# Default threshold: 80%
# =============================================================================

set -euo pipefail

THRESHOLD=${1:-80}
ALERT_COUNT=0

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

echo "Disk Usage Check - Threshold: ${THRESHOLD}%"
echo "============================================"
echo ""

while IFS= read -r line; do
    mount=$(echo "$line" | awk '{print $1}')
    size=$(echo "$line" | awk '{print $2}')
    used=$(echo "$line" | awk '{print $3}')
    avail=$(echo "$line" | awk '{print $4}')
    pct=$(echo "$line" | awk '{print $5}' | tr -d '%')
    if [ "$pct" -ge "$THRESHOLD" ]; then
        echo -e "${RED}[ALERT]${NC} ${mount}"
        echo "  Size: ${size}  Used: ${used}  Available: ${avail}  Usage: ${pct}%"
        ALERT_COUNT=$((ALERT_COUNT + 1))
    else
        echo -e "${GREEN}[  OK ]${NC} ${mount} - ${pct}% used (${avail} free)"
    fi
done < <(df -h --output=target,size,used,avail,pcent -x tmpfs -x devtmpfs | tail -n +2)

echo ""
if [ "$ALERT_COUNT" -gt 0 ]; then
    echo -e "${RED}${ALERT_COUNT} partition(s) above ${THRESHOLD}% threshold${NC}"
    exit 1
else
    echo -e "${GREEN}All partitions within threshold${NC}"
    exit 0
fi
