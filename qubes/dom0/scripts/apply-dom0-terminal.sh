#!/usr/bin/env bash
# Copies the Nord xfce4-terminal config into dom0's home directory.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

mkdir -p "$HOME/.config/xfce4/terminal"
cp "$REPO_ROOT/qubes/dom0/config/xfce4-terminal.conf" \
   "$HOME/.config/xfce4/terminal/terminalrc"

echo "xfce4-terminal Nord config installed. Restart the terminal to apply."
