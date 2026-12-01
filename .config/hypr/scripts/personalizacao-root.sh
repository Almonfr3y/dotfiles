#!/usr/bin/env bash
# Parte da personalização que precisa de sudo (rodar uma vez).
#  - instala cava (visualizador de áudio) e zoxide (cd inteligente)
#  - troca o tema da tela de boot (Plymouth) e regera o initramfs
# Para voltar o boot antigo: sudo plymouth-set-default-theme -R cachyos
set -euo pipefail

TEMA_BOOT="${1:-bgrt}"   # bgrt = logo do fabricante do notebook + spinner discreto

sudo pacman -S --needed --noconfirm cava zoxide
sudo plymouth-set-default-theme -R "$TEMA_BOOT"

echo
echo "Pronto. Tema de boot: $(plymouth-set-default-theme). Abra um terminal novo para usar o zoxide (z)."
