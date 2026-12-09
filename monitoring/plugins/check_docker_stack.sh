#!/usr/bin/env bash
# check_docker_stack.sh - Nagios plugin: are all docker-compose services running and healthy?
# Needs access to the Docker socket, so NRPE runs it through sudo (see roles/nrpe).
# Usage: check_docker_stack.sh [-p compose_project] [-s "svc1 svc2 ..."]
PROJECT="landrecords"
SERVICES="mysql ipfs hardhat ocr-service backend frontend"

while getopts "p:s:h" opt; do
  case "$opt" in
    p) PROJECT="$OPTARG" ;;
    s) SERVICES="$OPTARG" ;;
    *) echo "Usage: $0 [-p project] [-s \"svc1 svc2\"]"; exit 3 ;;
  esac
done

if ! command -v docker >/dev/null 2>&1; then
  echo "UNKNOWN - docker is not installed"
  exit 3
fi
if ! docker info >/dev/null 2>&1; then
  echo "CRITICAL - cannot talk to the Docker daemon"
  exit 2
fi

crit=()
warn=()
ok=0
total=0

for svc in $SERVICES; do
  total=$((total + 1))
  line=$(docker ps -a \
    --filter "label=com.docker.compose.project=${PROJECT}" \
    --filter "label=com.docker.compose.service=${svc}" \
    --format '{{.State}}|{{.Status}}' | head -n1)

  if [[ -z "$line" ]]; then
    crit+=("${svc}: missing")
    continue
  fi
  state="${line%%|*}"
  status="${line#*|}"

  if [[ "$state" != "running" ]]; then
    crit+=("${svc}: ${state}")
  elif [[ "$status" == *"(unhealthy)"* ]]; then
    crit+=("${svc}: unhealthy")
  elif [[ "$status" == *"health: starting"* ]]; then
    warn+=("${svc}: starting")
  else
    ok=$((ok + 1))
  fi
done

perf="healthy=${ok};;;0;${total}"

if ((${#crit[@]} > 0)); then
  echo "CRITICAL - ${crit[*]} | ${perf}"
  exit 2
elif ((${#warn[@]} > 0)); then
  echo "WARNING - ${warn[*]} | ${perf}"
  exit 1
fi
echo "OK - all ${total} containers running and healthy | ${perf}"
exit 0
