-- 窓の内側に沿う、ワークスペース色の細い角丸の枠を描く SVG。
-- cheatbar.lua が背景レイヤーの1枚として窓と同じ大きさで敷く。本文は透けたまま。
-- 角の丸みは Hyprland の decoration.rounding (8 論理 px) に合わせる。
-- 寸法はすべて物理 px。s は表示倍率に合わせた線の太さの倍率。
local M = {}

M.RADIUS = 8 -- 論理 px。s 倍して物理 px にする
M.WIDTH = 1.25

function M.svg(win_w, win_h, color, s)
  s = s or 1
  local w = M.WIDTH * s
  local half = w / 2
  return string.format(
    '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">'
      .. '<rect x="%.2f" y="%.2f" width="%.2f" height="%.2f" rx="%.1f" fill="none" stroke="%s" stroke-width="%.2f" stroke-opacity="0.9"/>'
      .. '</svg>',
    win_w, win_h, half, half, win_w - w, win_h - w, M.RADIUS * s, color, w)
end

return M
