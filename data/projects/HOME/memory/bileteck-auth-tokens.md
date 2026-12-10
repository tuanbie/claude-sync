---
name: bileteck-auth-tokens
description: "Every BileTeck app (past and new) must authenticate with short JWT access token + rotating refresh token, not plain session tokens"
metadata:
  node_type: memory
  type: feedback
  originSessionId: cff554cb-d35d-4112-9e47-11db6dc8994d
  modified: 2026-12-10T11:26:24.720Z
---

User rule (2026-12-10): all BileTeck apps, existing and new, must implement access token + refresh token authentication.

Reference implementation: BileEdu backend `src/modules/core/auth/` (access-token.service.ts, refresh-sessions.service.ts): JWT HS256 access token, 15 min (claims sub, sid, typ='access'); opaque random refresh token, only SHA-256 stored, 30 days, rotated on every refresh within a family; reuse of a rotated token outside a 30 s grace window revokes the whole family (REFRESH_TOKEN_REUSED); auth guard still checks the session row per request so logout / password change revoke instantly.

**Why:** user stated it as the standard for every BileTeck app after seeing Gia Phả used opaque session tokens only.
**How to apply:** when building or reviewing auth in any BileTeck project ([[bileteck-layout]], [[gia-pha-project]], [[bioder-project]], [[eduquest-project]]), use this scheme; web BFFs keep both tokens in httpOnly cookies and refresh server-side.
