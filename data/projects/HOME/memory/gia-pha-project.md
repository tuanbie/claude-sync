---
name: gia-pha-project
description: Gia Phả Việt family-tree SaaS at ~/Documents/personal/gia-pha (backend/web/admin/mobile/shared), status in TIEP-TUC.md
metadata:
  type: project
---

Personal project started 2026-12-10: multi-clan family tree (gia phả) SaaS with login, roles, clan fund, lunar death anniversaries, kinship terms, notifications, billing plans + support tickets, superadmin console, 8 languages (vi/en/zh/ja/ko/lo/km/th), Vietnamese personal-data law compliance.

User decisions: one repo folder `gia-pha` holding separate sources (backend, web, admin, mobile, shared) — each independent ([[independent-node-projects]]); relational DB (PostgreSQL), not Mongo; CI/CD with lint/typecheck/build gates and staged deploys; push to GitHub as tuanbie ([[claude-sync-setup]]); run it locally for the user when done.

Git identity for personal repos (set repo-local, never global): user.name `tuanbie`, user.email `tuansk1002@gmail.com`; remote `git@github-personal:tuanbie/gia-pha.git`.

Repo created 2026-12-10: https://github.com/tuanbie/gia-pha (private). On this machine gh now holds tuanbie as a secondary account; use `GH_TOKEN=$(gh auth token --user tuanbie) gh ...` and keep JacobNguyen201 active. User decided pricing plans stay switched off (PLANS_ENABLED=false) until they design them.

**How to apply:** read ~/Documents/personal/gia-pha/TIEP-TUC.md first; it lists what's built and the remaining order of work.
