# WezTerm 完全ガイド

Linux (Omarchy / Hyprland が主。Ubuntu でも動く) 向けの WezTerm 設定リファレンスです。  
WezTerm を初めて使う方にも分かるよう、基本概念から応用機能まで全てを解説しています。

---

## 目次

1. [WezTerm とは](#1-wezterm-とは)
2. [基本概念と用語](#2-基本概念と用語)
3. [セットアップ](#3-セットアップ)
4. [設定ファイルの構成](#4-設定ファイルの構成)
5. [基本操作](#5-基本操作)
6. [タブ操作](#6-タブ操作)
7. [ペイン操作](#7-ペイン操作)
8. [スクロールと履歴](#8-スクロールと履歴)
9. [テキスト選択とコピー](#9-テキスト選択とコピー)
10. [コピーモード（Vim互換）](#10-コピーモードvim互換)
11. [検索モード](#11-検索モード)
12. [設定モード（リサイズ）](#12-設定モードリサイズ)
13. [ワークスペース](#13-ワークスペース)
14. [QuickSelect（画面内テキストの高速選択）](#14-quickselect画面内テキストの高速選択)
15. [LEADERキー操作一覧](#15-leaderキー操作一覧)
16. [拡張モジュール](#16-拡張モジュール)
17. [ステータスバー](#17-ステータスバー)
18. [タブ表示の仕組み](#18-タブ表示の仕組み)
19. [外観のカスタマイズ](#19-外観のカスタマイズ)
20. [カスタマイズの手引き](#20-カスタマイズの手引き)
21. [依存ツール一覧](#21-依存ツール一覧)
22. [トラブルシューティング](#22-トラブルシューティング)
23. [全キーバインド早見表](#23-全キーバインド早見表)

---

## 1. WezTerm とは

[WezTerm](https://wezfurlong.org/wezterm/) は、Rust で開発された高機能ターミナルエミュレータです。  
主な特徴は以下の通りです：

- **GPU アクセラレーション**: WebGPU を利用した高速描画
- **Lua で設定**: 設定ファイルが Lua スクリプトなので、条件分岐やループなどプログラム的な制御が可能
- **タブ・ペイン・ワークスペース**: tmux なしでも画面分割やセッション管理が可能
- **ホットリロード**: 設定ファイルを保存するだけで即座に反映
- **クロスプラットフォーム**: Linux, macOS, Windows で同じ設定ファイルが使える
- **内蔵マルチプレクサ**: SSH 越しのセッション維持が可能
- **Nerd Fonts 対応**: アイコンフォントをネイティブに表示

---

## 2. 基本概念と用語

WezTerm を使いこなすために、以下の概念を理解しておくことが重要です。

### ウィンドウ (Window)

WezTerm のアプリケーションウィンドウそのものです。`SUPER + n` で新しいウィンドウを開けます。  
1つのウィンドウには複数の**タブ**が含まれます。

### タブ (Tab)

ブラウザのタブと同じ概念です。画面下部のタブバーに一覧が表示されます。  
各タブには1つ以上の**ペイン**が含まれます。  
画面上端には、今のアプリでよく使うキーを並べた帯（cheatbar、[16章](#16-拡張モジュール)）があります。

```
┌─────────────────────────────────────────┐
│ [wezterm] ^Q g project ^Q l …      tip  │ ← 上の帯
│ ┌─────────────────────────────────────┐ │
│ │ タブ1の内容（ペインが1つ以上）          │ │
│ └─────────────────────────────────────┘ │
│ [タブ1] [タブ2] [タブ3]     ← タブバー     │
└─────────────────────────────────────────┘
```

### ペイン (Pane)

タブ内をさらに分割した領域です。1つのペインに1つのシェル（ターミナル）が動いています。  
tmux の「ペイン」と同じ概念です。

```
┌──────────┬──────────┐
│ ペイン1   │ ペイン2   │  ← 横分割
├──────────┤          │
│ ペイン3   │          │  ← 縦分割
└──────────┴──────────┘
```

### ワークスペース (Workspace)

複数のウィンドウ・タブをグループにまとめたものです。  
「プロジェクトA用のワークスペース」「メモ用のワークスペース」のように、作業を切り替えるのに使います。  
tmux の「セッション」に相当します。

### LEADER キー

tmux の prefix キーと同じ仕組みです。本設定では **`CTRL + q`** がLEADERキーです。  
LEADER を押した後、**2秒以内**に次のキーを押すことで、様々な操作を実行できます。

```
CTRL + q を押す（一度離す）→ 2秒以内に次のキーを押す
例: CTRL+q → d  =  縦分割
```

### モード

WezTerm にはいくつかの「モード」があり、モードに入ると通常のキー入力が一時的に別の動作になります。

| モード名 | 入り方 | 用途 |
|----------|--------|------|
| **通常モード** | デフォルト | 普通のターミナル操作 |
| **コピーモード** | `CTRL + SHIFT + x` | Vim のようにカーソルを動かしてテキストをコピー |
| **検索モード** | コピーモード中に `/` | テキスト検索 |
| **設定モード** | `LEADER + s` | ペインのサイズを自在にリサイズ |
| **ワークスペースモード** | `LEADER + w` | ワークスペースの選択・作成 |

### 修飾キーの表記

| 表記 | キー | 備考 |
|------|------|------|
| `SUPER` | Windows キー / Super キー | Hyprland が `SUPER + 数字/T/W/Space/F` などを先に取るので、それらは WezTerm では使わない |
| `CTRL` | Control キー | |
| `SHIFT` | Shift キー | |
| `ALT` | Alt キー | |
| `LEADER` | `CTRL + q` → 離す → 次のキー | 2秒のタイムアウトあり |

### キー表記の読み方

```
CTRL + SHIFT + x     →  3つのキーを同時に押す
LEADER + d           →  CTRL+q を押して離し、その後 d を押す
ALT + [              →  Alt と [ を同時に押す
LEADER + SHIFT + h   →  CTRL+q を押して離し、その後 Shift+h (= H) を押す
```

---

## 3. セットアップ

### 前提条件

| ツール | 必須 | 用途 |
|--------|------|------|
| [WezTerm](https://wezfurlong.org/wezterm/) | ✅ | ターミナル本体 |
| [JetBrains Mono](https://www.jetbrains.com/mono/) | ✅ | フォント |
| [Nerd Fonts](https://www.nerdfonts.com/) | ✅ | タブやステータスバーのアイコン表示 |
| [GNU Stow](https://www.gnu.org/software/stow/) | ✅ | シンボリックリンク管理 |
| [fzf](https://github.com/junegunn/fzf) | ⚠️ 推奨 | Claude セッション切替 |
| [git](https://git-scm.com/) | ⚠️ 推奨 | ステータスバーのブランチ表示 |
| `rsvg-convert` (librsvg) | ⚠️ 推奨 | 上の帯・枠の画像生成 |

### インストール手順

```bash
# 1. WezTerm のインストール
#   Arch / Omarchy: sudo pacman -S wezterm (公式 extra。今は Wayland の問題が解消した新しいビルドなので nightly は要らない)
#   Ubuntu:
curl -fsSL https://apt.fury.io/wez/gpg.key | sudo gpg --yes --dearmor -o /usr/share/keyrings/wezterm-fury.gpg
echo 'deb [signed-by=/usr/share/keyrings/wezterm-fury.gpg] https://apt.fury.io/wez/ * *' | sudo tee /etc/apt/sources.list.d/wezterm.list
sudo apt update
sudo apt install wezterm

# 2. フォントのインストール (Ubuntu)
sudo apt install fonts-jetbrains-mono

# 3. dotfiles のリンク
cd ~/dotfiles
stow -v wezterm
```

### 設定ファイルの場所

WezTerm は以下の順序で設定ファイルを探します（先に見つかったものを使用）：

1. `~/.wezterm.lua` ← **これがあると `.config` 以下は無視されます！**
2. `~/.config/wezterm/wezterm.lua` ← 本設定はここに配置

> **注意**: ホームディレクトリ直下に `~/.wezterm.lua` がある場合は削除してください。

### 設定の反映方法

| 方法 | 操作 | 説明 |
|------|------|------|
| 自動リロード | ファイル保存 | `automatically_reload_config = true` により自動検知 |
| 手動リロード | `SUPER + r` | 強制的にリロード |
| 手動リロード | `CTRL + SHIFT + R` | 予備のリロードキー |
| 完全リセット | WezTerm を閉じて再起動 | リロードで反映されない場合に使う |

> **重要**: Lua の構文エラーがある場合、WezTerm は最後に成功した設定を使い続けます。  
> エラーがあると画面上部に赤いバナーが表示されます。

---

## 4. 設定ファイルの構成

```
~/.config/wezterm/
├── wezterm.lua              # エントリポイント（一般設定 + モジュール読み込み）
├── appearance.lua           # テーマ、ウィンドウ外観、タブバースタイル
├── omarchy_theme.lua        # Omarchyの現在パレットをWezTermへ変換
├── keymaps.lua              # キーバインド定義（全モード含む）
├── statusbar.lua            # ステータスバー（workspace, CWD, Git, SSH）
├── tab.lua                  # タブ描画ロジック（プロセス検出, アイコン）
├── workspace.lua            # ワークスペース管理
├── workspace_color.lua      # ワークスペース名 → 色 (左下・アクティブタブ・カーソル・枠で共通)
├── modules/
│   ├── cheatbar.lua         # 上端のキー一覧の帯 + tips + 背景レイヤーの一元管理
│   ├── frame.lua            # 窓の内側のワークスペース色の角丸枠 (SVG)
│   ├── opacity.lua          # 背景の透過度 (cheatbar の背景レイヤーへ渡す)
│   ├── background.lua       # Omarchy壁紙を背景に敷くトグル (LEADER+i)
│   ├── claude_session.lua   # Claude Code セッション切替 (状態・プレビュー付き)
│   ├── project_cockpit.lua  # zoxideからプロジェクトworkspaceを起動 (Dev Layout / .cockpit.lua)
│   ├── aws_profile.lua      # AWS プロファイル選択 (aws があるときだけ読む)
│   ├── translate.lua        # テキスト翻訳 (plamo-translate があるときだけ読む)
│   ├── colorscheme.lua      # カラースキーム切替
│   ├── session.lua          # セッション保存・起動時復元 (自動保存 + ペイン分割)
│   ├── resurrect.lua        # resurrect.wezterm による定期保存と選択復元
│   ├── notify.lua           # デスクトップ・ベル通知
│   ├── smart_open.lua       # URL / パス / path:line / owner/repo / Hash の自動判別
│   ├── hyperlinks.lua       # owner/repo#123・#123・path:line をクリックで開く
│   ├── ssh_domains.lua      # tailscale のピア / ~/.ssh/config を SSH ドメインとして開く
│   ├── hub.lua              # Claude の母艦 (scripts/claude-hub) を開く
│   ├── palette.lua          # コマンドパレットに自作操作を追加 (最後に読む)
│   ├── ui.lua               # ヘッダーとフッターで共有するピル部品・色 (ライブラリ)
│   ├── gitinfo.lua          # .git を直接読んでブランチ・ルートを得る (ライブラリ)
│   └── memo.lua             # 設定の読み直しをまたいで外部コマンドの結果を覚える (ライブラリ)
└── scripts/
    └── preview_claude_session.lua  # fzf プレビュー用
```

### 設計パターン

すべてのモジュールは統一されたパターンで書かれています：

```lua
local module = {}

function module.apply_to_config(config)
  -- ここで config に設定を追加する
end

return module
```

`wezterm.lua` がすべてのモジュールをこの形式で読み込みます：

```lua
require("appearance").apply_to_config(config)
require("keymaps").apply_to_config(config)
-- ...
```

`ui` / `gitinfo` / `memo` / `frame` は `apply_to_config` を持たない部品で、他のモジュールから `require` されます。  
`palette` は `config.keys` を参照するので最後に読みます。

> **読み込みの重さに注意**: WezTerm は `set_config_overrides` のたびに `wezterm.lua` を最初から実行し直します（cheatbar が nvim を開く・閉じるたびに呼ぶ）。  
> そのため `config_builder()` は使わず、外部コマンドの結果は `modules/memo` に覚えさせ、git は `modules/gitinfo` でファイルを直接読みます。

---

## 5. 基本操作

### ウィンドウ操作

| キー | 動作 |
|------|------|
| `SUPER + n` | 新しいウィンドウを開く |
| `ALT + Enter` | フルスクリーン切替 |
| `SUPER + r` | 設定ファイルをリロード |
| `CTRL + SHIFT + R` | 設定ファイルをリロード（予備） |

### デバッグ・開発ツール

| キー | 動作 |
|------|------|
| `LEADER + .` | デバッグオーバーレイ （Lua REPL + ログ閲覧）|
| `CTRL + SHIFT + P` | コマンドパレット（全コマンドを検索・実行） |

> **デバッグオーバーレイ**では、`wezterm.log_info()` で出力したログの確認や、  
> Lua コードのリアルタイム実行（REPL）ができます。

### コマンドパレット

`CTRL + SHIFT + P` で開くコマンドパレットは、WezTerm の全アクションを検索して実行できる万能ツールです。  
キーバインドを忘れた場合でも、ここからほぼ全てのコマンドにアクセスできます。  
先頭には自作の LEADER 操作が説明付きで並びます（`modules/palette.lua`）。

### フォントサイズ変更

画面の文字サイズを動的に変更できます。プレゼンテーション時やモニタを切り替えた時に便利です。  
上の帯とタブバーの文字も一緒に大きさが変わります。

| キー | 動作 |
|------|------|
| `SUPER + =` / `SUPER + SHIFT + ;` | フォントを大きくする（JIS 配列の `+` キーでも効く） |
| `SUPER + -` | フォントを小さくする |
| `SUPER + 0` | フォントサイズをリセット（デフォルトに戻す） |

> **補足**: WezTerm 既定の `CTRL + =` / `CTRL + -` / `CTRL + 0` も使えます。  
> `SUPER + i` / `SUPER + o` は Hyprland（入力言語切替・pop out）に取られるので使っていません。

### その他の便利機能

| キー | 動作 |
|------|------|
| `CTRL + SHIFT + U` | 文字・絵文字セレクター（CharSelect）|
| `Shift + Enter` | 改行コード（`\n`）を送信 |
| `LEADER + /` | チートシート（キー・スニペット一覧）を全画面で開く |

> **`Shift + Enter`** は Claude Code など、Enter がコマンド実行になるアプリで「改行だけしたい」時に使います。

---

## 6. タブ操作

タブはブラウザのタブと同じで、複数のターミナルセッションを切り替えるのに使います。  
本設定ではタブバーは**画面の下部**に表示されます。

### タブの作成と切替

| キー | 動作 |
|------|------|
| `CTRL + SHIFT + T` | 新しいタブを作成（WezTerm 既定） |
| `LEADER + q` | 現在のタブを閉じる（確認ダイアログあり） |
| `CTRL + Tab` / `ALT + →` | 次のタブに切替 |
| `CTRL + SHIFT + Tab` / `ALT + ←` | 前のタブに切替 |
| `ALT + SHIFT + ←/→` | タブの並びを左右に入れ替え |
| `LEADER + 1` 〜 `LEADER + 8` | タブ1〜8に直接ジャンプ |
| `LEADER + 9` | 最後のタブにジャンプ |

> `SUPER + T` / `SUPER + W` / `SUPER + 数字` は Hyprland が使うので、タブ操作は上のキーにしています。  
> タブを切り替えると、上の帯のキー一覧もすぐ切り替わります。

### タブのリネーム

| キー | 動作 |
|------|------|
| `LEADER + ,` | タブに任意のタイトルをつける |

1. `CTRL + q` を押して離す
2. `,`（カンマ）を押す
3. テキスト入力欄が表示されるので、好きな名前を入力して Enter
4. 空文字で Enter を押すと、タイトルがリセットされます

---

## 7. ペイン操作

ペインは、1つのタブ内を複数の領域に分割する機能です。  
tmux を使わなくても、WezTerm だけで画面分割ができます。

### ペインの作成

| キー | 動作 | イメージ |
|------|------|----------|
| `LEADER + r` | 横に分割（右に新しいペイン） | `[A] → [A][B]` |
| `LEADER + d` | 縦に分割（下に新しいペイン） | `[A] → [A]` / `[B]` |

### ペイン間の移動

| キー | 動作 |
|------|------|
| `CTRL + SHIFT + h` | 左のペインに移動 |
| `CTRL + SHIFT + j` | 下のペインに移動 |
| `CTRL + SHIFT + k` | 上のペインに移動 |
| `CTRL + SHIFT + l` | 右のペインに移動 |
| `CTRL + :` | ペイン選択UI（番号付きで選べる） |

### ペインの操作

| キー | 動作 |
|------|------|
| `LEADER + x` | 現在のペインを閉じる（確認付き） |
| `LEADER + f` | 現在のペインをズーム（全画面化 ↔ 元に戻す） |

> **ズーム**: ペインが複数ある時に `LEADER + f` を押すと、現在のペインだけが全画面になります。  
> もう一度押すと元のレイアウトに戻ります。ズーム中はタブに虫眼鏡アイコン（󰍉）が表示されます。

分割中は、操作していない側のペインが暗く（彩度 0.6・明度 0.45）表示されます。

### ペインの最小化と復元

| キー | 動作 |
|------|------|
| `CTRL + SHIFT + c` | 文字を選んでいなければ、ペインを1行に最小化 / 元の高さに復元 |

最小化されたペインには `◀ Pane Focused ▶` というラベルが表示されます。  
もう一度同じキーを押すと、元のサイズに戻ります。  
文字を選んでいるときは、WezTerm 既定どおりコピーになります。Omarchy の `SUPER + C`（Universal copy）は端末に `CTRL + SHIFT + C` を送るので、選択中にコピーにしておかないと `SUPER + C` でペインが縮んでしまうためです。

---

## 8. スクロールと履歴

ターミナルの出力履歴をさかのぼるための操作です。

### ページスクロール

| キー | 動作 |
|------|------|
| `SHIFT + PageUp` | 1ページ上にスクロール |
| `SHIFT + PageDown` | 1ページ下にスクロール |
| `ALT + CTRL + p` | 半ページ上にスクロール |
| `ALT + CTRL + n` | 半ページ下にスクロール |

### プロンプトジャンプ（SemanticZone）

WezTerm は Shell Integration（シェル統合）を使って、各コマンド的の「プロンプト」の位置を記録しています。  
これにより、コマンドの境界を瞬時にジャンプできます。

| キー | 動作 |
|------|------|
| `ALT + [` | 前のプロンプト（コマンドの開始位置）にジャンプ |
| `ALT + ]` | 次のプロンプト（コマンドの開始位置）にジャンプ |

> **使用例**: 長い `make` の出力を見た後、`ALT + [` を何回か押すと、  
> 各コマンドの先頭に素早く戻れます。`less` や `grep` するより速い場合があります。

### マウスでのスクロール

マウスホイールでもスクロールできます。これは WezTerm のデフォルト動作です。

---

## 9. テキスト選択とコピー

### マウスによる選択（デフォルト動作）

| 操作 | 動作 |
|------|------|
| ドラッグ | テキストを選択 |
| ダブルクリック | 単語を選択 |
| トリプルクリック | 行全体を選択 |
| `CTRL` + クリック | URL をブラウザで開く |

`owner/repo#123`（GitHub の Issue/PR）、`#123`（今いるリポジトリの Issue/PR、`gh browse`）、  
`path/file.ext:120`（Neovim で該当行）もクリックで開けるリンクになります（`modules/hyperlinks.lua`）。

### キーボードによるコピー＆ペースト

| キー | 動作 |
|------|------|
| `SUPER + c` | 選択中のテキストをクリップボードにコピー（Omarchy の Universal copy） |
| `SUPER + v` | クリップボードからペースト（Omarchy の Universal paste） |
| `CTRL + SHIFT + V` | クリップボードからペースト（WezTerm 既定） |

### QuickSelect（後述）と コピーモード（後述）

マウスを使わずにテキストを選択する強力な方法が2つあります：
- **QuickSelect** (`CTRL + SHIFT + Space`): 画面内の URL やパスに素早くジャンプ
- **コピーモード** (`CTRL + SHIFT + x`): Vim のようにカーソルを動かして選択

---

## 10. コピーモード（Vim互換）

コピーモードは、マウスを使わずにキーボードだけでテキストを選択・コピーするための強力なモードです。  
Vim のキーバインドをベースにしています。

### コピーモードに入る・出る

| キー | 動作 |
|------|------|
| `CTRL + SHIFT + x` | コピーモードに入る |
| `q` / `Escape` / `CTRL + c` | コピーモードを終了 |

コピーモード中は、左下のワークスペース表示が黄色（テーマの color3）になり、右側に操作ヒントが出ます。

### カーソル移動

| キー | 動作 | Vim との対応 |
|------|------|-------------|
| `h` | 左に移動 | ← |
| `j` | 下に移動 | ↓ |
| `k` | 上に移動 | ↑ |
| `l` | 右に移動 | → |
| `w` | 次の単語の先頭へ | word forward |
| `b` | 前の単語の先頭へ | word backward |
| `e` | 単語の末尾へ | word end |
| `g` | スクロールバッファの先頭（一番上）へ | `gg` 相当 |
| `G` | スクロールバッファの末尾（一番下）へ | `G` |
| `^` / `$` | 行頭 / 行末へ移動 | `^`, `$` |
| `o` / `O` | 選択範囲の反対の端へカーソルを移動 | `o`, `O` |
| `H` / `M` / `L` | 画面内（上、中、下）へ移動 | `H`, `M`, `L` |
| `[` / `]` | 前のプロンプト / 次のプロンプト（コマンド位置）へ移動 | `[` , `]` |

### ページスクロール

| キー | 動作 |
|------|------|
| `CTRL + u` / `CTRL + d` | 半ページ上 / 下にスクロール |
| `CTRL + b` / `CTRL + f` | 1ページ上 / 下にスクロール |

### 文字ジャンプ（f/t 系）

画面内の特定の文字めがけてカーソルを瞬時に移動させる機能です。

| キー | 動作 | 例 |
|------|------|------|
| `f` + 文字 | その文字の上に前方ジャンプ | `f(` → 次の `(` に移動 |
| `F` + 文字 | その文字の上に後方ジャンプ | `F"` → 前の `"` に移動 |
| `t` + 文字 | その文字の直前に前方ジャンプ | `t)` → 次の `)` の1つ手前に移動 |
| `T` + 文字 | その文字の直前に後方ジャンプ | |
| `;` | 直前のジャンプを同じ方向に繰り返す | |
| `,` | 直前のジャンプを逆方向に繰り返す | |

### テキスト選択

| キー | 動作 |
|------|------|
| `v` | 文字単位の選択を開始（もう一度押すと解除） |
| `V` | 行単位の選択を開始 |
| `CTRL + v` | 矩形（ブロック）選択を開始 |

1. まず `v` で選択を開始
2. `h` / `j` / `k` / `l` や `w` / `b` で範囲を広げる
3. `y` でコピー

### コピー

| キー | 動作 |
|------|------|
| `y` | 選択範囲をクリップボードにコピー（コピーモードは終了しない） |
| `Shift + Y` | 選択範囲を翻訳して表示（translate モジュール。`plamo-translate` がある時だけ） |

### 検索との連携

| キー | 動作 |
|------|------|
| `/` | 検索モードに入る（後述） |

> コピーモードの表は丸ごと置き換えているため、`n` / `N` は割り当てていません。マッチ間の移動は検索モード内の `CTRL + n` / `CTRL + p` で行います。

### 使用例：エラーメッセージをコピーする

1. `CTRL + SHIFT + x` でコピーモードに入る
2. `ALT + [` で前のコマンドのプロンプトにジャンプ（通常モード時）  
   または `g` でバッファ先頭に移動、`/error` で検索
3. `V` で行選択を開始
4. `j` を何回か押して範囲を広げる
5. `y` でコピー
6. `q` で終了

---

## 11. 検索モード

コピーモード中に `/` を押すと、検索モードに入ります。  
画面下部に検索バーが表示され、テキストを検索できます。

### 検索モードの操作

| キー | 動作 |
|------|------|
| 文字入力 | 検索文字列を入力 |
| `CTRL + n` | 次のマッチに移動してコピーモードに戻る |
| `CTRL + p` | 前のマッチに移動してコピーモードに戻る |
| `CTRL + r` | 検索モード（正規表現、大文字小文字など）を切り替える |
| `CTRL + u` | 検索文字列をクリアする |
| `CTRL + x` | パターンを確定し、その位置でコピーモードに戻る |
| `Escape` | 検索をキャンセル |

### 通常モードからの検索

コピーモードに入らなくても、`CTRL + SHIFT + F` で直接検索を開始できます（`SUPER + F` は Hyprland のフルスクリーン）。

---

## 12. 設定モード（リサイズ）

ペインのサイズを細かく調整するための専用モードです。

### 設定モードに入る・出る

| キー | 動作 |
|------|------|
| `LEADER + s` | 設定モードに入る |
| `Escape` または `q` | 設定モードを終了 |

設定モード中は、ステータスバーのワークスペース名が**緑色**（テーマの color2）になります。

### 1行ずつリサイズ

| キー | 動作 |
|------|------|
| `h` | 左に1行分縮める/広げる |
| `l` | 右に1行分縮める/広げる |
| `k` | 上に1行分縮める/広げる |
| `j` | 下に1行分縮める/広げる |

何度も押すことで、少しずつサイズを調整できます。

### パーセンテージ指定（ペインの高さ）

| キー | 高さ |
|------|------|
| `1` | 10% |
| `2` | 20% |
| `3` | 30% |
| `4` | 40% |
| `5` | 50% (画面の半分) |
| `6` | 60% |
| `7` | 70% |
| `8` | 80% |
| `9` | 90% |

### パーセンテージ指定（ペインの幅）

| キー | 幅 |
|------|------|
| `CTRL + 1` | 10% |
| `CTRL + 2` | 20% |
| `CTRL + 3` | 30% |
| `CTRL + 4` | 40% |
| `CTRL + 5` | 50% (画面の半分) |
| `CTRL + 6` | 60% |
| `CTRL + 7` | 70% |
| `CTRL + 8` | 80% |
| `CTRL + 9` | 90% |

### 使用例：コードとターミナルを7:3で分ける

1. `LEADER + d` で縦分割
2. `LEADER + s` で設定モードに入る
3. `7` を押す（上のペインが70%、下が30%になる）
4. `Escape` で設定モードを出る

---

## 13. ワークスペース

ワークスペースは、タブやペインのセットをまるごと切り替える機能です。  
プロジェクトごとに別々の作業環境を用意し、瞬時に行き来できます。

### 特別なワークスペース

| 名前 | 用途 | 切替キー |
|------|------|----------|
| `default` | デフォルトのワークスペース | 自動 |
| `scratch` | 一時的なメモやコマンド実行用 | `LEADER + Space` |

> `scratch` は「トグル」式で、押すたびに行って帰ってを繰り返します。

### ワークスペース操作

| キー | 動作 |
|------|------|
| `LEADER + Space` | scratch ワークスペースをトグル（行く/戻る） |
| `LEADER + ]` | 次のワークスペースへ（scratchをスキップ） |
| `LEADER + [` | 前のワークスペースへ（scratchをスキップ） |
| `LEADER + w` | ワークスペース一覧をfuzzy検索して選択 |

> 以前の `CTRL + SUPER + s/n/p` は Omarchy (Quattro) の Share / Network / Power に取られるので LEADER へ移しました。

### ワークスペースの色

ワークスペースごとに色が決まり（`default` はテーマのアクセント色、それ以外は名前から固定的に選ぶ）、  
左下のワークスペース名・アクティブタブ・カーソル・窓の内側の枠がその色になります（`workspace_color.lua`）。

### 新しいワークスペースを作成する

1. `LEADER + w` でワークスペース選択画面を開く
2. `Shift + C` を押す
3. 名前を入力して `Enter`
4. その名前の新しいワークスペースに切り替わり、新しいタブが開きます

---

## 14. QuickSelect（画面内テキストの高速選択）

画面に表示されている URL、ファイルパス、IP アドレス、Git ハッシュなどを、  
マウスを使わずに素早く選択してクリップボードにコピーする機能です。

### 使い方

1. `CTRL + SHIFT + Space` を押す（`SUPER + Space` は Omarchy メニュー）
2. 画面内の URL やパスにラベル（a, b, c...）が付く
3. 対応するラベルキーを押すとクリップボードにコピーされる

### 認識されるパターン

| パターン | 例 |
|----------|------|
| URL | `https://github.com/user/repo` |
| AWS ARN | `arn:aws:s3:::bucket-name` |
| ファイルパス | `/home/user/.config/wezterm/wezterm.lua` |
| Git ハッシュ | `a1b2c3d` (7〜40文字の16進数) |
| IP アドレス | `192.168.1.1` |

### スマートURL開き（拡張機能）

`LEADER + o` を押すと、パターンに応じて**適切なアプリで開く**ことができます：

| 検出パターン | 動作 |
|-------------|------|
| URL (`http://...`) | ブラウザで開く |
| `path:line` (`/path/to/file:120`) | Neovim で該当行を開く |
| ファイルパス (`/path/to/file`, `~/...`) | Neovim で開く |
| `owner/repo` | GitHub のリポジトリをブラウザで開く |
| Git ハッシュ | `git show` で差分を表示 |

---

## 15. LEADERキー操作一覧

**LEADER = `CTRL + q`** を押して離してから、2秒以内に以下のキーを入力します。

### ペイン

| キー | 動作 |
|------|------|
| `LEADER + r` | 右に分割（横分割） |
| `LEADER + d` | 下に分割（縦分割） |
| `LEADER + x` | 現在のペインを閉じる |
| `LEADER + f` | ペインのズーム切替 |

### タブ・ワークスペース・テーマ

| キー | 動作 |
|------|------|
| `LEADER + ,` | タブのリネーム |
| `LEADER + q` | タブを閉じる |
| `LEADER + 1`〜`9` | タブ番号で移動（9 は最後のタブ） |
| `LEADER + Space` | scratch ワークスペースをトグル |
| `LEADER + ]` / `[` | 次 / 前のワークスペース |
| `LEADER + t` | カラースキーム切替（500+ のテーマから fuzzy検索） |
| `LEADER + i` | Omarchy壁紙を背景に敷くトグル |

### ツール

| キー | 動作 |
|------|------|
| `LEADER + l` | ランチャー（Lazygit / Neovim / Yazi / Claude / gh-dash / btop を起動） |
| `LEADER + g` | Project Cockpit（zoxideからworkspaceと起動レシピを選択） |
| `LEADER + b` | スクロールバックバッファをフル画面の Neovim で開く |
| `LEADER + z` | 直前のコマンドと出力をまとめてコピー |
| `LEADER + o` | スマートオープン（URL / パス / ハッシュを選んで開く） |
| `LEADER + c` | Claude Code セッション切替（fzf、状態・プレビュー付き） |
| `LEADER + h` | SSH: tailscale のピア / `~/.ssh/config` のホストを新しいタブで開く |
| `LEADER + SHIFT + h` | Claude の母艦を開く（窓・リポジトリを選ぶ） |
| `LEADER + p` | AWS プロファイル選択（`aws` がある時だけ） |
| `LEADER + n` | 上の帯の tip を次へ進める（全文を通知でも表示） |
| `LEADER + /` | チートシート |
| `LEADER + SHIFT + s` | セッションを手動保存（5分毎の自動保存もあり） |
| `LEADER + SHIFT + d` | セッションのリセット（保存履歴を削除） |
| `LEADER + SHIFT + r` | resurrect の保存済みワークスペース / ウィンドウ / タブを選んで復元 |

### モード

| キー | 動作 |
|------|------|
| `LEADER + s` | 設定モード（リサイズ）に入る |
| `LEADER + w` | ワークスペース選択モードに入る |
| `LEADER + .` | デバッグオーバーレイを開く |

LEADER を押している間は、左下の表示が赤い `LEADER` に変わり、右側に主なキーのヒントが出ます。

---

## 16. 拡張モジュール

### modules/cheatbar.lua — 上端のキー一覧の帯

ウィンドウ上端に、**今アクティブなペインのアプリ**でよく使うキーを並べる帯です。  
アプリ（shell / Claude Code / 母艦 / Neovim / Lazygit / Yazi）ごとに中身が切り替わり、先頭にアプリ色のピル、キーは小さなキーキャップで描かれます。幅が足りないと末尾のキーから省かれます。

- **tips**: 帯の右 1/4 に `~/dotfiles/tips/tips.tsv` の tip を5分ごとに巡回表示します。`LEADER + n` で次の tip へ進み、全文が通知でも出ます。
- **仕組み**: WezTerm はタブバー以外に文字を描けないので、テーマ色の SVG を `rsvg-convert` で PNG にし、`config.background` のレイヤーとして上端に敷いて `window_padding.top` で本文を下げています。文字の大きさはセル寸法から決めるので、フォントサイズ変更に連動します。
- **背景レイヤーの一元管理**: `config.background` を使うと `window_background_opacity` / `window_background_image` が効かなくなるため、透過度（opacity）・壁紙（background）・カラースキーム切替（colorscheme）はすべてこのモジュールの `refresh` 経由で背景レイヤーを組み直します。

### modules/frame.lua — ワークスペース色の枠

窓の内側に沿って、ワークスペース色の細い角丸の枠（太さ 1.25px、角の丸みは Hyprland の rounding に合わせて 8px）を描く SVG を作ります。  
cheatbar が背景レイヤーの1枚として窓と同じ大きさで敷き、ワークスペースを切り替えると描き直します。本文は透けたままです。

### modules/session.lua — セッション保存・復元 (B-3)

`LEADER + SHIFT + s` で現在の全ワークスペースとタブ構成を保存し、次回起動時に自動的に復元するモジュールです。

**保存される情報**:
- ワークスペースの状態
- タブの数
- 各タブのカレントディレクトリ (CWD)

**使い方**:
- **手動保存**: `LEADER + SHIFT + s` を押すと `~/.local/share/wezterm/sessions/last.json` に状態を書き出します。
- **自動保存**: 起動中は5分ごとに静かに自動保存されます。
- **リセット**: `LEADER + SHIFT + d` を押すと保存されたセッションファイルを削除します。次回起動時は初期状態で始まります。
- **自動復元**: WezTerm 起動時に最後に保存した状態を自動的にロードします。

> **注記**: ペインの分割はジオメトリから方向・比率を推定して復元するベストエフォート方式です。タブとディレクトリは正確に復元されます。  
> ドロップダウン端末（`WEZTERM_DROPDOWN` が立っている別プロセス）では session / resurrect とも読み込みません。

### modules/resurrect.lua — 定期保存と選択復元

プラグイン [resurrect.wezterm](https://github.com/MLFlexer/resurrect.wezterm) で、15分ごとに全ワークスペース・ウィンドウを（各ペインの画面の文字も最大 2000 行）自動保存します。  
`LEADER + SHIFT + r` で保存済みのワークスペース / ウィンドウ / タブを一覧から選んで復元できます。起動時の自動復元は session.lua の担当です。  
プラグインは初回読み込み時に GitHub から取得されます（取得できない環境では何もしません）。

### modules/notify.lua — 通知連携モジュール (B-5)

WezTerm 上で発生したアクションや、背後で実行していた重い処理の完了をデスクトップ通知 (Toast) で教えてくれます。

**主な機能**:
- **長時間コマンドの完了通知**: シェル上で 30秒以上 かかるようなコマンド（`make` や `sleep` など）が終了した場合、非アクティブな状態の時にデスクトップ通知が表示されます。
- **ベルのデスクトップ通知化**: ベルが鳴ると、音の代わりにデスクトップ通知と画面内のビジュアルフラッシュでお知らせします。

> **注記**: 長時間実行の判断は非常に簡易的なロジックで実装されており、シェル内でアクティブなフォアグラウンドプロセスが何秒間走っていたかを計測しています。

### modules/opacity.lua — 背景の透過度

背景の透過度を決めます。以前はフォーカスで切り替えていましたが、今は**フォーカス中・非フォーカスとも 0.82** です（同じ値なのでフォーカス移動時のチラつきもありません）。

| 状態 | 透過度 |
|------|--------|
| フォーカス中 (`FOCUSED`) | 0.82 |
| 非フォーカス (`UNFOCUSED`) | 0.82 |

> 値は `window_background_opacity` ではなく、cheatbar の背景レイヤーの透過度として反映されます。

### modules/background.lua — 壁紙を背景に敷く

`LEADER + i` で、Omarchy の現在の壁紙を背景に暗く（明度 0.06）敷く / 外すを切り替えます。

### modules/claude_session.lua — Claude Code セッション切替

`LEADER + c` で、現在実行中の Claude Code セッションを全ウィンドウ/全タブからスキャンし、  
fzf のインターフェースでプレビュー付きで切り替えることができます。各セッションには状態（作業中・入力待ち・要対応）の色付き ● が付きます。

**前提**: `fzf` と `lua` がインストールされていること。

### modules/project_cockpit.lua — Project Cockpit

`LEADER + g` でzoxideの履歴からプロジェクトを選び、Dev Layout（nvim + 下30%シェル + lazygitタブ）/ Shell / Neovim / Claude Code / Lazygit / GitHub Dashboard のいずれかを専用workspaceとして起動します。Gitリポジトリ内のサブディレクトリはリポジトリルートへまとめられます。  
プロジェクトルートに `.cockpit.lua` を置くと、独自のレシピを先頭に足せます。

### modules/ssh_domains.lua — SSH ドメイン

`LEADER + h` で、tailscale のピア（Linux のもの）と `~/.ssh/config` の Host を一覧から選び、そのマシンのシェルを新しいタブで開きます。  
WezTerm の SSH ドメインとして開くので、リモート側に wezterm は要りません。一覧は設定読み込み時に作り、1分間覚えておきます。ホスト名はリポジトリに書きません。

### modules/hub.lua — Claude の母艦

`LEADER + SHIFT + h` で、常駐マシン（母艦）の tmux で動いている Claude と、母艦の git リポジトリの一覧から選んで開きます（`scripts/claude-hub` を使用）。

| 選択肢 | 動作 |
|--------|------|
| ● 動いている窓 | その Claude だけを新しいタブで開く |
| ↻ リポジトリ | そこでの前回の会話の続きから (`claude --continue`) |
| ＋ リポジトリ | 母艦のそこで新しい Claude を始める |
| 󰚩 母艦全体 | 全部の窓を行き来できる形でつなぐ |

母艦のタブはタイトル「󰚩 …」で見分けられ、タブと上の帯が母艦の色（紫）になります。母艦のホスト名はリポジトリの外（`~/.config/dotfiles/claude-hub`）に置きます。

### modules/hyperlinks.lua — クリックで開けるリンクの追加

標準の URL 検出に加えて、`owner/repo#123`（GitHub の Issue/PR）、`#123`（今いるリポジトリの Issue/PR を `gh browse` で）、`path/file.ext:120`（ペインの cwd 基準で Neovim の該当行。無いパスは無視）をリンクにします。

### modules/palette.lua — コマンドパレットへの追加

`CTRL + SHIFT + P` のコマンドパレットに、自作の LEADER 操作を説明・アイコン付きで追加します。  
動作は `config.keys` に登録済みのバインドを流用するので、キーを変えてもパレットが追従します（そのため最後に読み込みます）。

### modules/aws_profile.lua — AWS プロファイル選択

`LEADER + p` で、`~/.aws/config` に定義された AWS プロファイルを fuzzy 選択し、  
現在のシェルで `export AWS_PROFILE=選択したプロファイル` を自動実行します。  
`aws` コマンドがある時だけ読み込まれます。

### modules/translate.lua — テキスト翻訳

コピーモード中にテキストを選択した状態で `Shift + Y` を押すと、  
選択したテキストを翻訳して全画面のペイン（`less`）に表示します。

**前提**: `plamo-translate` CLI がインストールされていること。無い場合はこのモジュール自体が読み込まれず、`Shift + Y` も割り当てられません。

### modules/colorscheme.lua — カラースキーム切替

`LEADER + t` で、WezTerm に内蔵されている 500 種類以上のカラースキームを fuzzy 検索し、  
**再起動なしでリアルタイムに切り替え**ることができます（背景レイヤーもスキームの背景色に塗り直します）。

おすすめのスキーム（⭐マーク付き）がリストの先頭に表示されます。

> 切り替えたスキームは WezTerm を再起動すると Omarchy の現在テーマ（`omarchy_theme.lua`）に戻ります。

### modules/smart_open.lua — スマート URL 開き

`LEADER + o` で、画面内の URL / `path:line` / ファイルパス / `owner/repo` / Git ハッシュを自動検出し、  
種類に応じて適切なアプリケーションで開きます（[14章](#14-quickselect画面内テキストの高速選択)）。

### 部品: modules/ui.lua・gitinfo.lua・memo.lua

- **ui.lua**: 上の帯と下のタブバー・ステータスで共有する、角の丸いピル型の部品と色（Omarchy テーマから作る）。
- **gitinfo.lua**: git を起動せずに `.git/HEAD` などを直接読んでリポジトリのルートとブランチを得る（GUI スレッドを止めないため）。
- **memo.lua**: 設定の読み直しをまたいで外部コマンドの結果を `wezterm.GLOBAL` に覚えておく（`stamp` / `ttl` で読み直しを制御）。

---

## 17. ステータスバー

画面下部のタブバーの左右にステータス情報が表示されます。背景は塗らず、色付きアイコン + 淡い文字で並べます。

### 左ステータス

```
 󰕮 default  
```

現在のワークスペース名が表示されます。色はワークスペースの色（[13章](#ワークスペースの色)）で、アクティブなモードに応じて変化します：

| 状態 | 表示 |
|------|------|
| 通常 | ワークスペース色 |
| LEADER 入力待ち | 赤 (color1) で `LEADER` |
| コピーモード中 | 黄 (color3) |
| 設定モード中 | 緑 (color2) |

同じ色がカーソル色にも送られます（`OSC 12`）。

### 右ステータス（情報パネル）

```
󰝰 ~/dotfiles   󰊢 main   12:34
```

以下の情報がアイコン付きで表示されます。タブが増えて幅が足りなくなると、優先度の低いものから隠れます。

| 項目 | 表示条件 | 優先度 | データ取得元 |
|------|----------|--------|-------------|
| 操作ヒント | LEADER / コピー / 設定 / 検索モード中 | 90 | — |
| SSH ホスト名 | SSH接続中のみ | 80 | `user_vars.ssh_host` |
| push 認証の種別 | シェルが設定している時 | 70 | `user_vars.gh_push` |
| Git ブランチ | Gitリポジトリ内のみ | 60 | `.git/HEAD` を直接読む (`modules/gitinfo.lua`) |
| 時刻 | 常に | 50 | `wezterm.strftime` |
| Nix devshell | devshell 内のみ | 40 | `user_vars.nix_shell` |
| カレントディレクトリ | 常に | 30 | `pane:get_current_working_dir()` |
| バッテリー | バッテリーがある時 | 20 | `wezterm.battery_info()` |
| CPU 負荷 / メモリ使用率 | 常に | 10 | `/proc/loadavg`, `/proc/meminfo` |

---

## 18. タブ表示の仕組み

タブタイトルは、実行中のプロセスを自動検出してアイコンと名前を表示します。

### プロセス検出ルール

| 検出対象 | アイコン | 色 | 表示名 |
|----------|---------|------|--------|
| Neovim | (Linux) | 緑 | プロジェクト名 |
| Claude Code | ✳ | オレンジ（入力待ち: 黄 / 要対応: 赤） | プロジェクト名 + ペインタイトル |
| Claude の母艦 | 󰚩 | 紫 | `母艦 <窓の名前>` |
| Docker | 󰡨 | 青 | プロジェクト名 |
| SSH | 󰈀 | 赤 | ホスト名 |
| nb (notebook) | 󰠮 | 紫 | `nb` |
| その他 |  | グレー | ディレクトリ名 |

Claude Code の状態色は、Claude Code の hooks が送る user var（`claude_state`）で変わります。

### タイトルの優先順位

1. **カスタムタイトル**（`LEADER + ,` で設定したもの）
2. **母艦の窓の名前**
3. **SSH ホスト名**
4. **プロセス別の検出タイトル**
5. **カレントディレクトリ名**

### アクティブタブの見た目

- **アクティブ**: ワークスペース色で塗った角丸のピルに、背景色の太字
- **非アクティブ**: ピルなしの淡い文字（幅は同じなので、切り替えても並びが動かない）
- **SSH時のアクティブ**: 赤背景
- **ズーム中**: 虫眼鏡アイコン（󰍉）がタイトル先頭に表示

---

## 19. 外観のカスタマイズ

### 現在のテーマ

- **カラースキーム**: Omarchyの現在テーマに自動追従（`omarchy_theme.lua` が colors.toml を変換。`LEADER + t` で一時変更可能）
- **フォント**: `omarchy font current` の結果（フォールバック: JetBrainsMono Nerd Font → Noto Sans CJK JP、12pt）。斜体だけ Monaspace Radon（入っていれば）
- **ウィンドウ**: タイトルバー・装飾なし（`window_decorations = "NONE"`）。閉じる時の確認なし
- **上の帯**: 今のアプリのキー一覧 + 右に tip（`modules/cheatbar.lua`）
- **枠**: 窓の内側にワークスペース色の細い角丸の線（`modules/frame.lua`）
- **タブバー**: 画面下部、レトロスタイル（`use_fancy_tab_bar = false`。本体フォントで描くのでフォントサイズ変更に追従する）
- **背景透過度**: 0.82（フォーカスの有無にかかわらず同じ）
- **非アクティブペイン**: 暗く表示（彩度 0.6・明度 0.45）
- **描画**: WebGpu（LowPower）、最大 120fps
- **ベル**: 音なし、ビジュアルベル（150ms のフェード）

### Wayland と X11

wezterm 安定版 (20240203) はHyprlandのWaylandでウィンドウが表示されない既知問題があるため、**`enable_wayland` はバージョンから自動で決めます**。  
ビルド日付が 20240203 より新しい（nightly など）なら Wayland ネイティブ、安定版なら XWayland 経由です。`mise run doctor` がこの自動判定の存在を検査します。

---

## 20. カスタマイズの手引き

### カラースキームの恒久的な変更

色は Omarchy の現在テーマ（`colors.toml`）から `omarchy_theme.lua` が作るので、**Omarchy のテーマを切り替える**と WezTerm も追従します。  
WezTerm だけ別のスキームに固定したい場合は、`omarchy_theme.lua` の `config.color_scheme = "Omarchy Current"` を内蔵スキーム名に変えます。

### フォントの変更

フォントは `omarchy font set` で変えるのが基本です（fontconfig の変更を検知して調べ直します）。  
固定したい場合は `wezterm.lua` の以下を変更します：

```lua
config.font_size = 14.0  -- フォントサイズ
config.font = wezterm.font_with_fallback({ "Fira Code", "JetBrainsMono Nerd Font", "Noto Sans CJK JP" })
```

### 透過度の変更

`config.background`（上の帯の背景レイヤー）を使っているため、`window_background_opacity` は効きません。  
`modules/opacity.lua` の値を変更します：

```lua
module.FOCUSED = 0.82    -- フォーカス時 (0.0 完全透明 〜 1.0 不透明)
module.UNFOCUSED = 0.82  -- 非フォーカス時
```

起動直後の値は `modules/cheatbar.lua` の `DEFAULT_OPACITY` なので、そちらも揃えます。

### LEADERキーの変更

`keymaps.lua` の以下を変更します：

```lua
local leader = { key = "q", mods = "CTRL", timeout_milliseconds = 2000 }
--                     ^^^^^       ^^^^^^                          ^^^^
--                     キー         修飾キー                        タイムアウト(ms)
```

例: `CTRL + a` にする場合は `key = "a"` に変更。  
上の帯（`modules/cheatbar.lua` の `LEADER = "^Q"`）とコマンドパレットの表示（`modules/palette.lua` の `^Q`）も合わせて書き換えます。

### QuickSelect パターンの追加

`wezterm.lua` の `quick_select_patterns` に正規表現を追加します：

```lua
config.quick_select_patterns = {
  -- 既存パターン...
  "\\b[A-Z][A-Z0-9_]+\\b",  -- 追加: 全大文字の定数名
}
```

### ランチャーにアプリを追加

`keymaps.lua` のランチャー定義の `choices` にエントリを追加します。`id` が空白区切りでそのまま実行するコマンドになります：

```lua
choices = {
  { id = "lazygit", label = "Lazygit" },
  -- ...
  { id = "btop", label = "Btop" },
  { id = "htop", label = "Htop" },          -- ← 追加
  { id = "docker ps", label = "Docker ps" }, -- ← 追加
},
```

### 新しいモジュールを追加する

1. `modules/` に新しいファイルを作成：

```lua
-- modules/my_feature.lua
local wezterm = require("wezterm")
local module = {}

function module.apply_to_config(config)
  -- キーバインドを追加する例
  table.insert(config.keys, {
    key = "m",
    mods = "LEADER",
    action = wezterm.action_callback(function(window, pane)
      window:toast_notification("Hello", "My custom module!", nil, 2000)
    end),
  })
end

return module
```

2. `wezterm.lua` に読み込みを追加（`modules.palette` より前に）：

```lua
require("modules.my_feature").apply_to_config(config)
```

> 外部コマンドを呼ぶ場合は `modules/memo` で結果を覚えさせてください（設定は nvim を開く・閉じるたびに読み直されます）。

---

## 21. 依存ツール一覧

| ツール | 必須度 | 使用箇所 |
|--------|--------|----------|
| `rsvg-convert` (librsvg) | 推奨 | 上の帯・枠の画像生成 (cheatbar) |
| `fzf` | 推奨 | Claude セッション切替 (`LEADER + c`) |
| `lua` | 推奨 | Claude セッション fzf プレビュー |
| `zoxide` | 推奨 | Project Cockpit (`LEADER + g`) |
| `git` | 推奨 | スマートオープンの `git show`（ブランチ表示は git を起動せず `.git` を直接読む） |
| `nvim` | 推奨 | スマートオープン・`path:line` リンク・スクロールバック (`LEADER + o` / `b`) |
| `omarchy` | 推奨 | フォント・テーマ・壁紙の取得 |
| `gh` / `gh-dash` | 任意 | `#123` リンク (`gh browse`)、ランチャー・Cockpit の GitHub Dashboard |
| `tailscale` | 任意 | SSH ドメインの一覧 (`LEADER + h`) |
| `aws` CLI | 任意 | AWS プロファイル選択 (`LEADER + p`)。無ければモジュールを読まない |
| `plamo-translate` | 任意 | テキスト翻訳 (`Shift + Y`)。無ければモジュールを読まない |
| `lazygit` / `yazi` / `btop` | 任意 | ランチャー (`LEADER + l`) |

---

## 22. トラブルシューティング

### 設定が反映されない

1. `stow -R wezterm` でシンボリックリンクを再作成
2. `SUPER + r` でリロード
3. 画面上部に赤いバナー（エラーメッセージ）が出ていないか確認
4. それでも反映されない場合は **WezTerm を完全に閉じて再起動**

### `~/.wezterm.lua` が存在する場合

ホームディレクトリ直下に `wezterm.lua` があると、`.config/wezterm/` 以下が**完全に無視**されます。

```bash
ls -la ~/.wezterm.lua  # 存在するか確認
rm ~/.wezterm.lua       # あれば削除
```

### `SUPER + 何か` が WezTerm に届かない

`SUPER + T/W/F/Space/数字/I/O` などは Hyprland / Omarchy が先に使います。WezTerm とは無関係です。  
本設定ではタブは `CTRL + SHIFT + T` / `LEADER + q` / `LEADER + 1〜9`、検索は `CTRL + SHIFT + F`、QuickSelect は `CTRL + SHIFT + Space` を使います。

### フォントズーム（`+` キー）が効かない

日本語キーボードでは `+` キーの認識が異なる場合があります。  
`SUPER + SHIFT + ;`（JIS の `+` キー）か **`SUPER + =`** / **`SUPER + -`**、または `CTRL + =` / `CTRL + -` を使ってください。

### カラースキーム切替・透過度が反映されない

- 背景は cheatbar の背景レイヤー（`config.background`）で塗っているため、`window_background_opacity` や `colors.background` を変えても効きません。  
  透過度は `modules/opacity.lua`、背景色の塗り直しは `modules/cheatbar.lua` の `refresh` を通します。
- 色は `appearance.lua` で固定せず、`omarchy_theme.lua` がテーマの colors.toml から入れます。
- **WezTerm の完全再起動**が必要な場合があります。

### 上の帯が出ない・古いまま

- `rsvg-convert` が無いと帯の画像を作れません（`wezterm` のログに `cheatbar: rsvg-convert failed` が出ます）。
- 画像は `~/.cache/wezterm/cheatbar-*.png` にキャッシュされ、2日以上使われていないものは読み込み時に消えます。

### stow でコンフリクトが発生する

```
WARNING! stowing wezterm would cause conflicts:
  * existing target is neither a link nor a directory: .config/wezterm/wezterm.lua
```

既存のファイル（シンボリックリンクではない実体ファイル）が存在する場合に発生します。  
バックアップを取ってから削除してください：

```bash
mv ~/.config/wezterm/wezterm.lua ~/.config/wezterm/wezterm.lua.bak
cd ~/dotfiles && stow -v wezterm
```

### アイコンが □（豆腐）で表示される

Nerd Fonts がインストールされていないか、フォント設定が正しくありません。

```bash
# Nerd Fonts のインストール例
wget https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
unzip JetBrainsMono.zip -d ~/.local/share/fonts/
fc-cache -fv
```

`wezterm.lua` のフォント設定を Nerd Font に変更：

```lua
config.font = wezterm.font("JetBrainsMono Nerd Font")
```

---

## 23. 全キーバインド早見表

実際の割り当ては `wezterm show-keys` で確認できます（WezTerm 既定のキーも含めて全部出ます）。

### 基本操作

| キー | 動作 |
|------|------|
| `SUPER + n` | 新規ウィンドウ |
| `ALT + Enter` | フルスクリーン切替 |
| `SUPER + r` | 設定リロード |
| `CTRL + SHIFT + R` | 設定リロード（予備） |
| `LEADER + .` | デバッグオーバーレイ |
| `CTRL + SHIFT + P` | コマンドパレット |
| `CTRL + SHIFT + U` | 文字・絵文字セレクター |
| `LEADER + /` | チートシート |

### フォントサイズ

| キー | 動作 |
|------|------|
| `SUPER + =` / `SUPER + SHIFT + ;` | ズームイン（拡大） |
| `SUPER + -` | ズームアウト（縮小） |
| `SUPER + 0` | リセット |

### テキスト操作

| キー | 動作 |
|------|------|
| `SUPER + c` | コピー（Omarchy の Universal copy） |
| `SUPER + v` / `CTRL + SHIFT + V` | ペースト |
| `CTRL + SHIFT + F` | 検索 |
| `CTRL + SHIFT + Space` | QuickSelect |
| `LEADER + o` | スマートオープン |
| `Shift + Enter` | 改行送信（Claude Code用） |

### タブ

| キー | 動作 |
|------|------|
| `CTRL + SHIFT + T` | 新規タブ |
| `LEADER + q` | タブを閉じる |
| `CTRL + Tab` / `ALT + →` | 次のタブ |
| `CTRL + SHIFT + Tab` / `ALT + ←` | 前のタブ |
| `ALT + SHIFT + ←/→` | タブを左右に移動 |
| `LEADER + 1-9` | タブ番号で直接移動（9 は最後） |
| `LEADER + ,` | タブリネーム |

### ペイン

| キー | 動作 |
|------|------|
| `LEADER + r` | 横分割 |
| `LEADER + d` | 縦分割 |
| `LEADER + x` | ペインを閉じる |
| `LEADER + f` | ペインズーム切替 |
| `CTRL + SHIFT + h/j/k/l` | ペイン間移動 |
| `CTRL + :` | ペイン選択 |
| `CTRL + SHIFT + c` | ペイン最小化/復元 |

### スクロール

| キー | 動作 |
|------|------|
| `SHIFT + PageUp/Down` | 1ページスクロール |
| `ALT + CTRL + p/n` | 半ページスクロール |
| `ALT + [/]` | プロンプト間ジャンプ |

### ワークスペース

| キー | 動作 |
|------|------|
| `LEADER + Space` | scratch トグル |
| `LEADER + ]` / `[` | 次/前のワークスペース |
| `LEADER + w` | ワークスペース選択 |
| `LEADER + g` | Project Cockpit（プロジェクトを workspace で開く） |

### モード

| キー | 動作 |
|------|------|
| `CTRL + SHIFT + x` | コピーモード開始 |
| `LEADER + s` | 設定モード開始 |
| `LEADER + w` | ワークスペースモード開始 |

### LEADER ツール

| キー | 動作 |
|------|------|
| `LEADER + t` | カラースキーム切替 |
| `LEADER + i` | 壁紙を背景に敷く/外す |
| `LEADER + l` | ランチャー |
| `LEADER + g` | Project Cockpit |
| `LEADER + z` | 直前コマンドコピー |
| `LEADER + b` | スクロールバックを Neovim で開く |
| `LEADER + c` | Claude セッション切替 |
| `LEADER + h` | SSH でマシンを開く |
| `LEADER + SHIFT + h` | Claude の母艦を開く |
| `LEADER + p` | AWS プロファイル選択 |
| `LEADER + n` | 次の tip |
| `LEADER + SHIFT + s` / `d` | セッション保存 / リセット |
| `LEADER + SHIFT + r` | 保存済み状態から選んで復元 (resurrect) |
| `LEADER + .` | デバッグオーバーレイ |

### コピーモード内

| キー | 動作 |
|------|------|
| `h/j/k/l` | カーソル移動 |
| `w/b/e` | 単語ジャンプ |
| `g/G` | バッファ先頭/末尾 |
| `H/M/L` | 画面の上/中/下 |
| `[/]` | 前/次のプロンプト |
| `CTRL+u/d` | 半ページスクロール |
| `CTRL+b/f` | 1ページスクロール |
| `f/F/t/T` | 文字ジャンプ |
| `;/,` | ジャンプ繰り返し/逆方向 |
| `v/V/CTRL+v` | 文字/行/矩形選択 |
| `y` | コピー |
| `Shift+Y` | 翻訳（plamo-translate がある時） |
| `/` | 検索モードへ |
| `q/Escape/CTRL+c` | 終了 |

### 検索モード内

| キー | 動作 |
|------|------|
| `CTRL+n/p` | 次/前のマッチ（コピーモードへ） |
| `CTRL+r` | マッチ方式の切替 |
| `CTRL+u` | 検索文字列をクリア |
| `CTRL+x` | 確定 |
| `Escape` | キャンセル |

### 設定モード内

| キー | 動作 |
|------|------|
| `h/l/k/j` | 1行ずつリサイズ |
| `1-9` | ペイン高さ 10%-90% |
| `CTRL+1-9` | ペイン幅 10%-90% |
| `Escape/q` | 終了 |
