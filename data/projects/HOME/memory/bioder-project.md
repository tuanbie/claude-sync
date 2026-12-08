---
name: bioder-project
description: BiOder = F&B multi-tenant QR ordering SaaS at ~/Documents/BileTeck/BiOder (api, customer-web, merchant-web); key decisions
metadata:
  type: project
---

BiOder (name chosen by user 2026-12-05) – SaaS đặt món QR + POS/KDS/kho cho F&B. Code at ~/Documents/BileTeck/BiOder (folder was fnb until 2026-12-07; compose keeps `name: fnb`), pushed 2026-12-05 to private repo BileTeck-Company/bioder (branch dev, push as tuanbie). Apps: api :4000, customer-web :3000 (also landing page), merchant-web :5173, admin-web :5174 (Super Admin). Local dev uses LAN IP 192.168.1.3 in web .env files so the user's iPad can reach it. Specs in fnb/docs/01,02; server requirements docs/03-server.md; decisions docs/04-quyet-dinh.md.

User decisions 2026-12-05: "rút gọn" architecture (Postgres JSONB instead of MongoDB, Redis+BullMQ instead of Kafka); phase 1 = API + Customer PWA (Next.js) + Merchant web (React+antd, POS/KDS in browser); Expo app = phase 2 (Super Admin web was built anyway on user request). Added oiday.vn-inspired features: guest names, VietQR/payOS, item photos, CSV export. Logo user sent is Totoro (copyrighted) – used only as temporary asset, told user to replace.

**How to apply:** follow [[independent-node-projects]]; dev infra via fnb/docker-compose.yml (PG :55432, Redis :56379). Related: [[bileteck-layout]].

2026-12-07 deploy: own EC2 t3.micro 3.26.166.93 (AL2023, user ec2-user, key remote.pem shared with BileTeck), /opt/bioder, single domain with paths (/ customer+landing, /quan merchant, /admin super admin, /api). Domain bioder.bijancob.io.vn (DNS A record added by user at luutruso), fallback bioder.3-26-166-93.sslip.io. Deploy: `BiOder/deploy/deploy.sh {setup|all|api|web|static|seed|status}` builds amd64 images locally and ships via SSH; secrets + super admin login in ~/Documents/remote_server/bioder.env (never print). Demo data seeded with ALLOW_DEMO_SEED=true.
