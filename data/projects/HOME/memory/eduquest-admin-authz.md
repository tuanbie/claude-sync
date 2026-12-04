---
name: eduquest-admin-authz
description: EduQuest admin web and portals must implement RBAC + permissions + ABAC authorization
metadata:
  type: project
---

User requirement (2026-11-11): the EduQuest admin web (Admin CMS) and all portals must have full authorization: RBAC roles, fine-grained permissions, and ABAC contextual rules. Plan doc ~/Downloads/EduQuest-Ke-hoach-chi-tiet.md sections 5.2 and 7.8.2 define roles and ABAC rules. Implemented in ~/Documents/BileTeck/learn/backend/packages/authz; see docs/authz.md.

**Why:** User explicitly said "web quản trị phải có phân quyền, permission, abac, rbac".
**How to apply:** Any admin/portal feature: enforce authz in each NestJS service (CASL, @CheckPolicies + record-level ABAC), deny by default, audit sensitive actions, test 403 and IDOR cases. Related: [[eduquest-project]].
