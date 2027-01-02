local wezterm = require("wezterm")
-- config_builder() は使わない: 代入のたびに設定全体を検査するので、この設定では読み込みに約 270ms かかる。
-- WezTerm は nvim を開く・閉じるたびに (cheatbar の set_config_overrides で) この設定を読み直すため、
-- そのたびに画面が止まっていた。普通の表なら約 36ms。代わりに、知らないキーの警告は出なくなる
-- (書き間違いを調べるときは一時的に config_builder() に戻して wezterm show-keys を実行する)。
local config = {}

-- =============================================================================
-- 一般設定
-- =============================================================================

-- 設定変更を自動リロード
config.automatically_reload_config = true

local platform = require("modules.platform")

-- Omarchyの現在フォントを使用し、取得できない場合はNerd Fontへフォールバック
-- macOS は 72dpi 基準で同じ数字でも小さく見えるので大きめにする (Linux は 96dpi 基準)
config.font_size = platform.is_mac and 14.0 or 12.0
-- 外部コマンドの結果は modules/memo で覚える (この設定は nvim を開く・閉じるたびに読み直されるため)。
-- フォントは fontconfig が正本なので、fonts.conf の中身が変わったら (omarchy font set) 調べ直す
local memo = require("modules.memo")
local fonts_stamp = memo.read(wezterm.home_dir .. "/.config/fontconfig/fonts.conf")
local font_name = memo.get("font", function()
	-- omarchy が無い機械 (Ubuntu など) では run_child_process がエラーで止まるので pcall で包む
	local called, ok, out = pcall(wezterm.run_child_process, { "omarchy", "font", "current" })
	if called and ok and out and out:match("%S") then
		return (out:gsub("%s+$", ""))
	end
	return "JetBrainsMono Nerd Font"
end, { stamp = fonts_stamp })
-- 日本語は Noto Sans CJK JP を明示する (書かないと新しく開いた窓で日本語フォントの検索に数秒かかり、その間は □ になる)。
-- macOS は最初から入っているヒラギノを使う。ヒラギノは 2 マス分より細く字の間が空いて見えるので、少し大きくして詰める
config.font = wezterm.font_with_fallback({
	font_name,
	"JetBrainsMono Nerd Font",
	platform.is_mac and { family = "Hiragino Sans", scale = 1.15 } or "Noto Sans CJK JP",
})

-- 斜体 (コメント等) だけ手書き風の Monaspace Radon にする。未インストールなら通常の斜体のまま
-- (pacman -S otf-monaspace / brew install --cask font-monaspace)。require内ではrun_child_processが使えないのでここで判定する
local has_radon = memo.get("radon", function()
	if platform.is_mac then
		-- macOS には fc-list が無いことがある。Homebrew の cask はフォントを ~/Library/Fonts に置く
		return #wezterm.glob(wezterm.home_dir .. "/Library/Fonts/MonaspaceRadon*") > 0
			or #wezterm.glob("/Library/Fonts/MonaspaceRadon*") > 0
	end
	local called, ok, out = pcall(wezterm.run_child_process, { "fc-list", "Monaspace Radon" })
	return called and ok and out:match("%S") ~= nil
end, { stamp = fonts_stamp })
if has_radon then
	config.font_rules = {
		{
			italic = true,
			intensity = "Normal",
			font = wezterm.font_with_fallback({
				{ family = "Monaspace Radon", style = "Italic" },
				{ family = font_name, style = "Italic" },
			}),
		},
		{
			italic = true,
			intensity = "Bold",
			font = wezterm.font_with_fallback({
				{ family = "Monaspace Radon", weight = "Bold", style = "Italic" },
				{ family = font_name, weight = "Bold", style = "Italic" },
			}),
		},
	}
end

-- 描画: GPU (WebGpu) で高リフレッシュレートに追従させ、スクロールやアニメーションを滑らかにする
config.front_end = "WebGpu"
config.webgpu_power_preference = "LowPower" -- ノートの内蔵GPUで十分。電池優先
config.max_fps = 120
config.animation_fps = 60
config.cursor_blink_ease_in = "EaseOut"
config.cursor_blink_ease_out = "EaseOut"

-- Linux環境設定
-- wezterm 20240203 (安定版) はHyprlandのWaylandでウィンドウが表示されない既知問題がある。
-- バージョンから自動判定し、nightly (wezterm-nightly-bin) ならWaylandネイティブで起動する
local wez_build_date = tonumber(wezterm.version:match("^(%d+)")) or 0
config.enable_wayland = wez_build_date > 20240203
config.use_ime = true

-- macOS: タイトルバーを消してタブの列だけにする (Omarchy と同じ見た目)。端の数ピクセルで大きさは変えられる。
-- 半透明の背景はぼかす。フルスクリーンは macOS の別の画面 (Space) を作らず、その場で広げる (AeroSpace と相性がいい)。
-- 左の Option は Alt として端末に送り (zsh の Alt+b/f、Alt+←/→ のタブ移動)、右の Option は記号の入力に残す
if platform.is_mac then
	config.window_decorations = "RESIZE"
	config.macos_window_background_blur = 20
	config.native_macos_fullscreen_mode = false
	config.send_composed_key_when_left_alt_is_pressed = false
	config.send_composed_key_when_right_alt_is_pressed = true
