#!/usr/bin/env bash
# Posiciona os monitores externos em relação à tela principal (a do notebook, se houver).
# Funciona com qualquer monitor: lê os conectados no hyprctl e calcula as posições.
# Uso: monitores.sh              -> abre o menu (wofi)
#      monitores.sh esquerda     -> aplica direto (esquerda|direita|acima|abaixo)
#      monitores.sh --reaplicar  -> reaplica o último lado escolhido (usado ao plugar monitor)
set -euo pipefail
arquivo="$HOME/.config/hypr/monitores.lua"

lado_salvo() {
    sed -n 's/.*lado *= *"\([a-z]*\)".*/\1/p' "$arquivo" 2>/dev/null | head -n1
}

lado="${1:-}"
if [[ "$lado" == "--reaplicar" ]]; then
    lado="$(lado_salvo)"
    lado="${lado:-esquerda}"
elif [[ -z "$lado" ]]; then
    escolha=$(printf '%s\n' \
        "Monitor externo à esquerda" \
        "Monitor externo à direita" \
        "Monitor externo acima" \
        "Monitor externo abaixo" \
        | wofi --dmenu --prompt "Posição dos monitores" --insensitive) || exit 0
    case "$escolha" in
        *esquerda*) lado=esquerda ;;
        *direita*)  lado=direita ;;
        *acima*)    lado=acima ;;
        *abaixo*)   lado=abaixo ;;
        *) exit 0 ;;
    esac
fi

case "$lado" in
    esquerda|direita|acima|abaixo) ;;
    *) echo "Lado inválido: $lado (use esquerda, direita, acima ou abaixo)" >&2; exit 1 ;;
esac

# Calcula as posições em pixels lógicos (resolução / escala, trocando largura e altura se girado).
hyprctl monitors -j | python3 -I -c '
import json, sys
lado = sys.argv[1]
mons = sorted(json.load(sys.stdin), key=lambda m: m["id"])
interno = ("eDP", "LVDS", "DSI")
principal = next((m for m in mons if m["name"].startswith(interno)), mons[0])
externos = [m for m in mons if m is not principal]

def tam(m):
    w, h = round(m["width"] / m["scale"]), round(m["height"] / m["scale"])
    return (h, w) if m["transform"] % 2 else (w, h)

pos = {}
pw, ph = tam(principal)
if lado in ("esquerda", "direita"):
    fila = externos + [principal] if lado == "esquerda" else [principal] + externos
    x = 0
    for m in fila:
        pos[m["name"]] = (x, 0); x += tam(m)[0]
else:
    altura_ext = max((tam(m)[1] for m in externos), default=0)
    y_ext, y_pri = (0, altura_ext) if lado == "acima" else (ph, 0)
    pos[principal["name"]] = (0, y_pri)
    x = 0
    for m in externos:
        pos[m["name"]] = (x, y_ext); x += tam(m)[0]

linhas = [f"        {{ output = \"{n}\", position = \"{x}x{y}\" }}," for n, (x, y) in pos.items()]
print("-- Gerado por scripts/monitores.sh. Use o menu SUPER + SHIFT + D em vez de editar.")
print("return {")
print(f"    lado = \"{lado}\",")
print("    monitores = {")
print("\n".join(linhas))
print("    },")
print("}")
' "$lado" > "$arquivo.tmp"
mv "$arquivo.tmp" "$arquivo"

hyprctl reload >/dev/null
[[ "${1:-}" == "--reaplicar" ]] || notify-send "Monitores" "Monitor externo agora fica: $lado" 2>/dev/null || true
