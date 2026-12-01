source /usr/share/cachyos-fish-config/cachyos-config.fish

# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end

# Prompt: Starship (config em ~/.config/starship.toml)
if status is-interactive; and type -q starship
    starship init fish | source
end

# --- Terminal turbinado ---
# ls/la/ll/lt já usam eza com ícones (vêm do cachyos-config.fish). As cores do eza, bat e fzf
# são geradas pelo Noctalia a partir do wallpaper (~/.config/eza, ~/.config/bat, ~/.config/fzf).
if status is-interactive
    # cat com realce de sintaxe (cat original continua em "command cat")
    alias cat='bat --paging=never --style=plain'

    # fzf: Ctrl+R busca no histórico, Ctrl+T busca arquivos, Alt+C entra em pastas
    if type -q fzf
        test -f ~/.config/fzf/themes/noctalia.fish; and source ~/.config/fzf/themes/noctalia.fish
        set -gx FZF_CTRL_T_OPTS "--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
        fzf --fish | source
    end

    # zoxide: "z projeto" pula para a pasta mais usada que combina; "zi" escolhe com fzf
    if type -q zoxide
        zoxide init fish | source
    end
end
