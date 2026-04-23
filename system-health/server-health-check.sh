#!/bin/bash
# =============================================================================
# Server Health Check
# Generates a comprehensive health report for Ubuntu Server
# Usage: ./server-health-check.sh
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
HOSTNAME=$(hostname)

print_header() {
    echo -e "\n${BLUE}==================================================${NC}"
    echo -e "${BLUE}  Server Health Report - ${HOSTNAME}${NC}"
    echo -e "${BLUE}  ${TIMESTAMP}${NC}"
    echo -e "${BLUE}==================================================${NC}\n"
}

check_uptime() {
    echo -e "${BLUE}[UPTIME]${NC}"
    uptime -p
    echo ""
}

check_cpu() {
    echo -e "${BLUE}[CPU]${NC}"
    local load=$(cat /proc/loadavg | awk '{print $1}')
    local cores=$(nproc)
    local usage=$(awk -v load="$load" -v cores="$cores" 'BEGIN {printf "%.0f", (load/cores)*100}')
    echo "  Cores:    ${cores}"
    echo "  Load:     ${load}"
    if [ "$usage" -lt 70 ]; then
        echo -e "  Usage:    ${GREEN}${usage}%${NC}"
    elif [ "$usage" -lt 90 ]; then
        echo -e "  Usage:    ${YELLOW}${usage}%${NC}"
    else
        echo -e "  Usage:    ${RED}${usage}%${NC}"
    fi
    echo ""
}

check_memory() {
    echo -e "${BLUE}[MEMORY]${NC}"
    local total=$(free -m | awk '/Mem:/ {print $2}')
    local used=$(free -m | awk '/Mem:/ {print $3}')
    local pct=$((used * 100 / total))
    echo "  Total:    ${total} MB"
    echo "  Used:     ${used} MB"
    if [ "$pct" -lt 70 ]; then
        echo -e "  Usage:    ${GREEN}${pct}%${NC}"
    elif [ "$pct" -lt 90 ]; then
        echo -e "  Usage:    ${YELLOW}${pct}%${NC}"
    else
        echo -e "  Usage:    ${RED}${pct}%${NC}"
    fi
    echo ""
}

check_disk() {
    echo -e "${BLUE}[DISK]${NC}"
    df -h --output=target,size,used,avail,pcent -x tmpfs -x devtmpfs | head -20
    echo ""
}

check_docker() {
    echo -e "${BLUE}[DOCKER CONTAINERS]${NC}"
    if command -v docker &> /dev/null; then
        local running=$(docker ps -q | wc -l)
        local total=$(docker ps -aq | wc -l)
        local stopped=$((total - running))
        echo -e "  Running:  ${GREEN}${running}${NC}"
        if [ "$stopped" -gt 0 ]; then
            echo -e "  Stopped:  ${RED}${stopped}${NC}"
        else
            echo -e "  Stopped:  ${GREEN}0${NC}"
        fi
        echo ""
        docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' | head -20
    else
        echo -e "  ${YELLOW}Docker not installed${NC}"
    fi
    echo ""
}

check_network() {
    echo -e "${BLUE}[NETWORK]${NC}"
    local ip=$(hostname -I | awk '{print $1}')
    local gateway=$(ip route | awk '/default/ {print $3}' | head -1)
    local dns=$(grep nameserver /etc/resolv.conf | head -1 | awk '{print $2}')
    echo "  IP:       ${ip}"
    echo "  Gateway:  ${gateway}"
    echo "  DNS:      ${dns}"
    if ping -c 1 -W 2 8.8.8.8 &> /dev/null; then
        echo -e "  Internet: ${GREEN}Connected${NC}"
    else
        echo -e "  Internet: ${RED}Disconnected${NC}"
    fi
    echo ""
}

check_security() {
    echo -e "${BLUE}[SECURITY]${NC}"
    local updates=$(apt list --upgradable 2>/dev/null | grep -c upgradable || echo "0")
    local failed_logins=$(journalctl -u ssh --since "24 hours ago" 2>/dev/null | grep -c "Failed password" || echo "0")
    echo "  Pending updates:       ${updates}"
    echo "  Failed SSH (24h):      ${failed_logins}"
    echo ""
}

print_header
check_uptime
check_cpu
check_memory
check_disk
check_docker
check_network
check_security
echo -e "${GREEN}Health check complete.${NC}"
