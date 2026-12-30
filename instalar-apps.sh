#!/usr/bin/env bash
# Instala os aplicativos num Arch Linux ou CachyOS novo (lista decidida em 30/12/2026).
# Uso: ./instalar-apps.sh   (não rode com sudo; ele pede a senha quando precisa)
# Pode rodar mais de uma vez: o que já está instalado é pulado.
set -euo pipefail
cd "$(dirname "$0")"
[ "$EUID" -ne 0 ] || { echo "Rode sem sudo, com o seu usuário." >&2; exit 1; }
. "${OS_RELEASE:-/etc/os-release}"
PACMAN_CONF="${PACMAN_CONF:-/etc/pacman.conf}"   # as variáveis servem para testar

DIARIO=(hyprland noctalia noctalia-greeter alacritty konsole dolphin firefox)
FREQUENTE=(btop steam kcalc libreoffice-fresh libreoffice-fresh-pt-br mgba-qt flatpak)
PROJETOS=(base-devel git github-cli nodejs npm pnpm python python-playwright rustup postgresql
          ollama webkit2gtk-4.1 tesseract tesseract-data-eng dotnet-sdk fuse2)
OCASIONAL=(kate mpv bazaar)
# O que o visual e os scripts deste repositório usam
VISUAL=(awww slurp grim imagemagick wl-clipboard brightnessctl playerctl fish starship fzf bat eza
        zoxide fastfetch cava socat jq keyd power-profiles-daemon kvantum papirus-icon-theme breeze
        plasma-integration xsettingsd wofi libnotify python-pillow python-numpy ttf-jetbrains-mono
        ttf-jetbrains-mono-nerd noto-fonts noto-fonts-cjk noto-fonts-emoji inter-font adw-gtk-theme
        plymouth)
# O CachyOS já traz; num Arch mínimo é preciso pedir
SISTEMA=(xdg-desktop-portal-hyprland xdg-desktop-portal-kde polkit-kde-agent xorg-xwayland greetd
         pipewire pipewire-alsa pipewire-pulse wireplumber sof-firmware pavucontrol networkmanager
         bluez bluez-utils ufw openssh udisks2 rsync unzip unrar ark gwenview ffmpegthumbs man-db
         intel-ucode intel-media-driver vulkan-intel lib32-vulkan-intel pacman-contrib)
# Estão nos repositórios do CachyOS; no Arch vêm do AUR
EXTRAS=(waypaper wlogout grimblast-git faugus-launcher shelly phinger-cursors)

# Steam e lib32 precisam do repositório multilib, que vem desligado no Arch
if ! grep -q '^\[multilib\]' "$PACMAN_CONF"; then
    sudo cp "$PACMAN_CONF" "$PACMAN_CONF.antes-multilib"
    sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' "$PACMAN_CONF"
    grep -q '^\[multilib\]' "$PACMAN_CONF" || { echo "Não consegui ligar o multilib em $PACMAN_CONF." >&2; exit 1; }
fi

sudo pacman -Syu --needed "${DIARIO[@]}" "${FREQUENTE[@]}" "${PROJETOS[@]}" "${OCASIONAL[@]}" "${VISUAL[@]}" "${SISTEMA[@]}"
rustup default stable

if [ "$ID" = cachyos ]; then
    sudo pacman -S --needed "${EXTRAS[@]}" cachy-update paru
    AUR=(google-chrome)
else
    if ! command -v paru >/dev/null; then
        tmp=$(mktemp -d)
        git clone --depth 1 https://aur.archlinux.org/paru.git "$tmp/paru"
        (cd "$tmp/paru" && makepkg -si)
        rm -rf "$tmp"
    fi
    AUR=("${EXTRAS[@]}" arch-update google-chrome)
fi

# Um por vez: se um pacote do AUR falhar, os outros continuam
falhou=()
for p in "${AUR[@]}"; do paru -S --needed "$p" || falhou+=("$p"); done

# Base do vidro do Dolphin e do Kate (tema Nordic, de Eliver Lara, GPL-3). Não achado no AUR em 30/12/2026.
KV="${KVANTUM_DIR:-/usr/share/Kvantum}"
[ -d "$KV/Nordic-Darker" ] || { sudo mkdir -p "$KV" && sudo cp -r kvantum/Nordic-Darker "$KV/"; }

flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || falhou+=(flathub)
flatpak install -y flathub com.visualstudio.code || falhou+=("VS Code")
sudo systemctl enable --now bluetooth.service || falhou+=("serviço bluetooth")
command -v claude >/dev/null || [ -x "$HOME/.local/bin/claude" ] || curl -fsSL https://claude.ai/install.sh | bash || falhou+=("Claude Code")

[ ${#falhou[@]} -eq 0 ] || echo "Não instalou: ${falhou[*]}"
echo "Pronto. RetroArch, Football Manager 26 e Stardew Valley são instalados pela Steam."
