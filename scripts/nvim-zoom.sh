#!/usr/bin/env bash
set -euo pipefail

# =====================================================================================================
# TITLE: nvim-zoom.sh
# ABOUT: Zoom the tmux pane and hide NvimTree in the Neovim running there (enter), or restore (leave)
# USAGE: nvim-zoom.sh enter | leave <pane-id>
# =====================================================================================================

ACTION="${1:?usage: $0 enter|leave <pane-id>}"
PANE="${2:?usage: $0 enter|leave <pane-id>}"

# container pane (set by tmux-split.sh): nvim runs inside the container, so call it through docker/podman exec
CONTAINER_EXEC="$(tmux display-message -p -t "$PANE" '#{@container_exec}')"

# find the nvim server of this pane: the process whose environment has TMUX_PANE=<pane>
# (AppImage nvim runs the real nvim as a child, so the pane's direct children are not enough)
SOCK=""
for s in "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"/nvim.*.0; do
  [[ -S "$s" ]] || continue
  pid="${s##*/nvim.}"
  pid="${pid%.0}"
  if tr '\0' '\n' < "/proc/$pid/environ" 2>/dev/null | grep -qx "TMUX_PANE=$PANE"; then
    SOCK="$s"
    break
  fi
done

nvim_call() {
  if [[ -n "$CONTAINER_EXEC" ]]; then
    # inside the container: match the nvim by TMUX_PANE (passed by tmux-split.sh), else fall back to the newest server
    "${CONTAINER_EXEC%% *}" exec "${CONTAINER_EXEC##* }" sh -c '
    pane=$1; action=$2; sock=
    for s in "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"/nvim.*.0 /tmp/nvim.$(id -un)/*/nvim.*.0; do
      [ -S "$s" ] || continue
      pid=${s##*/nvim.}; pid=${pid%.0}
      if tr "\0" "\n" < /proc/$pid/environ 2>/dev/null | grep -qx "TMUX_PANE=$pane"; then sock=$s; break; fi
    done
    [ -n "$sock" ] || sock=$(ls -t "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"/nvim.*.0 /tmp/nvim.$(id -un)/*/nvim.*.0 2>/dev/null | head -n 1)
    [ -n "$sock" ] && nvim --server "$sock" --remote-expr "v:lua.Zen$action()"
    ' sh "$PANE" "$1" >/dev/null 2>&1 || true
  elif [[ -n "$SOCK" ]]; then
    nvim --server "$SOCK" --remote-expr "v:lua.Zen$1()" >/dev/null 2>&1 || true
  fi
}

ZOOMED="$(tmux display-message -p -t "$PANE" '#{window_zoomed_flag}')"

case "$ACTION" in
  enter)
    if [[ "$ZOOMED" != 1 ]]; then
      tmux resize-pane -Z -t "$PANE"
    fi
    nvim_call Enter
    ;;
  leave)
    if [[ "$ZOOMED" == 1 ]] then
      tmux resize-pane -Z -t "$PANE"
    fi
    nvim_call Leave
    ;;
  *)
    echo "usage: $0 enter|leave <pane-id>" >&2
    exit 1
    ;;
esac
