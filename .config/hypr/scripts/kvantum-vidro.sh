#!/usr/bin/env bash
# Gera o tema Kvantum "NoctaliaVidro": o Nordic-Darker (translúcido) pintado com as cores
# que o Noctalia tirou do wallpaper. Chamado por wallpaper-mudou.sh; pode rodar à mão.
# Só vale para janelas abertas depois. Mais/menos transparência: TRANSPARENCIA abaixo.
exec python3 -I - <<'PY'
import configparser, os, re

TRANSPARENCIA = 38   # % que se tira da opacidade do fundo da janela (0 = opaco)

casa = os.path.expanduser("~")
base = "/usr/share/Kvantum/Nordic-Darker/Nordic-Darker"
destino = f"{casa}/.config/Kvantum/NoctaliaVidro"

esquema = configparser.ConfigParser(strict=False, interpolation=None)
esquema.optionxform = str
esquema.read(f"{casa}/.local/share/color-schemes/noctalia.colors")

def rgb(secao, chave):
    return tuple(int(v) for v in esquema[f"Colors:{secao}"][chave].split(",")[:3])

def mistura(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))

def hexa(c):
    return "#%02x%02x%02x" % c

janela, visao = rgb("Window", "BackgroundNormal"), rgb("View", "BackgroundNormal")
botao, texto = rgb("Button", "BackgroundNormal"), rgb("Window", "ForegroundNormal")
destaque = rgb("Selection", "BackgroundNormal")
selecao = mistura(janela, destaque, 0.38)   # discreta, para o texto claro continuar legível

troca = {
    "#232831": janela, "#2e3440": visao, "#2f343f": visao, "#373b43": janela,
    "#3b4252": janela, "#3c4454": botao, "#434c5e": janela, "#4c566a": selecao,
    "#717e98": destaque, "#717d99": destaque, "#d8dee9": texto, "#c8c8ca": texto,
    "#d2d2d4": texto, "#c3c7d1": texto, "#646464": destaque, "#131621": visao,
}
troca = {k: hexa(v) for k, v in troca.items()}

def pintar(conteudo):
    return re.sub(r"#[0-9a-fA-F]{6}", lambda m: troca.get(m[0].lower(), m[0]), conteudo)

os.makedirs(destino, exist_ok=True)
for ext in ("svg", "kvconfig"):
    with open(f"{base}.{ext}") as f:
        conteudo = pintar(f.read())
    if ext == "kvconfig":
        conteudo = re.sub(r"(?m)^reduce_window_opacity=.*", f"reduce_window_opacity={TRANSPARENCIA}", conteudo)
        conteudo = re.sub(r"(?m)^comment=.*", "comment=Nordic-Darker com as cores do Noctalia (kvantum-vidro.sh)", conteudo)
    with open(f"{destino}/NoctaliaVidro.{ext}", "w") as f:
        f.write(conteudo)
PY
