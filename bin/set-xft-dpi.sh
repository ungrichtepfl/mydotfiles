#!/bin/sh
# Set Xft.dpi at login. Programs started later use it for their font size and,
# for Qt, their scale.
#
# X has one DPI for all monitors, and the font sizes in the configs are chosen
# for 96 DPI. So 168 (1.75x) is used only when a high DPI laptop panel is the
# only active monitor, and 96 otherwise. Xft.dpi must always be set: the X
# screen can report 0x0 mm, and without Xft.dpi Xft computes the DPI from that
# size, which makes the fonts tiny.

if ! monitors="$(xrandr --query)"; then
    echo "set-xft-dpi: xrandr failed, Xft.dpi is not changed" >&2
    exit 1
fi

# An active monitor line looks like:
# eDP-1 connected primary 3840x2160+0+0 (normal left ...) 344mm x 194mm
# A connected monitor that is switched off has no geometry.
dpi="$(printf '%s\n' "$monitors" | awk '
    $2 == "connected" && match($0, /[0-9]+x[0-9]+\+[0-9]+\+[0-9]+/) {
        active++
        width_px = substr($0, RSTART, RLENGTH) + 0
        width_mm = $(NF - 2) + 0
        high_dpi_laptop_panel = $1 ~ /^(eDP|LVDS|DSI)/ && width_mm > 0 && width_px * 25.4 / width_mm >= 200
    }
    END { print (active == 1 && high_dpi_laptop_panel) ? 168 : 96 }')"

echo "Xft.dpi: $dpi" | xrdb -merge
echo "set-xft-dpi: Xft.dpi set to $dpi"
