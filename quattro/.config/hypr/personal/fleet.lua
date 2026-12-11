-- 計算機たちの様子を見る (scripts/fleet)。
--   SUPER+ALT+M: fleet top (台ごとの主要な数値と、ジョブ・計算・Vivado・LLM などの主要なプロセスだけ)
--   fleet btop:  各機械の btop を 1 つの窓に 2 列で並べる (全部を見たいとき。端末から)
-- どちらも専用の WezTerm の窓を浮かせて開く (WEZTERM_DROPDOWN: 一時の窓なのでセッションの復元・保存を外す、
-- WEZTERM_OPAQUE: 読みやすいよう透かさない)
o.window("fleet-top", { float = true, center = true, size = { "monitor_w*0.72", "monitor_h*0.86" } })
o.window("fleet-btop", { float = true, center = true, size = { "monitor_w*0.96", "monitor_h*0.92" } })
o.bind("SUPER + ALT + M", "Machines (fleet top)",
  "env WEZTERM_DROPDOWN=1 WEZTERM_OPAQUE=1 wezterm --config font_size=11.0 start --always-new-process --class fleet-top -- $HOME/dotfiles/scripts/fleet top")
