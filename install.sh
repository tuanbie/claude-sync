#!/usr/bin/env bash
# Cai claude-sync tren may hien tai (Mac hoac Linux). Chay lai nhieu lan van an toan.
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
CLAUDE="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

mkdir -p "$HOME/.local/bin" "$CLAUDE/handoff" "$CLAUDE/skills"
ln -sf "$REPO/bin/ccsync" "$HOME/.local/bin/ccsync"
ln -sf "$REPO/bin/ccproj" "$HOME/.local/bin/ccproj"
ln -sf "$REPO/bin/cl" "$HOME/.local/bin/cl"

# skill handoff (dong bo cung cac skill khac)
mkdir -p "$CLAUDE/skills/handoff"
[ -f "$CLAUDE/skills/handoff/SKILL.md" ] || cp "$REPO/skill-handoff/SKILL.md" "$CLAUDE/skills/handoff/SKILL.md"

# PATH
for rc in "$HOME/.zshrc" "$HOME/.bashrc"; do
  [ -f "$rc" ] || continue
  grep -q 'claude-sync PATH' "$rc" || echo 'export PATH="$HOME/.local/bin:$PATH" # claude-sync PATH' >> "$rc"
done

# Hook: dau session keo ve; moi luot xong va cuoi session day len (chay tach han khoi Claude)
python3 - "$CLAUDE/settings.json" <<'EOF'
import json, os, sys
p = sys.argv[1]
s = json.load(open(p)) if os.path.exists(p) else {}
hooks = s.setdefault("hooks", {})
def add(event, cmd, timeout):
    # thay moi hook ccsync cu cua event nay bang lenh moi
    lst = [e for e in hooks.get(event, []) if "ccsync" not in json.dumps(e)]
    lst.append({"hooks": [{"type": "command", "command": cmd, "timeout": timeout}]})
    hooks[event] = lst
add("SessionStart", "$HOME/.local/bin/ccsync pull -q >/dev/null 2>&1 || true", 30)
# Xong moi luot tra loi -> day session len (toi da 1 lan/2 phut, luot cuoi luon duoc day)
add("Stop", "$HOME/.local/bin/ccsync hook --throttle 120 || true", 10)
# Thoat session -> day ngay
add("SessionEnd", "$HOME/.local/bin/ccsync hook || true", 10)
tmp = p + ".tmp"
json.dump(s, open(tmp, "w"), indent=2, ensure_ascii=False)
os.replace(tmp, p)
print("hooks ok:", p)
EOF

echo "Xong. Thu: ccsync status"
