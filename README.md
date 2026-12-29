# .dev

Dotfiles for macOS and Linux: Neovim, Ghostty, mise, tmux, zsh.

![Opening a project with pj, then Neovim, Claude Code and Codex in tmux](assets/demo.webp)

## Features

- **`pj`**: pick a Git project and open it in tmux with Neovim, Claude Code, Codex and a shell
- **mise**: installs languages and CLI tools with one command
- **Safe install**: symlinks the configs and backs up existing ones to `<name>.bak.<timestamp>`

## Install

Requires Git, Zsh, curl, unzip, Make, a C compiler, [mise](https://github.com/jdx/mise)
and [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh).
Optional: [Ghostty](https://github.com/ghostty-org/ghostty) and a [Nerd Font](https://github.com/ryanoasis/nerd-fonts) 3.3+.

```sh
git clone https://github.com/dangquyitt/.dev.git ~/.dev && ~/.dev/install.sh
mise install
```

Open a new shell, then install the tmux plugins with [TPM](https://github.com/tmux-plugins/tpm):

```sh
git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
~/.config/tmux/plugins/tpm/bin/install_plugins
```

In Neovim, run `make` in the `telescope-fzf-native.nvim` plugin directory, then install formatters from `:Mason`.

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
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
rm "$config_home/nvim" "$config_home/ghostty" "$config_home/mise" "$config_home/tmux" ~/.zshrc
```

Rename the `.bak.*` files back to restore your old configs.
