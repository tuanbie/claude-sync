#!/usr/bin/env bash
# Cai claude-sync tren may hien tai (Mac hoac Linux). Chay lai nhieu lan van an toan.
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
CLAUDE="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

mkdir -p "$HOME/.local/bin" "$CLAUDE/handoff" "$CLAUDE/skills"
ln -sf "$REPO/bin/ccsync" "$HOME/.local/bin/ccsync"
ln -sf "$REPO/bin/ccproj" "$HOME/.local/bin/ccproj"

# skill handoff (dong bo cung cac skill khac)
mkdir -p "$CLAUDE/skills/handoff"
[ -f "$CLAUDE/skills/handoff/SKILL.md" ] || cp "$REPO/skill-handoff/SKILL.md" "$CLAUDE/skills/handoff/SKILL.md"

# PATH
for rc in "$HOME/.zshrc" "$HOME/.bashrc"; do
  [ -f "$rc" ] || continue
  grep -q 'claude-sync PATH' "$rc" || echo 'export PATH="$HOME/.local/bin:$PATH" # claude-sync PATH' >> "$rc"
done

# Hook: dau session keo ve, cuoi session day len (nen)
python3 - "$CLAUDE/settings.json" <<'EOF'
import json, os, sys
p = sys.argv[1]
s = json.load(open(p)) if os.path.exists(p) else {}
hooks = s.setdefault("hooks", {})
def add(event, cmd, timeout):
    lst = hooks.setdefault(event, [])
    if any(cmd in json.dumps(e) for e in lst):
        return
    lst.append({"hooks": [{"type": "command", "command": cmd, "timeout": timeout}]})
add("SessionStart", "$HOME/.local/bin/ccsync pull -q >/dev/null 2>&1 || true", 30)
add("SessionEnd", "nohup $HOME/.local/bin/ccsync sync -q >/dev/null 2>&1 &", 5)
tmp = p + ".tmp"
json.dump(s, open(tmp, "w"), indent=2, ensure_ascii=False)
os.replace(tmp, p)
print("hooks ok:", p)
EOF

echo "Xong. Thu: ccsync status"
