#!/usr/bin/env bash

cd "$HOME/GameDev/Gameboy/Tetris" || exit 1

branch=$(git branch --show-current)
changes=$(git status --porcelain | wc -l)

if (( changes == 0 )); then
    echo " $branch ✓"
else
    echo " $branch *$changes"
fi
