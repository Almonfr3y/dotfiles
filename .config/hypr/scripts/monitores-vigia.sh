#!/usr/bin/env bash
# Fica escutando os eventos do Hyprland e reaplica a posição dos monitores quando um é plugado.
# Iniciado no hyprland.start (hyprland.lua). Só roda uma cópia por vez.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/monitores-vigia.lock"
flock -n 9 || exit 0
sock="${XDG_RUNTIME_DIR}/hypr/${HYPRLAND_INSTANCE_SIGNATURE}/.socket2.sock"
socat -U - "UNIX-CONNECT:$sock" | while read -r linha; do
    case "$linha" in
        monitoraddedv2\>\>*)
            sleep 1  # espera o Hyprland terminar de configurar o monitor
            "$HOME/.config/hypr/scripts/monitores.sh" --reaplicar
            ;;
    esac
done
