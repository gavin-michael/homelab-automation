#!/bin/bash
# =============================================================================
# Docker Cleanup
# Safely removes unused Docker resources to reclaim disk space
# Usage: ./docker-cleanup.sh [--force]
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

FORCE=false
[ "${1:-}" = "--force" ] && FORCE=true

echo "Docker Cleanup"
echo "=============="
echo ""

echo -e "${YELLOW}Current Docker disk usage:${NC}"
docker system df
echo ""

STOPPED=$(docker ps -aq --filter status=exited | wc -l)
DANGLING=$(docker images -qf dangling=true | wc -l)
UNUSED_VOL=$(docker volume ls -qf dangling=true | wc -l)

echo "Stopped containers:     ${STOPPED}"
echo "Dangling images:        ${DANGLING}"
echo "Unused volumes:         ${UNUSED_VOL}"
echo ""

if [ "$FORCE" = false ]; then
    read -p "Proceed with cleanup? (y/N): " confirm
    if [[ ! "$confirm" =~ ^[yY]$ ]]; then
        echo "Cleanup cancelled."
        exit 0
    fi
fi

echo ""
[ "$STOPPED" -gt 0 ] && echo -e "${YELLOW}Removing stopped containers...${NC}" && docker container prune -f
[ "$DANGLING" -gt 0 ] && echo -e "${YELLOW}Removing dangling images...${NC}" && docker image prune -f
[ "$UNUSED_VOL" -gt 0 ] && echo -e "${YELLOW}Removing unused volumes...${NC}" && docker volume prune -f

echo -e "${YELLOW}Removing build cache...${NC}"
docker builder prune -f

echo ""
echo -e "${YELLOW}Updated Docker disk usage:${NC}"
docker system df
echo ""
echo -e "${GREEN}Cleanup complete.${NC}"
