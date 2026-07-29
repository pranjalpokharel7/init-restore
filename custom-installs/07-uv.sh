#!/usr/bin/env bash
set -euo pipefail

# Installs uv (Python package/project manager) via its official curl installer.

if command -v uv >/dev/null 2>&1; then
  echo "uv already installed, skipping"
  exit 0
fi

curl -LsSf https://astral.sh/uv/install.sh | sh
