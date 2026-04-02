#!/bin/bash
# ── Waybar Launch Script ──────────────────────────────────────────────
# Kills any running Waybar instance, then relaunches it.
# Sourced from Hyprland via: exec-once = ~/.config/waybar/scripts/launch.sh
# Also bound to a keybind so you can hot-reload with $mainMod + W

pkill waybar
pkill swaync

waybar &
swaync &
