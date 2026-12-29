#!/usr/bin/env fish
# Base Python environment at ~/.venv/base, upgraded to the latest of everything
# in python/pyproject.toml. Add packages with:
#   UV_PROJECT_ENVIRONMENT=~/.venv/base uv add --project <repo>/python <pkg>
source (status dirname)/lib.fish; or exit 1

# uv-managed Python, so Arch's python upgrades can't break the venv
UV_PROJECT_ENVIRONMENT=$HOME/.venv/base uv sync --project $repo/python --managed-python --upgrade
