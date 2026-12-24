#!/usr/bin/env bash

set -eE

trap 'notify-send -a bspwm -u critical "Layout failed" "Error on line $LINENO: $BASH_COMMAND"' ERR

desktop=$(bspc query -D -d focused)

# Only apply to empty desktops.
if bspc query -N -d "$desktop" -n .window >/dev/null 2>&1; then
    notify-send -a bspwm -u normal \
        "Layout not applied" "Switch to an empty desktop first."
    exit 1
fi

# Check dependencies.
for cmd in alacritty ncmpcpp yazi cava; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        notify-send -a bspwm -u critical \
            "Layout failed" "$cmd is not installed."
        exit 1
    fi
done

# Match original desktop settings.
bspc desktop "$desktop" -l tiled || true
bspc config -d "$desktop" window_gap 12
bspc config -d "$desktop" border_width 2

# Launch terminal and return its window ID.
spawn() {
    local before after new

    before=$(bspc query -N -d "$desktop" -n .window || true)

    alacritty "$@" >/dev/null 2>&1 &

    for ((i=0; i<100; i++)); do
        after=$(bspc query -N -d "$desktop" -n .window || true)

        new=$(comm -13 \
            <(printf '%s\n' "$before" | sort) \
            <(printf '%s\n' "$after" | sort))

        if [[ -n "$new" ]]; then
            printf '%s\n' "$new"
            return 0
        fi

        sleep 0.05
    done

    notify-send -a bspwm -u critical \
        "Layout failed" "Could not launch terminal."
    return 1
}

# Left: standard terminal.
main=$(spawn --title "Terminal")

# Bottom: CAVA.
bspc node "$main" -f
bspc node "$main" -p south -o 0.80
cava_id=$(spawn --title "CAVA" -e cava)

# Upper-right: ncmpcpp.
bspc node "$main" -f
bspc node "$main" -p east -o 0.60
music=$(spawn --title "ncmpcpp" -e ncmpcpp)

# Lower-right: Yazi.
bspc node "$music" -f
bspc node "$music" -p south -o 0.52
files=$(spawn --title "Yazi" -e yazi)

# Return focus to standard terminal.
bspc node "$main" -f

# Dunst notification.
notify-send -a bspwm -u normal \
    -h string:x-dunst-stack-tag:music-layout \
    "Central workspace ready" \
    "Terminal · ncmpcpp · Yazi · CAVA"
