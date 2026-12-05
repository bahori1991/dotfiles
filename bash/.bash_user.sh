#!/usr/bin/env bash

# get Windows Username
if [[ -z "${WIN_USER:-}" || ! -d "/mnt/c/Users/${WIN_USER:-}" ]]; then
  if [ -f /.dockerenv ] || [ -f /run/.containerenv ] || ! command -v cmd.exe >/dev/null 2>&1; then
    : # skip Windows detection
  else
    _detected=$(cmd.exe /c 'echo %USERNAME%' 2>/dev/null | tr -d '\r\n')
    if [[ -n "$_detected" && -d "/mnt/c/Users/$_detected" ]]; then
      WIN_USER="$_detected"
    fi
    unset _detected
  fi
fi

export WIN_USER="${WIN_USER:-$USER}"
export WSL_USER="${WSL_USER:-$USER}"

