-- 計算機たちの負荷を並べて見る (scripts/fleet top)。各機械の btop を 1 つの窓に 2 列で並べる。
-- 4 台が入るよう、浮かせて画面いっぱい近くに広げる
o.window("fleet-top", { float = true, center = true, size = { "monitor_w*0.96", "monitor_h*0.92" } })
o.bind("SUPER + ALT + M", "Machines (fleet top)", "$HOME/dotfiles/scripts/fleet top")
