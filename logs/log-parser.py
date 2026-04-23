#!/usr/bin/env python3
"""
Log Parser
Parses syslog and Docker container logs, filters by severity,
and outputs structured reports.

Usage:
    python3 log-parser.py /var/log/syslog
    python3 log-parser.py /var/log/syslog --severity error
    docker logs grafana 2>&1 | python3 log-parser.py --stdin
"""

import sys
import re
import argparse
from collections import Counter

SEVERITY_PATTERNS = {
    'error':   re.compile(r'\b(error|err|fatal|critical|crit|panic)\b', re.IGNORECASE),
    'warning': re.compile(r'\b(warning|warn)\b', re.IGNORECASE),
    'info':    re.compile(r'\b(info|notice)\b', re.IGNORECASE),
}

def classify_line(line):
    for severity, pattern in SEVERITY_PATTERNS.items():
        if pattern.search(line):
            return severity
    return 'unknown'

def parse_logs(lines, severity_filter=None, last_n=None):
    if last_n:
        lines = lines[-last_n:]
    results = {'error': [], 'warning': [], 'info': [], 'unknown': []}
    counts = Counter()
    for line in lines:
        line = line.strip()
        if not line:
            continue
        severity = classify_line(line)
        counts[severity] += 1
        if severity_filter is None or severity == severity_filter:
            results[severity].append(line)
    return results, counts

def print_report(results, counts, severity_filter=None):
    total = sum(counts.values())
    print("=" * 60)
    print(f"  Log Analysis Report - {total} lines analyzed")
    print("=" * 60)
    print()
    print("Summary:")
    for sev in ['error', 'warning', 'info', 'unknown']:
        count = counts.get(sev, 0)
        pct = (count / total * 100) if total > 0 else 0
        marker = "***" if sev == 'error' and count > 0 else "   "
        print(f"  {marker} {sev.upper():10s}  {count:6d}  ({pct:.1f}%)")
    print()
    severities = [severity_filter] if severity_filter else ['error', 'warning', 'info', 'unknown']
    for sev in severities:
        entries = results.get(sev, [])
        if entries:
            print(f"--- {sev.upper()} ({len(entries)} entries) ---")
            for entry in entries[:20]:
                print(f"  {entry[:120]}")
            if len(entries) > 20:
                print(f"  ... and {len(entries) - 20} more")
            print()

def main():
    parser = argparse.ArgumentParser(description='Parse and analyze log files')
    parser.add_argument('logfile', nargs='?', help='Path to log file')
    parser.add_argument('--stdin', action='store_true', help='Read from stdin')
    parser.add_argument('--severity', choices=['error', 'warning', 'info'], help='Filter by severity')
    parser.add_argument('--last', type=int, help='Only analyze last N lines')
    args = parser.parse_args()

    if args.stdin:
        lines = sys.stdin.readlines()
    elif args.logfile:
        with open(args.logfile, 'r', errors='replace') as f:
            lines = f.readlines()
    else:
        parser.print_help()
        sys.exit(1)

    results, counts = parse_logs(lines, args.severity, args.last)
    print_report(results, counts, args.severity)

if __name__ == '__main__':
    main()
