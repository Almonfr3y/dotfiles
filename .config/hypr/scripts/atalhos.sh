#!/usr/bin/env bash
# Lista os atalhos do Hyprland (SUPER + /), no estilo do end-4.
# Mostra a descrição do bind quando existe; senão, o comando que ele executa.

hyprctl binds -j | python3 -I -c '
import json, sys

MODS = [(64, "SUPER"), (4, "CTRL"), (8, "ALT"), (1, "SHIFT")]
NOMES = {"mouse:272": "clique esq.", "mouse:273": "clique dir.",
         "mouse_down": "rolar baixo", "mouse_up": "rolar cima"}

linhas = []
for b in json.load(sys.stdin):
    if b.get("submap") or b["key"].startswith("XF86"):
        continue
    mods = [n for bit, n in MODS if b["modmask"] & bit]
    tecla = " + ".join(mods + [NOMES.get(b["key"], b["key"])])
    oque = b["description"] if b["has_description"] else (b["arg"] or b["dispatcher"])
    ws = "workspace" in oque  # workspaces numerados vão para o fim
    linhas.append((ws, f"{tecla:<26} {oque}"))

print("\n".join(t for _, t in sorted(linhas)))
' | noctalia dmenu -p "Atalhos" >/dev/null
