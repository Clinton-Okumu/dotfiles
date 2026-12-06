# ========================
# Prompt
# ========================
eval "$(starship init zsh)"

# ========================
# History settings
# ========================
HISTFILE=~/.history
HISTSIZE=10000
SAVEHIST=50000
setopt inc_append_history

# ========================
# Zsh completion system
# ========================
# Include custom function & completion directories
[[ -d ~/.zfunc ]] && fpath=(~/.zfunc $fpath)

autoload -Uz compinit
# Cache compinit: check once per day instead of re-scanning all completion directories
ZCOMPDUMP="${ZDOTDIR:-$HOME}/.zcompdump"
if [[ -s "$ZCOMPDUMP" && $(date +"%j") == $(date -r "$ZCOMPDUMP" +"%j" 2>/dev/null) ]]; then
    compinit -C -d "$ZCOMPDUMP"
else
    compinit -d "$ZCOMPDUMP"
fi

# ========================
# PATH setup
# ========================
export GOPATH="$HOME/go"
export GOBIN="$GOPATH/bin"

# Zsh automatically keeps PATH deduplicated with typeset -U
typeset -U path PATH
path=(
    "$HOME/.local/bin"
    "$HOME/.cargo/bin"
    "$HOME/.npm-global/bin"
    "$HOME/.opencode/bin"
    "$GOBIN"
    /usr/local/go/bin
    $path
)
export PATH

# ========================
# Editor & Terminal
# ========================
export EDITOR="nvim"
export SUDO_EDITOR="$EDITOR"
export TERMINAL="kitty"
export TERMINAL_PROG="kitty"

# Force Zed to use the Intel GPU instead of buggy NVK (Nouveau Vulkan) on Quadro
export ZED_DEVICE_ID=0x0416

# ========================
# fzf
# ========================
if [ -f ~/.fzf.zsh ]; then
    source ~/.fzf.zsh
fi

# ========================
# zoxide
# ========================
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
    alias cd="z"
fi

# ========================
# nvm (Node version manager)
# ========================
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# ========================
# Thefuck
# ========================
if command -v thefuck >/dev/null 2>&1; then
    fuck() {
        TF_PYTHONIOENCODING=$PYTHONIOENCODING
        export TF_SHELL=zsh
        export TF_ALIAS=fuck
        TF_SHELL_ALIASES=$(alias)
        export TF_SHELL_ALIASES
        TF_HISTORY="$(fc -ln -10)"
        export TF_HISTORY
        export PYTHONIOENCODING=utf-8
        TF_CMD=$(thefuck THEFUCK_ARGUMENT_PLACEHOLDER "$@") && eval "$TF_CMD"
        unset TF_HISTORY
        export PYTHONIOENCODING=$TF_PYTHONIOENCODING
        test -n "$TF_CMD" && print -s "$TF_CMD"
    }
fi

# ========================
# Atuin
# ========================
if [ -f "$HOME/.atuin/bin/env" ]; then
    . "$HOME/.atuin/bin/env"
    eval "$(atuin init zsh)"
fi

# ========================
# Google Cloud SDK
# ========================
if [ -f "$HOME/google-cloud-sdk/path.zsh.inc" ]; then
    . "$HOME/google-cloud-sdk/path.zsh.inc"
fi
if [ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ]; then
    . "$HOME/google-cloud-sdk/completion.zsh.inc"
fi

# ========================
# Aliases
# ========================
alias ls="eza -la --icons --group-directories-first"
alias ll="eza -alh"
alias tree="eza --tree"
alias cat="bat"
alias vim="nvim"
alias c="clear"
alias oc="opencode"
alias update="sudo dnf upgrade && flatpak update -y"
alias agy-auto="agy --dangerously-skip-permissions"

# ========================
# TMUX helper
# ========================
new_tmux() {
    local session_dir session_name notification
    session_dir=$(zoxide query --list | fzf)
    [ -z "$session_dir" ] && return
    session_name=$(basename "$session_dir")

    if tmux has-session -t "$session_name" 2>/dev/null; then
        if [ -n "$TMUX" ]; then
            tmux switch-client -t "$session_name"
        else
            tmux attach -t "$session_name"
        fi
        notification="tmux attached to $session_name"
    else
        if [ -n "$TMUX" ]; then
            tmux new-session -d -c "$session_dir" -s "$session_name" && tmux switch-client -t "$session_name"
            notification="new tmux session INSIDE TMUX: $session_name"
        else
            tmux new-session -c "$session_dir" -s "$session_name"
            notification="new tmux session: $session_name"
        fi
    fi

    if [ -n "$notification" ]; then
        notify-send "$notification"
    fi
}

# tmux shortcuts
alias tn='tmux new -s'          # tmux new session
alias ta='tmux attach -t'       # attach to session
alias tl='tmux ls'              # list sessions
alias tk='tmux kill-session -t' # kill a session
alias tks='tmux kill-server'    # kill all sessions

# ========================
# Yazi helper
# ========================
y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

# ========================
# Misc & Terminal
# ========================
# Preserve xterm-kitty and tmux-256color; fallback elsewhere
if [[ "$TERM" != "xterm-kitty" && "$TERM" != tmux* && -z "$TMUX" ]]; then
    export TERM=xterm-256color
fi
export PGHOST="/var/run/postgresql"

# Zsh autosuggestions
if [ -f ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
    source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
fi

# Cursor shape: steady bar / caret
if [[ -t 1 ]]; then
    echo -ne '\e[6 q'
    autoload -Uz add-zsh-hook
    _set_cursor_caret() {
        echo -ne '\e[6 q'
    }
    add-zsh-hook precmd _set_cursor_caret
fi

# Key bindings
bindkey '^P' up-history
bindkey '^N' down-history

# THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"

# Force zsh to load real config even if ZDOTDIR is hijacked
if [[ -n "$ZDOTDIR" && "$ZDOTDIR" != "$HOME" ]]; then
    export ZDOTDIR="$HOME"
    source "$HOME/.zshrc"
fi

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
    *":$PNPM_HOME:"*) ;;
    *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# chpwd hook
chpwd() {
    ls
}

# Vite+ bin (https://viteplus.dev)
[ -f "$HOME/.config/vite-plus/env" ] && . "$HOME/.config/vite-plus/env"

# Local & private configurations (not committed to git)
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
