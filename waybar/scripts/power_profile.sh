#!/bin/bash

# Get current profile
current=$(powerprofilesctl get)

# Function to switch to next profile
set_profile() {
    case $current in
        power-saver)
            next="balanced"
            icon="󰗄"
            ;;
        balanced)
            next="performance"
            icon="󰓅"
            ;;
        *)
            next="power-saver"
            icon="󰾆"
            ;;
    esac
    
    powerprofilesctl set $next
    notify-send -u low -t 1500 "Power Profile" "Mode: $next" -i "power-profile-$next" -h string:x-dunst-stack-tag:power-profile
}

# If "next" argument is passed, change the profile
if [ "$1" == "next" ]; then
    set_profile
    current=$(powerprofilesctl get)
fi

# Output for Waybar (JSON format)
case $current in
    power-saver)
        echo '{"text": "󰾆", "class": "power-saver", "tooltip": "Power Saver"}'
        ;;
    balanced)
        echo '{"text": "󰗄", "class": "balanced", "tooltip": "Balanced"}'
        ;;
    performance)
        echo '{"text": "󰓅", "class": "performance", "tooltip": "Performance"}'
        ;;
esac
