#!/usr/bin/env bash
set -euo pipefail

# Installs KeePassXC via Flathub.

if flatpak info --user org.keepassxc.KeePassXC >/dev/null 2>&1; then
  echo "keepassxc already installed, skipping"
  exit 0
fi

flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y flathub org.keepassxc.KeePassXC
