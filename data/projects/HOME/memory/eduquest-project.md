---
name: eduquest-project
description: EduQuest K-12 learning app project, stack and repo layout (backend/frontend/app)
metadata:
  type: project
---

User is building EduQuest, a K-12 Vietnamese learning app with gamification and voucher rewards. Plan: docs/ke-hoach-chi-tiet.md in the repo (~10.5k lines, read by section). User writes in Vietnamese; reply in Vietnamese.

Workspace ~/Documents/BileTeck/learn (not a git repo). User insisted (2026-11-11) on ONE REPO PER SOURCE in GitHub org Bileteck (all private): bileteck-platform (platform/: shared packages, docs, scripts, system-tests; not deployed), bileteck-{gateway,identity,content,gamification,audit} (services/<name>/), bileteck-admin and bileteck-portfolio (frontend/), bileteck-app (app/). Old bileteck-frontend archived. Each deploys separately to Vercel with root dir = repo root. Changes go to `staging` branch first. Parts:
- backend/: NestJS microservices (gateway 4000, identity 4001, content 4002, gamification 4003, audit 4004), MongoDB (db per service, replica set for transactions) + Redis; shared packages/authz and service-kit vendored as tgz; system-tests spawns built services.
- frontend/: admin (React + Vite), portfolio (Next.js, standalone package).
- app/: Flutter (local only for now).
User chose these over the plan's ADRs (monolith, PostgreSQL, Keycloak, Next admin); deviations recorded in docs/adr/README.md. Deploy target is Vercel (one project per folder); data-residency (plan wants data in Vietnam) still needs legal sign-off.
Machine: no Docker, no Xcode/Android SDK; Redis and Flutter installed via brew; local Mongo via `npm run infra` (mongodb-memory-server) because brew mongodb tap is untrusted.
See [[eduquest-admin-authz]].

Each repo has .claude/skills (incl. custom 7-step bileteck-review), ci/ci.yml (gitleaks, npm audit, build, test) and ci/ai-review.yml (anthropics/claude-code-action@v1) waiting in ci/ because gh token lacks `workflow`; activate with platform/scripts/activate-workflows.sh. Team/branch rules via platform/scripts/github-governance.sh (needs admin:org; branch protection needs GitHub Team plan, org is Free). Needs org secret ANTHROPIC_API_KEY.
PII is encrypted at field level (AES-256-GCM FieldCipher in service-kit; identity encrypts account email with blind index, student fullName/dateOfBirth/parentPhone/parentEmail). Keys DATA_KEYS/DATA_ACTIVE_KEY/BLIND_INDEX_KEY live only in services/identity/.env. Local .env files use the user's Upstash Redis (rediss://); never commit .env.
