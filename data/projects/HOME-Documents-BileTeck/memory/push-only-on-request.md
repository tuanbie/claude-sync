---
name: push-only-on-request
description: Never git push (any branch, incl. dev/prod) unless the user explicitly asks to push to a named branch
metadata:
  type: feedback
---

Since 2026-11-14 the user said: "từ giờ khi tôi yêu cầu push lên nhánh nào thì mới push chứ không tự ý push". This overrides the earlier "push when green" habit in [[autonomous-workflow]].

**Why:** pushing to `prod` now auto-deploys to the production server (GitHub Actions), and pushes to `dev` were happening without the user's say.

**How to apply:** after `pnpm verify` is green, commit locally only; tell the user which repos have unpushed commits and wait for an explicit "push lên <branch>". Also don't trigger deploy workflows/reruns on my own initiative.
