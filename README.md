# dotfiles

My macOS setup: Nushell in WezTerm, Neovim, and a tiling desktop with yabai and SketchyBar.
Built for Apple Silicon Macs.

| Folder | What it sets up |
|---|---|
| `nushell/` | Shell, with zoxide, atuin and `zj` (resumes the last Zellij session, including Neovim and Claude panes) |
| `nvim/` | Neovim, based on [NvChad](https://nvchad.com) 2.5 |
| `wezterm/`, `zellij/`, `starship.toml` | Terminal, multiplexer and prompt |
| `yabai/`, `skhd/` | Tiling windows and their hotkeys |
| `sketchybar/` | Status bar with RAM, CPU, network, volume, headphone jack and battery widgets |
| `atuin/`, `bat/`, `btop/`, `git/`, `zsh/` | Smaller tools |

## Install

```sh
git clone https://github.com/Kuon-dev/dotfiles.git ~/dotfiles
cd ~/dotfiles
brew bundle                     # the apps these configs need
./sketchybar/helpers/install.sh # fonts and Lua module for the status bar
./install.sh                    # link everything into your home folder
```

`install.sh` only makes symlinks. Anything already in the way is moved to
`~/.dotfiles-backup/` first. If Homebrew refuses to use the yabai or SketchyBar tap, run
`brew trust asmvik/formulae felixkratz/formulae` and try again.

Only want one part? Copy that folder to `~/.config/`.

## Keeping computers in sync

The files in your home folder are links to this repo, so editing a config edits the repo.

```sh
git add -A && git commit -m "..." && git push   # on the computer you changed
git pull                                        # on the others
./install.sh --check                            # lists anything that isn't linked
```

Run `./install.sh` again after pulling if a new config was added.

## Private settings

Tokens, server logins and your git identity go in `~/.dotfiles-private/`, outside this repo.
Every file is optional:

| File | Used by |
|---|---|
| `nushell.nu` | Nushell, loaded at the end of `config.nu` |
| `zshrc` | zsh |
| `gitconfig` | git: put your `[user]` name and email here |

Copy that folder between your own computers directly, for example with AirDrop. A pre-commit
hook runs [gitleaks](https://github.com/gitleaks/gitleaks) and blocks commits that look like
they contain a secret.
