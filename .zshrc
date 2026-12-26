# History
export HISTSIZE=6000
export SAVEHIST=5000
setopt HIST_IGNORE_SPACE
setopt HIST_IGNORE_DUPS
setopt HIST_EXPIRE_DUPS_FIRST
setopt SHARE_HISTORY

# Expansions
setopt GLOB_DOTS

setopt NO_BEEP

# Set uniqueness for PATH and fpath
typeset -U PATH
typeset -U fpath

export PATH="$HOME/Library/Application Support/Coursier/bin/metals:$HOME/.local/bin:$PATH"
export EDITOR=hx

# Colors are based on https://github.com/eza-community/eza-themes/blob/main/themes/default.yml
# See https://github.com/eza-community/eza/blob/main/man/eza_colors.5.md for more details
# LS_COLORS are used by completion, fd and other tools
export LS_COLORS='di=34:ln=36:so=31:pi=33:ex=32'
# For ls
export LSCOLORS="exgxbxDxcxegedabagacadah"

# Setup fpath for autoloading
fpath=("$HOME/Library/Application Support/ScalaCli/completions/zsh" $HOME/.docker/completions $HOME/.completions $fpath)

# Autocompletion section
autoload -U compinit
compinit

# Disable autocomplete for java
compdef -d java

# zstyle for completions
# _complete   - the main completer
# _extensions - extensions completer for *. globs
zstyle ':completion:*' completer _extensions _complete
zstyle ':completion:*' menu select # interactive #search
zstyle ':completion:*:*:*:*:descriptions' format '%F{green}%B-- %d --%b%f'
zstyle ':completion:*' group-name ''
zstyle ':completion:*:*:-command-:*:*' group-order aliases builtins functions commands
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*:ssh:*:users' ignored-patterns '_*' # Ignore system users starting with _
###

# Keybindings section
# ZLE custom keybindings
autoload -U edit-command-line
zle -N edit-command-line        # Install widget
bindkey "^[e" edit-command-line # Alt-e

# Arrow keys access only local history
up-line-or-local-history() {
  zle set-local-history 1
  zle up-line-or-search
  zle set-local-history 0
}
zle -N up-line-or-local-history
bindkey "^[[A" up-line-or-local-history

down-line-or-local-history() {
  zle set-local-history 1
  zle down-line-or-search
  zle set-local-history 0
}
zle -N down-line-or-local-history
bindkey "^[[B" down-line-or-local-history
###

# Aliases and aliasing functions
alias git='LANG=en_GB git'

alias edit-zshrc="$EDITOR ~/.zshrc"
alias reload-zshrc="source ~/.zshrc"

