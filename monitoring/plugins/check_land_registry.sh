#!/usr/bin/env bash
# check_land_registry.sh - Nagios plugin: is the LandRegistry smart contract deployed on the chain?
# The Hardhat dev chain is in-memory: if the container restarts, the chain is reset and
# the contract disappears until it is redeployed. This check detects exactly that situation.
# Needs the Docker socket (run through sudo by NRPE).
# Usage: check_land_registry.sh [-p compose_project] [-u rpc_url]
PROJECT="landrecords"
URL="http://127.0.0.1:8545"

while getopts "p:u:h" opt; do
  case "$opt" in
    p) PROJECT="$OPTARG" ;;
    u) URL="$OPTARG" ;;
    *) echo "Usage: $0 [-p project] [-u rpc_url]"; exit 3 ;;
  esac
done

cid=$(docker ps -q \
  --filter "label=com.docker.compose.project=${PROJECT}" \
  --filter "label=com.docker.compose.service=hardhat" | head -n1)
if [[ -z "$cid" ]]; then
  echo "CRITICAL - hardhat container is not running"
  exit 2
fi

json=$(docker exec "$cid" cat /app/deployments/localhost.json 2>/dev/null)
addr=$(printf '%s' "$json" | sed -n 's/.*"address"[[:space:]]*:[[:space:]]*"\(0x[0-9a-fA-F]\{40\}\)".*/\1/p' | head -n1)
if [[ -z "$addr" ]]; then
  echo "WARNING - deployments/localhost.json has no contract address yet (deploy still running?)"
  exit 1
fi

resp=$(curl -sS -m 5 -X POST -H 'Content-Type: application/json' \
  --data "{\"jsonrpc\":\"2.0\",\"method\":\"eth_getCode\",\"params\":[\"${addr}\",\"latest\"],\"id\":1}" "$URL" 2>&1)
code=$(printf '%s' "$resp" | sed -n 's/.*"result":"\(0x[0-9a-fA-F]*\)".*/\1/p')

if [[ -z "$code" ]]; then
  echo "CRITICAL - eth_getCode failed: ${resp:0:120}"
  exit 2
fi
if [[ "$code" == "0x" ]]; then
  echo "CRITICAL - no contract code at ${addr} (chain was reset; restart backend / redeploy contract)"
  exit 2
fi

bytes=$(((${#code} - 2) / 2))
echo "OK - LandRegistry deployed at ${addr} (${bytes} bytes of code) | code_bytes=${bytes};;;0;"
exit 0
