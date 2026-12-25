#!/usr/bin/env bash
# Usage: brightness.sh up|down|get
# Acts on the screens that are on: laptop panel via brightnessctl,
# external monitors via DDC/CI (ddcutil).
step=5; min=5
run="${XDG_RUNTIME_DIR:-/tmp}/i3-brightness"
mkdir -p "$run"
action="${1:-get}"
case "$action" in up|down|get) ;; *) echo "usage: $0 up|down|get" >&2; exit 2 ;; esac

laptop_get() { brightnessctl -c backlight -m | head -1 | cut -d, -f4 | tr -d %; }

# wanted value: from the cache if under a minute old, else from the monitor
ext_target() {
    local bus=$1 f="$run/$1.target" v
    if [ -s "$f" ] && [ $(( $(date +%s) - $(stat -c %Y "$f") )) -lt 60 ]; then
        cat "$f"; return
    fi
    v=$(flock "$run/$bus.ddc" ddcutil --bus "$bus" getvcp 10 --brief 2>/dev/null | awk '$1=="VCP" && $5>0 {print int($4*100/$5)}')
    [ -n "$v" ] || return 1
    echo "$v" > "$f"; echo "$v" > "$run/$bus.applied"; echo "$v"
}

# record the new value at once, then send it; quick key presses are merged
ext_step() {
    local bus=$1 v
    exec 8>"$run/$bus.lock"; flock 8
    v=$(ext_target "$bus") || { flock -u 8; return 1; }
    if [ "$action" = up ]; then v=$((v + step)); else v=$((v - step)); fi
    [ "$v" -gt 100 ] && v=100
    [ "$v" -lt "$min" ] && v=$min
    echo "$v" > "$run/$bus.target"
    flock -u 8
    refresh_bar
    exec 9>"$run/$bus.ddc"; flock 9
    v=$(cat "$run/$bus.target")
    if [ "$v" != "$(cat "$run/$bus.applied" 2>/dev/null)" ]; then
        ddcutil --bus "$bus" --noverify setvcp 10 "$v" >/dev/null 2>&1 && echo "$v" > "$run/$bus.applied"
    fi
    flock -u 9
}

refresh_bar() { py3-cmd refresh external_script >/dev/null 2>&1; }

shown=""
for d in /sys/class/drm/card*-*; do
    [ "$(cat "$d/enabled" 2>/dev/null)" = enabled ] || continue
    case "$d" in
        *-eDP-*|*-LVDS-*)
            case "$action" in
                up)   brightnessctl -q -c backlight set "$step%+"; refresh_bar ;;
                down) brightnessctl -q -c backlight --min-value=960 set "$step%-"; refresh_bar ;;
                get)  shown="${shown:+$shown/}$(laptop_get)%" ;;
            esac ;;
        *)
            for i in "$d"/ddc/i2c-dev/i2c-* "$d"/i2c-*; do
                [ -e "$i" ] || continue
                bus=${i##*-}
                if [ "$action" = get ]; then
                    v=$(ext_target "$bus") && shown="${shown:+$shown/}$v%"
                else
                    ext_step "$bus"
                fi
                break
            done ;;
    esac
done
[ "$action" = get ] && echo "${shown:-n/a}"
exit 0
