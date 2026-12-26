---
name: feedback-test-on-ci
description: "Never run tests/builds/simulators/dev servers on the user's Mac; test via GitHub Actions CI"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 9a850fb9-80c4-4620-b263-cb9d473c31cd
  modified: 2026-12-26T15:45:15.366Z
---

Do not use the user's machine to test: no local npm test/build, e2e/Playwright, docker, simulators/emulators, expo start, flutter test, dev servers or browsers. Push to a non-prod branch and verify with GitHub Actions (`gh run watch`, `gh run view --log-failed`); add CI workflows where missing.

**Why:** User said (2026-12-26) "tự test chứ không sử dụng máy tôi để test".
**How to apply:** Applies to all BileTeck / personal repos and to subagents — include this rule in agent briefs. Related: [[bileteck-layout]].
