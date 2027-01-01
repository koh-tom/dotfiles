local wezterm = require("wezterm")
local module = {}
local palette = require("omarchy_theme").get_palette()
local frame = require("modules.frame")
local workspace_color = require("workspace_color")
local ui = require("modules.ui")

-- ウィンドウ上端に「よく使うキー」を並べる帯。
-- WezTermはタブバー以外に文字を描けないので、テーマ色でSVG→PNGを生成して
-- backgroundレイヤーとして上端に敷き、window_padding.top でその分ターミナルを下げる。
-- 文字サイズは端末のセル寸法から決めるので、下のタブバーと同様に Ctrl+-/= に連動する。
-- backgroundを使うと window_background_opacity / window_background_image が無視されるため、
-- 透過度・壁紙・カラースキームの切替はすべて module.refresh 経由で背景レイヤーを組み直す。
-- 見た目: キーは小さなキーキャップ (角丸の箱)、先頭のアプリ名はアプリ色のピル。
-- 窓の内側にはワークスペース色の細い角丸の枠 (modules/frame.lua) を敷く。

-- =============================================================================
-- 表示内容。アクティブペインで動いているアプリごとに切り替える。
-- 各 (key, label) は先頭ほど優先され、幅が足りないと末尾から省かれる
-- shell の分を増やしたら dotfiles-cheatsheet の desc にも足すこと
-- =============================================================================

local LEADER = "^Q"
local CONTEXTS = {
  shell = {
    name = "wezterm", icon = "", color = palette.accent, scale = 0.82,
    keys = {
      { LEADER .. " g", "project" }, { LEADER .. " l", "launch" }, { LEADER .. " c", "claude" },
      { LEADER .. " r/d", "split" }, { LEADER .. " x", "close pane" }, { LEADER .. " q", "close tab" }, { LEADER .. " f", "zoom" }, { LEADER .. " w", "workspace" },
      { LEADER .. " z", "copy last" }, { "^⇧HJKL", "pane" }, { "⌥←→", "tab" }, { "^R", "history" },
      { "^T", "tv" }, { "⌘`", "dropdown" }, { "^⇧Space", "quick select" }, { "^⇧F", "search" }, { LEADER .. " 1-9", "tab #" },
      { LEADER .. " ␣", "scratch" }, { LEADER .. " [ ]", "workspace ←→" },
      { "^⇧X", "copy mode" }, { LEADER .. " ,", "rename" }, { LEADER .. " b", "scrollback" }, { LEADER .. " h", "ssh" }, { LEADER .. " ⇧H", "hub" },
      { LEADER .. " o", "smart open" }, { "^⇧P", "palette" }, { LEADER .. " /", "cheatsheet" },
    },
  },
  claude = {
    name = "claude", icon = "✳", color = "#D97757",
    keys = {
      { "Esc", "interrupt" }, { "⇧Tab", "mode" }, { "^O", "transcript" }, { "^O {", "prev prompt" },
      { "Esc Esc", "rewind" }, { "^R", "history" }, { "^G", "editor" }, { "^V", "paste img" },
      { "^B", "background" }, { "@", "file" }, { "/", "command" }, { "!", "bash" },
      { "\\⏎", "newline" }, { "^L", "clear" }, { "^C", "cancel" }, { "/btw", "side question" },
      { LEADER .. " c", "sessions" }, { "⌥←→", "tab" },
    },
  },
  -- 母艦 (claude-hub) のタブ: 母艦の tmux の中の Claude。tmux の操作 (prefix ^B) と Claude のよく使うキー
  hub = {
    name = "母艦", icon = "󰚩", color = palette.color5,
    keys = {
      { "^B C", "new claude" }, { "^B 1-9", "window" }, { "^B d", "detach" }, { "^B [", "scroll" },
      { "^B r", "reload" }, { LEADER .. " ⇧H", "hub menu" },
      { "Esc", "interrupt" }, { "⇧Tab", "mode" }, { "^O", "transcript" }, { "Esc Esc", "rewind" },
      { "@", "file" }, { "/", "command" }, { "\\⏎", "newline" }, { "/rc", "phone" },
    },
  },
  nvim = {
    name = "nvim", icon = "", color = palette.color2,
    keys = {
      { "F1", "早見表" }, { "␣␣", "files" }, { "␣/", "grep" }, { "␣e", "explorer" }, { "␣fr", "recent" },
      { "␣gg", "lazygit" }, { "gd", "definition" }, { "gr", "references" }, { "K", "hover" },
      { "␣ca", "action" }, { "␣cr", "rename" }, { "]d [d", "diagnostic" }, { "⇧H ⇧L", "buffer" },
      { "␣bd", "close buf" }, { "gcc", "comment" }, { "␣xx", "trouble" }, { "␣sk", "keymaps" },
      { "jj", "esc" }, { "␣l", "lazy" },
    },
  },
  lazygit = {
    name = "lazygit", icon = "", color = palette.color3,
    keys = {
      { "␣", "stage" }, { "a", "stage all" }, { "c", "commit" }, { "P", "push" }, { "p", "pull" },
      { "d", "discard" }, { "e", "edit" }, { "s", "stash" }, { "z", "undo" }, { "[ ]", "panel tab" },
      { "⏎", "open" }, { "/", "filter" }, { "?", "help" }, { "q", "quit" },
    },
  },
  yazi = {
    name = "yazi", icon = "󰇥", color = palette.color6,
    keys = {
      { "hjkl", "move" }, { "⏎", "open" }, { "␣", "select" }, { "y", "copy" }, { "x", "cut" },
      { "p", "paste" }, { "d", "trash" }, { "r", "rename" }, { "a", "create" }, { "/", "find" },
      { "z", "zoxide" }, { ".", "hidden" }, { "~", "help" }, { "q", "quit" },
    },
  },
}

