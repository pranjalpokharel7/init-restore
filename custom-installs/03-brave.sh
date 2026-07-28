#!/usr/bin/env bash
set -euo pipefail

if command -v brave-browser >/dev/null 2>&1; then
  echo "brave already installed, skipping"
  exit 0
fi

curl -fsS https://dl.brave.com/install.sh | sh
