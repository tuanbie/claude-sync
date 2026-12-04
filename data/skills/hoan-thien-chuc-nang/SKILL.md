---
name: hoan-thien-chuc-nang
description: Định nghĩa "xong" (Definition of Done) và quy trình rà soát chức năng chưa hoàn thiện cho web, app và API – tìm "có giao diện nhưng chưa có chức năng", nút không làm gì, dữ liệu giả, API chưa nối, thiếu trạng thái rỗng/lỗi/đang tải, thiếu phân quyền, thiếu test. Dùng khi được yêu cầu kiểm tra dự án còn thiếu gì, trước khi báo một chức năng đã xong, trước khi phát hành, hoặc khi review PR thêm màn hình mới.
---

# Hoàn thiện chức năng: "xong" nghĩa là chạy thật từ đầu đến cuối

Một chức năng chỉ được coi là **xong** khi đi trọn chuỗi sau và có bằng chứng (test hoặc ảnh chụp) cho từng mắt xích:

```
Giao diện (web/app, mọi cỡ màn hình) → API client (OpenAPI types) → Controller + DTO validate
→ Service (nghiệp vụ, transaction) → DB (migration, RLS, index) → Quyền (permission + phạm vi + entitlement)
→ Audit log → Thông báo (nếu có) → i18n vi/en → Trạng thái rỗng/lỗi/đang tải → Test (unit + e2e) → Tài liệu
```

## 1. Cách tìm phần "có giao diện nhưng chưa có chức năng"
Chạy trong từng repo rồi **đọc từng kết quả**; grep chỉ cho ra nơi cần xem, chưa phải kết luận.
```bash
# hành động rỗng hoặc tạm
rg -n "onClick=\{\(\) => \{\}\}|onPress=\{\(\) => \{\}\}|=> \{\s*\}|noop" src
rg -n -i "đang phát triển|sắp ra mắt|sắp có|coming soon|not implemented|todo|fixme|hack|xxx|placeholder|lorem" src
# dữ liệu giả
rg -n -i "mock|fake|dummy|sample|demo|MẪU|hardcode" src --glob '!**/*.spec.*' --glob '!**/*.test.*'
# backend
rg -n "NotImplemented|throw new Error\('TODO|return \[\]; *// ?TODO" src
```
Sau đó đối chiếu **hai chiều** giữa client và server:
- Mỗi lời gọi API ở web/app (thư mục `api/`, hook dùng `openapi-fetch`) phải có route và method tương ứng trong controller backend. Không có là **lỗi chặn**.
- Mỗi endpoint quan trọng ở backend nên có nơi dùng trong UI. Không có thì hoặc là chức năng chưa làm giao diện, hoặc là code thừa.
- Mỗi mục menu phải có route; mỗi route phải vào được từ menu, từ liên kết, hoặc có lý do rõ ràng.

## 2. Phân loại phát hiện
| Loại | Ví dụ | Mức |
|---|---|---|
| UI-không-chức-năng | nút không handler, báo "đang phát triển" | Chặn nếu ở luồng chính |
| Thiếu-API | client gọi route không tồn tại | Chặn |
| Dữ-liệu-giả | số liệu cứng, danh sách mẫu trong component | Quan trọng |
| Tích-hợp-giả | SMS, email, ngân hàng, hóa đơn điện tử ở chế độ mẫu hoặc sandbox | Quan trọng (Chặn khi bán) |
| Thiếu-quyền | trang hoặc nút không kiểm tra permission; API thiếu guard | Chặn (bảo mật) |
| Thiếu-trạng-thái | không có rỗng, lỗi, đang tải; không chống bấm hai lần | Quan trọng |
| Responsive | bảng tràn trên iPad, nút nhỏ hơn 44pt | Quan trọng |
| i18n | chuỗi cứng khi phần còn lại có i18n | Nhỏ |
| Test | luồng chính không có test e2e | Quan trọng |

Mỗi phát hiện ghi: mô tả, bằng chứng `đường/dẫn:dòng`, mức, loại, **đã có trong BACKLOG chưa**, và "cần làm gì" trong một dòng.

## 3. Definition of Done cho một chức năng
**Giao diện**
- [ ] Mọi nút có hành động thật; không còn chuỗi "đang phát triển" trên đường đi của người dùng. Phần thật sự chưa làm thì **ẩn đi** sau feature flag, không để nút chết.
- [ ] Có đủ bốn trạng thái: đang tải (skeleton), rỗng (kèm lời mời hành động), lỗi (thử lại), thành công (phản hồi rõ). Chặn gửi form hai lần.
- [ ] Form có kiểm tra phía client và hiện lỗi từ server theo từng trường; cảnh báo khi rời trang mà chưa lưu.
- [ ] Danh sách lớn phân trang, lọc, sắp xếp phía server.
- [ ] Hiển thị đúng ở 390 / 768 / 1024 / 1440; iPad dọc và ngang.
- [ ] i18n vi/en; định dạng ngày, tiền theo vi-VN.
- [ ] Ẩn hoặc khóa theo permission và theo gói; trợ năng: nhãn, focus, độ tương phản.

**API**
- [ ] DTO validate; mã lỗi thống nhất (`backend/src/shared`); OpenAPI cập nhật và client sinh lại type.
- [ ] Guard quyền, phạm vi (cơ sở, lớp, con), entitlement; test chéo tenant.
- [ ] Transaction cho thao tác nhiều bảng; idempotency cho thanh toán, webhook và hàng đợi ngoại tuyến.
- [ ] Audit log; không ghi PII vào log.

**Chất lượng**
- [ ] Unit test cho quy tắc nghiệp vụ (có ví dụ số); e2e cho luồng chính (web dùng Playwright; app có kịch bản kiểm thử thủ công nếu chưa có e2e).
- [ ] Typecheck, lint, test đều xanh; CI xanh.
- [ ] Cập nhật BACKLOG/DECISIONS và hướng dẫn sử dụng theo vai trò (GuidePage).

## 4. Báo cáo rà soát
Viết theo module, theo mức (Chặn → Quan trọng → Nhỏ), kết thúc bằng **top 10 ưu tiên** và danh sách **thông tin hoặc khóa thật chủ dự án phải cung cấp** (ngân hàng, MST, SMTP, Apple Developer…). Chỉ báo điều đã kiểm chứng trong code; điều chưa kiểm được thì nói rõ là chưa kiểm.
