# Mason / Neovim binaries
fish_add_path $HOME/.local/share/nvim/mason/bin

if status is-interactive
    # Starship custom prompt
    command -v starship &>/dev/null && starship init fish | source

    # Direnv + Zoxide
    command -v direnv &>/dev/null && direnv hook fish | source
    command -v zoxide &>/dev/null && zoxide init fish --cmd cd | source

    # Better ls
    command -v eza &>/dev/null && alias ls='eza --icons --group-directories-first -1'

    # Abbrs
    abbr lg lazygit
    abbr gd 'git diff'
    abbr ga 'git add .'
    abbr gc 'git commit -am'
    abbr gl 'git log'
    abbr gs 'git status'
    abbr gst 'git stash'
    abbr gsp 'git stash pop'
    abbr gp 'git push'
    abbr gpl 'git pull'
    abbr gsw 'git switch'
    abbr gsm 'git switch main'
    abbr gb 'git branch'
    abbr gbd 'git branch -d'
    abbr gco 'git checkout'
    abbr gsh 'git show'

    abbr l ls
    abbr ll 'ls -l'
    abbr la 'ls -a'
    abbr lla 'ls -la'

    abbr update 'sudo pacman -Syu'
    abbr ins 'sudo pacman -S'
    abbr remove 'sudo pacman -Rns'

    # Custom colours
    command cat ~/.local/state/caelestia/sequences.txt 2>/dev/null

    # For jumping between prompts in foot terminal
    function mark_prompt_start --on-event fish_prompt
        echo -en "\e]133;A\e\\"
    end

    # Custom fish config
    set -q XDG_CONFIG_HOME && set -l cConf $XDG_CONFIG_HOME/caelestia || set -l cConf $HOME/.config/caelestia
    source $cConf/user-config.fish 2>/dev/null

    # Better cat with bat
    if command -q bat
        alias cat='bat'
        alias catn='bat --style=plain'
        alias catnp='bat --style=plain --paging=never'
    end

    alias nv='nvim'
    alias ya='yazi'
    alias pdf='xdg-open'
    alias py='python3'

    alias arduino-upload='/opt/tools-arduino/arduino-upload'
    alias attiny-upload='/opt/tools-arduino/attiny-upload'
    alias esp-upload='/opt/tools-arduino/esp-upload'
    alias ardu-ports='/opt/tools-arduino/arduino-ports'
    alias ardu-serial='/opt/tools-arduino/arduino-monitor'
    alias pdfx='/opt/pdfx/pdfx'
    alias mensaje='/opt/mensajeria/chat_lan.py'

    # FZF: Ctrl+T para archivos; conservar Ctrl+R como historial nativo
    if command -q fzf
        fzf --fish | FZF_CTRL_R_COMMAND= FZF_ALT_C_COMMAND= source
        bind \cr history-pager
    end

    if test -f "$HOME/.config/nvidia/agent.env"
        set -l line (grep '^NVIDIA_API_KEY=' "$HOME/.config/nvidia/agent.env" | head -n 1)
        set -gx NVIDIA_API_KEY (string trim -c "'\"" (string replace 'NVIDIA_API_KEY=' '' $line))
    end
end
