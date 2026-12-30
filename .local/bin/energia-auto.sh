#!/usr/bin/env bash
# Tomada: modo performance + brilho 50%. Bateria: economia + brilho 15%.
ADP=/sys/class/power_supply/ADP1/online
ultimo=""

aplicar() {
    local estado
    estado=$(cat "$ADP" 2>/dev/null) || return
    [[ "$estado" == "$ultimo" ]] && return
    ultimo="$estado"
    if [[ "$estado" == 1 ]]; then
        powerprofilesctl set performance
        brightnessctl -q -d intel_backlight set 50%
    else
        powerprofilesctl set power-saver
        brightnessctl -q -d intel_backlight set 15%
    fi
    echo "$(date '+%F %T') carregador=$estado -> $(powerprofilesctl get)"
}

aplicar
udevadm monitor --udev --subsystem-match=power_supply | while read -r _; do
    sleep 1
    aplicar
done
