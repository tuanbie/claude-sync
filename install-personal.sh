#!/usr/bin/env bash
# Cai claude-sync cho Claude CA NHAN, tach biet hoan toan voi ~/.claude (Terralogic).
#   - Cau hinh Claude ca nhan:  ~/.claude-personal   (CLAUDE_CONFIG_DIR)
#   - Repo dong bo:             thu muc chua script nay (CCSYNC_REPO)
#   - KHONG sua ~/.claude, KHONG them hook vao cau hinh cong ty.
# Lenh sau khi cai:  clp (Claude ca nhan) | clpp (chon du an) | ccsync-p | ccproj-p
# (cl = claude Terralogic, alias trong ~/.bashrc)
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
PCLAUDE="${PERSONAL_CLAUDE_DIR:-$HOME/.claude-personal}"
BIN="$HOME/.local/bin"

mkdir -p "$BIN" "$PCLAUDE/handoff" "$PCLAUDE/skills/handoff"
[ -f "$PCLAUDE/skills/handoff/SKILL.md" ] || cp "$REPO/skill-handoff/SKILL.md" "$PCLAUDE/skills/handoff/SKILL.md"

ENV="$REPO/personal.env"
cat > "$ENV" <<EOF
export CLAUDE_CONFIG_DIR="$PCLAUDE"
export CCSYNC_REPO="$REPO"
EOF

# Chot chan: lenh ca nhan khong chay trong cay thu muc cong ty / harness
# (hook cua harness chay voi moi Claude mo trong do va se ghi vao ~/.claude-personal)
GUARD="$REPO/bin/personal-guard.sh"
cat > "$GUARD" <<'EOF'
# sourced boi cac lenh ca nhan (clp, clpp, ...). Dung neu dang o thu muc cong ty / harness.
_pg_d="$PWD"
while [ -n "$_pg_d" ] && [ "$_pg_d" != / ]; do
  if [ -e "$_pg_d/.harness" ] || [ "$_pg_d" = "$HOME/Documents/terralogic" ] || [ "$_pg_d" = "$HOME/terralogic" ]; then
    echo "Lenh ca nhan khong chay trong thu muc cong ty/harness: $_pg_d" >&2
    echo "Dung 'cl' (Claude cong ty) o day, hoac cd sang thu muc ca nhan." >&2
    exit 1
  fi
  _pg_d="${_pg_d%/*}"
done
unset _pg_d
EOF

mk() { # mk <ten-lenh> <lenh-that...>
  local name="$1"; shift
  cat > "$BIN/$name" <<EOF
#!/usr/bin/env bash
. "$GUARD"
. "$ENV"
export PATH="$BIN:\$PATH"
exec $* "\$@"
EOF
  chmod +x "$BIN/$name"
}
mk ccsync-p "$REPO/bin/ccsync"
mk ccproj-p "$REPO/bin/ccproj"
mk clp claude
mk claude-p claude
# cl goi 'ccsync' ben trong -> tro 'ccsync' sang ban ca nhan chi trong tien trinh nay
cat > "$BIN/clpp" <<EOF
#!/usr/bin/env bash
. "$GUARD"
. "$ENV"
d=\$(mktemp -d); ln -s "$REPO/bin/ccsync" "\$d/ccsync"
export PATH="\$d:$BIN:\$PATH"
"$REPO/bin/cl" "\$@"; rc=\$?; rm -rf "\$d"; exit \$rc
EOF
chmod +x "$BIN/clpp"

for rc in "$HOME/.zshrc" "$HOME/.bashrc"; do
  [ -f "$rc" ] || continue
  grep -q 'claude-sync PATH' "$rc" || echo 'export PATH="$HOME/.local/bin:$PATH" # claude-sync PATH' >> "$rc"
done

# Hook chi trong cau hinh ca nhan; goi ccsync voi env ca nhan
python3 - "$PCLAUDE/settings.json" "$ENV" "$REPO/bin/ccsync" <<'EOF'
import json, os, sys
p, env, cc = sys.argv[1:4]
s = json.load(open(p)) if os.path.exists(p) else {}
hooks = s.setdefault("hooks", {})
pre = '. "%s" && "%s"' % (env, cc)
def add(event, args, timeout):
    lst = [e for e in hooks.get(event, []) if "ccsync" not in json.dumps(e)]
    lst.append({"hooks": [{"type": "command", "command": "%s %s || true" % (pre, args), "timeout": timeout}]})
    hooks[event] = lst
add("SessionStart", "pull -q >/dev/null 2>&1", 30)
add("Stop", "hook --throttle 120", 10)
add("SessionEnd", "hook", 10)
tmp = p + ".tmp"
json.dump(s, open(tmp, "w"), indent=2, ensure_ascii=False)
os.replace(tmp, p)
print("hooks ok:", p)
EOF
echo "Xong. Mo terminal moi roi go: clp (Claude ca nhan), clpp (chon du an), cl (Terralogic)"
