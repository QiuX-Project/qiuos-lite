# QiuOS Lite (Violet Edition) - Zsh Cyber Prompt
export EDITOR=nano
export TERM=xterm-256color

HISTFILE=~/.zsh_history
HISTSIZE=2000
SAVEHIST=2000
setopt autocd interactivecomments

autoload -Uz compinit
compinit -d ~/.zcompdump

# Purple Powerline-style prompt
PROMPT='%F{#a855f7}╭─[%F{#f3e8ff}%n@qiuos%F{#a855f7}]─[%F{#e879f9}%~%F{#a855f7}]
╰─%F{#c084fc}❯%f '

alias ls='ls --color=auto'
alias ll='ls -lah --color=auto'
alias sys='fastfetch'

# Show fastfetch once when opening a fresh interactive terminal
if [ -z "$QIUOS_NO_FETCH" ] && command -v fastfetch >/dev/null 2>&1; then
    fastfetch
fi
