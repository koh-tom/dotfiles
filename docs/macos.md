# macOS (Apple Silicon) での使い方

Omarchy から移ってきて、初めて Mac を使う人向けのメモ。Mac も X13 と同じく**画面と入力だけ**に使い、
Claude・計算・ビルドは母艦 (desktop)、Vivado は lab でやる (スキル fleet)。

## 最初のセットアップ

```bash
git clone https://github.com/koh-tom/dotfiles ~/dotfiles
~/dotfiles/scripts/bootstrap-macos
```

`bootstrap-macos` がやること:

1. Xcode Command Line Tools と Homebrew を入れる (途中で Mac のパスワードを聞かれる)
2. `packages/Brewfile` のアプリとコマンドを入れる
3. 今ある設定ファイルを `*.bak.<時刻>` に退避して、dotfiles を stow で配置する
   (ツール群 + `aerospace` + `karabiner`。一覧は `scripts/lib/packages.sh`)
4. mise で開発用の CLI (nvim・lazygit・ripgrep・fzf・starship など) を入れる
5. `scripts/macos-defaults` の中身を見せて、よければ macOS の設定を変える

そのあと手で行うこと:

| やること | どこで |
|---|---|
| WezTerm を開き直す | 新しい zsh の設定が読まれる |
| AeroSpace・Raycast・LinearMouse などの許可 | 一度開いてから、システム設定 → プライバシーとセキュリティ → 「システムとAppの保護」の上書き (System & App Protection Override) の「+」で足す。macOS 27.3 で「アクセシビリティ」から分かれた (27.2 以前は「アクセシビリティ」)。AeroSpace は全部の窓を動かすので、対象は「Appを選択」ではなくシステム全体にする。許可が出るまでメニューバーに ⚠ が出る |
| Karabiner-Elements の許可 | 一度開いて、画面の案内に沿って許可する |
| Karabiner のキーボードの種類 | JIS と書いてある (`karabiner.json`)。US 配列の Mac で使うときは `"ansi"` に変える |
| Raycast を Cmd+Space に | システム設定 → キーボード → キーボードショートカット → Spotlight の「Spotlight 検索を表示」を外してから、Raycast の設定で Cmd+Space を割り当てる |
| Tailscale にログイン | メニューバーの Tailscale から |
| ssh の鍵 | 下の「ssh の鍵」 |
| git 外の設定 | 下の「git 外の設定」 |
| GitHub | `gh auth login` |
| ディスクの暗号化 | システム設定 → プライバシーとセキュリティ → FileVault をオン (Omarchy の LUKS にあたる)。復旧キーは手元に控える |
| ファイアウォール | システム設定 → ネットワーク → ファイアウォール をオン |
| 診断 | `mise run doctor` |

## 入るアプリ (packages/Brewfile)

| アプリ | 役目 |
|---|---|
| WezTerm | 端末 (Linux と同じ設定) |
| AeroSpace + JankyBorders | タイル型の窓の管理と、フォーカスのある窓の枠線 |
| Karabiner-Elements | キー配置 |
| Raycast | ランチャー。クリップボードの履歴・スニペット・計算機もこれで済ませる |
| Tailscale | 母艦・lab につなぐ。スマホからのファイルは Taildrop でも届く |
| Antigravity IDE | 母艦に Remote-SSH でつなぐ |
| Zotero / Skim | 論文の管理 / LaTeX の PDF (書き換わっても位置を保って読み直す) |
| Thaw | メニューバーのアイコンを畳む (ノッチの裏に隠れないように。Ice の後継)。一度開いて、ログイン時に起動をオン |
| LocalSend | スマホとのファイルや文字のやり取り |
| LuLu | 外へ出ていく通信をアプリごとに許可する。初回にネットワーク拡張の許可が要る。しばらくは確認がよく出る (許可したものは覚える) |
| KeyClu | Cmd を長押しすると、今のアプリのショートカット一覧が出る |
| LinearMouse | 外付けのマウスだけスクロールの向きを逆にする (トラックパッドはそのまま) |
| MonitorControl | 外部モニターの明るさ・音量をキーボードで変える |
| IINA / Keka | 動画 / 圧縮ファイル |
| choose-gui | Cmd+Option+h の母艦の選択の小窓 (`scripts/hub-choose`) |

既定のアプリ (PDF は Skim、動画は IINA、圧縮ファイルは Keka) は `system/macos/default-apps.duti` に書いてあり、`scripts/macos-defaults` が当てる。

## Omarchy との対応表

