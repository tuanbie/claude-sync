---
name: eduquest-progress
description: "Where EduQuest work stands (2026-11-13: PRD v2 done, all repos incl. ai/notify/growth pushed to GitHub staging)"
metadata:
  node_type: memory
  type: project
  originSessionId: 380ee08c-59d9-4a2a-8a8a-bb4ce301e3e0
  modified: 2026-11-22T15:29:08.834Z
---

2026-11-22 end of day: api/admin/app staging→prod done (api+admin deployed to EC2, healthy); CI enabled on platform/admin/app; app installed on user's iPhone 13 (free Apple team, steps in TIEP-TUC.md). Open: commit app env/prod.json API_BASE_URL (awaiting user OK).

2026-11-13: PRD v2 one-shot build finished. All backends, admin, Flutter app done; tests green. All repos pushed to `staging` on GitHub org Bileteck, including the new private repos bileteck-be-ai, bileteck-be-notify, bileteck-be-growth (created 2026-11-13 at the user's request).

RESUME: read ~/Documents/BileTeck/learn/TIEP-TUC.md. Remaining: update bileteck-docs (be-ai, be-notify, be-growth), backend gaps in platform/docs/prd-v2-viec-tich-hop.md, device builds for the app, open product decisions (exam answers visible after blank submit, tutor blocked during exams, batch entitlements).

User said "chỉ thực hiện chứ không cần chạy": implement only, do not start long-running services. Tests are fine and wanted: on 2026-11-21 "vẫn cứ test đi"; on 2026-11-22 "có thể chạy test trên máy luôn đi" after I skipped `npm run test:system` — so run system/e2e tests too (they start and stop their own processes), just don't leave dev servers running. See [[eduquest-project]].