-- アクティブペインのアプリ → CONTEXTS のキー
local function detect_context(pane)
  if not pane then return "shell" end
  local path = pane:get_foreground_process_name() or ""
  local proc = path:gsub(".*/", "")
  if proc == "nvim" or proc == "vim" then return "nvim" end
  if proc == "lazygit" then return "lazygit" end
  if proc == "yazi" then return "yazi" end
  -- 母艦 (claude-hub): tmux が付けるタイトル「󰚩 …」で見分ける (中身は ssh)
  if require("modules.hub").is_hub_title(pane:get_title()) then return "hub" end
  -- Claude Code の実体は ~/.local/share/claude/versions/<版> なので、名前ではなくパスで見る
  if proc == "claude" or path:find("/claude/versions/", 1, true) then return "claude" end
  local title = pane:get_title() or ""
  if title:find("✳") or title:lower():find("claude") then return "claude" end
  return "shell"
end

local FONT_FAMILY = "JetBrainsMono Nerd Font"
local LINE_HEIGHT_RATIO = 1.32 -- JetBrains Mono のセル高 / em
local FONT_SCALE = 0.72 -- 本文に対するヘッダー文字の大きさ (CONTEXTS の scale で個別に上書き)
local BAND_SCALE = 0.95 -- 本文1行に対するヘッダーの高さ。アプリが変わっても変えない (本文が上下に動かないように)
local MARGIN_X = 12
local BAND_PAD = 4 -- ヘッダーと本文の間の余白

-- =============================================================================
-- 画像生成 (セル寸法 → SVG → PNG)
-- =============================================================================

