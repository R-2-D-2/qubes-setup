#!/usr/bin/env bash
# Runs inside the debian-12-nord template as root.
# Installs kitty, zsh, starship and applies Nord config.
set -euo pipefail

PAYLOAD_DIR="/tmp/qubes-provision"

log() { echo "[provision] $*"; }

# ── Package installation ──────────────────────────────────────────────────────
log "Updating package lists"
apt-get update -qq

log "Installing base packages"
apt-get install -y --no-install-recommends \
  zsh \
  curl \
  wget \
  git \
  ca-certificates \
  fontconfig \
  unzip \
  xz-utils \
  libxcb-xkb1 \
  libxkbcommon-x11-0 \
  dbus-x11

# kitty is not in Debian 12 main — install from official binary installer
log "Installing kitty terminal"
if ! command -v kitty &>/dev/null; then
  curl -fsSL https://sw.kovidgoyal.net/kitty/installer.sh \
    | bash /dev/stdin launch=n dest=/opt/kitty
  ln -sf /opt/kitty/bin/kitty /usr/local/bin/kitty
  ln -sf /opt/kitty/bin/kitten /usr/local/bin/kitten
fi

# ── Nerd Font for starship / kitty ───────────────────────────────────────────
log "Installing JetBrainsMono Nerd Font"
FONT_DIR="/usr/local/share/fonts/JetBrainsMono"
if [[ ! -d "$FONT_DIR" ]]; then
  TMP_FONT="$(mktemp -d)"
  wget -q -O "$TMP_FONT/JetBrainsMono.zip" \
    "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"
  mkdir -p "$FONT_DIR"
  unzip -q "$TMP_FONT/JetBrainsMono.zip" -d "$FONT_DIR"
  rm -rf "$TMP_FONT"
  fc-cache -f
fi

# ── Starship prompt ───────────────────────────────────────────────────────────
log "Installing starship"
if ! command -v starship &>/dev/null; then
  curl -fsSL https://starship.rs/install.sh | sh -s -- --yes --bin-dir /usr/local/bin
fi

# ── zsh as default shell for user (user = first non-root non-system user) ─────
TARGET_USER="${SUDO_USER:-$(getent passwd | awk -F: '$3>=1000 && $3<65534{print $1}' | head -1)}"
if [[ -n "$TARGET_USER" ]]; then
  log "Setting zsh as default shell for $TARGET_USER"
  chsh -s "$(command -v zsh)" "$TARGET_USER"
fi

# ── Deploy dotfiles ───────────────────────────────────────────────────────────
deploy_dotfile() {
  local src="$1" dst="$2" owner="$3"
  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
  [[ -n "$owner" ]] && chown "$owner:$owner" "$dst"
}

log "Deploying kitty config"
deploy_dotfile "$PAYLOAD_DIR/config/kitty/kitty.conf" \
  /etc/skel/.config/kitty/kitty.conf ""

log "Deploying zsh config"
deploy_dotfile "$PAYLOAD_DIR/config/zsh/.zshrc" \
  /etc/skel/.zshrc ""
deploy_dotfile "$PAYLOAD_DIR/config/zsh/.zshenv" \
  /etc/skel/.zshenv ""

log "Deploying starship config"
deploy_dotfile "$PAYLOAD_DIR/config/starship/starship.toml" \
  /etc/skel/.config/starship.toml ""

# ── Nordic GTK theme (for AppVM windows) ─────────────────────────────────────
log "Installing Nordic GTK theme system-wide"
if [[ -f "$PAYLOAD_DIR/themes/Nordic.tar.xz" ]]; then
  mkdir -p /usr/share/themes
  tar -xJf "$PAYLOAD_DIR/themes/Nordic.tar.xz" -C /usr/share/themes
else
  log "SKIP: themes/Nordic.tar.xz not found — GTK theme not installed in template"
fi

# ── GTK settings ─────────────────────────────────────────────────────────────
log "Writing GTK settings"
cat > /etc/skel/.config/gtk-3.0/settings.ini <<'EOF'
[Settings]
gtk-theme-name=Nordic
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=Sans 10
gtk-application-prefer-dark-theme=1
gtk-cursor-theme-name=Adwaita
EOF

cat > /etc/skel/.gtkrc-2.0 <<'EOF'
gtk-theme-name="Nordic"
gtk-icon-theme-name="Papirus-Dark"
gtk-font-name="Sans 10"
gtk-cursor-theme-name="Adwaita"
EOF

log "Template provisioning complete."
