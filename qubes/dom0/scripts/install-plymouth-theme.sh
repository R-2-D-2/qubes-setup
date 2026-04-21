#!/usr/bin/env bash
# Installs the qubes-darth-vader Plymouth theme in dom0 and sets it as default.
# Must run as root in dom0.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
THEME_SRC="$REPO_ROOT/themes/qubes-darth-vader"
THEME_NAME="qubes-darth-vader"
THEME_DST="/usr/share/plymouth/themes/$THEME_NAME"

log() { echo "[plymouth] $*"; }

if [[ $EUID -ne 0 ]]; then
  echo "Run as root." >&2
  exit 1
fi

# ── Verify animation frames are present ──────────────────────────────────────
FRAMES_DIR="$THEME_SRC/frames"
if [[ ! -f "$FRAMES_DIR/progress-0.png" ]]; then
  echo ""
  echo "ERROR: Animation frames not found at $FRAMES_DIR/"
  echo "Run the following first to download them:"
  echo ""
  echo "  $SCRIPT_DIR/../../../themes/qubes-darth-vader/fetch-frames.sh"
  echo ""
  exit 1
fi

# ── Install theme files ───────────────────────────────────────────────────────
log "Installing theme to $THEME_DST"
mkdir -p "$THEME_DST"
cp "$THEME_SRC/qubes-darth-vader.plymouth" "$THEME_DST/"
cp "$THEME_SRC/qubes-darth-vader.script"   "$THEME_DST/"
cp "$FRAMES_DIR"/progress-*.png            "$THEME_DST/"

# ── Set as default and rebuild initramfs ─────────────────────────────────────
log "Setting $THEME_NAME as default Plymouth theme"
plymouth-set-default-theme "$THEME_NAME"

log "Rebuilding initramfs (this takes a moment)"
dracut -f --regenerate-all

log "Done. The new boot splash will appear on next reboot."
