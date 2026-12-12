#!/usr/bin/env python3
# 母艦の上で動く: ラップトップから送られた Claude Code の設定を、母艦の設定に混ぜる (claude-hub settings が呼ぶ)。
#   claude-settings-merge.py <送られたフォルダ> <ラップトップの $HOME>
# 送られたフォルダの中身:
#   settings.json   ラップトップの ~/.claude/settings.json
#   history.jsonl   ラップトップの ~/.claude/history.jsonl (↑ で出る過去の入力)
#   projects.json   ラップトップの ~/.claude.json の "projects" だけ (認証情報は送らない)
# パスはラップトップの $HOME を母艦の $HOME に書き換える。母艦にしかない設定 (remoteControlAtStartup など) は残す。
import json
import os
import shutil
import sys

staged, laptop_home = sys.argv[1], sys.argv[2].rstrip("/")
home = os.path.expanduser("~")


def rewrite(obj):
    if isinstance(obj, str):
        return obj.replace(laptop_home + "/", home + "/") if obj != laptop_home else home
    if isinstance(obj, list):
        return [rewrite(x) for x in obj]
    if isinstance(obj, dict):
        return {rewrite(k): rewrite(v) for k, v in obj.items()}
    return obj


def load(path, default):
    try:
        with open(path) as f:
            return json.load(f)
    except (OSError, ValueError):
        return default


def save(path, data):
    # 設定・入力の履歴・プロジェクトの一覧なので、控えも含めて自分だけが読めるようにする
    if os.path.exists(path):
        shutil.copy(path, path + ".bak-claude-hub")
        os.chmod(path + ".bak-claude-hub", 0o600)
    tmp = path + ".tmp"
    with open(os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), "w") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")
    os.replace(tmp, path)


# 1. settings.json: ラップトップの値を優先し、母艦にしか無いキーは残す
p = os.path.join(home, ".claude", "settings.json")
hub = load(p, {})
laptop = rewrite(load(os.path.join(staged, "settings.json"), {}))
merged = {**hub, **laptop}
merged["remoteControlAtStartup"] = True  # 母艦の Claude はスマホから見えるようにする
save(p, merged)
tmpdir = (merged.get("env") or {}).get("CLAUDE_CODE_TMPDIR")
if tmpdir:
    os.makedirs(tmpdir, exist_ok=True)
print(f"settings.json: {len(laptop)} 項目をそろえた")

# 2. history.jsonl: 両方の行を合わせ、時刻順に並べて重複を除く
p = os.path.join(home, ".claude", "history.jsonl")
lines = {}
for src in (p, os.path.join(staged, "history.jsonl")):
    try:
        with open(src) as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                try:
                    entry = rewrite(json.loads(line))
                except ValueError:
                    continue
                key = json.dumps(entry, sort_keys=True, ensure_ascii=False)
                lines[key] = entry
    except OSError:
        pass
entries = sorted(lines.values(), key=lambda e: e.get("timestamp", 0))
with open(p + ".tmp", "w") as f:
    for e in entries:
        f.write(json.dumps(e, ensure_ascii=False) + "\n")
os.replace(p + ".tmp", p)
os.chmod(p, 0o600)
print(f"history.jsonl: {len(entries)} 件")

# 3. ~/.claude.json の projects: 母艦に無いプロジェクトの設定 (信頼・許可したツールなど) を足す
p = os.path.join(home, ".claude.json")
conf = load(p, {})
projects = conf.setdefault("projects", {})
added = 0
for path, value in rewrite(load(os.path.join(staged, "projects.json"), {})).items():
    if path not in projects:
        projects[path] = value
        added += 1
    else:
        # 信頼済みの印は足す (母艦で聞き直されないように)
        if value.get("hasTrustDialogAccepted"):
            projects[path]["hasTrustDialogAccepted"] = True
save(p, conf)
os.chmod(p, 0o600)
print(f".claude.json: プロジェクトの設定を {added} 件足した")
