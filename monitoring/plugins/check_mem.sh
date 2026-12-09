#!/usr/bin/env bash
# check_mem.sh - Nagios plugin: percentage of memory in use (based on MemAvailable).
# Usage: check_mem.sh -w <warn_pct> -c <crit_pct>      (defaults 80 / 90)
WARN=80
CRIT=90

usage() { echo "Usage: $0 [-w warn_pct] [-c crit_pct]"; }

while getopts "w:c:h" opt; do
  case "$opt" in
    w) WARN="$OPTARG" ;;
    c) CRIT="$OPTARG" ;;
    *) usage; exit 3 ;;
  esac
done

for v in "$WARN" "$CRIT"; do
  [[ "$v" =~ ^[0-9]+$ ]] || { echo "UNKNOWN - thresholds must be integers"; exit 3; }
done

total_kb=$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)
avail_kb=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
if [[ -z "$total_kb" || -z "$avail_kb" || "$total_kb" -eq 0 ]]; then
  echo "UNKNOWN - cannot read /proc/meminfo"
  exit 3
fi

used_kb=$((total_kb - avail_kb))
used_pct=$((used_kb * 100 / total_kb))
used_mb=$((used_kb / 1024))
total_mb=$((total_kb / 1024))
perf="mem_used_pct=${used_pct}%;${WARN};${CRIT};0;100"
msg="Memory used ${used_pct}% (${used_mb} MB of ${total_mb} MB)"

if ((used_pct >= CRIT)); then
  echo "CRITICAL - ${msg} | ${perf}"
  exit 2
elif ((used_pct >= WARN)); then
  echo "WARNING - ${msg} | ${perf}"
  exit 1
fi
echo "OK - ${msg} | ${perf}"
exit 0
