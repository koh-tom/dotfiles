# zsh は ZDOTDIR が環境に残っていると ~/.zshenv ではなくこのファイルを読む (WezTerm をシェルから起動したときなど)。
# macOS ではそのままだと /etc/zprofile の path_helper が /bin を Homebrew より前に戻し、
# スクリプトが古い bash 3.2 や BSD 版のコマンドで動いてしまうので、~/.zshenv を読ませる。
# Linux では PATH が並べ替えられないので何もしない (venv や nix develop の中のシェルの PATH を崩さないため)
[[ $OSTYPE == darwin* && -r $HOME/.zshenv ]] && source "$HOME/.zshenv"
