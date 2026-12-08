#!/usr/bin/env bash
# Rebuild the core system on a fresh EndeavourOS install.
# Step 00 runs in bash (fish isn't installed yet); every later step runs in fish.
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

bash "$repo/scripts/00-fish.sh"

for step in "$repo"/scripts/[1-9]*.fish; do
    echo "==> $(basename "$step")"
    fish "$step"
done

# Interactive, so it runs last
gh auth status &>/dev/null || gh auth login
