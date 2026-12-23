# dotfiles

Meu desktop **Hyprland** no CachyOS, com a config em Lua (`hyprland.lua`) e o shell [Noctalia](https://github.com/noctalia-dev).
Tudo muda de cor junto com o wallpaper: as bordas das janelas, a barra, o terminal, o prompt, o fastfetch, o Firefox, a tela de login e até o menu do GRUB.

## O que tem aqui

| Pasta | O que é |
|---|---|
| `.config/hypr/hyprland.lua` | Config do Hyprland: visual (blur, sombras, borda em gradiente girando), animações, atalhos e regras de janela |
| `.config/hypr/scripts/` | Scripts de troca de wallpaper, lista de atalhos, conta-gotas, cores do Firefox, posição dos monitores, tela de login e tema do GRUB |
| `.config/noctalia/` | Barra, tela de bloqueio, ociosidade e templates de cores |
| `.config/alacritty/` | Terminal (JetBrainsMono Nerd Font, transparência) |
| `.config/waypaper/` | Seletor de wallpaper. Chama `wallpaper-mudou.sh` a cada troca |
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

`hyprland`, `noctalia`, `awww`, `waypaper`, `alacritty`, `wlogout`, `grimblast`, `slurp`, `grim`, `imagemagick`, `wl-clipboard`, `brightnessctl`, `playerctl`, `fish`, `starship`, `fzf`, `bat`, `eza`, `zoxide`, `fastfetch`, `cava`, `socat`, `phinger-cursors`, `ttf-jetbrains-mono-nerd`.

## Instalar

```sh
git clone https://github.com/Almonfr3y/dotfiles.git ~/dotfiles
cp -r ~/dotfiles/.config/. ~/.config/
```

Os scripts `instalar-tela-login.sh`, `liberar-sync-login.sh`, `personalizacao-root.sh` e `logo-boot.sh` (troca a logo da tela de boot pela imagem `.config/hypr/logo-boot.png`) mexem no sistema e precisam de `sudo`. Leia cada um antes de rodar.

## Atualizar este repositório

```sh
./atualizar.sh && git add -A && git commit -m "..." && git push
```
