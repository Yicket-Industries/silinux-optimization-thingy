#!/usr/bin/env bash
set -eu
uname -r
free -m
grep -E '^(MemTotal|MemFree|MemAvailable|Slab|SUnreclaim|KernelStack|PageTables|Percpu|VmallocUsed):' /proc/meminfo
{ cat /proc/[0-9]*/smaps_rollup 2>/dev/null || true; } | awk '/^Pss:/{s+=$2} END{printf "Userspace PSS: %.2f MiB\n",s/1024}'
systemctl --no-pager list-units --type=service --state=running