alias cd="z"
function hike() {
  if [[ ${#} -ne 1 ]]; then
    echo "Wrong number of arguments. Exactly one directory path expected!"
    return 1
  fi
  mkdir -p "${1}" && z "${1}"
}
###

export MDCAT_THEME="gruvbox-dark"

# bat section
export BAT_THEME=gruvbox-material-dark
export MANPAGER="col -bx | bat -p -l man"
alias bathelp='bat --plain --language=help'
function help() {
  "$@" --help 2>&1 | bathelp
}
###

# run-help override
# remove alias if it is defined
((${+aliases[run-help]})) && unalias run-help
autoload -U run-help
# Extracted help directory
export HELPDIR=/usr/share/zsh/5.9/help
alias run-help='PAGER="bat -p -l man" run-help'
###

# eza section
export EZA_ICONS_AUTO=enabled
alias eza="eza --ignore-glob .git"
###

# provides the ability to change the current working directory when exiting Yazi
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  command yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd <"$tmp"
  [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
  rm -f -- "$tmp"
}

function nucolored() {
  nu -c "open '${1}' | nu-highlight"
}

# === FZF SECTION ==
# Anonymous function to avoid polluting environment with local vars
function() {
  # Based on https://github.com/tinted-theming/tinted-fzf
  # local FZF_GRUVBOX="--color=bg+:#3c3836,bg:#282828,spinner:#689d6a,hl:#458588,fg:#928374,header:#458588,info:#d79921,pointer:#689d6a,marker:#689d6a,fg+:#fbf1c7,prompt:#d79921,hl+:#458588"
  local FZF_GRUVBOX_MATERIAL="--color=bg+:#2a2827,bg:#202020,spinner:#89b482,hl:#7daea3,fg:#bdae93,header:#7daea3,info:#d8a657,pointer:#89b482,marker:#89b482,fg+:#ebdbb2,prompt:#d8a657,hl+:#7daea3"

  # --ansi is not recommended as default because of performance. Can be extracted to per command opt
  export FZF_DEFAULT_OPTS="--no-height --no-reverse --highlight-line --ansi ${FZF_GRUVBOX_MATERIAL}"

  local EZA_IGNORE_GLOBS=(
    Applications
    Library
    .git
    .cabal
    .cache
    .cargo
    .cups
    .dart
    .dart-tool
    .dartServer
    .docker
    .expert
    .g8
    .ghcup
    .gradle
    .hex
    .homebrew
    .ipython
    .ivy2
    .local
    .metals
    .mix
    .npm
    .pub-cache
    .rustup
    .sbt
    .stack
    .terminfo
    .thumbnails
    .Trash
    .venv
    .yandex
    .DS_Store
  )
  local EZA_IGNORE="--ignore-glob \"${(j:|:)EZA_IGNORE_GLOBS}\"" # Join with | separator

  local FZF_EZA_PREVIEW_COMMAND="eza -Ta ${EZA_IGNORE} --color=always {}"
  local FZF_DIR_PREVIEW_OPTS="--preview '${FZF_EZA_PREVIEW_COMMAND}'"
  local FZF_PATH_PREVIEW_OPTS="--preview 'if [ -d {} ]; then ${FZF_EZA_PREVIEW_COMMAND}; else bat -n --color=always --line-range=:200 {}; fi'"

  # Default command to use when input is tty
  export FZF_DEFAULT_COMMAND="fd --hidden --follow --exclude ".git" --color=always"

  # Ctrl-T Paste the selected files and directories onto the command-line
  export FZF_CTRL_T_COMMAND=${FZF_DEFAULT_COMMAND}
  export FZF_CTRL_T_OPTS=${FZF_PATH_PREVIEW_OPTS}

  # Alt-C cd into the selected directory
  export FZF_ALT_C_COMMAND="fd --type dir --hidden --follow --exclude '.git'"
  export FZF_ALT_C_OPTS="--preview '${FZF_EZA_PREVIEW_COMMAND}'"

  # Ctrl-R Paste the selected command from history onto the command-line
  export FZF_CTRL_R_OPTS='--style=full'

  export FZF_COMPLETION_PATH_OPTS=${FZF_PATH_PREVIEW_OPTS}
  export FZF_COMPLETION_DIR_OPTS=${FZF_DIR_PREVIEW_OPTS}
}

# Use fd for listing path candidates
_fzf_compgen_path() {
  fd --hidden --follow --exclude ".git" . "$1"
}

# Use fd to generate the list for directory completion
_fzf_compgen_dir() {
  fd --type dir --hidden --follow --exclude ".git" . "$1"
}

# Set up fzf key bindings and fuzzy completion
source <(fzf --zsh)

function brew-search-install() {
  # Outer parenthesis capture output into an array
  local selection=($(brew search ${@} | fzf -m --preview 'brew info {}'))
  if [[ ${#selection} -ne 0 ]]; then
    brew install ${selection}
  else
    echo 'No packages selected for installation'
  fi
}

# === FZF SECTION END ===

[ -f "/Users/konstantin/.ghcup/env" ] && . "/Users/konstantin/.ghcup/env" # ghcup-env

# Those commands must be at the end of .zshrc
eval "$(zoxide init zsh)"
eval "$(starship init zsh)"
eval "$(zsh-patina activate)"

