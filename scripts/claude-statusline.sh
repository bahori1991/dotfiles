#!/usr/bin/env bash

CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/claude-usage"
input=$(cat)
IFS=$'\x1f' read -r five week model ctx dir < <(jq -r '[
  (.rate_limits.five_hour.used_percentage // ""),
  (.rate_limits.seven_day.used_percentage // ""),
  (.model.display_name // ""),
  ((.context_window.used_percentage // 0) | floor),
  ((.workspace.current_dir // "") | if . == "/" then "/" else rtrimstr("/") | split("/") | last // "" end)
  ] | join("\u001f")' <<<"$input")

if [[ -n "$five" && -n "$week" ]]; then
  mkdir -p "$(dirname "$CACHE")"
  printf '%.0f %.0f %s\n' "$five" "$week" "$(date +%s)" > "$CACHE.tmp" && mv "$CACHE.tmp" "$CACHE"
fi

printf '[%s] context %s%% %s' "$model" "$ctx" "$dir"
