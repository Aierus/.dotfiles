typeset -U path PATH
[[ -r ~/.cargo/env ]] && source ~/.cargo/env
path=("$HOME/.local/bin" $path)
export EDITOR=nvim VISUAL=nvim
