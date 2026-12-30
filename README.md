# dotfiles

Meu desktop **Hyprland** no Arch Linux e no CachyOS, com a config em Lua (`hyprland.lua`) e o shell [Noctalia](https://github.com/noctalia-dev).
Tudo muda de cor junto com o wallpaper: as bordas das janelas, a barra, o terminal, o prompt, o fastfetch, o Firefox, a tela de login e até o menu do GRUB.

O visual é inspirado no **Frutiger Aero**: vidro com blur na barra, no Dolphin, no Kate e no Firefox, reflexo nos botões do menu de desligar e pastas do Windows 7 pintadas na cor do wallpaper.

## O que tem aqui

| Pasta | O que é |
|---|---|
| `.config/hypr/hyprland.lua` | Config do Hyprland: visual (blur, sombras, borda em gradiente girando), animações, atalhos e regras de janela |
| `.config/hypr/scripts/` | Scripts de troca de wallpaper, lista de atalhos, conta-gotas, cores do Firefox, posição dos monitores, tela de login e tema do GRUB |
| `.config/noctalia/` | Barra, tela de bloqueio, ociosidade e templates de cores |
| `.config/alacritty/` | Terminal (JetBrainsMono Nerd Font, transparência) |
| `.config/waypaper/` | Seletor de wallpaper. Chama `wallpaper-mudou.sh` a cada troca |
| `.config/wlogout/` | Menu de desligar, com reflexo de vidro |
| `.config/Kvantum/`, `.config/dolphinrc`, `.config/gtk-*/` | Estilo dos apps KDE e GTK. O tema `NoctaliaVidro` é gerado por `kvantum-vidro.sh` |
| `firefox/` | Abas e barra de endereço em vidro (`userChrome.css`) e preferências (`user.js`) |
| `instalar-apps.sh` | Instala os aplicativos num Arch Linux ou CachyOS novo |
| `kvantum/` | Tema Nordic-Darker (de Eliver Lara, GPL-3.0), base do estilo de vidro |
| `.local/bin/energia-auto.sh` | Perfil de energia e brilho conforme tomada ou bateria (serviço `energia-auto`) |
| `instalar-visual.sh` | Prepara ícones, estilo Kvantum e Firefox numa instalação nova |
| `.config/fish/`, `.config/starship.toml` | Shell e prompt |
| `.config/fastfetch/`, `.config/cava/` | Fastfetch e visualizador de áudio |

Os arquivos `hypr/noctalia.lua`, `alacritty/themes/noctalia.toml`, `cava/themes/noctalia` e `fastfetch/config.jsonc` são **gerados automaticamente** a partir do wallpaper. Eles estão aqui só para a config carregar numa instalação nova.

## Principais atalhos (SUPER = tecla Windows)

| Atalho | Ação |
|---|---|
| `SUPER + Q` / `E` / `F` | Terminal / arquivos / Firefox |
| `SUPER + R` | Launcher |
| `SUPER + W` | Escolher wallpaper |
| `SUPER + /` | Lista de todos os atalhos |
| `SUPER + Escape` ou `ALT + F4` | Menu de desligar |
| `SUPER + '` | Terminal suspenso |
| `SUPER + SHIFT + D` | Posição dos monitores |
| `SUPER + SHIFT + S` | Captura de área |
| `SUPER + SHIFT + X` | Conta-gotas |
| `SUPER + SHIFT + V` | Histórico do clipboard |

## Dependências

`hyprland`, `noctalia`, `awww`, `waypaper`, `alacritty`, `wlogout`, `grimblast`, `slurp`, `grim`, `imagemagick`, `wl-clipboard`, `brightnessctl`, `playerctl`, `fish`, `starship`, `fzf`, `bat`, `eza`, `zoxide`, `fastfetch`, `cava`, `socat`, `phinger-cursors`, `kvantum`, `kvantum-theme-nordic-git`, `python-pillow`, `python-numpy`, `ttf-jetbrains-mono-nerd`.

## Instalar

```sh
git clone https://github.com/Almonfr3y/dotfiles.git ~/dotfiles
~/dotfiles/instalar-apps.sh
cp -r ~/dotfiles/.config/. ~/.config/
mkdir -p ~/.local/bin && cp ~/dotfiles/.local/bin/* ~/.local/bin/
systemctl --user enable --now energia-auto.service
~/dotfiles/instalar-visual.sh
```

Os ícones não estão no repositório. Antes do `instalar-visual.sh`, baixe o tema [Win2-7 / Windows Se7en](https://www.gnome-look.org/content/show.php/Win2-7+Pack?content=113264) e extraia em `~/.local/share/icons/Windows-7`. Sem ele, o script pula os ícones e faz o resto.

Cor das pastas:

```sh
~/.config/hypr/scripts/pastas-cor.sh '#3aa0ff'   # cor escolhida, até trocar o wallpaper
~/.config/hypr/scripts/pastas-cor.sh --amarelo   # volta ao amarelo original
~/.config/hypr/scripts/pastas-cor.sh --ligar     # volta a seguir o wallpaper
```

Os scripts `instalar-tela-login.sh`, `liberar-sync-login.sh`, `personalizacao-root.sh` e `logo-boot.sh` (troca a logo da tela de boot pela imagem `.config/hypr/logo-boot.png`) mexem no sistema e precisam de `sudo`. Leia cada um antes de rodar.

## Atualizar este repositório

```sh
./atualizar.sh && git add -A && git commit -m "..." && git push
```
