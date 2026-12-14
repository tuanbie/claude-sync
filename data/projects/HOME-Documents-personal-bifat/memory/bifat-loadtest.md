---
name: bifat-loadtest
description: "BiFat load-test setup (Docker postgres:17 + redis on 55432/56379, backend :4100) and the 2026-12-14 baseline numbers"
metadata:
  node_type: memory
  type: project
  originSessionId: 51494b1c-d1e9-45d2-a216-aaa1d53491d4
  modified: 2026-12-14T16:29:37.032Z
---

BiFat (~/Documents/BileTeck/BiFat) has a load-test kit in backend/src/loadtest (generate.ts, run.ts, realtime-check.ts; npm run loadtest:*). Results and the scaling roadmap are in platform/docs/05-hieu-nang.md.

Local setup used on 2026-12-14:
- Docker containers `bifat-loadtest-pg` (postgres:17-alpine, port 55432) and `bifat-loadtest-redis` (port 56379). postgis/postgis has no arm64 image, so plain postgres was used.
- Backend instance on :4100 with WEB_CONCURRENCY=4.
- Baseline: about 4,000 req/s, 167 orders/s, 0 errors. Node CPU is the bottleneck, not Postgres.

**Why:** the user wants the app to stay fast at large scale. This is the baseline to compare against.
**How to apply:** rerun the kit after perf-related changes. Never point it at the dev PGlite DB or at production.

Pushing: the user's standing rule is to push BiFat with the gh account **tuanbie**. Do not switch the default gh account; push through a one-off credential helper (see the sync skill): `git -c credential.helper= -c 'credential.helper=!f(){ echo username=x-access-token; echo password=$(gh auth token --user tuanbie); }; f' push`. Never push prod and never force-push.
