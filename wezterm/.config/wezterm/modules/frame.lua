-- 窓の内側の枠と、上下の帯 (ヘッダー・タブバー) を「RPG のメニュー窓」風に描く SVG。
-- cheatbar.lua が背景レイヤーの1枚として窓と同じ大きさで敷く。本文は透けたまま。
--   いちばん外の白い線は Hyprland の枠 (quattro/.config/hypr/personal/wezterm-frame.lua)。
--   ここではその内側に沿う紺の線を描いて二重線に見せ、上下の帯を紺のグラデーションで塗り、
--   本文との境に白い線を引く。白い線を窓の中に描くとタブバーの文字に重なるので描かない。
-- 寸法はすべて物理 px。s は表示倍率に合わせた線の太さの倍率。
local M = {}

M.BLUE_TOP = "#4265e0"
M.BLUE_MID = "#1a2b8f"
M.BLUE_BOTTOM = "#0c1660"
M.EDGE = "#0a1240"
M.WHITE = "#eef1f8"
M.TEXT = "#ffffff"
M.SUBTEXT = "#b9c6f5"
M.SHADOW = "#050a26"

-- 本文側の余白の目安 (s 倍する)。cheatbar.lua が帯の中の文字の位置に使う
M.INSET = 1

-- top_h: 上の帯の下端 (y)。bottom_h: 下の帯の高さ (タブバー1行分)
function M.svg(win_w, win_h, top_h, bottom_h, s)
  s = s or 1
  local w_white = 2 * s
  local w_edge = 1.5 * s
  local bottom_y = win_h - bottom_h

  local function band(y, h)
    return string.format('<rect x="0" y="%.1f" width="%d" height="%.1f" fill="url(#g)"/>', y, win_w, h)
  end

  -- 帯と本文の境: 白の線と、その本文側に紺の影
  local function divider(y, dir)
    return string.format(
      '<line x1="0" y1="%.1f" x2="%d" y2="%.1f" stroke="%s" stroke-width="%.1f"/>'
        .. '<line x1="0" y1="%.1f" x2="%d" y2="%.1f" stroke="%s" stroke-width="%.1f" stroke-opacity="0.8"/>',
      y, win_w, y, M.WHITE, w_white * 0.75,
      y + dir * w_white, win_w, y + dir * w_white, M.EDGE, w_edge)
  end

  local half = w_edge / 2
  return table.concat({
    string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">', win_w, win_h),
    string.format('<defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1">'
      .. '<stop offset="0" stop-color="%s"/><stop offset="0.55" stop-color="%s"/><stop offset="1" stop-color="%s"/>'
      .. '</linearGradient></defs>', M.BLUE_TOP, M.BLUE_MID, M.BLUE_BOTTOM),
    band(0, top_h),
    band(bottom_y, bottom_h),
    divider(top_h, 1),
    divider(bottom_y, -1),
    -- Hyprland の白い枠の内側に沿う紺の線 (角は Hyprland の角丸が切り落とす)
    string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="none" stroke="%s" stroke-width="%.1f"/>',
      half, half, win_w - w_edge, win_h - w_edge, M.EDGE, w_edge),
    '</svg>',
  })
end

return M
