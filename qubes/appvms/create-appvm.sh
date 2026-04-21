#!/usr/bin/env bash
# Creates a new AppVM based on debian-12-nord.
# Usage: ./create-appvm.sh <name> [netvm] [label]
#   name   — qube name
#   netvm  — network VM (default: sys-firewall)
#   label  — Qubes label color (default: blue)
set -euo pipefail

NAME="${1:?Usage: $0 <name> [netvm] [label]}"
NETVM="${2:-sys-firewall}"
LABEL="${3:-blue}"
TEMPLATE="debian-12-nord"

log() { echo "[create-appvm] $*"; }

log "Creating AppVM: $NAME (template=$TEMPLATE, netvm=$NETVM, label=$LABEL)"
qvm-create "$NAME" \
  --template "$TEMPLATE" \
  --label    "$LABEL" \
  --prop     netvm="$NETVM"

log "Setting memory limits"
qvm-prefs "$NAME" memory     400
qvm-prefs "$NAME" maxmem     4000
qvm-prefs "$NAME" vcpus      2

log "AppVM $NAME created."
