#!/usr/bin/env bash
# Troca a logo do Arch (embaixo da logo da Samsung, na tela de boot) por uma imagem sua.
# Cria o tema Plymouth "bgrt-logo": cópia do bgrt (logo do fabricante + spinner) com outra watermark.
# Não mexe nos arquivos do pacote plymouth, então atualizações não trazem a logo do Arch de volta.
#
# Uso:    sudo ~/.config/hypr/scripts/logo-boot.sh [imagem.png]
# Desfaz: sudo plymouth-set-default-theme -R bgrt
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Rode com sudo: sudo $0 [imagem.png]" >&2
  exit 1
fi

CASA=$(getent passwd "${SUDO_USER:-root}" | cut -d: -f6)
IMG="${1:-$CASA/.config/hypr/logo-boot.png}"   # a imagem original fica junto da config (e no repositório de dotfiles)
ALTURA=100   # px; a logo do Arch tem 86. Aparece em tamanho real (sem escala).

ORIGEM=/usr/share/plymouth/themes/bgrt
SPINNER=/usr/share/plymouth/themes/spinner
TEMA=/usr/share/plymouth/themes/bgrt-logo

[ -f "$IMG" ] || { echo "Imagem não encontrada: $IMG" >&2; exit 1; }

# 1. Pasta do tema: animação do spinner + a sua watermark (recortada e reduzida)
mkdir -p "$TEMA"
cp -a "$SPINNER"/*.png "$TEMA"/
magick "$IMG" -trim +repage -resize "x$ALTURA" -strip "PNG32:$TEMA/watermark.png"

# 2. Arquivo do tema: igual ao bgrt, mas lendo as imagens da pasta nova
sed -e "s|^ImageDir=.*|ImageDir=$TEMA|" \
    -e "s|^Name=BGRT$|Name=BGRT com logo própria|" \
    -e "s|^Description=.*|Description=bgrt com watermark própria (gerado por logo-boot.sh)|" \
    "$ORIGEM/bgrt.plymouth" > "$TEMA/bgrt-logo.plymouth"

# 3. Ativa e regera o initramfs (o Plymouth roda de dentro dele)
plymouth-set-default-theme -R bgrt-logo

echo
echo "Pronto. Tema de boot: $(plymouth-set-default-theme). A logo nova aparece no próximo boot."
