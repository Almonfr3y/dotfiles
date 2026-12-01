#!/usr/bin/env bash
# Copia wallpaper + cores do desktop para a tela de login (Noctalia Greeter).
# Chamado por wallpaper-mudou.sh; também dá pra rodar à mão: sincronizar-tela-login.sh [imagem]
#
# Por que não basta "noctalia msg greeter-sync": com [wallpaper] enabled = false no Noctalia
# (o fundo é do awww), o sync dele manda só as cores e pula a imagem. Então:
#  1. o Noctalia prepara e aplica as cores (staging em /run/user/<uid>/noctalia-greeter-sync);
#  2. este script acrescenta a imagem nesse staging e aplica de novo pelo mesmo helper.
# Sem senha graças à regra polkit de liberar-sync-login.sh.
set -euo pipefail

img="${1:-$(awww query 2>/dev/null | sed -n 's/.*currently displaying: image: //p' | head -1)}"
[ -f "$img" ] || { echo "imagem não encontrada: $img" >&2; exit 1; }

STAGING="/run/user/$(id -u)/noctalia-greeter-sync"
DESTINO=/var/lib/noctalia-greeter
HELPER=/usr/bin/noctalia-greeter-apply-appearance

# 1. Cores: o Noctalia gera o sync.toml no staging e aplica
antes=$(stat -c %Y "$STAGING/sync.toml" 2>/dev/null || echo 0)
noctalia msg greeter-sync >/dev/null
for _ in $(seq 50); do   # espera até 10s o sync.toml novo e o helper do Noctalia terminar
    agora=$(stat -c %Y "$STAGING/sync.toml" 2>/dev/null || echo 0)
    [ "$agora" -gt "$antes" ] && ! pgrep -f "$HELPER" >/dev/null && break
    sleep 0.2
done
[ -f "$STAGING/sync.toml" ] || { echo "o Noctalia não gerou $STAGING/sync.toml" >&2; exit 1; }

# 2. Imagem: wallpaper.<ext> no staging + [appearance.wallpaper] apontando pro destino final
ext=$(printf '%s' "${img##*.}" | tr 'A-Z' 'a-z' | tr -cd 'a-z0-9')
rm -f "$STAGING"/wallpaper "$STAGING"/wallpaper.* "$STAGING"/wallpaper-*
install -m 600 "$img" "$STAGING/wallpaper.$ext"

python3 -I - "$STAGING/sync.toml" "$DESTINO/wallpaper.$ext" <<'PY'
import re, sys
arq, caminho = sys.argv[1], sys.argv[2]
texto = open(arq).read()
# tira um [appearance.wallpaper] de uma rodada anterior (vai até a próxima seção)
texto = re.sub(r'\n[ \t]*\[appearance\.wallpaper\][^\[]*', '\n', texto)
texto = texto.rstrip() + f'\n\n[appearance.wallpaper]\npath = "{caminho}"\nfill_mode = "crop"\n'
open(arq, "w").write(texto)
PY
chmod 600 "$STAGING/sync.toml"

pkexec "$HELPER" --sync "$STAGING"
