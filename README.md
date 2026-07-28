# Restoring the home directory backup on a new distro

Applies to archives produced by `backup-home.sh`.
These archives exclude reinstallable caches/toolchains/binaries 
— restoring them is a two-part process:
extract the archive, then reinstall what was excluded.

## 1. Copy the archive to the new machine

```bash
scp /tmp/home-backup-*.tar.gz user@new-distro:/tmp/
# or via USB/cloud storage - however you're transferring it
```

## 2. Extract into the new home directory

The archive stores paths as `home/<username>/...` (tar strips the leading `/`
but keeps the rest), so extract from `/` to land everything in the right
place. Do this as the same username (`<username>`) on the new distro, or adjust
paths afterward if the username differs.

```bash
cd /
sudo tar xzf /tmp/home-backup-*.tar.gz
```

If your username on the new distro is different, extract to a temp dir and
move contents instead:

```bash
mkdir -p /tmp/restore
tar xzf /tmp/home-backup-*.tar.gz -C /tmp/restore
cp -a /tmp/restore/home/<username>/. ~/
```

## 3. Fix ownership and permissions

Since extraction with `sudo` creates files owned by root:

```bash
sudo chown -R "$USER":"$USER" ~
```

`.ssh` and `.gnupg` need strict permissions or ssh/gpg will refuse to use
them:

```bash
chmod 700 ~/.ssh ~/.gnupg
chmod 600 ~/.ssh/id_* ~/.gnupg/* 2>/dev/null
chmod 644 ~/.ssh/*.pub 2>/dev/null
```

## 4. Reinstall packages

Nothing package-related is in the archive — it's reinstalled in two parts:
a package-list export/init pair for standard package managers, and a
`custom-installs/` folder for tools with one-off install commands (curl
installers, etc).

### 4a. Standard packages (apt, npm globals, pipx, nvm/node)

On the **old machine**, before decommissioning it (or any time before —
re-run it if the package set changes):

```bash
bash ./init-restore/export-packages.sh
```

This writes `apt-packages.txt`, `npm-global-packages.txt`,
`pipx-packages.txt`, and `nvm-node-versions.txt` into `./init-restore/packages/`
(and `vscode-extensions.txt` into `./init-restore/custom-installs/`, see 4b).
The `packages/` folder is **not** included in the home directory tarball, so
copy it to the new machine separately, alongside the archive:

```bash
scp -r ./init-restore/packages user@new-distro:/tmp/
```

On the **new machine**, after restoring the home directory (steps 1–3
above) and cloning `init-restore` itself:

```bash
git clone <init-restore-repo-url> 
bash ./init-resotore/init-packages.sh /tmp/packages
```

This installs the apt packages, nvm + recorded node version(s), global npm
packages, and pipx tools from those lists — then runs every script in
`custom-installs/` (see below) as its last step.

### 4b. Custom installers (curl-based tools, non-standard install steps)

Some tools don't fit a package manager — e.g. Claude Code:

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

These live as individual scripts in `custom-installs/`,
named `NN-toolname.sh` (the number controls run order). `init-packages.sh`
runs them all in sorted order automatically, as its last step. A failing
script doesn't stop the others — failures are collected and printed in a
summary at the end, so one dead URL doesn't block the rest of your setup.

VS Code itself and its extensions are installed this way, via
`custom-installs/04-vscode.sh` (downloads the latest stable `.deb`, then
installs extensions from `custom-installs/vscode-extensions.txt` — kept
alongside the script rather than in `packages/` so the script is
self-contained and doesn't depend on the `$IN_DIR` argument).

Neovim is also installed this way, via `custom-installs/05-neovim.sh`
(downloads the latest release binary to `/opt/nvim-linux-x86_64` and
symlinks it into `/usr/local/bin`, since Ubuntu's apt package lags
upstream — bump `NVIM_VERSION` in the script to update).

To add a new one: copy `custom-installs/TEMPLATE.sh.example` to
`custom-installs/NN-toolname.sh`, fill in the install command, and
`chmod +x` it. Make it idempotent (check `command -v <tool>` first) so
re-running `init-packages.sh` doesn't repeat or fail on a second install.

Anything not covered by 4a or 4b still needs manual attention:

| Item | Reinstall with |
|---|---|
| Rust (rustup/cargo), if you want it back | `curl https://sh.rustup.rs -sSf \| sh` — or turn this into a `custom-installs/` script |
| VS Code Server | Regenerates automatically when VS Code Remote-SSH/WSL reconnects |
| nvim plugins (`.local/share/nvim`) | Launch nvim once — lazy.nvim reinstalls plugins from `lazy-lock.json` in your config |
| Python venv / node_modules / .next inside any project | `pip install -r requirements.txt`, `npm install`, `next build` respectively, from within the cloned project |

## 5. Sanity checks

```bash
echo $SHELL                  # confirm your shell (zsh) is set correctly
ssh -T git@bitbucket.org     # confirm ssh keys restored and work
gpg --list-keys              # confirm gpg keys restored
nvim --version               # confirm Release build, not Debug
```

## Notes

- Shell history, `.oh-my-zsh`, `.tmux`, and `.config` are included as-is, so
  your shell setup should work immediately after ownership/permissions are
  fixed.
