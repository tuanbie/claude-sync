---
name: bifat-project
description: "BiFat = provincial food-ordering platform (\"quán tự giao\"); local ~/Documents/personal/bifat, repos bifat-* in BileTeck-Company"
metadata:
  node_type: memory
  type: project
  originSessionId: 8e8245d3-35fc-4270-b18f-e7205340f85f
  modified: 2026-12-14T07:19:21.423Z
---

Started 2026-12-14 from spec ~/Downloads/t_i_li_u_c_t_nghi_p_v_ph_m_vi_b_o_m_t_h_th_ng.md (copied to platform/docs/01). Decisions in platform/docs/02-quyet-dinh.md, API contract 03-api.md, design 04-thiet-ke.md.

User decisions: name **BiFat**; one folder per part under ~/Documents/personal/bifat (platform, shared, backend, admin, portfolio, merchant, customer), each its own repo `bifat-<part>` in BileTeck-Company, branch dev, push as tuanbie (ssh alias `github-personal`, repo-local identity like [[gia-pha-project]]). User wants tech presented and approved before building; approved stack: NestJS 11+/Fastify + Drizzle + PostgreSQL/PostGIS + Redis/BullMQ + Socket.IO; Expo apps (customer, merchant); Next.js + shadcn admin; Astro portfolio. Do NOT model it on other own apps (Gia Phả/BileEdu) — "không dựng theo bất kì app nào". Visual style: like Xanh SM (jade/teal, big hero, bold) for apps AND portfolio site, but own logo/text/palette. Languages: vi (default), en, km, lo, th everywhere.

**How to apply:** follow [[independent-node-projects]] and [[bileteck-auth-tokens]]; read platform/TIEP-TUC.md for status.
