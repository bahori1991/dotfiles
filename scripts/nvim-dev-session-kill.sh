#!/usr/bin/env bash
set -euo pipefail

# =====================================================================================================
# TITLE: nvim-dev-session-kill.sh
# ABOUT: Quit nvim in the tmux session, stop claude in the compose containers, then kill the session
# USAGE: nvim-dev-session-kill.sh <tmux-session> [compose-root]
# =====================================================================================================

SESSION="${1:-}"
ROOT="${2:-}"

if [[ -z "$SESSION" ]] && command -v tmux >/dev/null 2>&1; then
  SESSION="$(tmux display-message -p '#{session_name}' 2>/dev/null || true)"
fi

if [[ -z "$ROOT" ]] && command -v tmux >/dev/null 2>&1; then
  ROOT="$(tmux show-environment -g DEV_COMPOSE_ROOT 2>/dev/null | cut -d= -f2- || true)"
fi

if [[ -z "$SESSION" ]]; then
  echo "usage: $0 <tmux-session> [compose-root]" >&2
  exit 1
fi

COMPOSE_OK=1
if [[ -z "$ROOT" || ! -f "$ROOT/compose.yaml" ]] || ! command -v docker >/dev/null 2>&1; then
  COMPOSE_OK=0
fi

COMPOSE=(docker compose --project-directory "$ROOT" -f "$ROOT/compose.yaml")

# List descendant PIDs of the given PID, recursively
descendants() {
  local p=$1 c
  for c in $(pgrep -P "$p" 2>/dev/null); do
    echo "$c"
    descendants "$c"
  done
}

pane_alive() {
  [[ "$(tmux display-message -p -t "$1" '#{pane_dead}' 2>/dev/null)" == 0 ]]
}

# Snapshot pane descendants before :qa; they are reparented to PID 1 once nvim exits
PANE_DESCENDANTS=()
for pane_pid in $(tmux list-panes -s -t "$SESSION" -F '#{pane_pid}' 2>/dev/null); do
  mapfile -t -O "${#PANE_DESCENDANTS[@]}" PANE_DESCENDANTS < <(descendants "$pane_pid")
done

nvim_panes="$(tmux list-panes -s -t "$SESSION" -F '#{pane_id} #{pane_start_command}' 2>/dev/null | awk '/(^|[ "\/])nvim([ "]|$)/ {print $1}' || true)"
for pane in $nvim_panes; do
  tmux send-keys -t "$pane" Escape ':qa' Enter 2>/dev/null || true
  for _ in $(seq 1 50); do
    pane_alive "$pane" || break
    sleep 0.1
  done
  if pane_alive "$pane"; then
    tmux display-message -t "$SESSION" "nvim did not quit (unsaved changes?). Session kept." 2>/dev/null || true
    echo "nvim in pane $pane did not quit; session kept" >&2
    exit 1
  fi
done

# --- 1b) SIGTERM remaining child processes in each pane (LSP, dotnet, etc.) after nvim has quit ---
for pid in ${PANE_DESCENDANTS[@]+"${PANE_DESCENDANTS[@]}"}; do
  kill -0 "$pid" 2>/dev/null && kill -TERM "$pid" 2>/dev/null || true
done
sleep 1

# --- 2) No compose environment: just close the tmux session ---
if ((!COMPOSE_OK)); then
  tmux kill-session -t "$SESSION" 2>/dev/null || true
  exit 0
fi

# --- 3) claude runs in podman exec sessions inside containers; stop it here, host-side kill cannot reach it ---
for svc in frontend backend; do
  "${COMPOSE[@]}" exec -T "$svc" pkill -TERM -x claude 2>/dev/null || true
done

# --- 4) Kill tmux session
tmux kill-session -t "$SESSION" || true
