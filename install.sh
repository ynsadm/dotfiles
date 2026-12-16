#!/usr/bin/env bash
set -euo pipefail

# Resolve the dotfiles dir from this script's own location, so the repo can be
# cloned anywhere (not just ~/Dotfiles).
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "🔗 Installing dotfiles..."

# Detect OS
OS="$(uname -s)"
echo "💻 Detected OS: $OS"

if [[ "$OS" == "Darwin" ]]; then
    VSCODE_DIR="$HOME/Library/Application Support/Code/User"
    CURSOR_DIR="$HOME/Library/Application Support/Cursor/User"
elif [[ "$OS" == "Linux" ]]; then
    VSCODE_DIR="$HOME/.config/Code/User"
    CURSOR_DIR="$HOME/.config/Cursor/User"
else
    echo "❌ Unsupported OS: $OS"
    exit 1
fi

# -----------------
# Helper function: symlink, replacing whatever is already there
# -----------------
link() {
    local TARGET="$1"
    local LINK_NAME="$2"

    mkdir -p "$(dirname "$LINK_NAME")"
    rm -rf "$LINK_NAME"
    ln -s "$TARGET" "$LINK_NAME"
    echo "✅ Linked $LINK_NAME"
}

# -----------------
# Symlink Dotfiles
# -----------------
link "$DOTFILES/zsh/zshrc" "$HOME/.zshrc"
link "$DOTFILES/vim/vimrc" "$HOME/.vimrc"
link "$DOTFILES/vim/autoload/airline/themes/tokyonight_moon.vim" "$HOME/.vim/autoload/airline/themes/tokyonight_moon.vim"
link "$DOTFILES/oh-my-posh/theme.omp.json" "$HOME/.oh-my-posh/theme.omp.json"
link "$DOTFILES/ghostty/config" "$HOME/.config/ghostty/config"

link "$DOTFILES/vscode/settings.json" "$VSCODE_DIR/settings.json"
link "$DOTFILES/vscode/keybindings.json" "$VSCODE_DIR/keybindings.json"

link "$DOTFILES/cursor/settings.json" "$CURSOR_DIR/settings.json"
link "$DOTFILES/cursor/keybindings.json" "$CURSOR_DIR/keybindings.json"

# -----------------
# Zsh as default shell
# -----------------
ZSH_PATH="$(command -v zsh || true)"
if [ -n "$ZSH_PATH" ] && [ "${SHELL:-}" != "$ZSH_PATH" ]; then
    echo "🔧 Changing default shell to Zsh..."
    chsh -s "$ZSH_PATH" || echo "⚠️ Could not change default shell, please run manually."
fi

# -----------------
# Homebrew
# -----------------
if ! command -v brew >/dev/null 2>&1; then
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Ensure brew is on PATH for the rest of this script (the installer does not
# modify the current shell's environment).
if ! command -v brew >/dev/null 2>&1; then
    if [[ "$OS" == "Darwin" ]]; then
        # Apple Silicon installs to /opt/homebrew, Intel to /usr/local
        for BREW_BIN in /opt/homebrew/bin/brew /usr/local/bin/brew; do
            if [ -x "$BREW_BIN" ]; then
                echo "eval \"\$($BREW_BIN shellenv)\"" >> "$HOME/.zprofile"
                eval "$("$BREW_BIN" shellenv)"
                break
            fi
        done
    elif [[ "$OS" == "Linux" ]]; then
        echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >> ~/.profile
        eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
    fi
fi

if ! command -v brew >/dev/null 2>&1; then
    echo "❌ Homebrew installation failed or brew is not on PATH. Please install manually and re-run."
    exit 1
fi

echo "📦 Installing Brew packages..."
brew bundle --file="$DOTFILES/brew/Brewfile"

# -----------------
# Fonts (macOS)
# -----------------
# True if macOS has registered the font, given its PostScript name. A font file
# can be in ~/Library/Fonts without apps being able to see it.
font_registered() {
    [ "$(osascript -l JavaScript -e "ObjC.import('AppKit'); !\$.NSFont.fontWithNameSize('$1', 12).isNil()" 2>/dev/null)" = "true" ]
}

fonts_registered() {
    font_registered "JetBrainsMono-Regular" && font_registered "MesloLGS-NF-Regular"
}

if [[ "$OS" == "Darwin" ]] && ! fonts_registered; then
    echo "🔤 Restarting the macOS font service to pick up new fonts..."
    killall fontd 2>/dev/null || true # macOS starts it again automatically
    for _ in {1..15}; do
        sleep 2
        if fonts_registered; then break; fi
    done
fi

# -----------------
# Node (nvm + pnpm)
# -----------------
export NVM_DIR="$HOME/.nvm"
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
    echo "🟢 Installing nvm..."
    # PROFILE=/dev/null stops the installer from editing ~/.zshrc (it's a
    # symlink into this repo, and zshrc already loads nvm).
    curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.5/install.sh | PROFILE=/dev/null bash
fi

# nvm.sh isn't compatible with `set -u`
set +u
source "$NVM_DIR/nvm.sh"
if ! nvm ls default >/dev/null 2>&1; then
    echo "🟢 Installing Node LTS..."
    nvm install --lts
    nvm alias default 'lts/*'
fi
nvm use default >/dev/null
set -u

if ! command -v pnpm >/dev/null 2>&1; then
    echo "📦 Installing pnpm..."
    npm install -g pnpm
fi

# -----------------
# Vim plugins
# -----------------
# After Node, which coc.nvim needs. Only installs the ones that are missing.
echo "🧩 Installing Vim plugins..."
vim -es -u "$HOME/.vimrc" -i NONE -c "PlugInstall --sync" -c "qa!" </dev/null >/dev/null 2>&1 || true

# -----------------
# Check the result
# -----------------
echo "🔍 Checking the setup..."
FAILED=0

check() {
    local LABEL="$1"
    shift
    if "$@" >/dev/null 2>&1; then
        echo "✅ $LABEL"
    else
        echo "❌ $LABEL"
        FAILED=1
    fi
}

# Run a command the way a newly opened terminal would (`eval` expands aliases)
in_new_shell() {
    env -i HOME="$HOME" USER="${USER:-}" TERM="${TERM:-xterm-256color}" \
        PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin \
        "$ZSH_PATH" -lic 'eval "$1"' zsh "$1" </dev/null
}

check "Oh My Posh prompt" in_new_shell 'oh-my-posh version && [[ -n "$POSH_SHELL" ]]'
check "Node" in_new_shell 'node --version'
check "pnpm" in_new_shell 'pnpm --version'
check "Python" in_new_shell 'python --version'
check "Vim theme" vim -es -u "$HOME/.vimrc" -i NONE \
    -c 'if get(g:, "colors_name", "") ==# "tokyonight-moon" | qa! | else | cquit | endif'
if [[ "$OS" == "Darwin" ]]; then
    check "Fonts" fonts_registered
fi

if ! git config --global user.email >/dev/null; then
    echo "⚠️ Git has no email set. Run: git config --global user.email <your GitHub email>"
fi

if [ "$FAILED" -ne 0 ]; then
    echo "❌ Some checks failed, see above."
    exit 1
fi

echo "🎉 All dotfiles installed successfully!"
echo "➡️ Restart your terminal to see Zsh + Oh My Posh with your theme."
echo "➡️ For Obsidian, open your vault once, quit Obsidian, then run:"
echo "   $DOTFILES/obsidian/install.sh <vault-path>"
