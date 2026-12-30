#!/usr/bin/env bash
# Reinstala os aplicativos num CachyOS novo (lista decidida em 30/12/2026).
# Uso: ./instalar-apps.sh   (não rode com sudo; ele pede a senha quando precisa)
set -euo pipefail

DIARIO=(hyprland noctalia noctalia-greeter alacritty konsole dolphin firefox)
FREQUENTE=(cachy-update btop steam kcalc libreoffice-fresh libreoffice-fresh-pt-br mgba-qt flatpak)
PROJETOS=(base-devel git github-cli nodejs npm pnpm python python-playwright rustup postgresql
          ollama webkit2gtk-4.1 tesseract tesseract-data-eng dotnet-sdk)
OCASIONAL=(kate mpv faugus-launcher bazaar shelly)
# O que o visual e os scripts deste repositório usam
VISUAL=(awww waypaper wlogout grimblast-git slurp grim imagemagick wl-clipboard brightnessctl playerctl
        fish starship fzf bat eza zoxide fastfetch cava socat keyd power-profiles-daemon
        kvantum kvantum-theme-nordic-git papirus-icon-theme python-pillow python-numpy ttf-jetbrains-mono-nerd)

sudo pacman -Syu --needed "${DIARIO[@]}" "${FREQUENTE[@]}" "${PROJETOS[@]}" "${OCASIONAL[@]}" "${VISUAL[@]}" paru
paru -S --needed google-chrome
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install -y flathub com.visualstudio.code
rustup default stable
command -v claude >/dev/null || curl -fsSL https://claude.ai/install.sh | bash

echo "Pronto. O RetroArch, o Football Manager 26 e o Stardew Valley são instalados pela Steam."
