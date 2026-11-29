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

## Install

```bash
git clone git@github.com:ynsadm/dotfiles.git ~/Dotfiles
cd ~/Dotfiles
./install.sh
```

The script symlinks each config into place, **replacing any existing file
without a backup**, then installs Homebrew, the Brewfile, and nvm/Node/pnpm.
