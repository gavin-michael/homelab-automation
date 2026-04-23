#!/bin/bash
# =============================================================================
# Container Status
# Displays a clean overview of all Docker containers
# Usage: ./container-status.sh
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

RUNNING=$(docker ps -q | wc -l)
STOPPED=$(docker ps -aq --filter status=exited | wc -l)
TOTAL=$((RUNNING + STOPPED))

echo -e "${BLUE}Docker Container Status${NC}"
echo "========================"
echo -e "Running: ${GREEN}${RUNNING}${NC}  Stopped: ${RED}${STOPPED}${NC}  Total: ${TOTAL}"
echo ""

if [ "$RUNNING" -gt 0 ]; then
    echo -e "${GREEN}Running Containers:${NC}"
    docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}' | (read -r header; echo "$header"; sort)
    echo ""
fi

if [ "$STOPPED" -gt 0 ]; then
    echo -e "${RED}Stopped Containers:${NC}"
    docker ps -a --filter status=exited --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}'
    echo ""
fi

if [ "$RUNNING" -gt 0 ]; then
    echo -e "${BLUE}Resource Usage:${NC}"
    docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}' | (read -r header; echo "$header"; sort)
fi
