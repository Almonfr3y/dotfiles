#!/usr/bin/env bash
# Tema "noctalia" do GRUB: wallpaper atual (desfocado e escurecido) e as cores que o Noctalia
# tira dele. Assim boot (GRUB) → login (greeter) → desktop ficam iguais.
#
# Instalar (uma vez):  sudo ~/.config/hypr/scripts/tema-grub.sh --instalar
#     Cria a pasta do tema com ícones e fontes, passa a pasta para o seu usuário e regera o grub.cfg.
# Atualizar (sem sudo): ~/.config/hypr/scripts/tema-grub.sh [imagem]
#     Troca só fundo, cores e theme.txt. O wallpaper-mudou.sh chama isto a cada troca.
#     Não precisa de grub-mkconfig: o grub.cfg só aponta para o theme.txt, lido a cada boot.
# Erros da atualização automática: journalctl -t tema-grub
# Desfaz: sudo cp /etc/default/grub.antes-tema-noctalia /etc/default/grub && sudo grub-mkconfig -o /boot/grub/grub.cfg
set -euo pipefail

TEMA="${TEMA_GRUB_DIR:-/usr/share/grub/themes/noctalia}"   # a variável serve para testar em outra pasta
LARGURA=1920; ALTURA=1080              # resolução da tela do notebook
ITEM=44                                # altura de cada linha do menu (px)

# ---------------------------------------------------------------- instalação (root)
if [ "${1:-}" = "--instalar" ]; then
    [ "$EUID" -eq 0 ] || { echo "Rode com sudo: sudo $0 --instalar" >&2; exit 1; }
    USUARIO="${SUDO_USER:-$(id -nu "${PKEXEC_UID:?rode com sudo a partir do seu usuário}")}"
    TEMA=/usr/share/grub/themes/noctalia
    BASE=/usr/share/grub/themes/mono-arch      # ícones dos sistemas
    CACHYOS=/usr/share/grub/themes/cachyos     # logo do CachyOS (no mono-arch ela é a do Arch)
    FONTE=/usr/share/fonts/TTF/JetBrainsMono-Regular.ttf
    FONTE_NEGRITO=/usr/share/fonts/TTF/JetBrainsMono-Bold.ttf

    mkdir -p "$TEMA"
    # Fora do CachyOS estas pastas podem não existir: o menu funciona, só fica sem ícones
    if [ -d "$BASE/icons" ]; then cp -a "$BASE/icons" "$TEMA/"; fi
    if [ -f "$CACHYOS/icons/cachyos.png" ]; then install -D -m 644 "$CACHYOS/icons/cachyos.png" "$TEMA/icons/cachyos.png"; fi

    # Fontes no formato do GRUB (mesma família do terminal)
    grub-mkfont -s 20 -o "$TEMA/jetbrains_20.pf2" "$FONTE"
    grub-mkfont -s 16 -o "$TEMA/jetbrains_16.pf2" "$FONTE"
    grub-mkfont -s 28 -o "$TEMA/jetbrains_bold_28.pf2" "$FONTE_NEGRITO"

    # Só a pasta muda de dono (o conteúdo de icons/ continua do root)
    chown "$USUARIO": "$TEMA"
    runuser -u "$USUARIO" -- env HOME="$(getent passwd "$USUARIO" | cut -d: -f6)" \
        XDG_RUNTIME_DIR="/run/user/$(id -u "$USUARIO")" "$(realpath "$0")"

    # Aponta o GRUB para o tema (backup da config na primeira vez) e regera o grub.cfg
    [ -f /etc/default/grub.antes-tema-noctalia ] || cp /etc/default/grub /etc/default/grub.antes-tema-noctalia
    grep -q '^GRUB_THEME=' /etc/default/grub || echo "GRUB_THEME=" >> /etc/default/grub
    sed -i "s|^GRUB_THEME=.*|GRUB_THEME='$TEMA/theme.txt'|" /etc/default/grub
    grep -q '^GRUB_GFXMODE=' /etc/default/grub || echo "GRUB_GFXMODE=" >> /etc/default/grub
    sed -i "s|^GRUB_GFXMODE=.*|GRUB_GFXMODE=${LARGURA}x${ALTURA},auto|" /etc/default/grub
    grub-mkconfig -o /boot/grub/grub.cfg
    echo "Pronto. O tema aparece no próximo boot e acompanha o wallpaper."
    exit 0
fi

# ---------------------------------------------------------------- atualização (usuário)
[ -w "$TEMA" ] || { echo "Sem acesso a $TEMA. Rode uma vez: sudo $0 --instalar" >&2; exit 1; }

# Uma atualização por vez. A imagem é lida depois da trava: em trocas rápidas, a última vence.
exec 9>"${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/tema-grub.lock"
flock 9

