#!/usr/bin/env bash
# Chamado pelo waypaper (post_command, com backend = none) sempre que o wallpaper muda.
# Tudo roda em paralelo para terminar junto, em ~1 segundo:
#  - awww troca o fundo com transição de 1s
#  - Noctalia recalcula as cores da barra a partir do wallpaper (~0,8s)
#  - fastfetch ganha as cores do logo do terminal
# Uso: wallpaper-mudou.sh /caminho/da/imagem

img="$1"
[ -f "$img" ] || { echo "imagem não encontrada: $img" >&2; exit 1; }

# --- Transição do fundo (ajuste aqui) ---
TIPO="fade"            # fade, grow, outer, wipe, wave...
DURACAO="1"            # segundos
ORIGEM="top-right"     # só usado por grow/outer: de onde o círculo nasce
CURVA=".25,.1,.25,1"   # suave, desacelera no fim (para grow, ".43,1.19,1,.4" dá um leve "quique")
FPS="60"               # taxa do monitor

# 1. Cores da barra: começa primeiro, porque o cálculo da paleta é a parte mais lenta
noctalia msg wallpaper-set "$img" >/dev/null &

# 2. Fundo
if ! awww query >/dev/null 2>&1; then
    awww-daemon >/dev/null 2>&1 &
    for _ in $(seq 50); do awww query >/dev/null 2>&1 && break; sleep 0.1; done
fi
awww img "$img" --resize crop \
    --transition-type "$TIPO" --transition-duration "$DURACAO" --transition-fps "$FPS" \
    --transition-pos "$ORIGEM" --transition-bezier "$CURVA" &

# 3. Cores do logo do fastfetch (mesmo esquema que o Noctalia usa: m3-content)
noctalia theme "$img" --dark --scheme m3-content 2>/dev/null | python3 -I -c '
import json, os, sys

c = json.load(sys.stdin)
destino = os.path.expanduser("~/.config/fastfetch/config.jsonc")
os.makedirs(os.path.dirname(destino), exist_ok=True)

config = {
    "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
    "logo": {
        "color": {"1": c["primary"], "2": c["tertiary"]},
    },
    "display": {
        "color": {"keys": c["primary"], "title": c["tertiary"]},
    },
    # Lista padrão do fastfetch (sem ela, um config do usuário mostra só o logo)
    "modules": ["title", "separator", "os", "host", "kernel", "uptime", "packages",
                "shell", "display", "de", "wm", "wmtheme", "theme", "icons", "font",
                "cursor", "terminal", "terminalfont", "cpu", "gpu", "memory", "swap",
                "disk", "localip", "battery", "poweradapter", "locale", "break", "colors"],
}

with open(destino, "w") as f:
    f.write("// Gerado por ~/.config/hypr/scripts/wallpaper-mudou.sh - nao editar a mao\n")
    json.dump(config, f, indent=2)
' &

# 4. Tela de login (Noctalia Greeter): copia wallpaper e cores depois que a paleta nova
#    ficou pronta. Roda solto pra não atrasar a troca. Erros vão para o journal
#    (journalctl --user -t tela-login). Detalhes em sincronizar-tela-login.sh.
# 5. Borda das janelas: o Noctalia regrava ~/.config/hypr/noctalia.lua; recarrega o Hyprland para pegar as cores novas
setsid -f sh -c 'sleep 3; hyprctl reload >/dev/null' >/dev/null 2>&1

setsid -f sh -c 'sleep 3; "$HOME/.config/hypr/scripts/sincronizar-tela-login.sh" "$1" 2>&1 | systemd-cat -t tela-login' _ "$img" >/dev/null 2>&1

wait
