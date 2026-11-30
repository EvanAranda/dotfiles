#!/usr/bin/env bash

set -euo pipefail

dotfiles=$(cd -- "$(dirname "${BASH_SOURCE[0]}")" && pwd)

link() {
  local src="$1"
  local dst="$2"

  mkdir -p "$(dirname "$dst")"

  if [[ -L "$dst" ]]; then
    if [[ "$(readlink "$dst")" == "$src" ]]; then
      # link already points to correct place
      return
    else
      # remove existing link
      rm "$dst"
    fi
  elif [[ -e "$dst" ]]; then
    # back up existing file/directory
    mv "$dst" "$dst.bak"
  fi

  ln -sf "$src" "$dst"

  printf "Linked %s -> %s\n" "$dst" "$src"
}

link "$dotfiles/bash/.bashrc.d" \
     "$HOME/.bashrc.d"

link "$dotfiles/git/.gitconfig" \
     "$HOME/.gitconfig"

link "$dotfiles/nvim/.config/nvim" \
     "$HOME/.config/nvim"

link "$dotfiles/ripgrep/.ripgreprc" \
     "$HOME/.ripgreprc"

link "$dotfiles/tmux/.tmux.conf" \
     "$HOME/.tmux.conf"

link "$dotfiles/opencode/opencode.jsonc" \
     "$HOME/.config/opencode/opencode.jsonc"

link "$dotfiles/opencode/cli.json" \
     "$HOME/.config/opencode/cli.json"
