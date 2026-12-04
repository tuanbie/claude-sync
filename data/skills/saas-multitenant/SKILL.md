---
name: saas-multitenant
description: Chuẩn xây dựng và vận hành SaaS nhiều khách hàng (multi-tenant) như BileEdu – cách ly dữ liệu theo tenant (RLS), gói dịch vụ và quyền theo gói (entitlement/feature flag), thuê bao và thu phí, onboarding/dùng thử, hỗ trợ có kiểm soát, phân quyền RBAC/ABAC, nhật ký, bảo mật, migration an toàn, sao lưu, giám sát. Dùng khi thêm bảng/endpoint/chức năng mới cho tenant, khi đụng tới gói/giá/thanh toán thuê bao, console super admin (platform-api/platform-web), hoặc khi rà soát bảo mật và độ sẵn sàng vận hành.
---

# SaaS nhiều tenant – chuẩn cho BileEdu

Kiến trúc hiện tại (xem `backend/docs/DECISIONS.md`):
- **Repo:** `backend` (API cho trường), `frontend` (web trường), `mobile` (app), `platform-api` + `platform-web` (console BileTeck). Hai bên dùng chung PostgreSQL; **chỉ repo `backend` quản lý schema và migration** (D-010).
- **Cách ly:** RLS dựa trên `app_current_tenant_id()` (D-007). Các bảng nền tảng (users, tenants, plans…) không có RLS và đi qua repository riêng (D-009).

## 1. Cách ly dữ liệu (bắt buộc cho mọi bảng nghiệp vụ)
- Mỗi bảng thuộc tenant phải có `tenant_id NOT NULL`, policy RLS, và index bắt đầu bằng `tenant_id`. Nếu dữ liệu chia theo cơ sở thì thêm `campus_id`.
- Context tenant được đặt cho mỗi request hoặc transaction (`SET LOCAL app.tenant_id`), không bao giờ lấy tenant từ body hay query do client gửi. Job nền và cron cũng phải đặt context trước khi truy vấn.
- Test bắt buộc cho mỗi module mới: **"tenant A không đọc/sửa được dữ liệu tenant B"**, kể cả qua id đoán được, qua export, qua tệp đính kèm (S3 key có tiền tố tenant + presigned URL ngắn hạn).
- Thao tác liên tenant chỉ đi qua platform-api với kết nối và quyền riêng, có nhật ký.

## 2. Gói, quyền theo gói, feature flag
- Gói (Starter/Standard/Professional/Enterprise) cộng add-on cho ra tập **entitlement**: chức năng bật/tắt và hạn mức (số học sinh, cơ sở, dung lượng, tin nhắn…).
- Kiểm tra entitlement ở **backend** (guard hoặc decorator theo mã chức năng), không chỉ ẩn nút ở UI. Web và app đọc danh sách entitlement để ẩn hoặc khóa chức năng và hiện lời mời nâng cấp.
- Đổi gói có hiệu lực ngay, hoặc theo kỳ nếu là hạ gói. Dữ liệu của chức năng bị tắt chỉ bị khóa, không bị xóa.
- Hạn mức: chặn mềm (cảnh báo khi đạt 80% và 100%), chặn cứng chỉ ở thao tác tạo mới.

## 3. Thuê bao và thu phí
- **Vòng đời:** dùng thử (có hạn) → đang hoạt động → quá hạn (nhắc nhiều mốc) → chỉ đọc → tạm ngưng → hủy (giữ dữ liệu N ngày, cho xuất).
- Hóa đơn thuê bao là chứng từ bất biến: có số và kỳ, PDF với VietQR; đối soát giao dịch bằng tay hoặc qua webhook ngân hàng. Webhook phải kiểm chữ ký, xử lý idempotent theo mã giao dịch và lưu bản gốc.
- Cron chuyển trạng thái phải idempotent, chạy lại không hỏng dữ liệu, có nhật ký và cảnh báo khi lỗi.
- **Không bao giờ** để dữ liệu ngân hàng, pháp nhân hay MST ở chế độ MẪU khi phát hành thật: có kiểm tra cấu hình lúc khởi động hoặc trên trang "sẵn sàng vận hành".

