#!/bin/bash
# =============================================================================
# Failed Login Monitor
# Monitors auth logs for failed SSH login attempts
# Usage: ./failed-login-monitor.sh [hours]
# Default: last 24 hours
# =============================================================================

set -euo pipefail

HOURS=${1:-24}
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}Failed SSH Login Monitor - Last ${HOURS} hours${NC}"
echo "============================================"
echo ""

FAILED_LOG=$(journalctl -u ssh --since "${HOURS} hours ago" 2>/dev/null | grep "Failed password" || true)

if [ -z "$FAILED_LOG" ]; then
    echo -e "${GREEN}No failed SSH login attempts in the last ${HOURS} hours.${NC}"
    exit 0
fi

TOTAL=$(echo "$FAILED_LOG" | wc -l)
echo -e "${RED}Total failed attempts: ${TOTAL}${NC}"
echo ""

echo -e "${YELLOW}Attempts by source IP:${NC}"
echo "$FAILED_LOG" | grep -oP 'from \K[0-9.]+' | sort | uniq -c | sort -rn | while read -r count ip; do
    if [ "$count" -ge 10 ]; then
        echo -e "  ${RED}${count}${NC}\tattempts from ${ip}"
    else
        echo -e "  ${YELLOW}${count}${NC}\tattempts from ${ip}"
    fi
done

echo ""
echo -e "${YELLOW}Targeted usernames:${NC}"
echo "$FAILED_LOG" | grep -oP 'for \K\S+' | sort | uniq -c | sort -rn | head -10 | while read -r count user; do
    echo -e "  ${count}\tattempts as '${user}'"
done
