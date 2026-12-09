#!/usr/bin/env bash
# check_ipfs.sh - Nagios plugin: does the IPFS (Kubo) HTTP API answer?
# The Kubo API only accepts POST, so the stock check_http cannot be used.
# Usage: check_ipfs.sh [-u http://127.0.0.1:5001]
URL="http://127.0.0.1:5001"

while getopts "u:h" opt; do
  case "$opt" in
    u) URL="$OPTARG" ;;
    *) echo "Usage: $0 [-u api_url]"; exit 3 ;;
  esac
done

resp=$(curl -sS -m 5 -X POST "${URL}/api/v0/id" 2>&1)
rc=$?
if ((rc != 0)); then
  echo "CRITICAL - IPFS API unreachable at ${URL}: ${resp}"
  exit 2
fi

id=$(printf '%s' "$resp" | sed -n 's/.*"ID"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n1)
if [[ -z "$id" ]]; then
  echo "CRITICAL - unexpected IPFS response: ${resp:0:120}"
  exit 2
fi
echo "OK - IPFS node ${id:0:12}... is answering"
exit 0
