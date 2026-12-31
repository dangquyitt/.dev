#!/usr/bin/env bash
# Symlink the configs listed in CONFIGS from this repo's .config/ into ~/.config/,
# and the files listed in HOME_LINKS into $HOME.
# Existing configs are moved to <name>.bak.<timestamp> before linking.
# Then install Oh My Zsh with its own installer and clone the plugins listed in ZSH_PLUGINS,
# whichever are not installed yet. Each is installed the way its README documents.
set -euo pipefail

CONFIGS=(ghostty mise nvim tmux tuicr)

# "<path in repo>:<path under $HOME>"
HOME_LINKS=(
  ".config/zsh/zshrc:.zshrc"
)

# Oh My Zsh plugins that do not ship with it: "<name>:<git url>"
ZSH_PLUGINS=(
  "fzf-tab:https://github.com/Aloxaf/fzf-tab"
)

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
TIMESTAMP="$(date +%Y%m%d%H%M%S)"

link() {
  local src="$1" dest="$2"

  if [ ! -e "$src" ]; then
    echo "missing $src" >&2
    exit 1
  fi

  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "ok      $dest"
    return
  fi

  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mv "$dest" "$dest.bak.$TIMESTAMP"
    echo "backup  $dest -> $dest.bak.$TIMESTAMP"
  fi

  ln -s "$src" "$dest"
  echo "link    $dest -> $src"
}

mkdir -p "$CONFIG_HOME"

for name in "${CONFIGS[@]}"; do
  link "$DOTFILES/.config/$name" "$CONFIG_HOME/$name"
done

for pair in "${HOME_LINKS[@]}"; do
  link "$DOTFILES/${pair%%:*}" "$HOME/${pair#*:}"
done

OMZ="${ZSH:-$HOME/.oh-my-zsh}"
OMZ_CUSTOM="${ZSH_CUSTOM:-$OMZ/custom}"
OMZ_INSTALLER="https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh"

if ! command -v zsh >/dev/null 2>&1; then
  echo "zsh is not installed: install it, then run this script again" >&2
  exit 1
fi

if [ -d "$OMZ" ]; then
  echo "ok      $OMZ"
else
  if ! ZSH="$OMZ" sh -c "$(curl -fsSL "$OMZ_INSTALLER")" "" --unattended --keep-zshrc >/dev/null 2>&1; then
    echo "Oh My Zsh install failed: run its installer by hand to see why" >&2
    exit 1
  fi
  echo "install $OMZ"
fi

for pair in "${ZSH_PLUGINS[@]}"; do
  name="${pair%%:*}"
  url="${pair#*:}"
  if [ -d "$OMZ/plugins/$name" ] || [ -d "$OMZ_CUSTOM/plugins/$name" ]; then
    echo "ok      zsh plugin $name"
  else
    git clone --quiet "$url" "$OMZ_CUSTOM/plugins/$name"
    echo "clone   zsh plugin $name"
  fi
done
