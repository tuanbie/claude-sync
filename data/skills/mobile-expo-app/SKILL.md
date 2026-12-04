---
name: mobile-expo-app
description: Chuẩn làm app di động React Native + Expo (Expo Router, openapi-fetch, SecureStore, expo-notifications) cho phụ huynh và giáo viên như app BileEdu – cấu trúc, đăng nhập/OTP/2FA, gọi API, ngoại tuyến và gửi lại, thông báo đẩy + deep link, ảnh và tệp, quyền hệ điều hành, ẩn chức năng theo gói, trợ năng, hiệu năng, build EAS, phát hành App Store/Google Play, cập nhật OTA. Dùng khi viết hoặc sửa màn hình, luồng hay cấu hình trong repo mobile, hoặc chuẩn bị bản phát hành.
---

# App di động Expo / React Native

Stack hiện tại (`mobile/`): Expo SDK 58, Expo Router (`src/app`), `openapi-fetch`, i18next, expo-secure-store, expo-notifications, expo-image, expo-image-picker, expo-screen-orientation. Đọc `mobile/CLAUDE.md`, `AGENTS.md` và `backend/docs/MOBILE_RELEASE.md` trước khi sửa.

## 1. Cấu trúc
- `src/app/` chỉ chứa route và layout, mỏng. Logic đặt trong `src/features/<miền>/` (màn hình, hook, api); component dùng chung trong `src/components/`.
- **Một client API duy nhất** sinh type từ OpenAPI của backend; không tự viết type trùng. Mọi lời gọi có timeout, hủy được khi rời màn hình, và chuẩn hóa lỗi theo mã lỗi backend.
- **Trạng thái server** dùng cache có invalidation (react-query hoặc lớp tương đương) thay cho useEffect + useState rải rác.
- **Vai trò:** một tài khoản có thể là phụ huynh và giáo viên, nhiều con, nhiều trường. Có bộ chọn ngữ cảnh rõ ràng, và mọi truy vấn gắn với ngữ cảnh đang chọn.

## 2. Đăng nhập và phiên
- Đăng nhập bằng mật khẩu hoặc OTP; 2FA khi trường bật. Access token để trong bộ nhớ, refresh token trong SecureStore (D-011). Tự làm mới token một lần; thất bại thì đưa về màn đăng nhập.
- Danh sách thiết bị đang đăng nhập và đăng xuất từ xa. Khi đăng xuất phải xóa cache, hàng đợi ngoại tuyến và gỡ push token khỏi backend.

## 3. Ngoại tuyến (điểm danh, báo cáo ngày)
- Ghi vào hàng đợi bền (lưu trên máy) với **khóa idempotency** sinh tại máy; gửi lại theo backoff khi có mạng; backend phải chấp nhận gửi trùng mà không nhân bản dữ liệu.
- UI cho người dùng biết rõ: "đã lưu trên máy – sẽ tự gửi", số mục đang chờ, mục gửi lỗi (cho thử lại hoặc xem lý do).
- Xung đột (giáo viên khác đã sửa, hoặc sau giờ chốt): server trả lỗi rõ ràng, app báo cho người dùng chứ không ghi đè im lặng.

## 4. Thông báo đẩy và deep link
- Xin quyền vào đúng lúc (sau khi người dùng hiểu lợi ích), không xin ngay khi mở app. Đăng ký push token gắn với người dùng, thiết bị và tenant; cập nhật khi token đổi.
- Payload mang `type` + `id` + tenant. Bấm vào thông báo mở đúng màn hình (Expo Router linking), kể cả khi app đang tắt; nếu sai ngữ cảnh trường thì chuyển ngữ cảnh trước.
- Cài đặt nhận thông báo theo loại; không gửi trùng.

## 5. Ảnh, tệp, quyền hệ điều hành
- Nén hoặc đổi cỡ ảnh trước khi tải (expo-image-manipulator), tải qua presigned URL, có tiến độ và có thể hủy. Ảnh trẻ chỉ chia sẻ khi phụ huynh đã đồng ý (kiểm ở backend).
- Có đủ chuỗi mô tả quyền (camera, thư viện ảnh, thông báo) bằng tiếng Việt và tiếng Anh trong `app.json` / `app.config.ts`, cùng privacy manifest của iOS.

## 6. Ẩn chức năng theo gói và phân quyền
App đọc entitlement và permission từ API: chức năng gói không có thì **ẩn**, không để nút chết. Backend vẫn là nơi chặn cuối cùng.

## 7. Giao diện, trợ năng, hiệu năng
- Theo skill `tablet-ipad-ui` cho bố cục điện thoại, máy tính bảng, iPad.
- Vùng chạm ≥ 44pt; có `accessibilityLabel` và `accessibilityRole`; hỗ trợ cỡ chữ lớn (không cắt chữ); chế độ tối; tôn trọng giảm chuyển động.
- Danh sách dài dùng FlatList hoặc FlashList, có `keyExtractor`, item được memo. Ảnh dùng expo-image có cache. Tránh render lại cả cây khi gõ phím.
- Có đủ trạng thái đang tải, rỗng, lỗi, kéo để làm mới; phản hồi xúc giác (haptics) vừa phải.

## 8. Build, phát hành, cập nhật
- `eas.json` có profile `development` / `preview` / `production`; mã nguồn khớp với `runtimeVersion`. Bundle id và package cố định. Tăng `version`/`buildNumber`/`versionCode` mỗi lần nộp.
- Biến môi trường `EXPO_PUBLIC_*` cho từng môi trường; không nhúng bí mật vào app.
- Cập nhật OTA (EAS Update) chỉ cho thay đổi JS **tương thích ngược** với bản native đang chạy. Đổi native thì build mới. Backend phải hỗ trợ ít nhất một phiên bản app cũ, và có cơ chế "bắt buộc cập nhật" theo `minVersion`.
- Báo lỗi treo app (Sentry hoặc tương đương) có source map; không gửi PII.
- **Trước khi nộp:** ảnh chụp App Store theo từng cỡ (iPhone 6.9", iPad 13"), mô tả, chính sách quyền riêng tư, nhãn dữ liệu (App Privacy / Data safety), tài khoản demo cho người duyệt.

## 9. Checklist một màn hình mới
- [ ] Route vào được từ điều hướng; deep link nếu là đích của thông báo.
- [ ] Gọi API thật qua client sinh type; xử lý lỗi, offline, đang tải, rỗng.
- [ ] Ẩn hoặc khóa theo vai trò, gói, ngữ cảnh con và trường.
- [ ] Đúng trên iPhone nhỏ (SE), iPhone lớn, iPad dọc và ngang, Android; chữ lớn; chế độ tối.
- [ ] i18n vi/en; định dạng vi-VN.
- [ ] Typecheck, lint xanh; có kịch bản kiểm thử thủ công (hoặc e2e) cho luồng chính.
