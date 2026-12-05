---
name: claude-sync-setup
description: ~/.claude sync across machines via private repo tuanbie/claude-sync (~/claude-sync) + EC2 Claude host; tuanbie account only
metadata:
  node_type: memory
  type: project
  originSessionId: e73bdbc0-6dee-462c-ab66-87b3f6fbdfba
  modified: 2026-12-04T14:15:38.140Z
---

Set up 2026-12-04: ~/claude-sync → github.com/tuanbie/claude-sync (private). Tools: `ccsync` (sync memory/skills/handoff/sessions, gz + redacted + images stripped), `ccproj` (pick project → claude in tmux, `ccproj rc` = Remote Control), `ec2/deploy.sh user@ip key.pem`. Hooks in ~/.claude/settings.json: SessionStart pull, SessionEnd sync. Terralogic projects excluded via ccsync.exclude.

**Why:** user wants to continue work from any device and run Claude 24/7 on EC2, kept separate from BileTeck work.
**How to apply:** for GitHub actions here use ONLY account tuanbie (repo-local credential helper uses `gh auth token --user tuanbie`; never switch the active gh account, which is JacobNguyen201). EC2 deploy pending: user still needs to provide IP + key. Related: [[bileteck-layout]]
