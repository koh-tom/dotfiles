---
name: fleet
description: このユーザーの計算機の役割分担と使い分け。手元のラップトップは画面と入力だけ (インターフェース)、desktop は計算・GPU・LLM と Claude の母艦、lab (研究室マシン) は FPGA・Vivado・ボード (ZCU102) と研究室の計算。重い処理・長いジョブ・学習・実験・GPU・CUDA・コンテナ・Vivado・合成・配置配線・ビットストリーム・FPGA・シミュレーション・ベンチマークを「どの機械で、どう流すか」、fleet / pueue / labwatch の使い方、新しいリポジトリを母艦に載せる方法 (claude-hub adopt) を扱う。
---

# 計算機の役割分担 (fleet)

このユーザーは 3 台を役割で分けて使う。**今どの機械の上にいるか**を最初に確かめてから動くこと
(`hostname`、`cat ~/.config/dotfiles/fleet.toml`)。

| 短い名前 | 役割 | ここでやること | ここでやらないこと |
|---|---|---|---|
| (ラップトップ) | インターフェース | 画面・入力・ブラウザ。母艦の Claude や IDE をつなぐ端末 | 重い計算、長いジョブ、会話の本体 |
| `desktop` | 計算・LLM・**Claude の母艦** | Claude Code / IDE のセッション本体、GPU (RTX 4070 12GB)、学習・実験・ビルド、コンテナ | Vivado (ライセンスとボードは lab にある) |
| `lab` | FPGA・研究室の計算 | Vivado の合成・配置配線、ZCU102 (lab に JTAG でつながる)、研究室のデータを使う計算 | 会話の本体 (母艦は desktop) |

- 機材の実名・ユーザー名・アドレスは `~/.config/dotfiles/fleet.toml` と `~/.config/dotfiles/ssh_config` (git 外) にある。
  機械固有の非公開メモがあれば `~/.config/dotfiles/fleet.local.md` も読む。
- `ssh desktop` / `ssh lab` の別名で入れる。ラップトップには ssh で入れない (サーバーを立てていない)。

## 長いジョブは pueue に入れる (その場で流しっぱなしにしない)

数分を超える処理 (学習、実験、ビルド、合成) は、端末や Claude のツール呼び出しで直接流さず **pueue** に入れる。
pueue に入れたジョブは、端末やセッションが切れても続き、終わるとラップトップのバーと通知に
成功/失敗 (終了コード) が出る (ラップトップの labwatch が 1 分ごとに各機械の pueue を読む)。

- グループ: desktop は `gpu` (同時 1)・`cpu` (同時 4)・`default`、lab は `fpga` (同時 1)・`default`
- その機械の上で: `pueue add -g gpu -l <短いラベル> -w <dir> -- '<コマンド>'`、`pueue status`、`pueue log <id>`、`pueue follow <id>`
- 別の機械へ: `fleet run <host> [-g group] [-l label] [-d dir] -- '<コマンド>'` (dir は相手の機械のパス。`~/...` 可)
- 一覧: `fleet` (全台の CPU・メモリ・GPU・ジョブ数)、`fleet jobs`、`fleet log <host> <id>`、`fleet follow <host> <id>`
- ラベルは短く。研究の中身が分かる長い名前を付けない (通知に出る)

## GPU (desktop)

- ドライバは入っている (`nvidia-smi`)。CUDA は mise / pip / コンテナで用意する (システムに CUDA Toolkit は入れていない)
- コンテナは **Podman (rootless)**。`docker` と打っても Podman が動く。GPU は CDI で渡す:
  `podman run --rm --device nvidia.com/gpu=all <image> ...`
- docker グループは使わない (実質 root になるため)

## Vivado / FPGA (lab)

- Vivado は lab にだけある。場所は fleet.toml の `xilinx`。
- `fleet vivado lab -d <プロジェクトのフォルダ> <script.tcl> [tclargs...]` で `fpga` グループにバッチ実行を入れる
  (ログは `<dir>/<script>.log`)。既存のシェルスクリプトは `fleet run lab -g fpga -d <dir> -- 'bash build.sh'`
- コードは **git で同期**する (desktop で commit/push → lab で pull)。lab の作業コピーに未コミットの変更があれば勝手に捨てない
- lab は研究室の共有機。基本はホーム配下だけで完結させ、システムの設定は変えない。sudo が要るときは自分で流さず、コマンドと理由を示してユーザーに打ってもらう (パスワードなしの sudo は設定しない)

## 新しいリポジトリを母艦に載せる

ラップトップで `claude-hub adopt <ラップトップのフォルダ | git の URL> [母艦での名前]` を 1 回流す。
フォルダごと (未コミットの変更も) desktop の `~/<名前>` にコピーし、そのフォルダでの Claude の会話の履歴も移す。
あとは `claude-hub` の一覧から ↻ (続き) か ＋ (新規) を選ぶ。

## 守ること

- dotfiles は公開リポジトリ。ホスト名・ユーザー名・Tailscale のアドレスや tailnet 名・鍵・研究室の情報を書かない
  (書く必要があるものは `~/.config/dotfiles/` の git 外のファイルへ)
- 権限を広げる変更 (NOPASSWD、docker グループ、鍵の追加) は、するなら一時的に、終わったら消えたことを確かめる
- 母艦の仕組み (tmux・Remote Control・hub の一覧) はスキル `claude-hub` を見る
