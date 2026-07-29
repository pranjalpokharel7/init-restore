#!/usr/bin/env bash
set -euo pipefail

# Ubuntu's apt neovim package lags upstream, so install the latest release
# binary directly instead: extracts to /opt/nvim-linux-x86_64 and symlinks
# into /usr/local/bin.
NVIM_VERSION_DEFAULT="v0.12.4"
if [ -t 0 ]; then
  read -r -p "Neovim version to install [default: ${NVIM_VERSION_DEFAULT}]: " NVIM_VERSION
fi
NVIM_VERSION="${NVIM_VERSION:-$NVIM_VERSION_DEFAULT}"
INSTALL_DIR="/opt/nvim-linux-x86_64"

if [ -x "$INSTALL_DIR/bin/nvim" ] && "$INSTALL_DIR/bin/nvim" --version | head -n1 | grep -qF "${NVIM_VERSION#v}"; then
  echo "neovim $NVIM_VERSION already installed, skipping"
  exit 0
fi

echo "Installing neovim $NVIM_VERSION..."
tmp_tar="$(mktemp --suffix=.tar.gz)"
curl -fsSL "https://github.com/neovim/neovim/releases/download/${NVIM_VERSION}/nvim-linux-x86_64.tar.gz" -o "$tmp_tar"

sudo rm -rf "$INSTALL_DIR"
sudo tar -C /opt -xzf "$tmp_tar"
rm -f "$tmp_tar"

sudo ln -sf "$INSTALL_DIR/bin/nvim" /usr/local/bin/nvim
