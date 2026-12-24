wid=$(bspc query -N -n focused)
pid=$(xprop -id "$wid" _NET_WM_PID | awk '{print $NF}') || exit 0

shell_pid=$(pgrep -P "$pid" -x bash | head -n 1)
[[ -z "$shell_pid" ]] && exit 0

cwd=$(readlink "/proc/$shell_pid/cwd" | head -n 1) || exit 0
alacritty --working-directory "$cwd" &
notify-send -a "terminal" --icon="" "Terminal Creation Successful" "$cwd" 