end

-- 透明度 (設定モードで後で可変にするがデフォルトは0.9前後を目標)
-- 非フォーカス時の透過度
config.window_background_opacity = 0.82 -- 実際は modules/opacity.lua (背景レイヤー) が決める

-- ステータスバー更新間隔 (1500msに変更して効率化)
config.status_update_interval = 1500

-- =============================================================================
-- $PATH 同期 (mise shims + local bin) — ベストプラクティス構成
-- =============================================================================
local home = wezterm.home_dir
-- macOS だけ Homebrew も (platform.extra_path。Linux では空なので何も足さない。空の要素は「今のフォルダ」になるので入れない)
local path_dirs = { home .. "/.local/share/mise/shims", home .. "/.local/bin" }
for _, dir in ipairs(platform.extra_path) do table.insert(path_dirs, dir) end
for _, dir in ipairs({ "/usr/local/bin", "/usr/bin", "/bin", os.getenv("PATH") }) do
	if dir and dir ~= "" then table.insert(path_dirs, dir) end
end
config.set_environment_variables = {
	PATH = table.concat(path_dirs, ":"),
}

-- =============================================================================
-- QuickSelect patterns (SUPER + Space等で利用)
-- =============================================================================
config.disable_default_quick_select_patterns = true
config.quick_select_patterns = {
	-- URL
	"\\bhttps?://[\\w\\-._~:/?#@!$&'()*+,;=%]+",
	-- AWS ARN
	"\\barn:[\\w\\-]+:[\\w\\-]+:[\\w\\-]*:[0-9]*:[\\w\\-/:]+",
	-- ファイルパス: スペース・記号の後にあるもののみ（プロンプト除外）
	"(?<=[\\s:=(\"'`])(?:~|/)[/\\w\\-.@~]+",
	-- ファイルパス: 行頭かつ行末まで（pwd出力など）
	"(?m)^(?:~|/)[/\\w\\-.@~]+(?=\\s*$)",
	-- Git commit hash (7-40 chars)
	"\\b[0-9a-f]{7,40}\\b",
	-- IP address
	"\\b(?:[0-9]{1,3}\\.){3}[0-9]{1,3}\\b",
}

-- =============================================================================
-- モジュール読み込み
-- =============================================================================

require("appearance").apply_to_config(config)
require("omarchy_theme").apply_to_config(config)
require("tab").apply_to_config(config)
require("statusbar").apply_to_config(config)
require("keymaps").apply_to_config(config)
require("workspace").apply_to_config(config)

-- 拡張モジュールの読み込み
require("modules.opacity").apply_to_config(config)
require("modules.claude_session").apply_to_config(config)
require("modules.project_cockpit").apply_to_config(config)
local function has_command(name)
	return memo.get("cmd:" .. name, function()
		return (wezterm.run_child_process(require("modules.platform").argv({ "sh", "-lc", "command -v " .. wezterm.shell_quote_arg(name) })))
	end, { ttl = 3600 })
end

if has_command("aws") then
	require("modules.aws_profile").apply_to_config(config)
end
if has_command("plamo-translate") then
	require("modules.translate").apply_to_config(config)
end
require("modules.colorscheme").apply_to_config(config)
require("modules.smart_open").apply_to_config(config)
require("modules.cheatbar").apply_to_config(config)
require("modules.background").apply_to_config(config)
-- ドロップダウン端末 (scripts/wezterm-dropdown) は別プロセスなので、
-- セッション復元でタブが全部開いたり、メインのセッションを上書きしたりしないよう外す
if not os.getenv("WEZTERM_DROPDOWN") then
	require("modules.session").apply_to_config(config)
	-- 15分ごとの自動保存と、保存済み状態の選択復元 (LEADER + Shift+R)
	require("modules.resurrect").apply_to_config(config)
end
require("modules.notify").apply_to_config(config)
-- LEADER + h: 研究室などのマシンを新しいタブで開く (tailscale / ~/.ssh/config から一覧)
require("modules.ssh_domains").apply_to_config(config)
require("modules.hub").apply_to_config(config)           -- LEADER+Shift+h: Claude の母艦 (scripts/claude-hub)
require("modules.hyperlinks").apply_to_config(config)
-- config.keys を参照するので最後に読む
require("modules.palette").apply_to_config(config)

-- 窓の枠・コマンドパレット・文字選択・ペイン選択の UI も端末と同じフォントにする。
-- 書かないと WezTerm 同梱の既定フォント (JetBrains Mono) を探しに行き、Arch の wezterm には
-- 同梱されていないので「font_rules のフォントが見つからない」エラーの窓が出る
config.window_frame = config.window_frame or {}
config.window_frame.font = config.font
config.command_palette_font = config.font
config.char_select_font = config.font
config.pane_select_font = config.font

return config
