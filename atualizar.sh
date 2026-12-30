#!/usr/bin/env bash
# Copia as configs atuais de ~/.config para este repositório (sem os backups *.antes-*).
# Uso: ./atualizar.sh && git add -A && git commit -m "..." && git push
set -euo pipefail
cd "$(dirname "$0")"

ITENS=(hypr noctalia alacritty waypaper fastfetch cava fish/config.fish starship.toml
       wlogout dolphinrc Kvantum/kvantum.kvconfig gtk-3.0/settings.ini gtk-4.0/settings.ini)

for item in "${ITENS[@]}"; do
    mkdir -p ".config/$(dirname "$item")"
    rsync -a --delete --exclude '*.antes-*' "$HOME/.config/$item" ".config/$(dirname "$item")/"
done
# Perfil de energia conforme tomada/bateria
mkdir -p .local/bin .config/systemd/user
cp "$HOME/.local/bin/energia-auto.sh" .local/bin/
cp "$HOME/.config/systemd/user/energia-auto.service" .config/systemd/user/
# Firefox: só o estilo e as preferências escritas à mão (nunca o perfil, que tem senhas e histórico)
perfil=$(find "$HOME/.config/mozilla/firefox" "$HOME/.mozilla/firefox" -maxdepth 1 -name '*.default-release' 2>/dev/null | head -1 || true)
if [ -n "$perfil" ]; then
    mkdir -p firefox/chrome
    cp "$perfil/chrome/userChrome.css" "$perfil/chrome/userContent.css" firefox/chrome/
    cp "$perfil/user.js" firefox/
fi
echo "Configs copiadas para $(pwd)/.config"
