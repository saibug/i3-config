#!/usr/bin/env bash
# Link the files of home/ into $HOME. Existing files are moved to a backup.
# Usage: ./install.sh [--dry-run]
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
backup="$HOME/.config/i3-config-backup-$(date +%Y%m%d-%H%M%S)"
dry=0
case "${1:-}" in
    "") ;;
    --dry-run) dry=1 ;;
    *) echo "usage: $0 [--dry-run]" >&2; exit 2 ;;
esac

while IFS= read -r -d '' src; do
    rel="${src#"$repo/home/"}"
    dst="$HOME/$rel"
    if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$src" ]; then
        echo "ok      $rel"; continue
    fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        echo "backup  $rel"
        if [ "$dry" = 0 ]; then
            mkdir -p "$backup/$(dirname "$rel")"
            mv "$dst" "$backup/$rel"
        fi
    fi
    echo "link    $rel"
    if [ "$dry" = 0 ]; then
        mkdir -p "$(dirname "$dst")"
        ln -s "$src" "$dst"
    fi
done < <(find "$repo/home" -type f ! -path '*/autorandr/*/setup' -print0 | sort -z)

[ -d "$backup" ] && echo "Previous files: $backup"
exit 0
