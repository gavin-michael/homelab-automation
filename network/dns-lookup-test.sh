#!/bin/bash
# =============================================================================
# DNS Lookup Test
# Validates DNS resolution across multiple servers
# Usage: ./dns-lookup-test.sh [domain]
# Default: google.com
# =============================================================================

set -euo pipefail

DOMAIN=${1:-"google.com"}
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

DNS_SERVERS=("10.0.20.20|Pi-hole" "10.0.20.1|OPNsense Unbound" "8.8.8.8|Google DNS" "1.1.1.1|Cloudflare DNS")

echo -e "${BLUE}DNS Lookup Test: ${DOMAIN}${NC}"
echo "================================"
echo ""

for entry in "${DNS_SERVERS[@]}"; do
    server=$(echo "$entry" | cut -d'|' -f1)
    name=$(echo "$entry" | cut -d'|' -f2)
    result=$(nslookup "$DOMAIN" "$server" 2>/dev/null | grep -A1 "Name:" | tail -1 | awk '{print $2}')
    if [ -n "$result" ]; then
        echo -e "  ${GREEN}[OK]${NC} ${name} (${server}) -> ${result}"
    else
        echo -e "  ${RED}[FAIL]${NC} ${name} (${server}) - no response"
    fi
done

echo ""
echo -e "${BLUE}Local DNS Records (*.homelab.local):${NC}"
for domain in grafana.homelab.local prometheus.homelab.local pihole.homelab.local; do
    result=$(nslookup "$domain" "10.0.20.20" 2>/dev/null | grep -A1 "Name:" | tail -1 | awk '{print $2}')
    if [ -n "$result" ]; then
        echo -e "  ${GREEN}[OK]${NC} ${domain} -> ${result}"
    else
        echo -e "  ${RED}[FAIL]${NC} ${domain} - not resolving"
    fi
done
