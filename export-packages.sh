#!/usr/bin/env bash
set -euo pipefail

# Exports package lists from this machine into a packages/ directory.
# Run init_packages.sh with that directory on the target machine to
# reinstall everything (see RESTORE.md for the full restore workflow).

OUT_DIR="${1:-$HOME/projects/backup-script/packages}"
mkdir -p "$OUT_DIR"

echo "Exporting apt manually-installed packages..."
apt-mark showmanual > "$OUT_DIR/apt-packages.txt"

if command -v npm >/dev/null 2>&1; then
  echo "Exporting global npm packages..."
  npm ls -g --depth=0 --json 2>/dev/null \
    | python3 -c "import json,sys; d=json.load(sys.stdin); print('\n'.join(k for k in d.get('dependencies',{}) if k != 'npm'))" \
    > "$OUT_DIR/npm-global-packages.txt"
fi

if command -v pipx >/dev/null 2>&1; then
  echo "Exporting pipx packages..."
  pipx list --short | awk '{print $1}' > "$OUT_DIR/pipx-packages.txt"
fi

if [ -d "$HOME/.nvm/versions/node" ]; then
  echo "Exporting nvm node versions..."
  ls "$HOME/.nvm/versions/node" > "$OUT_DIR/nvm-node-versions.txt"
fi

if command -v code >/dev/null 2>&1; then
  echo "Exporting VS Code extensions..."
  code --list-extensions > "$OUT_DIR/vscode-extensions.txt"
fi

echo
echo "Exported to $OUT_DIR:"
ls -la "$OUT_DIR"
