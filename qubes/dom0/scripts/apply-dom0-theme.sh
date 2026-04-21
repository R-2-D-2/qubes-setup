#!/usr/bin/env bash
# Applies Nord dark theme to dom0 (XFCE + GTK + Qt).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
THEMES_DIR="$REPO_ROOT/themes/nord"

log() { echo "[dom0-theme] $*"; }

# ── GTK theme (Nordic) ────────────────────────────────────────────────────────
log "Installing Nordic GTK theme"
NORDIC_DIR="$HOME/.themes/Nordic"
mkdir -p "$HOME/.themes"
if [[ ! -d "$NORDIC_DIR" ]]; then
  # Nordic theme ships as a pre-built archive in themes/nord/
  if [[ -f "$THEMES_DIR/Nordic.tar.xz" ]]; then
    tar -xJf "$THEMES_DIR/Nordic.tar.xz" -C "$HOME/.themes"
  else
    log "WARNING: Nordic.tar.xz not found in $THEMES_DIR — skipping GTK theme install"
    log "Download from https://github.com/EliverLara/Nordic/releases and place as themes/nord/Nordic.tar.xz"
  fi
fi

# ── Icon theme (Papirus Dark) ─────────────────────────────────────────────────
log "Installing Papirus-Dark icon theme"
PAPIRUS_DIR="$HOME/.icons/Papirus-Dark"
mkdir -p "$HOME/.icons"
if [[ ! -d "$PAPIRUS_DIR" ]]; then
  if [[ -f "$THEMES_DIR/Papirus-Dark.tar.xz" ]]; then
    tar -xJf "$THEMES_DIR/Papirus-Dark.tar.xz" -C "$HOME/.icons"
  else
    log "WARNING: Papirus-Dark.tar.xz not found — skipping icon theme"
  fi
fi

# ── XFCE settings ─────────────────────────────────────────────────────────────
log "Applying XFCE settings"
xfconf-query -c xsettings -p /Net/ThemeName        -s "Nordic"        --create -t string
xfconf-query -c xsettings -p /Net/IconThemeName    -s "Papirus-Dark"  --create -t string
xfconf-query -c xsettings -p /Gtk/FontName         -s "Sans 10"       --create -t string
xfconf-query -c xsettings -p /Net/EnableEventSounds -s false          --create -t bool

# Window manager theme
xfconf-query -c xfwm4 -p /general/theme            -s "Nordic"        --create -t string
xfconf-query -c xfwm4 -p /general/title_font        -s "Sans Bold 10" --create -t string

# Desktop background (solid Nord dark bg: #2E3440)
xfconf-query -c xfce4-desktop \
  -p /backdrop/screen0/monitorVirtual1/workspace0/color-style \
  -s 0 --create -t int
xfconf-query -c xfce4-desktop \
  -p /backdrop/screen0/monitorVirtual1/workspace0/rgba1 \
  -s "$(python3 -c "print(' '.join([str(x) for x in [0.180, 0.204, 0.251, 1.0]]))")" \
  --create -t string

# ── Qt theme via qt5ct ────────────────────────────────────────────────────────
log "Configuring Qt5 theme"
mkdir -p "$HOME/.config/qt5ct"
cat > "$HOME/.config/qt5ct/qt5ct.conf" <<'EOF'
[Appearance]
color_scheme_path=
custom_palette=false
icon_theme=Papirus-Dark
standard_dialogs=default
style=gtk2

[Fonts]
fixed=@Variant(\0\0\0@\0\0\0\x12\0M\0o\0n\0o\0s\0p\0a\0c\0e@$\0\0\0\0\0\0\xff\xff\xff\xff\x5\x1\0\x32\x10)
general=@Variant(\0\0\0@\0\0\0\x8\0S\0a\0n\0s@$\0\0\0\0\0\0\xff\xff\xff\xff\x5\x1\0\x32\x10)
EOF

log "dom0 theme applied. Log out and back in for all changes to take effect."
