if status is-interactive # Commands to run in interactive sessions can go here
    set -x PATH $HOME/.local/bin:/opt/flutter/bin:/opt/raddbg:/opt/lua_ls/bin:$PATH 
    set -x CC "/usr/bin/gcc"
    set -x CXX "/usr/bin/g++"
    set -x CMAKE_EXPORT_COMPILE_COMMANDS "ON"
    set -x EDITOR nvim
    set -x SAM_CLI_TELEMETRY 0
    set -x SSH_AUTH_SOCK "$XDG_RUNTIME_DIR/ssh-agent.socket"
    set -e DEBUGINFOD_URLS

    # source "$HOME/Stash/github/google-cloud-sdk/path.fish.inc"

    if test -z "$XDG_CURRENT_DESKTOP"
    	alias logout "bspc quit"
    else if [ "$XDG_CURRENT_DESKTOP" = "KDE" ]
    	alias logout "qdbus org.kde.ksmserver /KSMServer logout 0 0 0"
    else if [ $XDG_CURRENT_DESKTOP = "QTILE" ]
    	alias logout "qtile cmd-obj -o cmd -f shutdown"
    else if [ $XDG_CURRENT_DESKTOP = "sway" ]
    	alias logout "sway exit"
    else if [ $XDG_CURRENT_DESKTOP = "GNOME" ]
    	alias logout "gnome-session-quit --no-prompt --logout"
    else if [ $XDG_CURRENT_DESKTOP = "umbriel" ]
    	alias logout "umbriel msg session-quit skip-confirmation"
    else if [ $XDG_CURRENT_DESKTOP = "Hyprland" ]
    	alias logout "hyprctl dispatch 'hl.dsp.exit()'"
    end


    alias poweroff="systemctl poweroff"
    alias reboot "systemctl reboot"
    alias vim nvim 
    alias ssh 'TERM=tmux-256color command ssh'
    alias config='git --git-dir=$HOME/Projects/dotfiles_bare_git --work-tree=$HOME/.config'
    alias icat 'feh -F'
    alias top 'htop'
    alias cat 'cat -v'
    alias apg 'command apg -t -MSNCl -m 8'
    alias startx 'ssh-agent startx; exit'
    alias l 'ls'
    alias neofetch 'fastfetch'

    fzf --fish | source
    # eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv fish)"
    starship init fish | source
    nvm use latest --silent
    source "$HOME/.cargo/env.fish"

    # alt + backspace inside double quotes does not remove opening double quotes
    bind \e\x7f backward-kill-word
    bind ctrl-e accept-autosuggestion

    function multicd
      echo cd (string repeat -n (math (string length -- $argv[1]) - 1) ../)
    end
    function fish_greeting
      config status -s
    end

    abbr --add dotdot --regex '^\.\.+$' --function multicd
end
