---
name: handoff
description: Ghi lai trang thai cong viec hien tai thanh ghi chu ban giao (handoff) de tiep tuc tren may khac (Mac khac, EC2, dien thoai qua Remote Control) roi dong bo len repo claude-sync. Dung khi nguoi dung noi "handoff", "ban giao", "luu lai de lam tiep may khac", "chuyen sang EC2", hoac truoc khi ket thuc mot phien lam viec dai.
---

# Handoff giua cac may

1. Xac dinh du an: ten thu muc git hien tai (`basename $(git rev-parse --show-toplevel)`), hoac `general` neu khong o trong repo.
2. Ghi de file `~/.claude/handoff/<du-an>.md` voi noi dung (tieng Viet, ngan gon, cu the):

```markdown
# Handoff: <du-an>
- Cap nhat: <YYYY-MM-DD HH:MM> tu may <hostname>
- Thu muc: ~/<duong-dan-tuong-doi-HOME>
- Nhanh git: <branch> @ <short sha>  | Da push: co/khong
- Session id: <id neu biet> (tiep tuc: `claude --resume <id>`)

## Dang lam
## Da xong trong phien nay
## Viec tiep theo (theo thu tu)
## Luu y / quyet dinh / blocker
```

3. Neu con thay doi code chua commit: hoi nguoi dung co muon commit + push len nhanh hien tai khong (may khac chi thay duoc code da push).
4. Chay `ccsync sync` de day handoff, memory, session len repo.
5. Bao lai cho nguoi dung: file handoff, va lenh tiep tuc tren may khac: `ccproj open <du-an>` roi noi "doc handoff".

Khi bat dau tren may moi va nguoi dung noi "doc handoff" / "tiep tuc": chay `ccsync pull`, doc `~/.claude/handoff/<du-an>.md`, `git pull` trong du an, roi tom tat va tiep tuc tu "Viec tiep theo".
