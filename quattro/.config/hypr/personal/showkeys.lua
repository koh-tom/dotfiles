-- 打ったキーを画面の左下に出す (発表・画面録画用)。SUPER+CTRL+SHIFT+K で出す / 消す。
-- 中身は showmethekey (pacman -S showmethekey)。wheel グループならパスワードなしで動く。
-- 出している間はパスワードの入力も表示されるので、使い終わったら消すこと。

o.bind("SUPER + CTRL + SHIFT + K", "Show pressed keys",
  "pkill -x showmethekey-gtk || showmethekey-gtk --no-app-win --no-clickable")

hl.window_rule({
  name = "showmethekey",
  match = { class = "one.alynx.showmethekey", title = "Floating Window.*" },
  float = true,
  pin = true,
  no_focus = true,
  no_shadow = true,
  border_size = 0,
  size = { "(monitor_w*0.45)", "60" },
  move = { "16", "(monitor_h-76)" },
})
