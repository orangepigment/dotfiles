#!/usr/bin/env zsh

set -euo pipefail

readonly script_name=$0

readonly DOTFILES=(
  "$HOME/.zshrc:.zshrc"
  "$HOME/.local/bin/zshfmt:bin/zshfmt"
  "$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty:ghostty.config"
  "$HOME/Library/Application Support/nushell/config.nu:nushell/config.nu"
  "$HOME/.config/starship.toml:starship.toml"
  "$HOME/.config/yazi/yazi.toml:yazi.toml"
  "$HOME/.config/zed/settings.json:zed/settings.json"
  "$HOME/.config/zed/keymap.json:zed/keymap.json"
  "$HOME/.config/macchina/macchina.toml:macchina/macchina.toml"
  "$HOME/.config/macchina/themes/Cadmium.toml:macchina/themes/Cadmium.toml"
  "$HOME/.config/helix:helix"
  "$HOME/.config/delta/themes.gitconfig:delta/themes.gitconfig"
  "$HOME/.config/tombi/config.toml:tombi/config.toml"
  "$HOME/.config/dprint/dprint.jsonc:dprint/dprint.jsonc"
  "$HOME/.config/leaf/themes/gruvbox.toml:leaf/themes/gruvbox.toml"
  "$HOME/.config/codebook/codebook.toml:codebook/codebook.toml"
  "$HOME/Code/scripts/bat-theme-preview.sh:scripts/bat-theme-preview.sh"
  "$HOME/Code/scripts/delta-custom-theme-preview.zsh:scripts/delta-custom-theme-preview.zsh"
  "$HOME/Code/scripts/delta-theme-preview.zsh:scripts/delta-theme-preview.zsh"
  "$HOME/Code/scripts/dump-helix-health.nu:scripts/dump-helix-health.nu"
  "$HOME/Code/scripts/netcat-http-server.zsh:scripts/netcat-http-server.zsh"
  "$HOME/Code/scripts/print-ansi-colors.zsh:scripts/print-ansi-colors.zsh"
  "$HOME/Code/scripts/dump-zsh-keybindings.nu:scripts/dump-zsh-keybindings.nu"
)

readonly COMPL_DIR="${HOME}/.completions/"

readonly zsh_completions_base_url="https://raw.githubusercontent.com/zsh-users/zsh-completions/refs/heads/master/src/"

readonly completion_urls=(
  "${zsh_completions_base_url}_nu"
  "${zsh_completions_base_url}_sbt"
  "${zsh_completions_base_url}_shellcheck"
  "https://raw.githubusercontent.com/mosquito/docker-compose/refs/heads/master/contrib/completion/zsh/_docker-compose"
)

copy_with_mkdir() {
  source="$1"
  destination="$2"

  if [[ -d "$source" ]]; then
    mkdir -p "$destination"
    cp -Ra "$source"/* "$destination"
  else
    dest_dir=$(dirname "$destination")
    mkdir -p "$dest_dir"
    cp -a "$source" "$destination"
  fi
}

save() {
  for dotfile in ${DOTFILES}; do
    # Strip ':' and everything after it
    system_files="${dotfile%%:*}"
    # Strip everything up to and including ':'
    repo_files="${dotfile##*:}"
    copy_with_mkdir "${system_files}" "${repo_files}"
  done

  brew bundle dump -f
  echo "Dotfiles and Brewmake saved"
}

install() {
  if [[ -z $(command -v brew) ]]; then
    echo "Installing Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    PATH="/opt/homebrew/bin:$PATH"
  else
    echo "Updating Homebrew"
    brew update
  fi

  echo "Installing brew packages"
  brew bundle

  echo "Updating git config"
  git config --global include.path '~/.config/delta/themes.gitconfig'

  read "git_username?Input your git username: "
  git config --global user.name "${git_username}"

  read "git_email?Input your git email: "
  git config --global user.email "${git_email}"

  git config --global core.autocrlf input
  git config --global core.editor hx
  git config --global core.pager delta

  git config --global init.defaultBranch main
  git config --global branch.sort -committerdate

  git config --global --type=bool push.autoSetupRemote true
  git config --global merge.conflictStyle zdiff3
  git config --global --type=bool rebase.updateRefs true

  git config --global diff.algorithm histogram

  git config --global interactive.diffFilter 'delta --color-only'
  git config --global delta.features 'gruvmax-fang'
  git config --global --type=bool --comment 'use n and N to move between diff sections' delta.navigate 'true'
  git config --global --type=bool delta.line-numbers true
  git config --global --type=bool delta.side-by-side true

  git config --global alias.st status
  git config --global alias.summary '--summary --oneline'
  git config --global alias.diffstat 'diff --shortstat'
  git config --global alias.graph 'log --graph --abbrev-commit'
  git config --global alias.unstage 'restore --staged'
  git config --global alias.amend 'commit --amend'
  git config --global alias.uncommit 'reset --mixed HEAD~1'
  git config --global alias.showt '-c diff.external=difft show --ext-diff'
  git config --global alias.difft '-c diff.external=difft diff'

  echo "Extra completions setup"
  setup_extra_completions

  echo "Tools installed"
}

setup_extra_completions() {
  mkdir -p ${COMPL_DIR}

  # Download completions
  for url in ${completion_urls}; do
    # :t keeps only the trailing path part
    # print -u2 prints to stderr
    curl --fail -o "${COMPL_DIR}${url:t}" ${url} || print -u2 "warn: Failed to download completions from ${url}"
  done

  # Generate completions
  if [[ -n $(command -v delta) ]]; then
    delta --generate-completion zsh >"${COMPL_DIR}/_delta" || print -u2 "warn: Failed to setup completions for delta"
  fi

  if [[ -n $(command -v sttr) ]]; then
    sttr completion zsh >"${COMPL_DIR}/_sttr" || print -u2 "warn: Failed to setup completions for sttr"
  fi

  if [[ -n $(command -v rustup) ]]; then
    rustup completions zsh rustup >"${COMPL_DIR}/_rustup" || print -u2 "warn: Failed to setup completions for rustup"
    rustup completions zsh cargo >"${COMPL_DIR}/_cargo" || print -u2 "warn: Failed to setup completions for cargo"
  fi
}

apply() {
  for dotfile in ${DOTFILES}; do
    # Strip ':' and everything after it
    system_files="${dotfile%%:*}"
    # Strip everything up to and including ':'
    repo_files="${dotfile##*:}"
    copy_with_mkdir "${repo_files}" "${system_files}"
  done

  echo "Dotfiles applied"
}

show_help() {
  echo "Usage: ${script_name} ([-a] [-i]) | [-s] | [-h]"
  echo "  -i, --install   Install tools"
  echo "  -a, --apply      Apply dotfiles"
  echo "  -s, --save      Save dotfiles"
  echo "  -h, --help      Show this help menu"
}

local apply install save help

if [[ $# -eq 0 ]]; then
  show_help
  exit 0
fi

# Brace expansions are great for specifying short and long
# option names without duplicating any information.
zparseopts -D -F -K - \
  {i,-install}=install \
  {a,-apply}=apply \
  {s,-save}=save \
  {h,-help}=help || show_help

if [[ -n $help ]]; then
  show_help
  exit 0
fi

if [[ -n $save && (-n $apply || -n $install) ]]; then
  echo "--save option is incompatible with --apply and --install options"
  show_help
  exit 1
fi

if [[ -n $save ]]; then
  save
fi

if [[ -n $apply ]]; then
  apply
fi

if [[ -n $install ]]; then
  install
fi
