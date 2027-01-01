# Editor
export EDITOR="nvim"
export VISUAL="nvim"

# History
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE

# Completion
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# Emacs-style keys, plus Home/End/Delete
bindkey -e
bindkey '^[[H'  beginning-of-line
bindkey '^[[F'  end-of-line
bindkey '^[[3~' delete-char

# Plugins
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# This adds a newline before every command, except the very first one
precmd() {
  precmd() {
    echo ""
  }
}

# Fixes 'clear' command from leaving an unwanted blank line at the top
alias clear="precmd() { precmd() { echo \"\" } } && clear"

# Prompt
eval "$(starship init zsh)"
eval "$(zoxide init zsh)"

# Aliases
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

alias ls="eza --icons auto --group-directories-first"
alias ll="eza -la --icons auto --group-directories-first --git"
alias la="eza -a --icons auto --group-directories-first"
alias lh="eza -l --icons auto --group-directories-first"
alias ld="eza -D --icons auto"
alias lt="eza -l -s modified --icons auto"
alias lk="eza -l -s size --icons auto"
alias tree="eza --tree --icons auto"
alias cat="bat"

alias gs='git status --short --branch'
alias ga='git add'
alias gaa='git add --all'
alias gd='git diff'
alias gds='git diff --staged'
alias gc='git commit'
alias gca='git commit --amend'
alias gb='git branch'
alias gsw='git switch'
alias gnew='git switch -c'
alias glog='git log --oneline --decorate --graph'
alias gloga='git log --oneline --decorate --graph --all'
alias gp='git push'
alias gpl='git pull --ff-only'
alias gf='git fetch'
alias dotfiles='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'

# Shell wrapper
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
	command rm -f -- "$tmp"
}

# fzf theme
export FZF_DEFAULT_OPTS=" \
--color=bg+:#313244,bg:#1E1E2E,spinner:#F5E0DC,hl:#F38BA8 \
--color=fg:#CDD6F4,header:#F38BA8,info:#CBA6F7,pointer:#F5E0DC \
--color=marker:#B4BEFE,fg+:#CDD6F4,prompt:#CBA6F7,hl+:#F38BA8 \
--color=selected-bg:#45475A \
--color=border:#6C7086,label:#CDD6F4"

# rg theme
export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/config"

# vivid
export LS_COLORS="$(vivid generate catppuccin-mocha)"

# npm
export PATH="$HOME/.npm-global/bin:$PATH"
