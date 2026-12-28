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

find_connections() {
  local dir=$PWD
  while :; do
    if [[ -f "$dir/.sqlmux/connections.host.toml" ]]; then
      printf '%s\n' "$dir/.sqlmux/connections.host.toml"
      return 0
    fi
    if [[ -f "$dir/connections.toml" ]]; then
      printf '%s\n' "$dir/connections.toml"
      return 0
    fi
    [[ "$dir" == / ]] && return 1
    dir=$(dirname "$dir")
  done
}

if CONN=$(find_connections); then
  ln -s "$CONN" "$tmp/sqlmux/connections.toml"
else
  echo "sqlmux-launch: cannot find 'connections.toml'" >&2
fi

XDG_CONFIG_HOME="$tmp" sqlmux -layout "$DOTFILES_SQLMUX/layouts/empty.toml"
