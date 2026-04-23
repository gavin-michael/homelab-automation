# Homelab Automation Scripts

A collection of practical bash and Python scripts for Linux server administration, Docker management, and infrastructure monitoring. Built for real-world use in a production-style homelab environment.

## Scripts

### System Health

| Script | Description |
|--------|-------------|
| `system-health/server-health-check.sh` | Comprehensive server health report — CPU, RAM, disk, Docker containers, network, uptime |
| `system-health/disk-usage-alert.sh` | Monitors disk usage and alerts when thresholds are exceeded |
| `system-health/service-watchdog.sh` | Checks if critical services are running and restarts them if down |

### Docker Management

| Script | Description |
|--------|-------------|
| `docker/docker-cleanup.sh` | Removes unused images, stopped containers, and dangling volumes with safety checks |
| `docker/container-status.sh` | Clean overview of all running containers with ports, uptime, and resource usage |
| `docker/backup-compose.sh` | Backs up all docker-compose files and named volumes to timestamped archives |

### Network Diagnostics

| Script | Description |
|--------|-------------|
| `network/connectivity-test.sh` | Tests connectivity to all critical infrastructure endpoints (gateways, DNS, services) |
| `network/port-scanner.sh` | Scans a host for open ports and identifies running services |
| `network/dns-lookup-test.sh` | Validates DNS resolution across multiple servers and checks for inconsistencies |

### Log Analysis

| Script | Description |
|--------|-------------|
| `logs/log-parser.py` | Parses syslog and Docker logs, filters by severity, and outputs structured reports |
| `logs/failed-login-monitor.sh` | Monitors auth logs for failed SSH attempts and summarizes by IP |
| `logs/container-error-summary.sh` | Extracts and summarizes error logs from all Docker containers |

## Usage

All scripts are designed to run on Ubuntu Server 24.04 LTS with Docker installed.

```bash
# Clone the repo
git clone https://github.com/gavin-michael/homelab-automation.git
cd homelab-automation

# Make scripts executable
chmod +x **/*.sh

# Run a health check
./system-health/server-health-check.sh
```

## Environment

These scripts were built for and tested on:

- **OS:** Ubuntu Server 24.04 LTS
- **Docker:** Docker Engine + Docker Compose
- **Network:** OPNsense firewall, 4 VLANs, Pi-hole DNS
- **Monitoring:** Prometheus, Grafana, Loki, Uptime Kuma

## About

Part of a larger homelab project documented at [github.com/gavin-michael/HomeLab-Server](https://github.com/gavin-michael/HomeLab-Server).

Built by [Gavin White](https://gavinwhite.dev) — CompTIA Security+ certified, studying for CCNA.
