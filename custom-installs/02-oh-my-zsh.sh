#!/usr/bin/env bash
set -euo pipefail

# Installs oh-my-zsh via its official curl installer, without letting it
# touch the shell config (we keep our own .zshrc from the home backup) or
# switch the default shell.

if [ -d "$HOME/.oh-my-zsh" ]; then
  echo "oh-my-zsh already installed, skipping"
  exit 0
fi

KEEP_ZSHRC=yes RUNZSH=no CHSH=no \
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
