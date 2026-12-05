#!/usr/bin/env bash

source "$HOME/.config/dotfiles/bash/.bash_user.sh"
source "$HOME/.config/dotfiles/bash/.bash_env.sh"

# If not running interactivity, don't do anything
case $- in
  *i*) ;;
    *) return;;
esac

# Command History
HISTFILE="${XDG_STATE_HOME}/bash_history"
HISTSIZE=10000
HISTFILESIZE=10000
HISTTIMEFORMAT="[%Y/%m/%d %H:%M:%S]"
HISTCONTROL=ignoreboth
HISTIGNORE="nvim:c:clear:ls:ls *:ll:la:pwd:history:exit"
PROMPT_COMMAND="history -a; history -n${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# Check the window size after each command and, if necessary, update the values of lines and columns
shopt -s checkwinsize

# Display customized prompt
if [ -f ~/.config/dotfiles/bash/.bash_prompt ]; then
  . ~/.config/dotfiles/bash/.bash_prompt
fi

# Alias definitions
if [ -f ~/.config/dotfiles/bash/.bash_aliases ]; then
  source ~/.config/dotfiles/bash/.bash_aliases
fi

# Programmable completion features
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    source /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    source /etc/bash_completion
  fi
fi

# Load secret key of ssh
if [ ! -f /run/.containerenv ] && [ -x /usr/bin/keychain ]; then
  /usr/bin/keychain -q --nogui $HOME/.ssh/id_rsa $HOME/.ssh/id_ed25519 2>/dev/null
  [ -f "$HOME/.keychain/$(uname -n)-sh" ] && source "$HOME/.keychain/$(uname -n)-sh"
fi

# vite-plus env (for frontend Vite+)
if [ -f "$HOME/.local/share/vite-plus/env" ]; then
  source "$HOME/.local/share/vite-plus/env"
fi

# Podman rootless API (for lazydocker / docker compose)
export PODMAN_COMPOSE_PROVIDER="$HOME/.local/bin/docker-compose"
if [ -S "${XDG_RUNTIME_DIR}/podman/podman.sock" ]; then
  export DOCKER_HOST="unix://${XDG_RUNTIME_DIR}/podman/podman.sock"
fi
