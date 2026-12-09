-- WezTerm の窓の外枠を白くする (RPG のメニュー窓風の枠の、いちばん外の白い線)。
-- 内側の紺の線と上下の帯は WezTerm 側 (wezterm/.config/wezterm/modules/frame.lua) が描く。
-- 白い線を WezTerm の中で描くと、下のタブバーの文字に重なるので Hyprland に任せている。

hl.window_rule({
  name = "wezterm-frame",
  match = { class = "org.wezfurlong.wezterm.*" },
  border_size = 2,
  border_color = "rgb(eef1f8)",
})
