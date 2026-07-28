#!/usr/bin/env bash
set -euo pipefail

# Archives ~/ into a portable tarball for restoring on another distro.
# Excludes reinstallable caches/toolchains and one large venv (see
# home_disk_usage_report.md for the reasoning behind each exclusion).

HOME_DIR="$HOME"
OUT_DIR="${1:-/tmp}"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
ARCHIVE="$OUT_DIR/home-backup-$TIMESTAMP.tar.gz"

if [[ "$ARCHIVE" == "$HOME_DIR"* ]]; then
  echo "Error: output path must be outside \$HOME to avoid tar including its own output file." >&2
  exit 1
fi

EXCLUDES=(
  --exclude="$HOME_DIR/.cache"
  --exclude="$HOME_DIR/.vscode-server"
  --exclude="$HOME_DIR/.npm"
  --exclude="$HOME_DIR/.nvm"
  --exclude="$HOME_DIR/.local/share/claude/versions"
  --exclude="$HOME_DIR/.local/share/pipx"
  --exclude="$HOME_DIR/.local/share/GitKrakenCLI"
  --exclude="$HOME_DIR/.local/share/uv"
  --exclude="$HOME_DIR/.local/share/virtualenv"
  --exclude="$HOME_DIR/.local/bin"
  --exclude="$HOME_DIR/.local/share/nvim"
  --exclude="$HOME_DIR/.local/share/kiro-cli"
  --exclude="$HOME_DIR/.copilot/logs"
  --exclude="$HOME_DIR/projects"
)

tar czf "$ARCHIVE" "${EXCLUDES[@]}" "$HOME_DIR"

echo "Archive created: $ARCHIVE"
du -h "$ARCHIVE"
