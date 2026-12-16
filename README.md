# infinity

Rebuilds the core of an EndeavourOS system. The desktop is detected automatically:
KDE Plasma, then GNOME, otherwise a desktop-agnostic setup.

```sh
./install.sh
```

Steps, in order. Each can also be run on its own: `bash scripts/00-fish.sh`, then
`fish scripts/<step>.fish` for the rest.

| Step | Does |
| --- | --- |
| `scripts/00-fish.sh` | Updates the system, installs fish, sets it as the login shell |
| `scripts/10-system.fish` | Installs `packages/common.txt` + `packages/<desktop>.txt` if present, memory settings (ZRAM, zswap off, systemd-oomd), Rust/Julia, git identity |
| `scripts/20-dotfiles.fish` | Copies `home/userprofile/` into `~` (KDE-only files skipped outside KDE), links niri's `desktop.kdl` to `kde.kdl` or `gnome.kdl`, points hardcoded home paths at the current user, and on KDE copies the icon themes to `/usr/local/share/icons` for the login screen and, when run inside Plasma, applies the `infinityDark` global theme |
| `scripts/25-secrets.fish` | KDE only: makes oo7 the Secret Service provider in place of KWallet, unlocked by the login password through the display manager's PAM file. Takes effect after a reboot |
| `scripts/30-niri.fish` | Installs niri and noctalia v5 |
| `scripts/40-python.fish` | Upgrades `~/.venv/base` to the latest versions of `python/pyproject.toml`'s packages |

Every step is safe to rerun: after fixing a failure, run `./install.sh` again.

Then `gh auth login` runs if GitHub CLI isn't authenticated yet.

## Noctalia

`home/userprofile/.config/noctalia/config.toml` is the base config. Changes made in the
noctalia GUI are saved as overrides in `~/.local/state/noctalia/settings.toml`, which is not
tracked. To bring them into the repo, export the merged config and copy over what you want:

```fish
noctalia config export merged --credentials omit 2>/dev/null
```
