# .dev

Dotfiles for macOS and Linux: Neovim, Ghostty, mise, tmux, zsh.

![Opening this repo with pj, then Neovim, Claude Code and Codex in tmux, with the Christmas snowfall preset](assets/demo.webp)

## Prerequisites

- [Git](https://github.com/git/git), Bash, [Zsh](https://github.com/zsh-users/zsh)
- [curl](https://github.com/curl/curl), tar, gzip, unzip
- Make, Clang or GCC
- [mise](https://github.com/jdx/mise)
- [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh)
- [Tmux Plugin Manager (TPM)](https://github.com/tmux-plugins/tpm)
- [Ghostty](https://github.com/ghostty-org/ghostty), [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) 3.3+ (optional)

## Install

```sh
git clone https://github.com/dangquyitt/.dev.git ~/.dev && ~/.dev/install.sh
mise install
```

Once Neovim downloads [telescope-fzf-native.nvim](https://github.com/nvim-telescope/telescope-fzf-native.nvim), run `make` in the plugin directory and restart Neovim.

In Neovim, open `:Mason` and install the formatters you need (`stylua`, `goimports`, `jq` or `prettierd`).

Claude Code and Codex may prompt for sign-in on first use. For [GitHub Copilot](https://github.com/github/copilot.vim), run `:Copilot setup` in Neovim.

## Config links

The script symlinks `ghostty`, `mise`, `nvim` and `tmux` from the repo's `.config/` into `~/.config/`
(or `$XDG_CONFIG_HOME` if set), and `zshrc` into `~/.zshrc`:

```
~/.config/nvim    -> ~/.dev/.config/nvim
~/.config/ghostty -> ~/.dev/.config/ghostty
~/.config/mise    -> ~/.dev/.config/mise
~/.config/tmux    -> ~/.dev/.config/tmux
~/.zshrc          -> ~/.dev/.config/zsh/zshrc
```

- Existing configs are renamed to `<name>.bak.<timestamp>` before linking, never deleted.
- Safe to re-run: links that are already correct are skipped.
- The repo can be cloned anywhere; the script resolves its own location.
- To add a new tool: create `.config/<name>/` in the repo, add `<name>` to `CONFIGS` in `install.sh`, then re-run it.
  For a file that lives in `$HOME` (like `.zshrc`), add `"<path in repo>:<path under $HOME>"` to `HOME_LINKS` instead.

## Ghostty presets

Presets in `.config/ghostty/presets/` are off by default. To turn one on for this machine only,
name it in the Git-ignored `local` file, then press Cmd+R in Ghostty:

```bash
echo 'config-file = presets/christmas' > ~/.config/ghostty/local
```

Delete `local` and reload to turn it off. The `christmas` preset adds drifting snowflakes behind the text
while the window is focused.

## Project sessions

`pj` opens a Git project in tmux. It loads automatically in new zsh terminals.
To load it in the current terminal after editing (for the default install path):

```zsh
source ~/.dev/.config/zsh/pj.zsh
pj          # Pick a project
pj myapp    # Start with a search query
```

Type to filter, use Up/Down or Ctrl-p/Ctrl-n to select, and press Enter to open.
Press Esc to cancel. Works both inside and outside tmux.

The picker searches from `/`, including hidden directories and mounted drives,
while skipping system directories, caches, and dependencies. It shows full paths
of project roots containing a `.git` directory or file, including Git worktrees.
Ordinary subdirectories, nested repositories, and projects without Git are hidden.

The session name is the project folder name, with dots and colons replaced by
underscores. New sessions open four windows at the project root:

| Window | Command |
| --- | --- |
| `nvim` (selected first) | `nvim .` with a terminal pane below (10 rows high) |
| `claude` | `claude` |
| `codex` | `codex` |
| `shell` | Empty shell |

Selecting an existing session returns to it without adding windows or restarting
apps.

To limit the search, set the roots in your zsh configuration or current terminal:

```zsh
PJ_ROOTS=("$HOME/Documents" "$HOME/Desktop" "$HOME/Downloads")
```

Use `unset PJ_ROOTS` to restore searching from `/`.

## Update

```sh
cd ~/.dev && git pull && ./install.sh && mise install
```

Since `~/.config/*` and `~/.zshrc` point straight into the repo, every config edit lives in the repo — just commit and push.

## Uninstall

```sh
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
rm "$config_home/nvim" "$config_home/ghostty" "$config_home/mise" "$config_home/tmux" ~/.zshrc
```

Then rename the `.bak.*` backups back if you want your old configs restored.
