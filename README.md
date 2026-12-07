# Dotfiles

Personal development environment configuration.

## Included

- Zsh
- Vim
- Ghostty
- Oh-my-posh
- Brew
- Node (nvm + pnpm)
- VS Code
- Cursor
- Obsidian (settings, hotkeys, plugins, vimrc, templates)

## Install

```bash
git clone git@github.com:ynsadm/dotfiles.git ~/Dotfiles
cd ~/Dotfiles
./install.sh
```

The script symlinks each config into place, **replacing any existing file
without a backup**, then installs Homebrew, the Brewfile, and nvm/Node/pnpm.

## Obsidian

Obsidian keeps its settings inside each vault, so they aren't symlinked:
`install.sh` leaves them alone. Apply them to a vault with Obsidian closed:

```bash
./obsidian/install.sh ~/path/to/vault
```

This overwrites the vault's settings, hotkeys, plugins and `.obsidian.vimrc`,
and adds any template from `obsidian/templates` it doesn't already have.

After changing settings in your main vault, copy them back into the repo:

```bash
./obsidian/sync.sh
```
