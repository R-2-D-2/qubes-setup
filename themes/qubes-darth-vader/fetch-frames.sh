#!/usr/bin/env bash
# Downloads the 115 Darth Vader animation frames from adi1090x/plymouth-themes.
# Run this once before install-plymouth-theme.sh.
# Requires: curl, a qube with internet access (or run from a disposableVM
# and copy the frames/ directory into dom0 via qvm-run --pass-io).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FRAMES_DIR="$SCRIPT_DIR/frames"
BASE_URL="https://raw.githubusercontent.com/adi1090x/plymouth-themes/master/pack_2/darth_vader"
FRAME_COUNT=115

log() { echo "[fetch-frames] $*"; }

mkdir -p "$FRAMES_DIR"

log "Downloading $FRAME_COUNT frames from upstream repo…"
for i in $(seq 0 $((FRAME_COUNT - 1))); do
  fname="progress-${i}.png"
  dst="$FRAMES_DIR/$fname"
  if [[ -f "$dst" ]]; then
    continue
  fi
  curl -fsSL "$BASE_URL/$fname" -o "$dst"
  printf "\r  %3d / %d" "$((i + 1))" "$FRAME_COUNT"
done
echo ""

log "All frames saved to $FRAMES_DIR/"
log "Next: run qubes/dom0/scripts/install-plymouth-theme.sh as root in dom0."
