---
name: gia-pha-project
description: Gia Phả Việt family-tree SaaS at ~/Documents/personal/gia-pha (backend/web/admin/mobile/shared), status in TIEP-TUC.md
metadata:
  type: project
---

Personal project started 2026-12-10: multi-clan family tree (gia phả) SaaS with login, roles, clan fund, lunar death anniversaries, kinship terms, notifications, billing plans + support tickets, superadmin console, 8 languages (vi/en/zh/ja/ko/lo/km/th), Vietnamese personal-data law compliance.

User decisions: one repo folder `gia-pha` holding separate sources (backend, web, admin, mobile, shared) — each independent ([[independent-node-projects]]); relational DB (PostgreSQL), not Mongo; CI/CD with lint/typecheck/build gates and staged deploys; push to GitHub as tuanbie ([[claude-sync-setup]]); run it locally for the user when done.

Git identity for personal repos (set repo-local, never global): user.name `tuanbie`, user.email `tuansk1002@gmail.com`; remote `git@github-personal:tuanbie/gia-pha.git`.

2026-12-10: split into one private repo per source in org BileTeck-Company: giapha-backend, -web, -admin, -portfolio, -mobile, -shared, -platform (branch dev; deploy only on `git push origin dev:prod`, BileTeck convention). Local folder ~/Documents/personal/gia-pha holds each as its own git repo (identity tuanbie set per repo). Old monorepo tuanbie/gia-pha is obsolete (its .git backed up at ~/Documents/personal/.backup-gia-pha-monorepo); ask before deleting it. User kept admin console as web (asked about React Native). On this machine gh now holds tuanbie as a secondary account; use `GH_TOKEN=$(gh auth token --user tuanbie) gh ...` and keep JacobNguyen201 active. User decided pricing plans stay switched off (PLANS_ENABLED=false) until they design them.

**How to apply:** read ~/Documents/personal/gia-pha/platform/TIEP-TUC.md and BO-CUC.md first; it lists what's built and the remaining order of work.

2026-12-10 (evening): auth switched to JWT access + rotating refresh tokens ([[bileteck-auth-tokens]]); first `dev:prod` release done — images build/scan/push to ghcr, server deploy skipped (no DEPLOY_HOST / production environment yet; server .env must include JWT_ACCESS_SECRET). Local full stack: `platform/scripts/docker-local.sh` (http://app.giapha.localhost etc.), browser e2e: `platform/e2e` `npm run auth`. In zsh never write `$r:local` (`:l` modifier) — use `${r}:local`.

**2026-12-10 — no own domain for now:** user chose to stop using their domain and publish via free Cloudflare. User web is exposed with a Quick Tunnel (`platform/scripts/cloudflare-tunnel.sh`, cloudflared container on the `giapha-local` network, URL changes on restart); admin/API stay local. Landing site → `*.pages.dev` was proposed but not done yet (user: "web first"). Demo/admin local passwords rotated (see TAI-KHOAN-LOCAL.md).
**2026-12-10 — no third-party domains in code:** user: "không sử dụng domain của ai hết" → nothing hard-coded; real domains come only from config and must be the user's own (LEGAL_CONTACT_EMAIL, *_DOMAIN, mobile APP_ID). Tests/examples use reserved TLDs only (.test, .example). Service hosts (ghcr.io, github.com, expo) are fine.
