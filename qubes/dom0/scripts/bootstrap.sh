#!/usr/bin/env bash
# Orchestrates full Qubes OS bootstrap from dom0.
# Run once on a fresh Qubes 4.3 install.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
TEMPLATE_NAME="debian-12-nord"
BASE_TEMPLATE="debian-12"

log() { echo "[bootstrap] $*"; }

# ── 1. Clone base template ────────────────────────────────────────────────────
log "Cloning $BASE_TEMPLATE → $TEMPLATE_NAME"
if ! qvm-ls "$TEMPLATE_NAME" &>/dev/null; then
  qvm-clone "$BASE_TEMPLATE" "$TEMPLATE_NAME"
else
  log "$TEMPLATE_NAME already exists, skipping clone"
fi

# ── 2. Start template and copy provisioning payload ──────────────────────────
log "Starting $TEMPLATE_NAME"
qvm-start --skip-if-running "$TEMPLATE_NAME"

log "Copying provisioning scripts into template"
tar -czf /tmp/provision-template.tar.gz \
  -C "$REPO_ROOT/templates/debian-12-nord" .

qvm-run --pass-io "$TEMPLATE_NAME" \
  'mkdir -p /tmp/qubes-provision && tar -xzf - -C /tmp/qubes-provision' \
  < /tmp/provision-template.tar.gz

# ── 3. Run provisioner inside template ───────────────────────────────────────
log "Running provisioner inside $TEMPLATE_NAME"
qvm-run --user root "$TEMPLATE_NAME" \
  'bash /tmp/qubes-provision/scripts/provision.sh'

# ── 4. Shutdown and set as default template ───────────────────────────────────
log "Shutting down $TEMPLATE_NAME"
qvm-shutdown --wait "$TEMPLATE_NAME"

log "Setting $TEMPLATE_NAME as default template"
qubes-prefs default_template "$TEMPLATE_NAME"

log "Done. Run apply-dom0-theme.sh next."
