#!/usr/bin/env bash

HOME_DIR="$HOME"
DOTFILES_DIR="${DOTFILES_DIR:-$HOME_DIR/.config/dotfiles}"
source "$DOTFILES_DIR/bash/.bash_user.sh"

# link SRC DEST: create or update a symlink. Never replace a real file or directory.
link() {
  if [[ -e "$2" && ! -L "$2" ]]; then
    echo "skip: $2 is a real file or directory. Move it aside and re-run this script." >&2
    return 0
  fi
  ln -sfn "$1" "$2"
}

# bash
link "$DOTFILES_DIR/bash/.bashrc" "$HOME_DIR/.bashrc"
link "$DOTFILES_DIR/bash/.bash_logout" "$HOME_DIR/.bash_logout"
link "$DOTFILES_DIR/bash/.profile" "$HOME_DIR/.profile"

# Neovim
link "$DOTFILES_DIR/nvim" "$HOME_DIR/.config/nvim"

# Claude Code
mkdir -p ~/.claude
link "$DOTFILES_DIR/.claude/CLAUDE.md" ~/.claude/CLAUDE.md
link "$DOTFILES_DIR/.claude/settings.json" ~/.claude/settings.json
link "$DOTFILES_DIR/.claude/keybindings.json" ~/.claude/keybindings.json
link "$DOTFILES_DIR/.claude/hooks" ~/.claude/hooks

# tmux
mkdir -p ~/.config/tmux
link "$DOTFILES_DIR/tmux/tmux.conf" ~/.config/tmux/tmux.conf

# lazygit
mkdir -p ~/.config/lazygit
link "$DOTFILES_DIR/lazygit/config.yml" ~/.config/lazygit/config.yml

# lazydocker
mkdir -p ~/.config/lazydocker
link "$DOTFILES_DIR/lazydocker/config.yml" ~/.config/lazydocker/config.yml

# Podman
mkdir -p ~/.config/containers
link "$DOTFILES_DIR/containers/containers.conf" ~/.config/containers/containers.conf

# copy windows terminal settings.json (WSL only)
WT_SETTINGS="/mnt/c/Users/$WIN_USER/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json"
WT_TEMPLATE="$DOTFILES_DIR/terminal/settings.json.template"
if [[ -f "$WT_TEMPLATE" && -d "/mnt/c/Users/$WIN_USER" && -d "$(dirname "$WT_SETTINGS")" ]]; then
  sed "s/__WSL_USER__/$WSL_USER/g" "$WT_TEMPLATE" > "$WT_SETTINGS"
fi

