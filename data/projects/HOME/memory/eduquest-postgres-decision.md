---
name: eduquest-postgres-decision
description: 2026-11-12 user decided business data moves to PostgreSQL (Aiven); MongoDB stays only for chat
metadata:
  type: project
---

On 2026-11-12 the user said "sử dụng mongo cho chat còn áp dụng postgresql": all business data of the 6 backend services moves from MongoDB to PostgreSQL (Aiven, URL in `platform/.env` as DATABASE_URL, never committed). MongoDB is kept only for chat (future AI tutor / messaging). PRD v2.0 in Downloads (master_roadmap_prd_h_th_ng_edtech_3_c_p_h_c.md) is the product reference; plan at `docs/ke-hoach/2026-11-ke-hoach-theo-prd-v2.md`.

2026-11-12 DONE: all 5 data services migrated (drizzle, schema per service, `npm run db:migrate` = `node dist/migrate.js` via kit runSqlMigrations — NOT drizzle-kit migrate, which exits silently on Aiven SSL). Aiven has 19 tables + demo seed. Tests: identity 38, content 17, gamification 10, audit 8, billing 33, gateway 10, kit 11, system 21. Pushed to staging. Docs repo updated and pushed (main+staging). Optional MIGRATION_DATABASE_URL lets audit runtime use an INSERT/SELECT-only role. Next per plan: PRD phase 1 (accounts & legal).

**Why:** PRD v2.0 specifies PostgreSQL; user provisioned Aiven Postgres.
**How to apply:** New persistence code uses PostgreSQL (one schema per service on the shared Aiven instance). Do not add new MongoDB collections except for chat. Keep APIs and existing e2e tests green during migration. See [[eduquest-progress]].
