#!/usr/bin/env bash
# Prepara o que não é só copiar arquivo: caminhos, estilo Kvantum, ícones e Firefox.
# Rode depois de copiar .config/ para ~/.config/. Pode rodar mais de uma vez.
set -euo pipefail
cd "$(dirname "$0")"
C="$HOME/.config"

# Arquivos que só aceitam caminho absoluto
sed -i "s|/home/miguel/|$HOME/|g" "$C/wlogout/style.css" "$C/waypaper/config.ini"

# Vidro do Dolphin/Kate (precisa das cores que o Noctalia gera do wallpaper)
kwriteconfig6 --notify --file kdeglobals --group KDE --key widgetStyle kvantum
if [ -f "$HOME/.local/share/color-schemes/noctalia.colors" ]; then
    "$C/hypr/scripts/kvantum-vidro.sh"
else
    echo "Sem cores do Noctalia ainda: escolha um wallpaper (SUPER + W) para gerar o tema de vidro."
fi

# Ícones do Windows 7
T="$HOME/.local/share/icons/Windows-7"
if [ -f "$T/index.theme" ]; then
    # O KDE não reconhece os contextos "Filesystems"/"Mimetypes" e ignoraria essas pastas
    sed -i 's/^Context=Filesystems/Context=Places/; s/^Context=Mimetypes/Context=MimeTypes/
            s/^Inherits=.*/Inherits=Papirus-Dark,breeze-dark,hicolor/' "$T/index.theme"
    # Pastas que o tema não tem usam a pasta comum do Windows 7, em vez da do Papirus
    cores='blue|red|green|grey|black|brown|cyan|teal|orange|pink|violet|yellow|white|magenta|indigo|nordic|adwaita|breeze|yaru|carmine|palebrown|paleorange|darkcyan|bluegrey|deeporange|cat'
    for f in /usr/share/icons/Papirus-Dark/48x48/places/folder[-_]*.svg; do
        n=$(basename "$f" .svg)
        [[ "$n" =~ ^folder-($cores)(-|$) ]] && continue
        for d in filesystems filesystems/16; do
            [ -e "$T/$d/$n.png" ] || ln -sf folder.png "$T/$d/$n.png"
        done
    done
    "$C/hypr/scripts/pastas-cor.sh" --ligar
else
    echo "Ícones: extraia o tema em $T e rode de novo (veja o README)."
fi

# Firefox: estilo e preferências no perfil padrão. Vale ao reiniciar o Firefox.
perfil=$(find "$C/mozilla/firefox" "$HOME/.mozilla/firefox" -maxdepth 1 -name '*.default-release' 2>/dev/null | head -1 || true)
if [ -n "$perfil" ]; then
    mkdir -p "$perfil/chrome"
    for a in user.js chrome/userChrome.css chrome/userContent.css; do
        if [ -f "$perfil/$a" ] && ! cmp -s "firefox/$a" "$perfil/$a"; then cp "$perfil/$a" "$perfil/$a.antes"; fi
        cp "firefox/$a" "$perfil/$a"
    done
fi
echo "Pronto. Reabra o Dolphin e o Firefox."
