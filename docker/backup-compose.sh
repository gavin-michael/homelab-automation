#!/bin/bash
# =============================================================================
# Docker Compose Backup
# Backs up docker-compose files and configs to timestamped archives
# Usage: ./backup-compose.sh [backup_dir]
# Default: /home/$USER/backups/docker
# =============================================================================

set -euo pipefail

BACKUP_BASE=${1:-"/home/$USER/backups/docker"}
TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
BACKUP_DIR="${BACKUP_BASE}/${TIMESTAMP}"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

COMPOSE_DIRS=("/opt/monitoring" "/opt/services")

mkdir -p "$BACKUP_DIR"

echo "Docker Compose Backup"
echo "====================="
echo "Location: ${BACKUP_DIR}"
echo ""

for dir in "${COMPOSE_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        dirname=$(basename "$dir")
        echo -e "${YELLOW}Backing up ${dir}...${NC}"
        tar -czf "${BACKUP_DIR}/${dirname}-configs.tar.gz" --exclude='*/data' --exclude='*_data' -C "$(dirname "$dir")" "$dirname" 2>/dev/null || true
        echo -e "  ${GREEN}Saved: ${dirname}-configs.tar.gz${NC}"
    fi
done

echo ""
echo -e "${YELLOW}Named volumes:${NC}"
docker volume ls --format '  {{.Name}}'

TOTAL_SIZE=$(du -sh "$BACKUP_DIR" | awk '{print $1}')
echo ""
echo -e "${GREEN}Backup complete: ${TOTAL_SIZE}${NC}"

OLD=$(ls -dt "${BACKUP_BASE}"/*/ 2>/dev/null | tail -n +8)
[ -n "$OLD" ] && echo "$OLD" | while read -r old; do rm -rf "$old"; echo "Removed old: $(basename "$old")"; done
