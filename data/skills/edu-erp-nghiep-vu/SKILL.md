---
name: edu-erp-nghiep-vu
description: Nghiệp vụ ERP giáo dục Việt Nam cho BileEdu và phần mềm quản lý trường học – vòng đời học sinh, tuyển sinh, điểm danh, mầm non, điểm số/học bạ GDPT 2018, học phí–công nợ–thu chi, dịch vụ học đường, nhân sự–lương–BHXH–thuế TNCN, báo cáo, dữ liệu cá nhân. Dùng khi thiết kế, viết, rà soát hoặc kiểm thử bất kỳ chức năng nghiệp vụ nào của trường học (web, app, API), khi viết quy tắc tính tiền/lương/điểm, hoặc khi ai đó hỏi "nghiệp vụ đúng là gì".
---

# Nghiệp vụ ERP giáo dục (trường mầm non, phổ thông, hệ thống nhiều cơ sở)

Mục tiêu: mỗi chức năng đúng nghiệp vụ thật của trường Việt Nam, đối soát được, không mất dữ liệu, và giải trình được khi thanh tra.

## 0. Nguyên tắc ERP áp dụng cho mọi module
1. **Chứng từ, không phải con số trôi nổi.** Mọi thay đổi tiền, điểm, sĩ số đều sinh ra một chứng từ (hóa đơn, phiếu thu, phiếu chi, quyết định, biên bản) có số, ngày, người lập, người duyệt và trạng thái.
2. **Vòng đời trạng thái rõ ràng.** Nháp → chờ duyệt → đã duyệt/đã chốt → (hủy hoặc điều chỉnh bằng chứng từ mới). Chứng từ đã chốt **không sửa, không xóa**; muốn sai lệch thì lập chứng từ điều chỉnh, hoàn tiền hoặc hủy có lý do.
3. **Khóa kỳ.** Kỳ học phí, kỳ lương, sổ điểm học kỳ, điểm danh sau giờ chốt: sau khi khóa chỉ người có quyền mở lại, bắt buộc ghi lý do và để lại nhật ký.
4. **Tiền.** Lưu bằng `NUMERIC`/decimal (repo backend dùng `NUMERIC(14,2)` + `decimal.js`), không dùng float. Làm tròn theo quy tắc đã chốt, và chỉ làm tròn ở bước cuối của dòng hoặc chứng từ.
5. **Công nợ = tổng phát sinh − tổng đã thu − giảm trừ − hoàn**, tính từ chứng từ, không lưu một cột "còn nợ" rồi sửa tay. Cột tổng hợp chỉ là cache, phải tái tạo được.
6. **Quy tắc có phiên bản.** Biểu phí, tỉ lệ BHXH, giảm trừ gia cảnh, biểu thuế, cách tính điểm: lưu thành bảng quy tắc có `hiệu lực từ/đến` và nguồn văn bản. Kỳ cũ tính theo quy tắc cũ. Đây là mẫu đã có ở `backend/src/database/migrations/*Payroll.ts`; làm theo, không ghi cứng hằng số trong service.
7. **Đa cơ sở.** Mỗi dữ liệu thuộc một trường (tenant) và một cơ sở (campus). Báo cáo tổng hợp lên cấp hệ thống, quyền xem cắt theo cơ sở.
8. **Nhật ký kiểm toán** cho tạo/sửa/hủy/duyệt/xuất dữ liệu nhạy cảm. Không ghi giá trị nhạy cảm (số tiền lương, số BHXH, MST, sức khỏe) vào log.
9. **Nhập Excel**: xem trước → báo lỗi theo dòng → phát hiện trùng → xác nhận → có thể hoàn tác theo lô.

## 1. Vòng đời học sinh
Tuyển sinh (hồ sơ → xét → duyệt → nhập học) → xếp lớp → đang học (chuyển lớp, chuyển cơ sở có duyệt, bảo lưu) → lên lớp cuối năm (hàng loạt, có ngoại lệ ở lại lớp) → tốt nghiệp/thôi học (quyết toán công nợ trước khi đóng hồ sơ).
- Một học sinh có nhiều phụ huynh/người giám hộ, và một phụ huynh có nhiều con, có thể ở nhiều trường. Người đón thay phải được khai báo và đối chiếu khi trả trẻ.
- Không xóa học sinh: chuyển trạng thái và lưu trữ theo chính sách lưu giữ dữ liệu (`backend/docs/DATA_RETENTION.md`).

