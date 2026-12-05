#!/usr/bin/env bash
set -euo pipefail

DOTFILES_SQLMUX="${DOTFILES_DIR:-$HOME/.config/dotfiles}/sqlmux"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/sqlmux"
ln -s "$DOTFILES_SQLMUX/config.toml" "$tmp/sqlmux/config.toml"
ln -s "$DOTFILES_SQLMUX/keymaps.toml" "$tmp/sqlmux/keymaps.toml"
ln -s "$DOTFILES_SQLMUX/themes" "$tmp/sqlmux/themes"
ln -s "$DOTFILES_SQLMUX/layouts" "$tmp/sqlmux/layouts"

CONN="${DEV_COMPOSE_ROOT:-$PWD}/backend/.sqlmux/sqlmux/connections.toml"
if [[ -f "$CONN" ]]; then
  ln -s "$CONN" "$tmp/sqlmux/connections.toml"
fi

XDG_CONFIG_HOME="$tmp" sqlmux -layout "$DOTFILES_SQLMUX/layouts/empty.toml"
