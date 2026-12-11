# 機材の一覧 (~/.config/dotfiles/fleet.toml) を読む。scripts/fleet と scripts/labwatch が使う。
# 一覧は公開リポジトリに置かない (ホスト名・ユーザー名が入るため)。見本は presets/fleet.example.toml。
import os
import tomllib

CONFIG = os.path.join(os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config"), "dotfiles", "fleet.toml")

# 非対話の ssh では ~/.local/bin が PATH に無いことがあるので、pueue は場所を決め打ちで探す
PUEUE = 'p="$HOME/.local/bin/pueue"; [ -x "$p" ] || p=pueue; "$p"'

SSH_OPTS = [
    "-o", "BatchMode=yes",
    "-o", "ConnectTimeout=5",
    "-o", "ServerAliveInterval=5",
    "-o", "ServerAliveCountMax=2",
    "-o", "ControlMaster=auto",
    "-o", "ControlPath=~/.ssh/cm-%r@%h:%p",
    "-o", "ControlPersist=10m",
]


def load():
    """{name: {ssh, role, gpu, pueue, xilinx}} を返す。ファイルが無ければ空"""
    try:
        with open(CONFIG, "rb") as f:
            data = tomllib.load(f)
    except FileNotFoundError:
        return {}
    hosts = {}
    for name, h in (data.get("hosts") or {}).items():
        if not isinstance(h, dict) or not h.get("ssh"):
            continue
        hosts[name] = {
            "ssh": str(h["ssh"]),
            "role": str(h.get("role", "")),
            "gpu": bool(h.get("gpu", False)),
            "pueue": bool(h.get("pueue", False)),
            # Vivado/Vitis の settings64.sh か Vivado のフォルダ (fleet vivado が使う。無ければ PATH の vivado)
            "xilinx": str(h.get("xilinx", "")),
        }
    return hosts
