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

fish -c 'set -U fish_greeting; fish_add_path ~/.local/bin'