## 2. Điểm danh và xin nghỉ
- Một bản ghi cho mỗi học sinh × ngày × buổi (sáng/chiều/cả ngày), gồm trạng thái có mặt, vắng có phép, vắng không phép, đi muộn, về sớm, check-in/out có giờ.
- Giờ chốt theo cơ sở. Sau giờ chốt chỉ quản lý được sửa, bắt buộc lý do. Đơn nghỉ đã duyệt tự điền "vắng có phép".
- Điểm danh ngoại tuyến trên app: hàng đợi có khóa idempotency (học sinh + ngày + buổi + lần sửa) để gửi lại không tạo bản trùng.
- Điểm danh ảnh hưởng tiền ăn: ngày nghỉ có phép và báo trước giờ quy định thì trừ suất ăn theo biểu phí.

## 3. Mầm non
- Báo cáo ngày (ăn, ngủ, vệ sinh, hoạt động, tâm trạng, ảnh): nhập cho cả lớp rồi chỉnh từng trẻ, gửi phụ huynh, theo dõi đã đọc.
- Ảnh trẻ chỉ chia sẻ khi phụ huynh đã đồng ý. Đồng ý có phiên bản và rút lại được.
- Thực đơn tuần gồm dinh dưỡng, dị ứng, số suất cho bếp; công khai thực đơn theo quy định.
- Theo dõi phát triển theo bộ tiêu chí của chương trình giáo dục mầm non. Cân đo đối chiếu chuẩn tăng trưởng WHO.

## 4. Phổ thông: điểm số, thời khóa biểu, học bạ
- Môn học và hoạt động theo Chương trình GDPT 2018. Đánh giá theo thông tư hiện hành cho từng cấp (tiểu học đánh giá bằng nhận xét, mức đạt được; THCS/THPT có điểm số, nhận xét, xếp loại học lực và rèn luyện). **Trước khi code công thức hay ngưỡng xếp loại, đọc lại văn bản gốc còn hiệu lực và ghi nguồn vào bảng quy tắc.**
- Sổ điểm: cột điểm theo số tiết của môn, hệ số, nhập/xuất Excel, lịch sử thay đổi, khóa sổ theo học kỳ, công bố cho phụ huynh khi có lệnh.
- Thời khóa biểu: ràng buộc cứng (một giáo viên hoặc phòng không ở hai nơi cùng lúc, đủ số tiết mỗi môn) và ràng buộc mềm (tiết đôi, không dồn môn nặng). Xếp tự động xong vẫn cho chỉnh tay và kiểm tra xung đột.
- Học bạ số: PDF có chữ ký số và mã QR dẫn về trang xác minh công khai. Chỉ phát hành sau khi khóa sổ.

## 5. Học phí, công nợ, thu chi
- **Biểu phí** theo cơ sở, khối, lớp, từng học sinh (ghi đè). Gồm các loại phí định kỳ (tháng/quý/năm), một lần (nhập học, đồng phục) và theo sử dụng (bán trú, xe, ngoại khóa, đón muộn).
- **Giảm trừ**: anh chị em, chính sách, học bổng, vào học giữa kỳ (tính theo ngày), tiền ăn ngày nghỉ. Mỗi khoản giảm trừ là một dòng có lý do và căn cứ.
- **Hóa đơn hàng loạt** theo kỳ: nháp → kiểm tra → phát hành → gửi phụ huynh. Mã QR chuyển khoản theo chuẩn VietQR, nội dung chứa mã hóa đơn để đối soát.
- **Thu tiền**: tiền mặt (phiếu thu), chuyển khoản (đối soát với sao kê hoặc webhook ngân hàng), cổng thanh toán. Thu thiếu hoặc thừa tạo số dư chuyển kỳ. Hoàn tiền phải có duyệt.
- **Nhắc nợ** nhiều mốc (trước hạn, đến hạn, quá hạn N ngày). Báo cáo công nợ theo tuổi nợ, doanh thu theo kỳ và cơ sở. Bảng công khai mức thu.
- Hóa đơn điện tử: tích hợp nhà cung cấp theo quy định hiện hành về hóa đơn, chứng từ. Không tự sinh "hóa đơn đỏ" khi chưa tích hợp thật.

