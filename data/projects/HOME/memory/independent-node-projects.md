---
name: independent-node-projects
description: Every independently deployed project must have its own package.json, lockfile and node_modules (no npm workspaces)
metadata:
  type: feedback
---

Each separately deployed unit (every backend service, admin, portfolio, and any future source) must have its own package.json, package-lock.json, node_modules and .nvmrc, and must install/build/test/deploy from its own folder only. No npm workspaces or root-level shared node_modules. Shared code is packed to `vendor/*.tgz` per consumer via `npm run shared:sync`.

**Why:** User said (2026-11-11) that since backend pieces are deployed independently, their Node dependencies must be independent too, and the same applies to other sources.
**How to apply:** When adding a project or dependency, declare it in that project's own package.json; never rely on hoisted deps. See [[eduquest-project]].
