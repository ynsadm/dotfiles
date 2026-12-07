#!/usr/bin/env bash
# Apply the Obsidian settings in this repo to one or more vaults.
#
#   ./obsidian/install.sh ~/Notes ~/Work/Notes
#
# Settings, hotkeys, plugins and the vimrc overwrite the vault's own.
# Templates are only added when the vault doesn't already have them.
# Files are copied, not symlinked: a symlink inside an iCloud vault breaks
# sync to other devices.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$#" -eq 0 ]; then
    echo "Usage: $0 <vault-path> [<vault-path>...]"
    exit 1
fi

if pgrep -xi obsidian >/dev/null 2>&1; then
    echo "⚠️ Obsidian is running. Quit it first, or it may write its old settings back."
    exit 1
fi

for VAULT in "$@"; do
    VAULT="${VAULT%/}"
    if [ ! -d "$VAULT" ]; then
        echo "❌ Not a folder: $VAULT"
        exit 1
    fi

    mkdir -p "$VAULT/.obsidian"
    rsync -a "$HERE/config/" "$VAULT/.obsidian/"
    cp "$HERE/vimrc" "$VAULT/.obsidian.vimrc"

    mkdir -p "$VAULT/Templates"
    rsync -a --ignore-existing "$HERE/templates/" "$VAULT/Templates/"

    echo "✅ Obsidian settings applied to $VAULT"
done
