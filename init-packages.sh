#!/usr/bin/env bash
set -euo pipefail

# Reinstalls packages on a new Debian/Ubuntu (apt-based) machine from the
# lists produced by export_packages.sh. Run on the target system after
# restoring the home directory backup (see RESTORE.md).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IN_DIR="${1:-$HOME/projects/backup-script/packages}"
CUSTOM_DIR="$SCRIPT_DIR/custom-installs"

if [ ! -d "$IN_DIR" ]; then
  echo "Error: package list directory not found: $IN_DIR" >&2
  exit 1
fi

# install apt packages
if [ -f "$IN_DIR/apt-packages.txt" ]; then
  echo "Installing apt packages..."
  sudo apt-get update
  xargs -a "$IN_DIR/apt-packages.txt" sudo apt-get install -y
else
  echo "Skipping apt packages (no apt-packages.txt found)"
fi

# install node version manager and the required node versions
if [ -f "$IN_DIR/nvm-node-versions.txt" ]; then
  if ! command -v nvm >/dev/null 2>&1; then
    echo "Installing nvm..."
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
    export NVM_DIR="$HOME/.nvm"
    # shellcheck disable=SC1091
    source "$NVM_DIR/nvm.sh"
  fi
  echo "Installing node versions..."
  while read -r version; do
    nvm install "$version"
  done < "$IN_DIR/nvm-node-versions.txt"
else
  echo "Skipping nvm/node (no nvm-node-versions.txt found)"
fi

# install global npm packages
if [ -f "$IN_DIR/npm-global-packages.txt" ]; then
  if command -v npm >/dev/null 2>&1; then
    echo "Installing global npm packages..."
    xargs -a "$IN_DIR/npm-global-packages.txt" npm install -g
  else
    echo "Skipping npm globals: npm not found (install node first)" >&2
  fi
else
  echo "Skipping npm globals (no npm-global-packages.txt found)"
fi

# install pipx global packages
if [ -f "$IN_DIR/pipx-packages.txt" ]; then
  if ! command -v pipx >/dev/null 2>&1; then
    echo "Installing pipx..."
    sudo apt-get install -y pipx
    pipx ensurepath
  fi
  echo "Installing pipx packages..."
  while read -r pkg; do
    pipx install "$pkg"
  done < "$IN_DIR/pipx-packages.txt"
else
  echo "Skipping pipx packages (no pipx-packages.txt found)"
fi

if [ -f "$IN_DIR/vscode-extensions.txt" ]; then
  if command -v code >/dev/null 2>&1; then
    echo "Installing VS Code extensions..."
    while read -r ext; do
      code --install-extension "$ext"
    done < "$IN_DIR/vscode-extensions.txt"
  else
    echo "Skipping VS Code extensions: 'code' command not found" >&2
  fi
else
  echo "Skipping VS Code extensions (no vscode-extensions.txt found)"
fi

# run custom install scripts (one file per package with non-standard
# install steps, e.g. curl-based installers). Runs in sorted filename
# order; a failing script doesn't stop the rest, failures are summarized
# at the end. See custom-installs/TEMPLATE.sh.example for the pattern.
failed_custom=()
if [ -d "$CUSTOM_DIR" ]; then
  echo "Running custom install scripts from $CUSTOM_DIR..."
  while IFS= read -r -d '' script; do
    name="$(basename "$script")"
    echo "--- $name ---"
    if bash "$script"; then
      echo "$name: OK"
    else
      echo "$name: FAILED" >&2
      failed_custom+=("$name")
    fi
  done < <(find "$CUSTOM_DIR" -maxdepth 1 -type f -name '*.sh' -print0 | sort -z)
else
  echo "Skipping custom install scripts (no custom-installs directory found)"
fi

echo
if [ ${#failed_custom[@]} -gt 0 ]; then
  echo "The following custom install scripts failed:"
  printf '  - %s\n' "${failed_custom[@]}"
fi
echo "Done. Review any errors above."