## 6. Dịch vụ học đường
Bán trú/nội trú (phòng, giường, điểm danh ngủ, suất ăn); xe đưa đón (tuyến, chuyến, điểm đón, quét mã lên xuống, checklist không bỏ quên trẻ, báo phụ huynh); y tế (hồ sơ sức khỏe, cân đo, tiêm chủng, dặn thuốc có xác nhận đã cho uống); thư viện; cơ sở vật chất và đặt phòng; CLB, sự kiện, dã ngoại (đăng ký, phí, giấy đồng ý của phụ huynh).

## 7. Nhân sự và lương
- Hồ sơ, hợp đồng (loại, hạn, nhắc hạn), bằng cấp và chứng chỉ, chấm công, nghỉ phép (số ngày theo luật, ngày lễ theo lịch Việt Nam, xem `hr/vn-calendar.ts`), đánh giá theo chuẩn nghề nghiệp giáo viên.
- Kỳ lương: nháp → duyệt → chốt → phiếu lương. Khấu trừ BHXH, BHYT, BHTN theo tỉ lệ và mức trần hiện hành; thuế TNCN lũy tiến sau giảm trừ gia cảnh. **Tất cả lấy từ bảng quy tắc có hiệu lực theo kỳ** (đã có các mốc 2025 và 2026 trong migration Payroll). Khi luật đổi, thêm phiên bản mới, không sửa phiên bản cũ.
- Xuất tệp báo cáo bảo hiểm và thuế theo mẫu cơ quan quản lý.

## 8. Báo cáo và quản trị
Bảng điều khiển theo vai trò (hiệu trưởng: sĩ số, lớp chưa điểm danh, công nợ, đã thu); so sánh cơ sở; báo cáo định kỳ cho Phòng/Sở và xuất dữ liệu phục vụ cơ sở dữ liệu ngành. Mọi số trên dashboard phải truy ngược được về chứng từ chi tiết.

## 9. Dữ liệu cá nhân của trẻ em
Áp dụng quy định hiện hành về bảo vệ dữ liệu cá nhân (dữ liệu trẻ em và sức khỏe là dữ liệu nhạy cảm):
- có đồng ý của cha mẹ cho từng mục đích;
- tối thiểu hóa dữ liệu;
- phân quyền theo vai trò và theo lớp hoặc cơ sở;
- nhật ký truy cập;
- xuất và xóa theo yêu cầu;
- hỗ trợ kỹ thuật chỉ xem dữ liệu khi hiệu trưởng duyệt, có thời hạn.

## 10. Checklist khi làm một chức năng nghiệp vụ
- [ ] Đã viết rõ: ai làm, lúc nào, chứng từ gì, trạng thái nào, ai duyệt, khóa khi nào.
- [ ] Quy tắc tính toán nằm trong bảng có phiên bản và nguồn văn bản; có test ví dụ số cụ thể, gồm biên và làm tròn.
- [ ] Không có đường sửa hoặc xóa chứng từ đã chốt, chỉ có điều chỉnh hoặc hủy có lý do.
- [ ] Phân quyền: vai trò, cơ sở, lớp; phụ huynh chỉ thấy con mình.
- [ ] Nhật ký kiểm toán; không ghi dữ liệu nhạy cảm vào log.
- [ ] Nhập/xuất Excel và in nếu nghiệp vụ cần, theo mẫu trường quen dùng.
- [ ] Thông báo đúng người (phụ huynh, giáo viên, kế toán), không gửi trùng.
- [ ] Báo cáo tổng hợp đối chiếu được với chi tiết.
