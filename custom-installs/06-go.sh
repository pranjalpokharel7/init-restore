#!/usr/bin/env bash
set -euo pipefail

# Installs Go from the official tarball, per the upstream install
# instructions: wipes and re-extracts /usr/local/go (untarring over an
# existing tree produces a broken install), then adds /usr/local/go/bin
# and $HOME/go/bin (GOPATH/bin) to PATH via $HOME/.profile.
GO_VERSION_DEFAULT="1.26.5"
if [ -t 0 ]; then
  read -r -p "Go version to install [default: ${GO_VERSION_DEFAULT}]: " GO_VERSION
fi
GO_VERSION="${GO_VERSION:-$GO_VERSION_DEFAULT}"

if [ -x /usr/local/go/bin/go ] && /usr/local/go/bin/go version | grep -qF "go${GO_VERSION} "; then
  echo "go $GO_VERSION already installed, skipping"
else
  echo "Installing go $GO_VERSION..."
  tmp_tar="$(mktemp --suffix=.tar.gz)"
  curl -fsSL "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz" -o "$tmp_tar"

  sudo rm -rf /usr/local/go
  sudo tar -C /usr/local -xzf "$tmp_tar"
  rm -f "$tmp_tar"
fi

PROFILE="$HOME/.profile"
if ! grep -qF '/usr/local/go/bin' "$PROFILE" 2>/dev/null; then
  echo "Adding /usr/local/go/bin to PATH in $PROFILE..."
  echo 'export PATH=$PATH:/usr/local/go/bin' >> "$PROFILE"
fi

if ! grep -qF '$(go env GOPATH)/bin' "$PROFILE" 2>/dev/null; then
  echo "Adding \$HOME/go/bin to PATH in $PROFILE..."
  echo 'export PATH="$PATH:$(go env GOPATH)/bin"' >> "$PROFILE"
fi