## 4. Onboarding
Tự đăng ký dùng thử → xác minh email hoặc số điện thoại → wizard (thông tin trường, cơ sở, năm học, khối lớp, nhập Excel học sinh) → mời thành viên → dữ liệu mẫu tùy chọn và xóa được. Đo thời gian tới giá trị đầu tiên (trường đầu tiên điểm danh hoặc phát hóa đơn).

## 5. Danh tính và phân quyền
- **Danh tính:** một người dùng có thể thuộc nhiều tenant (membership). Mỗi membership có vai trò và phạm vi (cơ sở, lớp).
- **RBAC:** vai trò dựng sẵn cộng vai trò tự đặt, quyền chọn theo nhóm. **ABAC:** phạm vi theo cơ sở, lớp, quan hệ phụ huynh–con. Kiểm tra ở service, không chỉ ở controller.
- 2FA (bắt buộc cho quản trị nền tảng, khuyên dùng cho trường), xác thực lại trước thao tác nhạy cảm, thu hồi phiên ngay lập tức (D-011), khóa đăng nhập theo định danh và IP.
- **Hỗ trợ có kiểm soát:** nhân viên BileTeck chỉ vào tenant khi hiệu trưởng duyệt; chỉ đọc, có hạn, che PII trẻ em, mọi truy cập đều có nhật ký và tenant xem được.

## 6. Nhật ký, quan sát, vận hành
- **Audit log** (ai, lúc nào, tenant, đối tượng, hành động, trước/sau đã che dữ liệu nhạy cảm), tenant xuất được.
- **Log có cấu trúc** (pino) với requestId và tenantId, không chứa PII. **Metrics:** độ trễ p95 theo endpoint, lỗi 5xx, độ dài hàng đợi BullMQ, job lỗi.
- **Health/readiness, chế độ bảo trì, banner thông báo.** Runbook cho sự cố (`backend/docs/RUNBOOK.md`, `SU_CO_SERVER.md`).
- **Sao lưu:** PITR hoặc dump định kỳ, **thử khôi phục định kỳ**, mã hóa. Có quy trình khôi phục dữ liệu cho một tenant riêng lẻ.

## 7. Migration và phát hành an toàn
- Mô hình **expand → migrate → contract**: thêm cột hoặc bảng trước, deploy code đọc được cả hai dạng, backfill, rồi mới xóa. Không khóa bảng lớn trong giờ học; index lớn tạo bằng `CONCURRENTLY`.
- Nhánh `dev → staging → prod` (D-008). CI phải xanh, có rollback ảnh Docker (`deploy.sh` đã có).
- Feature mới có thể bật dần theo tenant (feature flag) trước khi mở cho tất cả.

## 8. Giới hạn và chống lạm dụng
Rate limit theo IP và người dùng ở đăng nhập, OTP, form công khai, xuất dữ liệu. Giới hạn kích thước upload và kiểm tra MIME. Phân trang bắt buộc phía server. Chống liệt kê id bằng UUID cộng kiểm tra quyền.

## 9. Checklist cho một chức năng mới trong SaaS
- [ ] Bảng có tenant_id, RLS, index; có test chéo tenant.
- [ ] Mã chức năng (entitlement) và quyền (permission) được khai báo, kiểm ở backend; UI ẩn hoặc khóa theo đó.
- [ ] Audit log cho thao tác ghi; không ghi PII vào log.
- [ ] Hạn mức theo gói nếu tốn tài nguyên.
- [ ] Migration theo expand/contract; tương thích ngược với app mobile bản cũ (app không cập nhật ngay).
- [ ] Console nền tảng xem được trạng thái hoặc cấu hình nếu cần hỗ trợ khách.
- [ ] Tài liệu: DECISIONS (nếu có lựa chọn), BACKLOG, hướng dẫn người dùng theo vai trò.
