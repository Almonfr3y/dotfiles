#!/usr/bin/env bash
# Deixa a tela de login (Noctalia Greeter) com a mesma cara da tela de bloqueio:
# wallpaper e cores do desktop, desfocados, relógio grande e data em português.
# Rode como o seu usuário (SEM sudo na frente): ~/.config/hypr/scripts/personalizar-tela-login.sh
# O script pede a senha quando precisa. Vale a partir do próximo login.
# Pra desfazer: sudo cp /var/lib/noctalia-greeter/greeter.toml.antes-personalizar /var/lib/noctalia-greeter/greeter.toml
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
  echo "Rode sem sudo: o sync precisa falar com o Noctalia da sua sessão." >&2
  exit 1
fi

ARQ=/var/lib/noctalia-greeter/greeter.toml

# 1. Copia wallpaper, paleta, fonte e layout do monitor do Noctalia para o greeter.
#    Abre uma janela pedindo a senha de administrador.
echo ">> Sincronizando wallpaper e cores com o greeter (vai pedir a senha numa janela)..."
noctalia msg greeter-sync

# 2. Ajustes visuais do greeter (têm prioridade sobre o sync, e o sync nunca os sobrescreve)
echo ">> Gravando $ARQ (vai pedir a senha no terminal)..."
if sudo test -f "$ARQ" && ! sudo test -f "$ARQ.antes-personalizar"; then
  sudo cp -a "$ARQ" "$ARQ.antes-personalizar"
  echo "   backup do original: $ARQ.antes-personalizar"
fi

sudo tee "$ARQ" >/dev/null <<EOF
# Gerado por ~/.config/hypr/scripts/personalizar-tela-login.sh
# Backup do original: $ARQ.antes-personalizar

[session]
default = "Hyprland"

[user]
default = "$USER"                      # já abre direto no campo de senha

[appearance]
scheme = "Synced"                      # cores do wallpaper, vindas do sync
theme_mode = "dark"
hide_logo = true
scheme_selector_position = "hidden"
power_buttons_position = "bottom-right"

[appearance.wallpaper]                 # mesmo efeito da tela de bloqueio
blur = 0.65
tint = 0.35

[clock]
enabled = true
position = "above-panel"
time_format = "{:%H:%M}"
date_format = "%A, %d de %B"
time_font_size = 84
date_font_size = 18
EOF

sudo chmod 644 "$ARQ"
echo
echo "Pronto. A tela de login nova aparece no próximo login (saia da sessão ou reinicie)."
