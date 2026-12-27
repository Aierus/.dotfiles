# Framework Pro 13 — work-computer shell
HISTFILE=${ZDOTDIR:-$HOME}/.zsh_history
HISTSIZE=20000
SAVEHIST=10000
setopt extendedhistory sharehistory appendhistory histexpiredupsfirst histignorealldups
setopt histfindnodups histreduceblanks histignorespace
setopt correct extendedglob nocaseglob numericglobsort nobeep autocd
ZLE_RPROMPT_INDENT=0
bindkey -v
KEYTIMEOUT=15

[[ -r ~/.opam/opam-init/init.zsh ]] && source ~/.opam/opam-init/init.zsh
export SDKMAN_DIR="$HOME/.sdkman" NVM_DIR="$HOME/.nvm"
[[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
[[ -d ~/.docker/completions ]] && fpath=(~/.docker/completions $fpath)

zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' rehash true
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path ~/.cache/zsh/completions
zstyle ':completion:*:*:docker*:*' option-stacking yes
mkdir -p ~/.cache/zsh
ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
if [[ -r "$ZINIT_HOME/zinit.zsh" ]]; then
  source "$ZINIT_HOME/zinit.zsh"
  zinit light zsh-users/zsh-completions
fi
autoload -Uz compinit
compinit -d ~/.cache/zsh/zcompdump
if (( $+functions[zinit] )); then
  source ~/.config/zsh/plugins.zsh
else
  [[ -t 0 && -r /usr/share/fzf/completion.zsh ]] && source /usr/share/fzf/completion.zsh
  [[ -t 0 && -r /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh
  alias g=git gst='git status' ga='git add' gd='git diff' gl='git pull' gp='git push'
fi
[[ -r ~/deps/zui/zui.plugin.zsh ]] && source ~/deps/zui/zui.plugin.zsh
bindkey -M viins '^H' backward-kill-word
bindkey -M viins '^[[Z' undo
if (( $+widgets[history-search-multi-word] )); then
  bindkey -M viins '^R' history-search-multi-word
fi
if (( $+widgets[fancy-ctrl-z] )); then
  bindkey -M viins '^Z' fancy-ctrl-z
  bindkey -M vicmd '^Z' fancy-ctrl-z
fi

alias python=python3 py=python3 pip='python3 -m pip' youtube-dl=yt-dlp
# Follow Firefox links from interactive terminal apps.
if [[ -n $HYPRLAND_INSTANCE_SIGNATURE && -x ~/.config/kitty/terminal-tools/xdg-open ]]; then
  path=("$HOME/.config/kitty/terminal-tools" $path)
  export BROWSER="$HOME/.config/kitty/terminal-tools/xdg-open"
fi
alias lf=ranger vim=nvim vimdiff='nvim -d' finder=xdg-open open=xdg-open
alias cp='cp -i' mv='mv -i' rm='rm -i' df='df -h' free='free -mh'
alias dotfiles='git -C "$HOME/.dotfiles"' dtig='tig -C "$HOME/.dotfiles"'
alias gitu='git add . && git commit && git push' unreset='git reset "HEAD@{1}"'
alias gtags='ctags -R -f ./.git/tags .' gpgverify='gpg --digest-algo SHA256 --verify'
alias jnotebook='jupyter lab' pytest='python3 -m doctest' stock=tstock
alias s='kitty +kitten ssh'
[[ $TERM == xterm-kitty ]] && alias ssh='TERM=xterm-256color ssh'
git-retag() { git tag "$1" "$1^{}" -f -a; }
alias retag=git-retag
exportenv() { setopt localoptions allexport; source ./.env; }
alias ppjson='python3 -m json.tool'
(( $+commands[pygmentize] )) && alias ppjson='python3 -m json.tool | pygmentize -l JSON -P style=gruvbox-dark'
export BAT_THEME=gruvbox-dark
if (( $+commands[bat] )); then
  alias cat=bat
  alias fzf="fzf --preview 'bat --color=always --style=numbers --line-range=:500 {}'"
  export MANPAGER="sh -c 'col -bx | bat -p -l man'"
fi
if (( $+commands[lsd] )); then
  alias ls='lsd -l' l='lsd -l' la='lsd -a' lla='lsd -la' lt='lsd --tree'
else
  alias ls="ls --color=auto -l" l="ls" la='ls -a' lla='ls -la' lt='ls -R'
fi
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
unsetopt promptsubst
source ~/.promptlinex.sh
if (( $+functions[zinit] )); then
  zinit light zdharma-continuum/fast-syntax-highlighting
fi
