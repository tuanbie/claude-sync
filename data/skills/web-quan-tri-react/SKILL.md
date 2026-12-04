---
name: web-quan-tri-react
description: Chuẩn làm phần mềm web quản trị/nghiệp vụ bằng React + Ant Design + TanStack Query + openapi-fetch (như web trường BileEdu và console platform-web) – trang danh sách, chi tiết, form, phân quyền trên giao diện, lọc/phân trang phía server, nhập/xuất Excel, in/PDF, bảng điều khiển, i18n, trợ năng, hiệu năng, e2e Playwright. Dùng khi tạo hoặc sửa trang, form, bảng, dashboard trong repo frontend hoặc platform-web.
---

# Web quản trị React + antd

Stack (`frontend/`, `platform-web/`): React 19, antd 6, @tanstack/react-query, openapi-fetch (type sinh từ OpenAPI của backend), react-router-dom, i18next, dayjs.

## 1. Cấu trúc theo tính năng
`src/features/<miền>/` gồm `pages/`, `components/`, `api.ts` (hook query và mutation), `types` lấy từ OpenAPI. Không gọi `fetch` trực tiếp trong component.
- **Query key** theo mẫu `[miền, 'list', params]` / `[miền, 'detail', id]`. Mutation xong thì invalidate đúng key; cập nhật lạc quan chỉ dùng khi rollback được.
- **Lỗi:** một bộ chuyển mã lỗi backend thành thông điệp i18n dùng chung; lỗi theo trường đổ về `Form.setFields`.

## 2. Trang danh sách (mẫu chuẩn)
- Lọc, tìm, sắp xếp và **phân trang phía server**. Tham số nằm trên URL (`useSearchParams`) để chia sẻ được và giữ khi quay lại.
- Có thao tác hàng loạt khi chọn nhiều dòng (kèm xác nhận), xuất Excel theo đúng bộ lọc hiện tại (backend sinh tệp bằng exceljs, file lớn đi qua job và tải về sau).
- Có trạng thái rỗng với lời mời ("Chưa có học sinh – Nhập từ Excel"), skeleton khi tải và lỗi có nút thử lại.
- Cột hành động chỉ hiện những hành động người dùng có quyền làm.

## 3. Form
- antd `Form` với rule kiểm tra khớp DTO backend. Ngày dùng dayjs, hiển thị `DD/MM/YYYY`, gửi lên theo ISO. Tiền nhập có định dạng `1.000.000` và gửi số nguyên hoặc chuỗi decimal.
- Nút lưu khóa trong lúc gửi; cảnh báo khi rời trang mà chưa lưu; tạo xong thì chuyển tới chi tiết hoặc đóng drawer và invalidate danh sách.
- Form dài chia bước hoặc chia nhóm có tiêu đề; trường có điều kiện ẩn hoặc hiện theo `Form.useWatch`.

## 4. Phân quyền trên giao diện
Có hook `useCan(permission, scope?)` và component `<Can>`, đọc permission và entitlement từ phiên đăng nhập.
- Menu, route guard, nút và cột đều dựa trên đó.
- Trang không có quyền thì hiện 403 thân thiện.
- Chức năng không có trong gói thì hiện thẻ nâng cấp, không để lỗi.
- Backend vẫn là nơi chặn cuối.

## 5. Nhập Excel, in, PDF
- **Nhập Excel:** tải mẫu → upload → xem trước (bảng có đánh dấu lỗi theo dòng, trùng) → xác nhận → kết quả có thể hoàn tác.
- **In:** hóa đơn, phiếu thu, phiếu lương, học bạ do backend sinh PDF (pdfkit; học bạ có ký số). Web chỉ mở hoặc tải về, không in bằng CSS cho chứng từ chính thức.

## 6. Dashboard
Thẻ số liệu bấm vào được, dẫn tới danh sách đã lọc tương ứng. Biểu đồ có tiêu đề, đơn vị và khoảng thời gian, có trạng thái rỗng. Số liệu tổng hợp đến từ API báo cáo, không tự cộng ở client trên dữ liệu đã phân trang.

## 7. Responsive và trợ năng
- Theo skill `tablet-ipad-ui`: bảng có `scroll.x` và cột ẩn theo breakpoint, drawer full màn hình trên điện thoại, menu thu gọn ở dưới `lg`.
- Điều hướng được bằng bàn phím, focus rõ, `aria-label` cho nút chỉ có icon, độ tương phản AA, hỗ trợ chế độ tối nếu theme có.

## 8. i18n và định dạng
Mọi chuỗi đi qua `t()` (vi, en). Định dạng số, tiền, ngày theo `vi-VN`. Không ghép chuỗi có biến theo thứ tự tiếng Anh.

## 9. Hiệu năng
Chia route bằng lazy và Suspense; danh sách rất dài dùng virtual list; ảnh lazy-load; tránh re-render bảng khi gõ ô tìm (debounce 300ms); dùng `staleTime` hợp lý cho dữ liệu danh mục ít đổi.

## 10. Kiểm thử
- Playwright e2e cho luồng chính của mỗi vai trò, theo mẫu `đăng nhập → làm nghiệp vụ → thấy kết quả`, chạy với dữ liệu seed.
- Test component cho logic phức tạp (bộ lọc, tính tiền hiển thị).
- Typecheck, lint, test xanh trước khi commit.
