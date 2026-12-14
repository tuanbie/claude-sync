---
name: sync
description: Đồng bộ ngay lên repo claude-sync (memory, skill, session, handoff) để máy khác pull về làm tiếp; tuỳ chọn đẩy luôn code các repo dự án đang làm. Dùng khi người dùng gõ /sync, "sync", "đồng bộ", "đẩy lên để máy kia làm tiếp".
---

# /sync – đồng bộ sang máy khác

Đối số (tuỳ chọn): `code` = đẩy luôn code của các repo đang làm; `status` = chỉ xem, không đẩy.

## Bước 1 – đồng bộ dữ liệu Claude
Chạy `ccsync sync` (nếu `status` thì chạy `ccsync status` rồi dừng ở bước 3).
Lệnh này kéo thay đổi từ máy khác về, rồi đẩy memory / skills / sessions / handoff lên `tuanbie/claude-sync`.
Nếu `ccsync` không có trong PATH, dùng `~/Documents/personal/claude-sync/bin/ccsync sync`.

## Bước 2 – code dự án
Rà các repo git của dự án đang làm trong phiên (thư mục làm việc hiện tại và các repo anh em nếu là bộ nhiều repo như `~/Documents/personal/bifat/*`, `~/Documents/personal/gia-pha/*`):
- Với mỗi repo: `git status -sb` → ghi nhận thay đổi chưa commit và commit chưa đẩy.
- Không có đối số `code`: chỉ báo cáo, KHÔNG commit/push.
- Có `code`:
  - Repo trên nhánh `dev` (hoặc nhánh làm việc, không phải `main`/`prod`): kiểm tra không có file bí mật (`.env`, khoá, `*.pem`, `*.p8`, `*.jks`) trong thay đổi; `git add -A`, commit với message tiếng Việt mô tả ngắn thay đổi + dòng `Co-Authored-By` theo quy định phiên, rồi `git push`.
  - Repo cá nhân / BileTeck: push bằng tài khoản **tuanbie** (remote `git@github-personal:...` đã dùng SSH tuanbie; nếu remote là https thì dùng `git -c credential.helper= -c 'credential.helper=!f(){ echo username=x-access-token; echo password=$(gh auth token --user tuanbie); }; f' push`). Không đổi tài khoản gh mặc định.
  - Không bao giờ push `prod` hay force-push.
- Nếu dự án có file trạng thái (`platform/TIEP-TUC.md`, `TIEP-TUC.md`), cập nhật ngắn phần "đã xong / việc tiếp theo" trước khi commit khi có thay đổi đáng kể.

## Bước 3 – báo cáo
Một bảng ngắn: claude-sync (số file kéo/đẩy), từng repo (đã đẩy / còn thay đổi chưa đẩy / sạch).
Nhắc cách làm tiếp trên máy kia: `ccsync pull` (hook SessionStart cũng tự pull) → `ccproj` chọn dự án → đọc TIEP-TUC.md.
