#!/usr/bin/env bash
set -euo pipefail

# Installs the Claude Code CLI plus the rtk plugin (token-optimizing proxy,
# see RTK.md) via their official curl installers.

if command -v claude >/dev/null 2>&1; then
  echo "claude already installed, skipping"
  exit 0
fi

# install the claude command line
curl -fsSL https://claude.ai/install.sh | bash

# install the rtk plugin since we have it configured for claude
curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | sh
