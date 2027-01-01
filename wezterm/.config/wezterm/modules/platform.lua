-- OS の違いを 1 か所に集める (いまは Linux と macOS)。
-- macOS では Finder や Dock から開いた WezTerm の PATH が /usr/bin:/bin:/usr/sbin:/sbin だけで、
-- Homebrew (/opt/homebrew) も mise のツールも見えない。WezTerm 自身が呼ぶ外部コマンドは、ここで PATH を補ってから呼ぶ
-- (タブで開くシェルの PATH は wezterm.lua の set_environment_variables と ~/.zshenv が決める)。
local wezterm = require("wezterm")
local module = {}

module.is_mac = wezterm.target_triple:find("darwin") ~= nil

local home = wezterm.home_dir
-- WezTerm から呼ぶコマンドに足す PATH (macOS だけ。Linux はログインしたときの PATH をそのまま継ぐ)
module.extra_path = module.is_mac and {
  home .. "/.local/share/mise/shims",
  home .. "/.local/bin",
  "/opt/homebrew/bin",
  "/opt/homebrew/sbin",
} or {}

local prefix = ""
if module.is_mac then
  prefix = "PATH=" .. wezterm.shell_quote_arg(table.concat(module.extra_path, ":")) .. ':"$PATH" '
end

-- io.popen / os.execute に渡すシェルの文字列の頭に PATH を付ける
function module.sh(command)
  return prefix .. command
end

-- run_child_process に渡す引数の表。macOS では zsh を挟んで ~/.zshenv (Homebrew・GNU 版のコマンド・mise) を読ませる
function module.argv(args)
  if not module.is_mac then return args end
  local wrapped = { "/bin/zsh", "-c", 'exec "$@"', "zsh" }
  for _, a in ipairs(args) do table.insert(wrapped, a) end
  return wrapped
end

-- tailscale の CLI。macOS のアプリ版は PATH に置かれず、アプリの中にある
module.tailscale = module.is_mac and "/Applications/Tailscale.app/Contents/MacOS/Tailscale" or "tailscale"

return module
