---
name: nestjs-api-chuan
description: Chuẩn viết API NestJS + TypeORM + PostgreSQL + BullMQ cho phần mềm nghiệp vụ nhiều tenant (backend, platform-api của BileEdu) – module, DTO/validate, mã lỗi, guard quyền/phạm vi/gói, transaction, idempotency, webhook, hàng đợi và cron, migration, file S3, PDF/Excel, OpenAPI, test unit/tích hợp. Dùng khi thêm hoặc sửa endpoint, service, job, migration hay tích hợp bên thứ ba ở backend.
---

# API NestJS chuẩn cho phần mềm nghiệp vụ

Repo `backend` (API trường) và `platform-api` (console). Đọc `backend/docs/DECISIONS.md` (D-001…), `PLAN.md` và skill `saas-multitenant` trước.

## 1. Module và tầng
`src/modules/<miền>/<tính-năng>/`: `*.controller.ts` (mỏng: nhận DTO, gọi service, trả DTO) → `*.service.ts` (nghiệp vụ, transaction) → repository/entity. Quy tắc tính toán thuần (học phí, lương, điểm) tách thành hàm thuần (`*.rules.ts`) để unit test dễ (đã có `hr.rules.ts`).

## 2. DTO, validate, OpenAPI
- Mọi input có DTO (class-validator hoặc zod) với whitelist, forbidNonWhitelisted và transform. Không nhận `tenantId` từ client.
- Response có DTO riêng; không trả entity thô và không lộ trường nội bộ.
- Decorator `@nestjs/swagger` đầy đủ, để web và app sinh type bằng openapi-fetch. Thay đổi phá vỡ thì tăng version hoặc giữ tương thích cho app cũ.

## 3. Lỗi
Mã lỗi thống nhất trong `src/shared` (ví dụ `ATTENDANCE_LOCKED`, `PLAN_LIMIT_REACHED`), có HTTP status đúng nghĩa và thông điệp i18n ở client. Không trả stack trace.

## 4. Bảo vệ
- Guard theo thứ tự: xác thực → membership tenant → permission (RBAC) → phạm vi (cơ sở, lớp, con – ABAC, kiểm ở service) → entitlement theo gói.
- Mỗi endpoint mới phải khai báo rõ quyền. Endpoint công khai phải đánh dấu tường minh và có rate limit.
- Audit log cho thao tác ghi và xuất dữ liệu.

## 5. Transaction và đồng thời
- Thao tác nhiều bảng chạy trong một transaction (có `SET LOCAL app.tenant_id`). Dùng khóa lạc quan (version) hoặc `SELECT … FOR UPDATE` cho số chứng từ và số dư.
- **Idempotency:** header `Idempotency-Key` cho tạo thanh toán, phát hành hóa đơn, đồng bộ ngoại tuyến; lưu kết quả theo key trong 24–72 giờ.
- Số chứng từ tăng dần theo tenant, kỳ và loại, cấp trong transaction, không có lỗ trống do rollback (dùng bảng counter).

## 6. Tích hợp bên ngoài (ngân hàng, SMS/Zalo, email, hóa đơn điện tử, push)
- Viết adapter theo interface, có bản **sandbox/mẫu**. Chế độ đang chạy phải hiện trên health/readiness, và production **không được khởi động ở chế độ mẫu** nếu chức năng đó đang bán.
- Webhook: kiểm chữ ký, lưu payload gốc, xử lý idempotent theo mã giao dịch, trả 2xx nhanh rồi xử lý qua hàng đợi.
- Gọi ra ngoài có timeout, retry với backoff và circuit breaker. Không ghi bí mật vào log.

## 7. Hàng đợi và cron (BullMQ + Redis)
- Job idempotent, có `jobId` ổn định để chống trùng, giới hạn số lần thử, và đưa vào dead-letter kèm cảnh báo.
- Cron (nhắc phí, chuyển trạng thái thuê bao, gửi báo cáo) đăng ký ở một nơi, chỉ chạy trên một instance (khóa Redis), có nhật ký mỗi lần chạy.
- Job nhận tenantId trong payload và đặt context RLS trước khi truy vấn.

## 8. Migration và dữ liệu
- Mỗi thay đổi schema là một migration (chỉ repo backend sở hữu). Theo mẫu expand/contract; có index cho truy vấn nóng (`tenant_id`, ngày, trạng thái); dùng `NUMERIC` cho tiền; dùng `timestamptz` và lưu UTC, hiển thị theo `Asia/Ho_Chi_Minh`.
- Seed dữ liệu demo tách riêng, không chạy trên production.

## 9. Tệp, PDF, Excel
S3 key có tiền tố `tenant/<id>/…`, presigned URL ngắn hạn, kiểm MIME và kích thước. PDF dùng pdfkit (font hỗ trợ tiếng Việt: dejavu), ký số bằng @signpdf khi cần. Excel dùng exceljs dạng stream cho tệp lớn và đi qua job.

## 10. Test
- **Unit:** quy tắc nghiệp vụ với ví dụ số (biên, làm tròn, quy tắc theo kỳ).
- **Tích hợp:** controller + DB thật (Testcontainers ở CI), có test chéo tenant và test quyền cho mỗi endpoint.
- **E2E luồng tiền:** hóa đơn → thanh toán → công nợ; kỳ lương → chốt → phiếu lương.
- Typecheck, lint, test xanh; CI chặn merge khi đỏ.

## 11. Checklist endpoint mới
- [ ] DTO vào/ra + Swagger; client đã sinh lại type.
- [ ] Guard: auth, tenant, permission, phạm vi, entitlement; rate limit nếu công khai.
- [ ] Transaction và idempotency nếu ghi tiền hoặc chứng từ.
- [ ] Audit log; không ghi PII vào log.
- [ ] Migration và index; test chéo tenant.
- [ ] Mã lỗi rõ ràng; đã cập nhật tài liệu.
