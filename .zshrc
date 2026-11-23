typeset -g _dotfiles_shell_dir="${${(%):-%x}:A:h}"

[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

typeset -U path PATH
path+=(
  "$HOME/.local/scripts"
  "$HOME/.local/bin"
)

command -v mise >/dev/null 2>&1 && eval "$(mise activate zsh)"

source "$_dotfiles_shell_dir/zsh/history.zsh"
source "$_dotfiles_shell_dir/zsh/integrations.zsh"
