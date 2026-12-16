# exports
export FZF_DEFAULT_COMMAND='fd --type file --follow --hidden --exclude .git --color=always'
export FZF_CTRL_T_COMMAND=
export FZF_DEFAULT_OPTS="
  --ansi
  --border=none
  --color=bg+:#363a4f,bg:#24273a,spinner:#f4dbd6,hl:#ed8796
  --color=fg:#cad3f5,header:#ed8796,info:#c6a0f6,pointer:#f4dbd6
  --color=marker:#f4dbd6,fg+:#cad3f5,prompt:#c6a0f6,hl+:#ed8796
  --color=selected-bg:#494d64
  --color=border:#6e738d,label:#cad3f5"
export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH
export LANG=en_US.UTF-8
export LANGUAGE=en_US.UTF-8
export LC_ALL=en_US.UTF-8
export EDITOR='nvim'
export VISUAL='nvim'
export GIT_EDITOR='vim'
if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

# completion
autoload -Uz compinit
compinit

# source all
if command -v fzf >/dev/null 2>&1; then
    source <(fzf --zsh)
fi
[ -f ~/.zsh/plugins/powerlevel10k/powerlevel10k.zsh-theme ] && source ~/.zsh/plugins/powerlevel10k/powerlevel10k.zsh-theme
[ -f ~/.p10k.zsh ] && source ~/.p10k.zsh
[ -f ~/.zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ] && source ~/.zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
[ -f ~/.zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && source ~/.zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
[ -f ~/.zshrc.private ] && source ~/.zshrc.private

# options and binds
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000000
SAVEHIST=10000000
setopt SHARE_HISTORY
setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_REDUCE_BLANKS
bindkey -e
bindkey "^[[1;3D" backward-word
bindkey "^[[1;3C" forward-word
bindkey '^[[1~' beginning-of-line
bindkey '^[[H'  beginning-of-line
bindkey '^[[4~' end-of-line
bindkey '^[[F'  end-of-line

# aliases
alias y="yazi"
alias bu="brew update && brew upgrade && brew upgrade --cask --greedy && brew cleanup"
alias vpn="~/scripts/vpn.sh"
alias db="~/dotfiles/local/scripts/database.sh"
alias db-cli="~/dotfiles/local/scripts/database-cli.sh"
alias g="lazygit"
alias gp='git pushall ; git pushalltags'
alias gpo='git pull origin'
alias gl='git log --graph --decorate --date=short --pretty=format:"%C(auto)%h%Creset %C(green)%cd%Creset %C(auto)%d%Creset %s %C(dim white)- %an%Creset"'
alias ta='tmux new -As default'
alias fzf='fzf --preview="bat --color=always {}" --preview-window="right:50%:border-none"'
alias v='nvim'
alias ll='ls -alF'
alias la='ls -A'
alias l='eza -a --long --color=always --git --icons --group --time-style=long-iso --group-directories-first'
alias lt='eza -a --long --color=always --git --icons --group --time-style=long-iso --group-directories-first --tree'
alias c='clear'
o() {
    open "sftp://$1"
}
cal() {
    if [[ "$1" == "sync" ]]; then
        vdirsyncer sync >/dev/null 2>&1
    fi
    khal list today 5d
}
tunnel() {
    ssh -N -D "127.0.0.1:${2:-9999}" "${1:-macbook}"
}
tunnel2() {
    ssh -N -L "127.0.0.1:${2:-8001}:127.0.0.1:${3:-8000}" "${1:-macbook}"
}
compdef _hosts o
compdef _hosts tunnel
compdef _hosts tunnel2

command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

