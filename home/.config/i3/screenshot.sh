#!/usr/bin/env bash
# Usage: screenshot.sh full|area|delay
dir="$HOME/screenshots"
mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d--%H-%M-%S)_maim.png"

case "${1:-full}" in
    full)  args=() ;;
    area)  args=(--select) ;;
    delay) args=(--delay=5) ;;
    *) echo "usage: $0 full|area|delay" >&2; exit 2 ;;
esac

if maim --hidecursor "${args[@]}" "$file"; then
    xclip -selection clipboard -t image/png -i "$file" >/dev/null 2>&1
    notify-send -i "$file" "Screenshot" "${file/#$HOME/\~} (copied)"
else
    rm -f "$file"   # selection cancelled
    exit 1
fi
