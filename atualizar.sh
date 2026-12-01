#!/usr/bin/env bash
# Copia as configs atuais de ~/.config para este repositório (sem os backups *.antes-*).
# Uso: ./atualizar.sh && git add -A && git commit -m "..." && git push
set -euo pipefail
cd "$(dirname "$0")"

ITENS=(hypr noctalia alacritty waypaper fastfetch cava fish/config.fish starship.toml)

for item in "${ITENS[@]}"; do
    mkdir -p ".config/$(dirname "$item")"
    rsync -a --delete --exclude '*.antes-*' "$HOME/.config/$item" ".config/$(dirname "$item")/"
done
echo "Configs copiadas para $(pwd)/.config"
