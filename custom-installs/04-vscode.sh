#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if command -v code >/dev/null 2>&1; then
  echo "vscode already installed, skipping"
else
  echo "Installing VS Code..."
  tmp_deb="$(mktemp --suffix=.deb)"
  curl -fsSL "https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-x64" -o "$tmp_deb"
  sudo apt-get install -y "$tmp_deb"
  rm -f "$tmp_deb"
fi

if [ -f "$SCRIPT_DIR/vscode-extensions.txt" ]; then
  echo "Installing VS Code extensions..."
  while read -r ext; do
    code --install-extension "$ext"
  done < "$SCRIPT_DIR/vscode-extensions.txt"
else
  echo "Skipping VS Code extensions (no vscode-extensions.txt found in $SCRIPT_DIR)"
fi