local function xml_escape(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

-- キーキャップの色: 本文の背景より少し明るい面、下に厚めの濃い縁、上辺にうっすら光
local CAP_FACE = ui.blend(palette.background, palette.foreground, 0.17)
local CAP_EDGE = ui.blend(palette.background, palette.foreground, 0.34)
local CAP_LIP = ui.blend(palette.background, "#000000", 0.55)
local CAP_SHINE = ui.blend(CAP_FACE, "#ffffff", 0.22)

-- キーキャップ1個 (token はキー1つ分の文字)。返り値: SVG, 幅
local function keycap_one(x, token, m)
  local h = math.floor(m.font_px * 1.3 + 0.5)
  local lip = math.max(2, math.floor(m.font_px * 0.14 + 0.5))
  local y = math.floor((m.band_h - h - lip) / 2)
  local w = math.max((wezterm.column_width(token) + 0.9) * m.cw, h * 0.95) -- 1文字のキーは正方形に近く
  local r = h * 0.22
  local svg = string.format(
    '<rect x="%.1f" y="%d" width="%.1f" height="%d" rx="%.1f" fill="%s"/>'
      .. '<rect x="%.1f" y="%d" width="%.1f" height="%d" rx="%.1f" fill="%s" stroke="%s" stroke-width="1"/>'
      .. '<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-width="1" stroke-linecap="round"/>'
      .. '<text x="%.1f" y="%.1f" fill="%s" font-weight="bold" text-anchor="middle">%s</text>',
    x, y + lip, w, h, r, CAP_LIP,
    x, y, w, h, r, CAP_FACE, CAP_EDGE,
    x + r, y + 1.5, x + w - r, y + 1.5, CAP_SHINE,
    x + w / 2, y + h / 2 + m.font_px * 0.36, palette.foreground, xml_escape(token))
  return svg, w
end

-- 「^Q g」「Esc Esc」のような組み合わせは、空白で区切ってキーごとにキャップを並べる
local function keycaps(x, key, m)
  local parts, x0 = {}, x
  for token in key:gmatch("%S+") do
    if x > x0 then x = x + m.cw * 0.35 end
    local svg, w = keycap_one(x, token, m)
    parts[#parts + 1] = svg
    x = x + w
  end
  return table.concat(parts), x - x0
end

-- keycaps と同じ幅を描かずに測る
local function keycaps_width(key, m)
  local _, w = keycaps(0, key, m)
  return w
end

-- ピル: アプリ色で塗った丸い札に、背景色の太字
local function pill(x, w, m, color, body)
  local h = math.floor(m.font_px * 1.4 + 0.5)
  local y = math.floor((m.band_h - h) / 2)
  return string.format(
    '<rect x="%.1f" y="%d" width="%.1f" height="%d" rx="%.1f" fill="%s"/>'
      .. '<text x="%.1f" y="%.1f" fill="%s" font-weight="bold">%s</text>',
    x, y, w, h, h / 2, color, x + m.cw * 0.8, m.baseline, palette.background, body)
end

-- 小さい文字の寸法
local function metrics(cell_w, cell_h, scale)
  scale = scale or FONT_SCALE
  local font_px = math.floor(cell_h / LINE_HEIGHT_RATIO * scale + 0.5)
  local band_h = math.ceil(cell_h * BAND_SCALE)
  return {
    font_px = font_px,
    cw = cell_w * scale, -- 1文字の幅
    band_h = band_h,
    baseline = band_h / 2 + font_px * 0.36,
  }
end

-- cell_w/cell_h: 端末1セルの物理px。max_w: 帯に使える幅。ctx: CONTEXTS のキー
local function build_svg(cell_w, cell_h, max_w, ctx)
  local c = CONTEXTS[ctx] or CONTEXTS.shell
  local m = metrics(cell_w, cell_h, c.scale)
  local cw, baseline = m.cw, m.baseline
  local gap_key_label = cw * 0.6
  local gap_item = cw * 1.6

  local parts = {}
  -- 先頭に今のアプリ名のピル
  local badge = c.icon .. " " .. c.name
  -- アイコンは実際には1セルより広く描かれることがあるので1セル分多めに取る
  local bw = (wezterm.column_width(badge) + 2.6) * cw
  parts[#parts + 1] = pill(2, bw, m, c.color, xml_escape(badge))
  local x = 2 + bw + cw * 1.5

  for i, item in ipairs(c.keys) do
    local key, label = item[1], item[2]
    local kw = keycaps_width(key, m)
    local lw = wezterm.column_width(label) * cw
    local sep = (i > 1) and gap_item or 0
    if x + sep + kw + gap_key_label + lw > max_w then break end

    x = x + sep
    -- キーはキーキャップ、説明は本文より少し淡い色
    parts[#parts + 1] = (keycaps(x, key, m))
    x = x + kw + gap_key_label
    parts[#parts + 1] = string.format('<text x="%.1f" y="%.1f" fill="%s" fill-opacity="0.85">%s</text>',
      x, baseline - 1, palette.color7, xml_escape(label))
    x = x + lw
  end

  local width = math.max(math.ceil(x + 2), 1)
  local svg = string.format(
    '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" font-family="%s" font-size="%d">%s</svg>',
    width, m.band_h, FONT_FAMILY, m.font_px, table.concat(parts))
  return svg, width, m.band_h
end

-- 内容・寸法・テーマ色が変わったときだけ再生成する
local function hash(s)
  local h = 5381
  for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
  return string.format("%08x", h)
end

local CACHE_DIR = wezterm.home_dir .. "/.cache/wezterm"
-- アプリ別・寸法別・tip別に画像が増えていくので、読み込み時に2日以上使われていないものを消す
os.execute("find " .. wezterm.shell_quote_arg(CACHE_DIR) .. " -maxdepth 1 -name 'cheatbar-*.png' -atime +2 -delete 2>/dev/null")

-- run_child_process はconfig overrides再評価時に "yield across a C-call boundary" で落ちるので os.execute を使う
local function svg_to_png(svg, width, cell_h)
  local png = string.format("%s/cheatbar-%s.png", CACHE_DIR, hash(svg))

  local f = io.open(png, "rb")
  if f then
    f:close()
    return { path = png, width = width, height = cell_h }
  end

  os.execute("mkdir -p " .. wezterm.shell_quote_arg(CACHE_DIR))
  local svg_path = CACHE_DIR .. "/cheatbar.svg"
  local out = io.open(svg_path, "w")
  if not out then return nil end
  out:write(svg)
  out:close()

  if not os.execute(require("modules.platform").sh("rsvg-convert -o ") .. wezterm.shell_quote_arg(png) .. " " .. wezterm.shell_quote_arg(svg_path)) then
    wezterm.log_warn("cheatbar: rsvg-convert failed")
    return nil
  end
  return { path = png, width = width, height = cell_h }
end

local function render(cell_w, cell_h, max_w, ctx)
  local svg, width, height = build_svg(cell_w, cell_h, max_w, ctx)
  return svg_to_png(svg, width, height)
end

-- =============================================================================
-- tips (右側に5分ごとに巡回表示。中身は ~/dotfiles/tips/tips.tsv)
-- =============================================================================

local TIPS_FILE = wezterm.home_dir .. "/dotfiles/tips/tips.tsv"
local TIP_ROTATE_SEC = 300
local TIP_AREA_RATIO = 1 / 4 -- 帯の右何割を tip に使うか

local function load_tips()
  local tips = {}
  local f = io.open(TIPS_FILE, "r")
  if not f then return tips end
  for line in f:lines() do
    if not line:match("^#") and line:match("%S") then
      local cat, key, desc = line:match("^([^\t]*)\t([^\t]*)\t(.*)$")
      if cat then tips[#tips + 1] = { cat = cat, key = key, desc = desc } end
    end
  end
  f:close()
  return tips
end

local tips = load_tips()
local tip_offset = 0 -- LEADER n で進める分

local function gcd(a, b)
  while b ~= 0 do a, b = b, a % b end
  return a
end

-- カテゴリ順に偏らないよう「slot * step mod 件数」で散らして巡回する
local function current_tip()
  local n = #tips
  if n == 0 then return nil end
  local step = 17
  while gcd(step, n) ~= 1 do step = step + 1 end
  local slot = math.floor(os.time() / TIP_ROTATE_SEC) + tip_offset
  return tips[(slot * step) % n + 1]
end

local function build_tip_svg(tip, cell_w, cell_h, max_w)
  -- キー一覧と同じ小ささ・淡さ
  local m = metrics(cell_w, cell_h)
  local font_px, cw, baseline = m.font_px, m.cw, m.baseline
  local max_cols = math.floor(max_w / cw)
  local icon = "󰛨 "
  local key = tip.key .. "   " -- キーキャップの余白の分 (幅の見積もり用)
  local desc_cols = max_cols - wezterm.column_width(icon) - wezterm.column_width(key)
  if desc_cols < 4 then return nil end
  local desc = tip.desc
  if wezterm.column_width(desc) > desc_cols then
    desc = wezterm.truncate_right(desc, desc_cols - 1) .. "…"
  end

  local x1 = wezterm.column_width(icon) * cw
  local x2 = x1 + keycaps_width(tip.key, m) + cw * 0.8
  local width = math.ceil(x2 + wezterm.column_width(desc) * cw + 2)
  local svg = string.format(
    '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" font-family="%s" font-size="%d">'
      .. '%s%s%s</svg>',
    width, m.band_h, FONT_FAMILY, font_px,
    string.format('<text x="0" y="%.1f" fill="%s" fill-opacity="0.8">%s</text>', baseline - 1, palette.color3, xml_escape(icon)),
    (keycaps(x1, tip.key, m)),
    string.format('<text x="%.1f" y="%.1f" fill="%s" fill-opacity="0.9">%s</text>', x2, baseline - 1, palette.color8, xml_escape(desc)))
  return svg, width
end

local function render_tip(cell_w, cell_h, max_w)
  local tip = current_tip()
  if not tip then return nil end
  local svg, width = build_tip_svg(tip, cell_w, cell_h, max_w)
  if not svg then return nil end
  return svg_to_png(svg, width, metrics(cell_w, cell_h).band_h)
end

-- 起動直後 (セル寸法が分かる前) の仮サイズ: 12pt @ 1.5倍スケール相当
local DEFAULT_CELL_W, DEFAULT_CELL_H = 14, 32
local default_image = render(DEFAULT_CELL_W, DEFAULT_CELL_H, 1800, "shell")

-- =============================================================================
-- 枠 (modules/frame.lua)。キー一覧は枠の線にかからないよう少し下げて置く
-- =============================================================================

-- s: 線の太さの倍率 (12pt・1.5倍表示でセル高 32px → 約1.5)
local function frame_geom(cell_h)
  local s = cell_h / 21
  return s, math.floor(3 * s + 0.5)
end

local function render_frame(win_w, win_h, color, cell_h)
  local s = frame_geom(cell_h)
  local img = svg_to_png(frame.svg(win_w, win_h, color, s), win_w, win_h)
  if img then img.height = win_h end
  return img
end

-- =============================================================================
-- 背景レイヤー
-- =============================================================================

local DEFAULT_OPACITY = os.getenv("WEZTERM_OPAQUE") and 1.0 or 0.82 -- modules/opacity.lua の FOCUSED と揃える
local WALLPAPER = require("omarchy_theme").current_dir() .. "/background"

-- window_id -> { opacity, wallpaper, image, tip, win_w, win_h, cell_h, metrics }
local states = {}

local function state_of(window)
  local id = window:window_id()
  states[id] = states[id] or { opacity = DEFAULT_OPACITY, wallpaper = false, image = default_image }
  return states[id]
end

local function scheme_background(scheme)
  if not scheme then return palette.background end
  local s = wezterm.get_builtin_color_schemes()[scheme]
  return (s and s.background) or palette.background
end

local function build_layers(opts)
  local layers = {
    {
      source = { Color = scheme_background(opts.scheme) },
      width = "100%",
      height = "100%",
      opacity = opts.opacity,
    },
  }
  if opts.wallpaper then
    layers[#layers + 1] = {
      source = { File = WALLPAPER },
      width = "Cover",
      height = "Cover",
      vertical_align = "Middle",
      horizontal_align = "Center",
      opacity = opts.opacity,
      -- 文字が読める明るさまで落とす
      hsb = { brightness = 0.06, saturation = 0.9 },
    }
  end
  -- 枠 (窓と同じ大きさの1枚)。透過度は本文に合わせず、いつも不透明に描く
  if opts.frame then
    layers[#layers + 1] = {
      source = { File = opts.frame.path },
      width = opts.frame.width .. "px",
      height = opts.frame.height .. "px",
      repeat_x = "NoRepeat",
      repeat_y = "NoRepeat",
      vertical_align = "Top",
      horizontal_align = "Left",
    }
  end
  local _, text_y = frame_geom(opts.cell_h or DEFAULT_CELL_H)
  if opts.image then
    layers[#layers + 1] = {
      source = { File = opts.image.path },
      width = opts.image.width .. "px",
      height = opts.image.height .. "px",
      repeat_x = "NoRepeat",
      repeat_y = "NoRepeat",
      vertical_align = "Top",
      horizontal_align = "Left",
      horizontal_offset = MARGIN_X .. "px",
      vertical_offset = text_y .. "px",
    }
  end
  if opts.tip and opts.win_w then
    layers[#layers + 1] = {
      source = { File = opts.tip.path },
      width = opts.tip.width .. "px",
      height = opts.tip.height .. "px",
      repeat_x = "NoRepeat",
      repeat_y = "NoRepeat",
      vertical_align = "Top",
      horizontal_align = "Left",
      horizontal_offset = (opts.win_w - opts.tip.width - MARGIN_X) .. "px",
      vertical_offset = text_y .. "px",
    }
  end
  return layers
end

local function padding_top(image, cell_h)
  -- キー一覧の下端 + 本文が密着しないための余白
  if not image then return "0px" end
  local _, text_y = frame_geom(cell_h or DEFAULT_CELL_H)
  return (text_y + image.height + BAND_PAD) .. "px"
end

-- changes: { opacity = number?, wallpaper = bool?, image = table? }
function module.refresh(window, changes)
  local st = state_of(window)
  for k, v in pairs(changes or {}) do st[k] = v end
  local overrides = window:get_config_overrides() or {}
  overrides.background = build_layers({
    opacity = st.opacity,
    wallpaper = st.wallpaper,
    image = st.image,
    tip = st.tip,
    frame = st.frame,
    win_w = st.win_w,
    win_h = st.win_h,
    cell_h = st.cell_h,
    scheme = overrides.color_scheme,
  })
  local wp = overrides.window_padding or {}
  wp.top = padding_top(st.image, st.cell_h)
  overrides.window_padding = wp
  window:set_config_overrides(overrides)
end

function module.wallpaper_enabled(window)
  return state_of(window).wallpaper
end

-- アクティブペインからセル寸法を測り、フォントサイズ/ウィンドウ幅が変わっていたら帯を作り直す
local function sync_metrics(window, pane)
  if not pane then return end
  local d = pane:get_dimensions()
  if not d or d.cols == 0 or d.viewport_rows == 0 then return end
  local cell_w = math.floor(d.pixel_width / d.cols + 0.5)
  local cell_h = math.floor(d.pixel_height / d.viewport_rows + 0.5)
  local win = window:get_dimensions()
  local inner_w = win.pixel_width - MARGIN_X * 2
  -- 右 1/4 を tip、残りをキー一覧に割り当てる (間に2セル空ける)
  local tip_w = math.floor(inner_w * TIP_AREA_RATIO)
  local cmd_w = inner_w - tip_w - cell_w * 2

  local st = state_of(window)
  local slot = math.floor(os.time() / TIP_ROTATE_SEC) + tip_offset
  local size_key = string.format("%d:%d:%d:%d:%d", cell_w, cell_h, inner_w, win.pixel_height, slot)
  -- 寸法が変わったときだけ、全アプリ分の画像をまとめて作っておく (切り替えは差し替えだけで済む)
  if st.size_key ~= size_key then
    st.size_key = size_key
    st.images = {}
    for name in pairs(CONTEXTS) do st.images[name] = render(cell_w, cell_h, cmd_w, name) end
    st.tip_image = render_tip(cell_w, cell_h, tip_w)
    st.frame_color = nil
    st.ctx = nil
  end

  -- 枠の色はワークスペース色。ワークスペースを切り替えたら描き直す
  local color = workspace_color(window:active_workspace())
  if st.frame_color ~= color then
    st.frame_color = color
    st.frame_image = render_frame(win.pixel_width, win.pixel_height, color, cell_h)
    st.ctx = nil
  end

  local ctx = detect_context(pane)
  if st.ctx == ctx then return end
  st.ctx = ctx
  module.refresh(window, {
    image = st.images[ctx],
    tip = st.tip_image,
    frame = st.frame_image,
    win_w = win.pixel_width,
    win_h = win.pixel_height,
    cell_h = cell_h,
  })
end

-- タブ・ペイン切り替えの直後に呼ぶ (update-status の周期を待たずに反映する)
function module.sync(window)
  sync_metrics(window, window:active_pane())
end

-- LEADER n: 次の tip へ進め、全文を通知でも出す
local function next_tip(window, pane)
  tip_offset = tip_offset + 1
  sync_metrics(window, pane)
  local tip = current_tip()
  if tip then
    window:toast_notification("Tip [" .. tip.cat .. "] " .. tip.key, tip.desc, nil, 6000)
  end
end

function module.apply_to_config(config)
  if not default_image then return end
  config.background = build_layers({ opacity = DEFAULT_OPACITY, wallpaper = false, image = default_image })
  config.window_padding = config.window_padding or {}
  config.window_padding.top = padding_top(default_image)

  wezterm.on("window-resized", sync_metrics)
  wezterm.on("update-status", sync_metrics)

  config.keys = config.keys or {}
  table.insert(config.keys, { key = "n", mods = "LEADER", action = wezterm.action_callback(next_tip) })
end

return module
