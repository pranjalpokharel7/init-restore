#!/usr/bin/env bash
set -euo pipefail

# Installs Brave via its official curl installer (adds the apt repo + key
# and installs the browser package).

if command -v brave-browser >/dev/null 2>&1; then
  echo "brave already installed, skipping"
  exit 0
fi

curl -fsS https://dl.brave.com/install.sh | sh
