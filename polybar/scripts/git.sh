#!/usr/bin/env bash
wid=$(bspc query -N -n focused)
pid=$(xprop -id "$wid" _NET_WM_PID | awk '{print $NF}')

shell_pid=$(pgrep -P "$pid" -x bash | head -n 1)
[[ -z "$shell_pid" ]] && exit 0

cwd=$(readlink "/proc/$shell_pid/cwd") || exit 0
cd "$cwd" || exit 0

# Determine branch and changes, exiting if git is not able to find the information 
branch=$(git branch --show-current)
if [[ "$?" != "0" ]]; then
	exit 0
fi

changes=$(git status --porcelain | wc -l)
if [[ "$?" != "0" ]]; then
	exit 0
fi


if (( changes == 0 )); then
    echo " $branch ✓"
else
    echo " $branch *$changes"
fi
