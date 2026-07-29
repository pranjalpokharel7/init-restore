#!/usr/bin/env bash
set -euo pipefail

# Installs DBeaver Community Edition from the official .deb package.
#
# No version prompt: upstream only publishes a "latest" .deb at a stable
# URL, so this always tracks the current release. Upgrades are handled by
# re-running this script after removing the package (apt-get install on the
# same .deb path is a no-op once installed).

if command -v dbeaver >/dev/null 2>&1 || dpkg -s dbeaver-ce >/dev/null 2>&1; then
  echo "dbeaver-ce already installed, skipping"
  exit 0
fi

echo "Installing dbeaver-ce..."
tmp_deb="$(mktemp --suffix=.deb)"
curl -fsSL https://dbeaver.io/files/dbeaver-ce-latest-linux-x86_64.deb -o "$tmp_deb"

# apt-get install resolves the .deb's dependencies (dpkg -i would leave
# them unconfigured and require a follow-up `apt-get -f install`).
sudo apt-get install -y "$tmp_deb"
rm -f "$tmp_deb"
