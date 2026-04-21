# qubes-darth-vader Plymouth theme

A Qubes OS boot splash that combines:
- **Structure** from [renehoj/qubes-plymouth-themes `qubes-theme-ani-04`](https://github.com/renehoj/qubes-plymouth-themes/tree/main/qubes-theme-ani-04) — LUKS passphrase prompt, boot progress %, status messages
- **Animation** from [adi1090x/plymouth-themes `pack_2/darth_vader`](https://github.com/adi1090x/plymouth-themes/tree/master/pack_2/darth_vader) — 115-frame Darth Vader sequence

## Files

| File | Purpose |
|------|---------|
| `qubes-darth-vader.plymouth` | Theme descriptor read by Plymouth |
| `qubes-darth-vader.script` | Merged animation + Qubes UI script |
| `fetch-frames.sh` | Downloads `progress-0.png … progress-114.png` from upstream |
| `frames/` | Populated by `fetch-frames.sh` (not committed — download at install time) |

## Installation

**Step 1 — fetch frames** (run from a networked qube, then copy `frames/` to dom0):

```bash
./themes/qubes-darth-vader/fetch-frames.sh
```

To copy the frames into dom0 from a qube named `work`:

```bash
# In dom0:
qvm-run --pass-io work 'tar -czf - -C /path/to/qubes-setup/themes/qubes-darth-vader frames/' \
  | tar -xzf - -C ~/qubes-setup/themes/qubes-darth-vader/
```

**Step 2 — install** (run as root in dom0):

```bash
sudo ./qubes/dom0/scripts/install-plymouth-theme.sh
```

This copies the theme to `/usr/share/plymouth/themes/qubes-darth-vader/`,
sets it as default via `plymouth-set-default-theme`, and rebuilds the initramfs with `dracut -f`.

## What was changed from the originals

- Fixed two bugs in the qubes base script:
  - `imputs.key_press` → `inputs.key_press`
  - `src.half.w` → `screen.half.w` in `MessageFunction`
- Replaced 186-frame `animation*.png` loop with 115-frame `progress-*.png` Darth Vader loop
- Adopted `state.status = "pause"` during password entry (stops animation cleanly)
- Added `DisplayQuestionCallback` for TPM PIN / generic prompts
- Used `Window.GetX()` / `Window.GetY()` offsets for correct multi-monitor centering
- Unified variable naming to `screen.*` throughout
