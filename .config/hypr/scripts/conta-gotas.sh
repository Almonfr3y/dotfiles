#!/usr/bin/env bash
# Conta-gotas: clique num ponto da tela e a cor (#rrggbb) vai pro clipboard.
# Usa grim + slurp + ImageMagick (não precisa do hyprpicker).

ponto=$(slurp -p -b 00000000) || exit 0   # Esc cancela
cor=$(grim -g "$ponto" -t ppm - | magick - -format '#%[hex:p{0,0}]' info: | cut -c1-7 | tr 'A-F' 'a-f')

[ -n "$cor" ] || { notify-send "Conta-gotas" "Não consegui ler a cor"; exit 1; }
printf '%s' "$cor" | wl-copy
notify-send "Conta-gotas" "$cor copiado"
