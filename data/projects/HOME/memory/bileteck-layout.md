---
name: bileteck-layout
description: ~/Documents/BileTeck holds BileEdu (school SaaS) repos plus learn/ (EduQuest/Bilelearn); branch and deploy rules
metadata:
  node_type: memory
  type: project
  originSessionId: 83c16360-6817-4cbc-9cf0-44e7639ba243
  modified: 2026-11-18T15:34:07.324Z
---

~/Documents/BileTeck (checked 2026-11-18):
- BileEdu school-management SaaS: `backend` (NestJS, web trường API), `frontend` (web trường, React+antd, có GuidePage theo vai trò), `platform-api` + `platform-web` (super admin console), `mobile` (Expo), websites. Branch `dev`; push dev/staging = CI only, deploy production only on push to `prod`. Session notes: ~/Documents/BileTeck/TIEP-TUC-PHIEN.md. Secrets in ~/Documents/remote_server/ops.env (never print).
- `learn/` = EduQuest/Bilelearn (see [[eduquest-project]]); branch `staging`. Integration with BileEdu designed in learn/platform/docs/m26-tich-hop-bileedu.md: BileEdu is source of truth for schools/classes/students, so "quản trị trường" UI lives in BileEdu frontend.

**Why:** The user says "trường"/"superadmin"/"tất cả server" meaning BileEdu repos too, not only learn.
**How to apply:** For school-side or super-admin asks, check BileEdu repos first; never push `prod` without explicit ask.

2026-11-19: Production domain switched to **bijancob.io.vn** (DNS at luutruso, EC2 16.178.27.22) via backend/deploy/switch-domain.sh with KEEP_OLD=1 (sslip.io still served as LEGACY_DOMAIN). bileteck.io.vn was still NXDOMAIN at VNNIC. ops.env DOMAIN updated.

2026-11-27: GitHub org is **BileTeck-Company** (repos bileteck-website, bileedu-website, bileedu-*). Active gh account JacobNguyen201 cannot see it → push with the `tuanbie` gh account per command: `git -c credential.helper= -c 'credential.helper=!f(){ echo username=x-access-token; echo password=$(gh auth token --user tuanbie); }; f' push ...` (don't switch the global gh account). Websites deploy prod via `git push origin dev:prod` (CI → GHCR → EC2): bijancob.io.vn, bileedu.bijancob.io.vn.

2026-11-27: bileteck-website "Phần mềm và dự án" page shows showcase sites, each its own private repo in BileTeck-Company (branch dev) and sibling folder in ~/Documents/BileTeck: vibetyper (npm), gio-mua. Built into bileteck-website/public/showcase/<slug>/ by `bash scripts/sync-showcase.sh [slug]` (then commit + push dev:prod). Each supports `?preview=1` (auto-enter, muted, auto-scroll) for the live card preview; in-page viewer opens `#xem-<slug>`. User rule for sites built from reference URLs: must be improved/different, own professional palette still related, and include a related-products section; never copy their text/images/brand.

2026-12-07: Local folders regrouped (local only, GitHub unchanged): `BiOder/` (was fnb), `BileEdu/` (backend, frontend, frontend-m17-hr, platform-api, platform-web, mobile, bileedu-website, document, .worktrees), `Websites/` (bileteck-website + showcase repos, must stay siblings), `learn/` unchanged. Map in ~/Documents/BileTeck/BO-CUC-THU-MUC.md.

2026-12-08: User deleted showcase projects bileedu-launch, canho-portfolio (vong-thien), hu-finance, lam-chau, nhip-studio (local, GitHub, portfolio, session). Only gio-mua + vibetyper remain. NOTE (checked 2026-12-26): those 5 repos still exist on GitHub BileTeck-Company (only local copies gone).
