#!/usr/bin/env bash
# Pastas do Windows 7 na cor do wallpaper: gera o tema de ícones "Windows-7-Noctalia", que tem só
# as pastas repintadas e herda o resto do Windows-7 (que não é alterado).
# Chamado por wallpaper-mudou.sh.
#   pastas-cor.sh             usa a cor atual do Noctalia
#   pastas-cor.sh '#3aa0ff'   usa uma cor escolhida (até a próxima troca de wallpaper)
#   pastas-cor.sh --amarelo   volta às pastas amarelas; pastas-cor.sh --ligar religa as coloridas
set -euo pipefail

usar_tema() {
    kwriteconfig6 --notify --file kdeglobals --group Icons --key Theme "$1"
    gsettings set org.gnome.desktop.interface icon-theme "$1"
    # Numa instalação nova alguns destes arquivos ainda não existem: ajusta só os que houver
    local f
    for f in ~/.config/gtk-3.0/settings.ini ~/.config/gtk-4.0/settings.ini ~/.gtkrc-2.0; do
        if [ -f "$f" ]; then sed -i -E "s/^(gtk-icon-theme-name=\"?)[^\"]*/\1$1/" "$f"; fi
    done
    f=~/.config/xsettingsd/xsettingsd.conf
    if [ -f "$f" ]; then sed -i -E "s/^(Net\/IconThemeName \")[^\"]*/\1$1/" "$f"; fi
}

case "${1:-}" in
    --amarelo) usar_tema Windows-7; exit ;;
    --ligar)   usar_tema Windows-7-Noctalia; shift ;;
esac

python3 -I - "${1:-}" <<'PY'
import os, re, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

casa = Path.home()
origem = casa / ".local/share/icons/Windows-7"
destino = casa / ".local/share/icons/Windows-7-Noctalia"
PASTAS = ["filesystems", "filesystems/16", "mimetypes", "mimetypes/16",
          "actions", "actions/16", "actions/25", "actions/32", "actions/48"]
NOMES = re.compile(r"^(folder|user-home|gnome-fs-home|gnome-fs-directory|stock_folder|application-x-gnome-saved)")

cor = sys.argv[1]
if not cor:
    tema = (casa / ".config/hypr/noctalia.lua").read_text()
    cor = re.search(r'local primary = "rgb\(([0-9a-fA-F]{6})', tema)[1]
cor = cor.lstrip("#")
if not re.fullmatch(r"[0-9a-fA-F]{6}", cor):
    sys.exit(f"cor inválida: {cor}")

def para_hsv(rgb):
    mx, mn = rgb.max(-1), rgb.min(-1)
    d = mx - mn
    dd = np.where(d == 0, 1, d)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    h = np.where(mx == r, ((g - b) / dd) % 6, np.where(mx == g, (b - r) / dd + 2, (r - g) / dd + 4)) * 60
    return h, np.where(mx == 0, 0, d / np.where(mx == 0, 1, mx)), mx

def para_rgb(h, s, v):
    k = (np.stack([np.full_like(h, 5), np.full_like(h, 3), np.full_like(h, 1)], -1) + h[..., None] / 60) % 6
    return v[..., None] * (1 - s[..., None] * np.clip(np.minimum(k, 4 - k), 0, 1))

alvo = np.array([[int(cor[i:i + 2], 16) / 255 for i in (0, 2, 4)]])
matiz, sat, _ = (float(x[0]) for x in para_hsv(alvo))
# As cores do Noctalia são pálidas: garante um mínimo de saturação, sem ficar neon (um cinza de verdade continua cinza)
sat_alvo = sat if sat < 0.08 else min(0.58, max(0.42, sat * 1.05))
SAT_DO_AMARELO = 0.45    # saturação média da pasta original

def rampa(x, a, b):
    return np.clip((x - a) / (b - a), 0, 1)

def pintar(img):
    a = np.asarray(img.convert("RGBA"), dtype=float) / 255
    h, s, v = para_hsv(a[..., :3])
    # peso 1 no amarelo da pasta; 0 no azul, na pele e nos cinzas
    peso = rampa(h, 34, 41) * (1 - rampa(h, 64, 72)) * rampa(s, 0.04, 0.12)
    # Enfeites amarelos (estrela, cadeado, aviso, escudo) são bem mais saturados que a pasta: onde há
    # uma mancha deles, a região inteira fica com a cor original.
    if img.width >= 32:
        vivo = Image.fromarray(((s > 0.67) & (h > 25) & (h < 64) & (a[..., 3] > 0.5)).astype("uint8") * 255)
        mancha = np.asarray(vivo.filter(ImageFilter.GaussianBlur(img.width / 40)), dtype=float) / 255
        peso = peso * (1 - rampa(mancha, 0.12, 0.30))
    nova = para_rgb(np.full_like(h, matiz), np.clip(s * sat_alvo / SAT_DO_AMARELO, 0, 0.80), v * 0.95)
    rgb = a[..., :3] * (1 - peso[..., None]) + nova * peso[..., None]
    return Image.fromarray((np.dstack([rgb, a[..., 3]]) * 255).round().astype("uint8"), "RGBA")

# index.theme: as mesmas seções do Windows-7, só para as pastas usadas aqui
secoes = re.split(r"(?m)^(?=\[)", (origem / "index.theme").read_text())
usadas = [p for p in PASTAS if any(x.startswith(f"[{p}]") for x in secoes)]
indice = ("[Icon Theme]\nName=Windows-7-Noctalia\nComment=Pastas do Windows 7 na cor do wallpaper (pastas-cor.sh)\n"
          "Inherits=Windows-7,Papirus-Dark,breeze-dark,hicolor\n"
          f"Directories={','.join(usadas)}\n\n" + "".join(x for x in secoes if any(x.startswith(f"[{p}]") for p in usadas)))
destino.mkdir(parents=True, exist_ok=True)
(destino / "index.theme").write_text(indice)

total = 0
for pasta in usadas:
    (destino / pasta).mkdir(parents=True, exist_ok=True)
    prontas = {}
    for arq in sorted((origem / pasta).glob("*.png")):
        real = arq.resolve()
        if not real.is_file() or not NOMES.match(real.name):
            continue
        saida = destino / pasta / arq.name
        temp = saida.with_name(f".{saida.name}.tmp")
        temp.unlink(missing_ok=True)
        if real in prontas:
            temp.symlink_to(prontas[real])
        else:
            pintar(Image.open(real)).save(temp, "PNG")
            prontas[real] = saida.name
        os.replace(temp, saida)      # troca atômica: nenhum app lê um ícone pela metade
        total += 1
for p in [destino / u for u in usadas] + [destino]:
    os.utime(p)
print(f"{total} ícones de pasta na cor #{cor}")
PY

# Avisa os apps abertos para recarregar os ícones
rm -f ~/.cache/icon-cache.kcache
for grupo in 0 1 2 3 4 5; do
    dbus-send --session --type=signal /KIconLoader org.kde.KIconLoader.iconChanged int32:$grupo || true
done
