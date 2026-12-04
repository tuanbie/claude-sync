#!/bin/sh
# Claude Code status line: dir (branch) | model | ctx % | account | 5h usage + reset | 7d usage + reset
exec python3 -I -c '
import sys, json, os, subprocess, time

try:
    d = json.load(sys.stdin)
except Exception:
    d = {}

def get(obj, *keys):
    for k in keys:
        if not isinstance(obj, dict):
            return None
        obj = obj.get(k)
    return obj

cwd = get(d, "workspace", "current_dir") or d.get("cwd") or os.getcwd()
parts = []

dir_part = os.path.basename(cwd.rstrip("/")) or cwd
def git(*args):
    try:
        r = subprocess.run(["git", "-C", cwd, "--no-optional-locks", *args],
                           capture_output=True, text=True, timeout=1)
        return r.stdout.strip() if r.returncode == 0 else ""
    except Exception:
        return ""
branch = git("symbolic-ref", "--short", "HEAD") or git("rev-parse", "--short", "HEAD")
if branch:
    dir_part += f" ({branch})"
parts.append(dir_part)

model = get(d, "model", "display_name")
if model:
    parts.append(model)

ctx = get(d, "context_window", "used_percentage")
if ctx is not None:
    parts.append(f"ctx {float(ctx):.0f}%")

try:
    with open(os.path.expanduser("~/.claude.json")) as f:
        email = (json.load(f).get("oauthAccount") or {}).get("emailAddress")
    if email:
        parts.append(email)
except Exception:
    pass

def left(ts):
    try:
        secs = int(float(ts) - time.time())
    except Exception:
        return ""
    if secs <= 0:
        return "now"
    h, m = divmod(secs // 60, 60)
    dd, h = divmod(h, 24)
    if dd:
        return f"{dd}d{h}h"
    return f"{h}h{m:02d}m" if h else f"{m}m"

for key, label in (("five_hour", "5h"), ("seven_day", "7d")):
    rl = get(d, "rate_limits", key)
    if not isinstance(rl, dict):
        continue
    pct = rl.get("used_percentage")
    if pct is None:
        continue
    s = f"{label} {float(pct):.0f}%"
    reset = rl.get("resets_at")
    if reset is not None:
        when = time.strftime("%H:%M" if key == "five_hour" else "%a %H:%M",
                             time.localtime(float(reset)))
        s += f" reset {when} ({left(reset)})"
    parts.append(s)

sys.stdout.write(" | ".join(parts))
'
