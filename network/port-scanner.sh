#!/bin/bash
# =============================================================================
# Port Scanner
# Scans a host for common open ports using bash built-ins
# Usage: ./port-scanner.sh <host> [port_range]
# Example: ./port-scanner.sh 10.0.20.20
# =============================================================================

set -euo pipefail

if [ $# -lt 1 ]; then
    echo "Usage: $0 <host> [start-end]"
    exit 1
fi

HOST=$1
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

COMMON_PORTS=(22 53 80 81 443 3000 3001 3002 3100 5514 8080 8090 9000 9090 9100 9116 12345 25565)

echo -e "${BLUE}Port Scan: ${HOST}${NC}"
echo "========================="

if [ -n "${2:-}" ]; then
    START=$(echo "$2" | cut -d'-' -f1)
    END=$(echo "$2" | cut -d'-' -f2)
    echo "Scanning ports ${START}-${END}..."
    echo ""
    for port in $(seq "$START" "$END"); do
        if timeout 1 bash -c "echo > /dev/tcp/${HOST}/${port}" 2>/dev/null; then
            echo -e "  ${GREEN}[OPEN]${NC} Port ${port}"
        fi
    done
else
    echo "Scanning common ports..."
    echo ""
    for port in "${COMMON_PORTS[@]}"; do
        if timeout 1 bash -c "echo > /dev/tcp/${HOST}/${port}" 2>/dev/null; then
            echo -e "  ${GREEN}[OPEN]${NC} Port ${port}"
        fi
    done
fi

echo ""
echo "Scan complete."
