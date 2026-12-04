---
name: tablet-ipad-ui
description: Thiết kế và hiện thực giao diện chạy tốt trên điện thoại, máy tính bảng Android và iPad (dọc/ngang, Split View, bàn phím, bút, chuột) cho app React Native/Expo và web quản trị React/antd – cỡ màn hình, bố cục master–detail, điều hướng thích ứng, bảng → thẻ, vùng chạm, chữ động, chế độ tối, safe area. Dùng khi làm hoặc sửa bất kỳ màn hình nào cần chạy trên tablet/iPad, khi rà soát responsive, hoặc khi người dùng nói giao diện "vỡ", "trống", "phí chỗ" trên máy lớn.
---

# Giao diện điện thoại, máy tính bảng, iPad

Nguyên tắc: **tablet không phải điện thoại phóng to.** Dùng chỗ rộng để hiện nhiều ngữ cảnh hơn (danh sách + chi tiết), không kéo giãn một cột.

## 1. Cỡ cửa sổ (dựa trên chiều rộng hiện tại, không dựa trên loại thiết bị)
| Lớp | Chiều rộng | Ví dụ | Bố cục |
|---|---|---|---|
| Hẹp (compact) | < 600 dp/pt | điện thoại dọc, iPad Slide Over | 1 cột, tab dưới |
| Vừa (medium) | 600–839 | iPad mini dọc, Split View 1/2, tablet Android dọc | 1–2 cột, rail bên |
| Rộng (expanded) | ≥ 840 | iPad dọc lớn/ngang, tablet ngang | master–detail 2–3 cột, sidebar |

- RN: `useWindowDimensions()` cộng một hook `useLayoutClass()` dùng chung, **cập nhật khi xoay hoặc đổi Split View**. Không dùng `Platform.isPad` để quyết định bố cục.
- iPad Split View / Slide Over: `requireFullScreen: false` và cho phép xoay (`orientation: default`, app BileEdu đã đổi). Thử ở 1/3, 1/2 và 2/3 màn hình.
- Web: breakpoint của antd (`xs` < 576, `sm`, `md` ≥ 768, `lg` ≥ 992, `xl` ≥ 1200, `xxl` ≥ 1600) qua `Grid.useBreakpoint()`; CSS dùng container query khi cần.

## 2. Mẫu bố cục
- **Master–detail:** danh sách lớp hoặc học sinh bên trái (320–400), chi tiết bên phải. Ở lớp hẹp thì chuyển thành điều hướng đẩy (push). Giữ mục đang chọn khi xoay máy.
- **Điều hướng thích ứng:** tab dưới (hẹp) → rail bên (vừa) → sidebar có nhãn (rộng).
- **Bảng → thẻ:** bảng nhiều cột trên web hoặc tablet; ở hẹp chuyển thành thẻ có 2–3 trường chính và mở chi tiết. antd `Table` phải có `scroll={{ x }}`, cột cố định cho tên, ẩn cột phụ theo breakpoint (`responsive: ['md']`).
- **Form:** 1 cột ở hẹp, 2 cột ở rộng cho trường ngắn; không có ô nhập nào rộng quá ~640px. Bàn phím không được che ô đang nhập (KeyboardAvoidingView hoặc keyboard controller).
- **Lưới thẻ:** số cột tính theo chiều rộng (`minmax(260px, 1fr)` trên web; `numColumns` theo lớp cửa sổ trên RN, có `key` đổi theo số cột).
- **Hộp thoại và sheet:** điện thoại dùng bottom sheet; iPad dùng popover hoặc modal ở giữa, rộng tối đa ~560.
- **Độ rộng đọc:** đoạn văn tối đa ~70 ký tự; trên iPad ngang căn giữa vùng nội dung, không kéo hết 1366px.

## 3. Nhập liệu trên tablet
- Vùng chạm ≥ 44×44pt (iOS) / 48dp (Android); khoảng cách giữa các nút ≥ 8.
- iPad có bàn phím rời: Tab và Enter điều hướng được form; phím tắt cho thao tác lặp (lưu, tìm). Có con trỏ hoặc trackpad: trạng thái hover và focus rõ ràng.
- Điểm danh nhanh trên tablet: lưới ảnh học sinh, chạm để đổi trạng thái, thao tác hàng loạt ("tất cả có mặt"), có hoàn tác.

## 4. Chữ, màu, an toàn
- Chữ động: không đặt chiều cao cố định cho ô chữ; thử với cỡ chữ lớn nhất của hệ điều hành. Số liệu dùng `fontVariant: ['tabular-nums']`.
- Chế độ tối dùng token màu, không ghi mã màu rải rác; độ tương phản đạt WCAG AA.
- Safe area (tai thỏ, home indicator, thanh trạng thái của iPad ở chế độ ngang); ảnh dùng `contentFit` phù hợp và không méo.

## 5. Kiểm thử bắt buộc trước khi báo xong
Ma trận tối thiểu (simulator hoặc thiết bị):
- iPhone SE (375).
- iPhone 16 Pro Max (440).
- iPad mini dọc (744) và iPad mini ngang.
- iPad Pro 13" ngang (1366) và Split View 1/2.
- Tablet Android 10" dọc và ngang.
- Web: 390 / 768 / 1024 / 1440.

Chụp màn hình lưu vào PR. Không có cuộn ngang ngoài ý muốn; không còn vùng trống lớn vô nghĩa; xoay máy không mất trạng thái.
