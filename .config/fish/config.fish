# No CachyOS usa a config da distro; em outras (Arch), o essencial dela fica aqui
if test -f /usr/share/cachyos-fish-config/cachyos-config.fish
    source /usr/share/cachyos-fish-config/cachyos-config.fish
else
    fish_add_path ~/.local/bin ~/.cargo/bin
    function fish_greeting
        fastfetch
    end
    set -gx MANROFFOPT -c
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
    alias ls='eza -al --color=always --group-directories-first --icons=always'
    alias la='eza -a --color=always --group-directories-first --icons=always'
    alias ll='eza -l --color=always --group-directories-first --icons=always'
    alias lt='eza -aT --color=always --group-directories-first --icons=always'
    alias ..='cd ..'
    alias ...='cd ../..'
    alias grep='grep --color=auto'
    alias grubup='sudo grub-mkconfig -o /boot/grub/grub.cfg'
    alias update='sudo pacman -Syu'
    alias jctl='journalctl -p 3 -xb'
    # !! repete o último comando e !$ o último argumento
    function __history_previous_command
        switch (commandline -t)
            case "!"
                commandline -t $history[1]
                commandline -f repaint
            case "*"
                commandline -i !
        end
    end
    function __history_previous_command_arguments
        switch (commandline -t)
            case "!"
                commandline -t ""
                commandline -f history-token-search-backward
            case "*"
                commandline -i '$'
        end
    end
    bind ! __history_previous_command
    bind '$' __history_previous_command_arguments
end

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
# ls/la/ll/lt já usam eza com ícones (vêm do bloco acima). As cores do eza, bat e fzf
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
