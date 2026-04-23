#!/bin/bash
# =============================================================================
# Container Error Summary
# Extracts and summarizes errors from all Docker container logs
# Usage: ./container-error-summary.sh [lines_per_container]
# Default: last 500 lines per container
# =============================================================================

set -euo pipefail

LINES=${1:-500}
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}Docker Container Error Summary${NC}"
echo "==============================="
echo "Scanning last ${LINES} lines per container"
echo ""

TOTAL_ERRORS=0
CONTAINERS_WITH_ERRORS=0

for container in $(docker ps --format '{{.Names}}' | sort); do
    errors=$(docker logs --tail "$LINES" "$container" 2>&1 | grep -iE '(error|fatal|critical|panic|exception)' | grep -iv 'context canceled' | wc -l)
    if [ "$errors" -gt 0 ]; then
        echo -e "${RED}[${errors} errors]${NC} ${container}"
        docker logs --tail "$LINES" "$container" 2>&1 | grep -iE '(error|fatal|critical|panic|exception)' | grep -iv 'context canceled' | sort | uniq -c | sort -rn | head -3 | while read -r count msg; do
            echo -e "  ${YELLOW}(${count}x)${NC} ${msg:0:100}"
        done
        echo ""
        TOTAL_ERRORS=$((TOTAL_ERRORS + errors))
        CONTAINERS_WITH_ERRORS=$((CONTAINERS_WITH_ERRORS + 1))
    else
        echo -e "${GREEN}[  clean  ]${NC} ${container}"
    fi
done

echo ""
if [ "$TOTAL_ERRORS" -eq 0 ]; then
    echo -e "${GREEN}All containers clean - no errors found.${NC}"
else
    echo -e "${RED}${TOTAL_ERRORS} total errors across ${CONTAINERS_WITH_ERRORS} container(s)${NC}"
fi
