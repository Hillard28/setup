#!/usr/bin/env bash
# Install fish and make it the login shell.
set -euo pipefail

# Full sync first: installing against stale databases risks a partial upgrade
yay -Syu --noconfirm
yay -S fish --needed --noconfirm

# Takes effect at next login; later steps are run with `fish` explicitly
if [[ $(getent passwd "$USER" | cut -d: -f7) != /usr/bin/fish ]]; then
    chsh -s /usr/bin/fish
fi

# fish_add_path returns 1 when it adds nothing (folder missing or already
# added), which would stop this script under `set -e`. -U: save it even when
# a package (e.g. rocm-core) has made fish_user_paths a global.
mkdir -p ~/.local/bin
fish -c 'set -U fish_greeting; fish_add_path -U ~/.local/bin; true'
