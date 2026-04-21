# qubes-setup

Bootstrap repository for Qubes OS 4.3 — Debian templates, Nord color scheme, dark theme everywhere.

## What this does

- Creates a hardened `debian-12-nord` template with kitty, zsh, and starship
- Applies the Nord color scheme to all VMs
- Configures dom0 with a dark GTK/Qt theme and Nord-styled XFCE
- Provides helper scripts to provision AppVMs from the template

## Quick start

Run everything from dom0 (copy this repo in via `qvm-run` or a disposable):

```bash
# 1. Clone into dom0 (via a trusted qube)
qvm-run --pass-io vault 'cat /path/to/qubes-setup.tar.gz' > /tmp/qubes-setup.tar.gz
tar -xzf /tmp/qubes-setup.tar.gz -C ~

# 2. Bootstrap the Debian template
./qubes/dom0/scripts/bootstrap.sh

# 3. Apply dom0 theme
./qubes/dom0/scripts/apply-dom0-theme.sh
```

## Structure

```
templates/debian-12-nord/   Ansible-style scripts + dotfiles for the template
qubes/dom0/                 dom0 configuration and orchestration scripts
qubes/appvms/               Per-AppVM provisioning snippets
themes/nord/                Nord palette references and GTK/Qt theme assets
docs/                       Notes and references
```

## Requirements

- Qubes OS 4.3
- `debian-12` base template available (standard Qubes install)
- Internet access from a `sys-net`-connected qube during provisioning
