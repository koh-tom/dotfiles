# /etc/zprofile, /etc/zshrc, /etc/zlogin をスキップ (Ubuntu)
setopt no_global_rcs

# XDG
export XDG_CONFIG_HOME=${XDG_CONFIG_HOME:-${HOME}/.config}
export XDG_CACHE_HOME=${XDG_CACHE_HOME:-${HOME}/.cache}
export XDG_DATA_HOME=${XDG_DATA_HOME:-${HOME}/.local/share}
export XDG_STATE_HOME=${XDG_STATE_HOME:-${HOME}/.local/state}

# Omarchy の現在テーマの場所: 4.x (Quattro) は ~/.local/state/omarchy/current、
# 3.x は ~/.config/omarchy/current。両対応のため存在する方を使う。
if [[ -d "$XDG_STATE_HOME/omarchy/current/theme" ]]; then
  export OMARCHY_CURRENT_DIR="$XDG_STATE_HOME/omarchy/current"
else
  export OMARCHY_CURRENT_DIR="$HOME/.config/omarchy/current"
fi

# Omarchy creates this file from the user theme template on theme changes.
if [[ -r "$OMARCHY_CURRENT_DIR/theme/starship.toml" ]]; then
  export STARSHIP_CONFIG="$OMARCHY_CURRENT_DIR/theme/starship.toml"
else
  export STARSHIP_CONFIG="$XDG_CONFIG_HOME/starship.toml"
fi

# ssh の鍵の預け先: SSH_AUTH_SOCK が無いか、指す先が無いとき (WezTerm の中継が切れているなど) は
# systemd の ssh-agent (systemctl --user enable --now ssh-agent.socket) を使う
if [[ ! -S ${SSH_AUTH_SOCK:-} && -S ${XDG_RUNTIME_DIR:-/run/user/$UID}/ssh-agent.socket ]]; then
  export SSH_AUTH_SOCK=${XDG_RUNTIME_DIR:-/run/user/$UID}/ssh-agent.socket
fi

# rustup で入れた Rust (~/.cargo/bin) があれば使う (apt や mise の Rust の機械では何もしない)
[[ -r $HOME/.cargo/env ]] && . "$HOME/.cargo/env"

# ZDOTDIR
export ZDOTDIR=$XDG_CONFIG_HOME/zsh

# macOS: 上の no_global_rcs で /etc/zprofile (path_helper が /etc/paths を PATH に入れる) を飛ばすので、
# ここで path_helper を呼び、Homebrew (/opt/homebrew) を足す。
# さらに Homebrew の GNU 版 (coreutils の timeout・readlink -f・date -d、sed -i、find、grep、awk、tar) を
# BSD 版より前に置き、dotfiles のスクリプトを Linux と同じ動きにする (brew install coreutils gnu-sed ...)
if [[ $OSTYPE == darwin* ]]; then
  [[ -x /usr/libexec/path_helper ]] && eval "$(/usr/libexec/path_helper -s)"
  if [[ -x /opt/homebrew/bin/brew ]]; then
    export HOMEBREW_PREFIX=/opt/homebrew HOMEBREW_CELLAR=/opt/homebrew/Cellar HOMEBREW_REPOSITORY=/opt/homebrew
    path=(/opt/homebrew/bin /opt/homebrew/sbin $path)
    for _gnu in coreutils gnu-sed findutils grep gawk gnu-tar; do
      [[ -d $HOMEBREW_PREFIX/opt/$_gnu/libexec/gnubin ]] && path=($HOMEBREW_PREFIX/opt/$_gnu/libexec/gnubin $path)
    done
    unset _gnu
  fi
fi

# ロケール: Linux は C.UTF-8 (どの機械にもある)。macOS で確実にあるのは en_US.UTF-8
if [[ $OSTYPE == darwin* ]]; then
  export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
else
  export LANG=C.UTF-8 LC_ALL=C.UTF-8
fi

# Path (入れ子のシェルで同じディレクトリが何度も先頭に足されないよう重複を除く)
typeset -U path PATH
export PATH=$HOME/.local/bin:$PATH
export PATH=/usr/local/sbin:$PATH

# WezTerm integration
if [[ "$TERM_PROGRAM" == "WezTerm" ]]; then
  export PATH="$HOME/.local/share/wezterm:$PATH"
fi

# mise shims (for subshells)
export PATH="$HOME/.local/share/mise/shims:$PATH"
