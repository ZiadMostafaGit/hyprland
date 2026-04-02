#!/bin/bash
# ── Cava → Waybar custom module script ───────────────────────────────
# Location: ~/.config/waybar/scripts/cava.sh
# chmod +x ~/.config/waybar/scripts/cava.sh
#
# Runs cava in raw mode and maps the output to ▁▂▃▄▅▆▇█ block chars.
# Waybar reads stdout line by line and updates the module each line.

BLOCKS=('▁' '▁' '▂' '▃' '▄' '▅' '▆' '▇' '█')

# Inline cava config passed via -p to avoid touching ~/.config/cava/config
CAVA_CONFIG=$(mktemp /tmp/cava-waybar-XXXX.conf)
cat > "$CAVA_CONFIG" << 'CONF'
[general]
bars            = 10
framerate       = 60
autosens        = 0
sensitivity     = 300

[input]
method          = pipewire
source          = auto

[output]
method          = raw
raw_target      = /dev/stdout
data_format     = ascii
ascii_max_range = 8
bit_format      = 8bit

[smoothing]
monstercat      = 1
noise_reduction = 50
CONF

# Clean up temp file on exit
trap "rm -f $CAVA_CONFIG" EXIT

cava -p "$CAVA_CONFIG" | while IFS=';' read -ra values; do
    output=""
    for val in "${values[@]}"; do
        [[ -z "$val" || "$val" == $'\n' ]] && continue
        # clamp 0–8
        (( val < 0 )) && val=0
        (( val > 8 )) && val=8
        output+="${BLOCKS[$val]}"
    done
    [[ -n "$output" ]] && echo "$output"
done
