# .dev

Dotfiles for macOS and Linux: Neovim, Ghostty, mise, tmux, zsh.

![Opening a project with pj, then Neovim, Claude Code and Codex in tmux](assets/demo.webp)

## Features

- **`pj`**: pick a Git project and open it in tmux with Neovim, Claude Code, Codex and a shell
- **mise**: installs languages and CLI tools with one command
- **Safe install**: symlinks the configs and backs up existing ones to `<name>.bak.<timestamp>`

## Install

Requires Git, Zsh, curl, unzip, Make, a C compiler and [mise](https://github.com/jdx/mise).
Optional: [Ghostty](https://github.com/ghostty-org/ghostty), a [Nerd Font](https://github.com/ryanoasis/nerd-fonts) 3.3+ and [ImageMagick](https://github.com/ImageMagick/ImageMagick) (images other than PNG in Neovim).

```sh
git clone https://github.com/dangquyitt/.dev.git ~/.dev && ~/.dev/install.sh
mise install
```

Open a new shell, then install the tmux plugins with [TPM](https://github.com/tmux-plugins/tpm):

```sh
git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
~/.config/tmux/plugins/tpm/bin/install_plugins
```

In Neovim, install formatters from `:Mason`.

## Usage

```zsh
pj          # Pick a project
pj myapp    # Start with a search
```

`pj` searches from `/`. To limit it, set the roots in your zsh config:

```zsh
PJ_ROOTS=("$HOME/Documents" "$HOME/Desktop")
```

## Update

```sh
cd ~/.dev && git pull && ./install.sh && mise install && mise upgrade
```

## Uninstall

```sh
~/.dev/uninstall.sh
```

Removes the symlinks and restores the newest `.bak.*` backup of each config.
