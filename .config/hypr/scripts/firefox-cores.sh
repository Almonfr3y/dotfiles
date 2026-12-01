#!/usr/bin/env bash
# Aplica as cores do Noctalia no Firefox sempre que ele abre.
# Iniciado pelo hyprland.lua (hyprland.start). Escuta os eventos do Hyprland e, quando
# abre uma janela do Firefox com um host do Pywalfox novo (= Firefox recém-aberto),
# espera o host conectar e manda `noctalia firefox-theme update`.

sock="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
ultimo_host=""

host_pid() { pgrep -f 'noctalia .*native-messaging-hosts/pywalfox.json' | head -1; }

socat -U - "UNIX-CONNECT:$sock" | while IFS= read -r linha; do
    case "$linha" in
        openwindow\>\>*,firefox,*) ;;
        *) continue ;;
    esac
    # Espera até 20s o host do Pywalfox subir (a extensão conecta logo após a janela abrir)
    for _ in $(seq 40); do
        pid=$(host_pid)
        [ -n "$pid" ] && break
        sleep 0.5
    done
    [ -z "$pid" ] || [ "$pid" = "$ultimo_host" ] && continue  # outra janela do mesmo Firefox
    ultimo_host="$pid"
    sleep 1  # dá tempo da extensão terminar de iniciar
    noctalia firefox-theme update >/dev/null 2>&1
done
