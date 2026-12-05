#!/usr/bin/env bash

set -euo pipefail

WINDOW="$1"
CWD="$2"
ROOT="$(tmux show-environment -g DEV_COMPOSE_ROOT 2>/dev/null | cut -d= -f2- || true)"

dir="$CWD"

if [[ -n "$ROOT" && ( "$WINDOW" == frontend || "$WINDOW" == backend ) ]]; then
  dir="$ROOT/$WINDOW"
fi

# tmux new-window -n lazygit -c "$dir" "lazygit"
tmux display-popup -E -w 90% -h 90% -d "$dir" "lazygit"
