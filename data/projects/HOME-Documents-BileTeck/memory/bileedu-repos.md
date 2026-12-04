---
name: bileedu-repos
description: BileEdu is split into 7 separate git repos under /Users/tuanbie/Documents/BileTeck; project docs live in backend/docs
metadata:
  node_type: memory
  type: project
  originSessionId: 91e079e5-2254-4bb3-972b-a1734593a51f
  modified: 2026-11-13T15:46:13.363Z
---

Repos (each its own git repo + GitHub repo in BileTeck-Company): backend (tenant API, owns schema/migrations and docs/), frontend (school web), mobile (Expo), platform-api + platform-web (BileTeck super-admin console, separate DB role app_platform and schema `platform`), bileedu-website and bileteck-website (Astro marketing sites). The user requested this split (3 repos, then 5, then 7) over the monorepo described in the original CLAUDE.md.

**Why:** user wants independent sources per app and a fully separate super-admin stack.

**How to apply:** schema changes go only in backend migrations; frontend/mobile/platform-web regenerate API types from OpenAPI (`pnpm gen:api`); start from backend/docs/PLAN.md "Nhật ký" and DECISIONS.md (D-001…D-020). Session summary doc: https://claude.ai/artifact/P2d138D7j9Wrwg7t71pPLB. See [[autonomous-workflow]].

Branches (2026-11-14, user request): GitHub default branch of the 6 deployable repos is now `prod` (push to `prod` = production deploy via GitHub Actions). Daily work still on `dev`; release = `git push origin dev:prod` (fast-forward only, never force).