# Imagem: argumento, o que o awww está mostrando ou o que está salvo no waypaper
IMG="${1:-$(awww query 2>/dev/null | sed -n 's/.*currently displaying: image: //p' | head -1 || true)}"
[ -n "$IMG" ] || IMG=$(sed -n 's/^wallpaper = //p' "$HOME/.config/waypaper/config.ini")
IMG="${IMG/#\~/$HOME}"
[ -f "$IMG" ] || { echo "Imagem não encontrada: $IMG" >&2; exit 1; }

# Mesmo wallpaper de antes (ex.: a cada login): nada a fazer
if grep -Fxqs "# Wallpaper: $IMG" "$TEMA/theme.txt" \
    && [ "$TEMA/theme.txt" -nt "$IMG" ] && [ "$TEMA/theme.txt" -nt "$0" ]; then
    exit 0
fi

# Gera tudo numa pasta temporária e só troca no fim: se algo falhar, o tema antigo fica inteiro
NOVO=$(mktemp -d "$TEMA/.novo.XXXXXX"); trap 'rm -rf "$NOVO"' EXIT

# 1. Cores (mesmo esquema do resto do desktop: m3-content, modo escuro)
cores=$(noctalia theme "$IMG" --dark --scheme m3-content 2>/dev/null)
cor() { python3 -I -c 'import json,sys; print(json.loads(sys.argv[1])[sys.argv[2]])' "$cores" "$1"; }
PRIMARIA=$(cor primary)
SOBRE_PRIMARIA=$(cor on_primary)
TEXTO=$(cor on_surface_variant)
FUNDO=$(cor surface)

# 2. Fundo: wallpaper cortado na resolução da tela, desfocado e escurecido (o texto fica legível)
magick "${IMG}[0]" -resize "${LARGURA}x${ALTURA}^" -gravity center -extent "${LARGURA}x${ALTURA}" \
    -blur 0x18 -fill "$FUNDO" -colorize 45% -strip "PNG24:$NOVO/background.png"

# 3. Destaque do item selecionado: pílula na cor primária, em 3 pedaços (esquerda, meio, direita)
#    para o GRUB esticar o meio sem deformar os cantos arredondados
raio=$((ITEM / 2))
magick -size "$((ITEM * 2))x$ITEM" xc:none -fill "$PRIMARIA" \
    -draw "roundrectangle 0,0 $((ITEM * 2 - 1)),$((ITEM - 1)) $raio,$raio" "$NOVO/pilula.png"
magick "$NOVO/pilula.png" -crop "${raio}x${ITEM}+0+0" +repage "PNG32:$NOVO/select_w.png"
magick "$NOVO/pilula.png" -crop "1x${ITEM}+${raio}+0" +repage "PNG32:$NOVO/select_c.png"
magick "$NOVO/pilula.png" -crop "${raio}x${ITEM}+$((ITEM * 2 - raio))+0" +repage "PNG32:$NOVO/select_e.png"

# 4. theme.txt
cat > "$NOVO/theme.txt" <<EOF
# Tema "noctalia" — gerado por ~/.config/hypr/scripts/tema-grub.sh (não editar à mão)
# Wallpaper: $IMG
title-text: ""
desktop-image: "background.png"
desktop-color: "$FUNDO"
terminal-font: "JetBrains Mono Regular 16"
terminal-left: "0"
terminal-top: "0"
terminal-width: "100%"
terminal-height: "100%"
terminal-border: "0"

+ label {
  left = 0
  top = 26%
  width = 100%
  align = "center"
  text = "Escolha o sistema"
  color = "$PRIMARIA"
  font = "JetBrains Mono Bold 28"
}

+ boot_menu {
  left = 25%
  top = 35%
  width = 50%
  height = 45%
  item_font = "JetBrains Mono Regular 20"
  item_color = "$TEXTO"
  selected_item_font = "JetBrains Mono Regular 20"
  selected_item_color = "$SOBRE_PRIMARIA"
  icon_width = 32
  icon_height = 32
  item_icon_space = 16
  item_height = $ITEM
  item_padding = 12
  item_spacing = 8
  selected_item_pixmap_style = "select_*.png"
  scrollbar = false
}

+ label {
  left = 0
  top = 84%
  width = 100%
  align = "center"
  id = "__timeout__"
  text = "Iniciando em %d s  ·  ↑↓ escolher  ·  Enter iniciar  ·  e editar"
  color = "$TEXTO"
  font = "JetBrains Mono Regular 16"
}
EOF

# 5. Troca os arquivos (theme.txt por último) e grava no disco
rm "$NOVO/pilula.png"
chmod 644 "$NOVO"/*
mv -f "$NOVO"/*.png "$TEMA/"
mv -f "$NOVO/theme.txt" "$TEMA/"
sync -f "$TEMA"
echo "Tema do GRUB atualizado com $(basename "$IMG")."
