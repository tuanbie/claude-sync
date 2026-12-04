---
name: master-thesis-lrrsp-pcc
description: "User's HUTECH master's thesis (data mining: LRR-SP + prerequisite constraint PCC); project folder and key findings"
metadata:
  node_type: memory
  type: project
  originSessionId: cd63fe32-1a55-4202-8e4e-bc1b541c01de
  modified: 2026-11-18T16:12:43.480Z
---

User is doing an IT master's thesis at HUTECH (class 25SCT22): "khai phá dữ liệu hành vi học tập... gợi ý học tập cá nhân hóa", extending LRR-SP (Song et al. 2025) with a Prerequisite Consistency Constraint (PCC). Original outline: ~/Downloads/[25SCT22] NguyenVanTuan - Đề Cương luận văn thạc sĩ (1).md.

Work folder (created 2026-11-18): ~/Documents/LuanVan-ThacSi-KhaiPhaDuLieu — 01 analysis, 02 rewritten outline, 03 process/demo md, Python src/lrrsp, scripts, results, Canvas Network data in data/raw.

Key findings: Canvas time is quarter-level; 94.5% of A→B orderings are just course schedule → need schedule-controlled mining; order-only rules have precision ~0.11 on synthetic ground truth, adding grade-outcome evidence → ~0.80; ratio PCC is not anti-monotone, multiplicative PCC is; PCC on patterns has ~no effect, history-aware PCC_hist is what reduces violations. Markov-1 beats the reimplemented LRR-SP on Canvas.

**How to apply:** user wants scope limited to the data-mining side, answers in Vietnamese; continue from 03-QUY-TRINH section 9 checklist.
