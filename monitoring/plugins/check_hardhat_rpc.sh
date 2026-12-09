#!/usr/bin/env bash
# check_hardhat_rpc.sh - Nagios plugin: does the Hardhat JSON-RPC node answer eth_blockNumber?
# Usage: check_hardhat_rpc.sh [-u http://127.0.0.1:8545]
URL="http://127.0.0.1:8545"

while getopts "u:h" opt; do
  case "$opt" in
    u) URL="$OPTARG" ;;
    *) echo "Usage: $0 [-u rpc_url]"; exit 3 ;;
  esac
done

resp=$(curl -sS -m 5 -X POST -H 'Content-Type: application/json' \
  --data '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' "$URL" 2>&1)
rc=$?
if ((rc != 0)); then
  echo "CRITICAL - Hardhat RPC unreachable at ${URL}: ${resp}"
  exit 2
fi

hex=$(printf '%s' "$resp" | sed -n 's/.*"result":"0x\([0-9a-fA-F]*\)".*/\1/p')
if [[ -z "$hex" ]]; then
  echo "CRITICAL - unexpected RPC response: ${resp:0:120}"
  exit 2
fi

block=$((16#${hex}))
echo "OK - Hardhat RPC responding, block ${block} | block=${block};;;0;"
exit 0
