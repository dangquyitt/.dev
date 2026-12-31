#!/usr/bin/env bash
# Undo install.sh: remove the symlinks it created and put back the newest
# <name>.bak.<timestamp> backup of each config, when there is one.
# Anything that is not a symlink into this repo is left alone.
# CONFIGS and HOME_LINKS must match the lists in install.sh.
set -euo pipefail

CONFIGS=(ghostty mise nvim tmux tuicr)

# "<path in repo>:<path under $HOME>"
HOME_LINKS=(
  ".config/zsh/zshrc:.zshrc"
)

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

unlink_and_restore() {
  local src="$1" dest="$2" backup

  if [ ! -L "$dest" ] || [ "$(readlink "$dest")" != "$src" ]; then
    echo "skip    $dest (not a link to $src)"
    return
  fi

  rm "$dest"
  echo "unlink  $dest"

  backup="$(find "$(dirname "$dest")" -maxdepth 1 -name "$(basename "$dest").bak.*" | sort | tail -n 1)"
  if [ -n "$backup" ]; then
    mv "$backup" "$dest"
    echo "restore $backup -> $dest"
  fi
}

for name in "${CONFIGS[@]}"; do
  unlink_and_restore "$DOTFILES/.config/$name" "$CONFIG_HOME/$name"
done

for pair in "${HOME_LINKS[@]}"; do
  unlink_and_restore "$DOTFILES/${pair%%:*}" "$HOME/${pair#*:}"
done
