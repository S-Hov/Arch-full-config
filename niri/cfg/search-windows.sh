#!/bin/sh
# Requires fuzzel and jq.

windows=$(niri msg --json windows) || exit 1
entries=$(printf '%s\n' "$windows" | jq -r '
    .[] | "\(.app_id // "") — \(.title // "")" | gsub("[[:cntrl:]]"; " ")
') || exit 1
[ -n "$entries" ] || exit 0

selection=$(printf '%s\n' "$entries" |
    fuzzel --dmenu --index --only-match --prompt='Окно: ') || exit 0
[ -n "$selection" ] || exit 0

id=$(printf '%s\n' "$windows" | jq -er --argjson index "$selection" '.[$index].id') || exit 1
exec niri msg action focus-window --id "$id"
