#!/bin/bash
# =============================================================================
# Connectivity Test
# Tests connectivity to all critical infrastructure endpoints
# Usage: ./connectivity-test.sh
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

PASS=0
FAIL=0

test_ping() {
    local name=$1 host=$2
    if ping -c 1 -W 2 "$host" &> /dev/null; then
        echo -e "  ${GREEN}[PASS]${NC} ${name} (${host})"
        PASS=$((PASS + 1))
    else
        echo -e "  ${RED}[FAIL]${NC} ${name} (${host})"
        FAIL=$((FAIL + 1))
    fi
}

test_port() {
    local name=$1 host=$2 port=$3
    if timeout 3 bash -c "echo > /dev/tcp/${host}/${port}" 2>/dev/null; then
        echo -e "  ${GREEN}[PASS]${NC} ${name} (${host}:${port})"
        PASS=$((PASS + 1))
    else
        echo -e "  ${RED}[FAIL]${NC} ${name} (${host}:${port})"
        FAIL=$((FAIL + 1))
    fi
}

test_dns() {
    local name=$1 domain=$2 server=$3
    if nslookup "$domain" "$server" &> /dev/null; then
        echo -e "  ${GREEN}[PASS]${NC} ${name} - ${domain} via ${server}"
        PASS=$((PASS + 1))
    else
        echo -e "  ${RED}[FAIL]${NC} ${name} - ${domain} via ${server}"
        FAIL=$((FAIL + 1))
    fi
}

echo -e "${BLUE}Network Connectivity Test${NC}"
echo "=========================="
echo ""

echo -e "${BLUE}Gateways:${NC}"
test_ping "Lab Gateway (VLAN 20)"     "10.0.20.1"
test_ping "Trusted Gateway (VLAN 10)" "10.0.10.1"
test_ping "IoT Gateway (VLAN 30)"     "10.0.30.1"
test_ping "Guest Gateway (VLAN 40)"   "10.0.40.1"
echo ""

echo -e "${BLUE}External:${NC}"
test_ping "Google DNS"      "8.8.8.8"
test_ping "Cloudflare DNS"  "1.1.1.1"
echo ""

echo -e "${BLUE}DNS Resolution:${NC}"
test_dns "Pi-hole"    "google.com" "10.0.20.20"
test_dns "OPNsense"   "google.com" "10.0.20.1"
echo ""

echo -e "${BLUE}Local Services:${NC}"
test_port "Grafana"     "10.0.20.20" "3000"
test_port "Prometheus"  "10.0.20.20" "9090"
test_port "Uptime Kuma" "10.0.20.20" "3001"
test_port "Pi-hole DNS" "10.0.20.20" "53"
test_port "Loki"        "10.0.20.20" "3100"
test_port "Portainer"   "10.0.20.20" "9000"
test_port "Minecraft"   "10.0.20.20" "25565"
echo ""

TOTAL=$((PASS + FAIL))
echo "=========================="
if [ "$FAIL" -eq 0 ]; then
    echo -e "${GREEN}All ${TOTAL} tests passed${NC}"
else
    echo -e "${GREEN}${PASS} passed${NC}, ${RED}${FAIL} failed${NC} out of ${TOTAL} tests"
    exit 1
fi