| やりたいこと | Omarchy | Mac |
|---|---|---|
| ワークスペースを移る | SUPER+1〜9 | Option+1〜9 (AeroSpace) |
| 窓を別のワークスペースへ | SUPER+SHIFT+1〜9 | Option+Shift+1〜9 |
| 隣の窓へ | SUPER+矢印 | Option+h/j/k/l |
| 窓を動かす | SUPER+SHIFT+矢印 | Option+Shift+h/j/k/l |
| 端末を開く | SUPER+Enter | Option+Enter |
| 窓を閉じる | SUPER+W | Option+w (アプリごと終わらせるのは Cmd+Q) |
| 全画面 | SUPER+F | Option+f |
| 浮かせる / 並べる | SUPER+T | Option+t |
| 並べる向き | SUPER+J | Option+/ |
| ランチャー・メニュー | SUPER+Space | Cmd+Space (Raycast) |
| 母艦を開く | SUPER+ALT+H | Cmd+Option+h (画面中央の小窓で選ぶ) |
| fleet top | SUPER+ALT+M | Cmd+Option+m |
| コピー / 貼り付け | SUPER+C / SUPER+V | Cmd+C / Cmd+V |
| スクリーンショット | PrintScreen | Cmd+Shift+4 (範囲)、Cmd+Shift+5 (メニュー)。保存先は ~/Pictures/Screenshots |
| 画面のロック | — | Ctrl+Cmd+Q |
| 英数 / かな | 半角/全角 | 左 Command / 右 Command を単独で押す (JIS 配列なら [英数] [かな] キーも使える) |
| CapsLock | — | Control (Karabiner) |

WezTerm の中 (Linux と同じものが多い):

| やりたいこと | キー |
|---|---|
| 新しいタブ / タブを閉じる | Cmd+T / Cmd+W |
| タブを番号で選ぶ | Cmd+1〜9 (LEADER+1〜9 も使える) |
| 隣のタブ (母艦のタブでは母艦の窓) | Option+← / → |
| LEADER | Ctrl+q (Linux と同じ) |
| 母艦の一覧 | LEADER+Shift+H |
| バックスラッシュ | [¥] キー (¥ は Option+[¥]) |

## 初めての Mac で戸惑うところ

- **Cmd と Ctrl:** アプリのショートカットは Cmd (Linux の Ctrl の役)。端末の中の Ctrl+C・Ctrl+R などは Linux と同じ Ctrl のまま。
- **窓を閉じてもアプリは終わらない:** 赤いボタンや Cmd+W は窓を閉じるだけ。終わらせるのは Cmd+Q。
- **隠しファイル:** Finder で Cmd+Shift+. を押すと見える (macos-defaults を流していれば最初から見える)。
- **端末から開く:** `open .` で今のフォルダを Finder で、`open file.pdf` で既定のアプリで開く。
- **クリップボード:** `pbcopy` / `pbpaste` (Linux の wl-copy / wl-paste の代わり)。
- **アプリとコマンドの入れ方:** `brew install <名前>` (コマンド)、`brew install --cask <名前>` (アプリ)。
  ずっと使うものは `packages/Brewfile` に書いてコミットする。開発用の CLI は mise (`mise use -g <名前>`)。
- **更新:** `mise run update` (Homebrew とアプリ)、`mise run update-tools` (mise のツール)。macOS 本体はシステム設定の「ソフトウェアアップデート」。
- **スクリプトの動き:** zsh では Homebrew の GNU 版のコマンド (`sed`・`date`・`readlink` など) が macOS 版より前にあるので、Linux と同じ書き方で動く。
  macOS 版が要るときは `/usr/bin/sed` のようにフルパスで呼ぶ。

## ssh の鍵

パスフレーズを付けて作り、キーチェーンに覚えさせる (再起動してもパスフレーズを聞かれない。`ssh/.ssh/config` の `UseKeychain`)。

```bash
ssh-keygen -t ed25519 -C "<この Mac の名前>"
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub
```

公開鍵 (`.pub`) を母艦の `~/.ssh/authorized_keys` と GitHub に登録する。lab は Tailscale SSH なので鍵は要らない。

## git 外の設定

機材の名前やアドレスは公開リポジトリに書かず、`~/.config/dotfiles/` (自分だけ読める) に置く。

| ファイル | 中身 | 使うもの |
|---|---|---|
| `claude-hub` | 母艦の ssh 先を 1 行 (`ユーザー@ホスト`) | `hub`、WezTerm の母艦の一覧、Cmd+Option+h |
| `fleet.toml` | 機材の一覧 (見本: `presets/fleet.example.toml`) | `fleet` |
| `ssh_config` | ssh の別名 (`lab`・`desktop` など) | `ssh/.ssh/config` が Include する |
| `known_hosts` | 母艦と lab の ssh のホスト鍵 (確かめたもの) | `cat ~/.config/dotfiles/known_hosts >> ~/.ssh/known_hosts` で足す |

X13 や母艦にあるものを写すのが早い。写したら `chmod 700 ~/.config/dotfiles && chmod 600 ~/.config/dotfiles/*`。

## Omarchy から来ないもの

- テーマの同期 (Omarchy のテーマに WezTerm・fzf・bat の色を合わせる仕組み): Mac では WezTerm の既定の配色になる
- バー (omarchy-shell) とバーの通知: ジョブの終わりはスマホの ntfy と、WezTerm の通知で知る
- Hyprland の設定 (`hypr`・`quattro`)・keyd (`system/keyd`)・電池の上限 (`system/battery`)
