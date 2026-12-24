#!/usr/bin/env bash
# Link these configs into your home folder. Safe to run again at any time.
#
#   ./install.sh           create the links; anything in the way is backed up first
#   ./install.sh --check   change nothing, only list what isn't linked
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

CHECK=false
case "${1:-}" in
  "") ;;
  --check) CHECK=true ;;
  *) echo "usage: ./install.sh [--check]" >&2; exit 2 ;;
esac

problems=0

# link <file or folder> <place in the home folder>
link() {
  local src="$1" dest="$HOME/$2"
  if [[ "$(readlink "$dest" || true)" == "$src" ]]; then
    return
  fi
  if $CHECK; then
    echo "not linked: ~/$2"
    problems=$((problems + 1))
    return
  fi
  if [[ -e "$dest" || -L "$dest" ]]; then
    mkdir -p "$BACKUP/$(dirname "$2")"
    mv "$dest" "$BACKUP/$2"
    echo "backed up:  ~/$2"
  fi
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  echo "linked:     ~/$2"
}

if [[ "$(uname)" == "Darwin" ]]; then
  NU_DIR="Library/Application Support/nushell"
  link "$REPO/sketchybar"     ".config/sketchybar"
  link "$REPO/skhd"           ".config/skhd"
  link "$REPO/yabai"          ".config/yabai"
else
  NU_DIR=".config/nushell"
fi

link "$REPO/nushell/config.nu"    "$NU_DIR/config.nu"
link "$REPO/nushell/env.nu"       "$NU_DIR/env.nu"
link "$REPO/nvim"                 ".config/nvim"
link "$REPO/wezterm/wezterm.lua"  ".wezterm.lua"
link "$REPO/zellij"               ".config/zellij"
link "$REPO/starship.toml"        ".config/starship.toml"
link "$REPO/atuin"                ".config/atuin"
link "$REPO/bat"                  ".config/bat"
link "$REPO/btop"                 ".config/btop"
link "$REPO/git/config"           ".gitconfig"
link "$REPO/git/ignore"           ".config/git/ignore"
link "$REPO/zsh/zshrc"            ".zshrc"
link "$REPO/zsh/zprofile"         ".zprofile"

if $CHECK; then
  [[ $problems -eq 0 ]] && echo "everything is linked"
  exit $((problems > 0))
fi

# Check every commit for secrets
git -C "$REPO" config core.hooksPath .githooks

# Files the configs expect to exist
if command -v starship >/dev/null; then
  mkdir -p "$HOME/.cache/starship"
  starship init nu > "$HOME/.cache/starship/init.nu"
fi
if command -v bat >/dev/null; then
  bat cache --build >/dev/null
fi

[[ -d "$BACKUP" ]] && echo "old files are in $BACKUP"
echo "done"
