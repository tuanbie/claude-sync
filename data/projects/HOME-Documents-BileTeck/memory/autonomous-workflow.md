---
name: autonomous-workflow
description: "User wants Claude to work autonomously through BileEdu milestones and self-verify; push ONLY when the user names the branch (since 2026-11-14)"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 91e079e5-2254-4bb3-972b-a1734593a51f
  modified: 2026-11-13T15:46:08.462Z
---

User (BileTeck owner, writes in Vietnamese) asked to: tự hoàn thiện, tự kiểm tra, tự cải thiện, tự tìm hiểu nghiệp vụ trên mạng, and push to GitHub (org BileTeck-Company, branches dev/staging/prod, default dev) when each part is complete. They do not want to be blocked per milestone despite CLAUDE.md's "stop after each milestone" rule.

**Why:** they explicitly overrode the stop-and-wait rule mid-project (13/11/2026) and repeatedly asked to "push everything".

**How to apply:** keep going milestone by milestone; gate every commit on the repo's `pnpm verify` exit code (and e2e for websites) — never chain commit after a failing check; commit locally after green but do NOT push (see [[push-only-on-request]]); still record decisions in backend/docs/DECISIONS.md and log in PLAN.md. Ask only for credentials/legal/money decisions. Related: [[bileedu-repos]].
