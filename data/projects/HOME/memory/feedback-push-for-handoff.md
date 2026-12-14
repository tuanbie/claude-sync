---
name: feedback-push-for-handoff
description: "Push work to GitHub incrementally and before a session runs out, with a TIEP-TUC handoff note, so the user can pull and continue on another machine"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 8e8245d3-35fc-4270-b18f-e7205340f85f
  modified: 2026-12-14T07:40:24.732Z
---

User (2026-12-14, BiFat): "khi gần hết session thì compact lại rồi đẩy lên github" — they continue work on other machines.

**Why:** they switch machines; unpushed local work is lost to them.
**How to apply:** in long build sessions commit + push each repo as soon as a part works (branch dev, as tuanbie), keep platform/TIEP-TUC.md updated with status and next steps, and always push before the context/session is nearly exhausted. Related: [[bifat-project]], [[claude-sync-setup]].
