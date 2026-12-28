# CHANGELOG: bộ tài liệu LQD Stair, từ 2.0 sang 2.1

Ngày: 28/12/2026. Trạng thái: chờ phê duyệt lần cuối. Chỉ sửa tài liệu: không có mã plugin, công cụ chụp hay RBZ nào được tạo. GĐ1 chưa bắt đầu.

- "Y1" đến "Y6" là sáu nội dung bạn yêu cầu cho kế hoạch kiểm thử.
- "L1" đến "L6" là sáu lỗi trong bản rà soát lộ trình bạn gửi kèm.
- "KT" là `REGRESSION_TEST_PLAN.md`, "LT" là `DEVELOPMENT_ROADMAP.md`.

Bản 2.0 được giữ nguyên trong thư mục `v2.0/` để so.

## 1. Thay đổi theo từng yêu cầu

| Yêu cầu | Thay đổi | Ở đâu |
|---|---|---|
| Y1. Phiên bản Ruby | Bảng Ruby đích cho từng bản SketchUp: 2022 là 2.7.2, 2023 là 2.7.7, 2024 đến 2026 là 3.2.2, kèm nguồn và độ chắc chắn. Cấm dùng kết quả của phiên bản này thay phiên bản khác. Thêm RUBY-01 đến RUBY-03 | KT mục 2.1 |
| Y1 | Ghi rõ GĐ0 đã chạy bằng 3.1.6, 3.2.6, 3.3.6 và bộ phân tích mô phỏng. **Chưa bài nào chạy trên đúng Ruby đích** | KT mục 11 |
| Y2. DATA-01 | Tách thành DATA-01a đến DATA-01h, phủ đủ sáu ý của bạn, có ma trận mở và sửa đối tượng cũ. Thêm DATA-02 cho `backup` | KT mục 4.1 |
| Y3. Chữ ký hình | Hệ quy chiếu, vị trí, góc xoay, kích thước, Group và Component lồng nhau, số lượng, tag, vật liệu, thuộc tính; quy tắc phân biệt CHỦ ĐÍCH và NGOÀI Ý MUỐN; bảng khác biệt được phép. Thêm SIG-01, SIG-02 để kiểm chính công cụ so | KT mục 3.3 |
| Y4. GEO-07 | Tách thành GEO-07a đến GEO-07g với cách đo và ngưỡng, gồm đổi chiều rộng, góc xoay và ca cố tình thiếu cấu kiện | KT mục 8.1, LT GĐ3 |
| Y5. OLD-05 | Ghi đúng quy tắc giới hạn của bản gốc, bảng số nhập và số thật, 9 trường hợp, đo từ hình | KT mục 5.1.1, LT GĐ2 |
| Y6. SHA256 | Bốn nhóm: file khóa (16), file được phép sửa (7), file mới, manifest riêng cho mỗi RBZ. Thêm LOCK-03 | KT mục 5.2, LT mục 6.1 |
| L1. "Bảy kiểu" | Danh sách bảy tên theo mã nguồn, phạm vi GĐ1 cho từng kiểu; nói rõ GĐ1 không đổi quy trình dựng thang bê tông và nêu hai điểm dùng chung trong `main.rb` | LT mục 3.0.1 |
| L2. `backup` | Từ điển, khóa, cấu trúc, có `free`, thời điểm tạo, lần sửa thứ hai, cách khôi phục. Mở, chọn, xem, đọc không ghi gì | LT mục 5.1, 5.2 |
| L3. Tương thích ngược | Cả mục 7 và từng hàng ghi CHƯA XÁC MINH; ghi rõ mở được model không phải là bằng chứng. Thêm phần bản 1.30.1 làm gì với khóa mới và cách bản mới nhận ra | LT mục 5.3, mục 7; KT mục 10.2 |
| L4. Khóa file | Như Y6, kèm bảng file được phép sửa ở từng giai đoạn | LT mục 6.1 |
| L5. Cửa kiểm riêng cho GĐ1 | FIX-04, FIX-08, FIX-10, FIX-17, FIX-18: dữ liệu trước, sau, khóa được đổi, khóa phải giữ, kết quả đọc lại sau khi lưu, đóng, mở lại. BUG-08 phải ghi là xử lý một phần | KT mục 6.1, LT mục 3.0.2 |
| L6. Đồng bộ | Kiểm chéo bằng chương trình: mọi ID bài kiểm nhắc ở LT đều có trong KT và ngược lại; số mục, số giai đoạn, ngưỡng GEO-07 và OLD-05 khớp nhau | Cả hai file |

## 2. Hệ quả kéo theo

| Thay đổi | Lý do |
|---|---|
| BASE tăng từ 93 lên 96 trường hợp | OLD-05 cần thêm ca "đúng mức giới hạn" cho ba kiểu sắt |
| OLD-04 tăng từ 15 lên 18 trường hợp | Như trên |
| So đỉnh theo cặp gần nhất, thay cho so danh sách đã làm tròn | Cách cũ có thể báo sai khi số nằm sát ranh giới làm tròn |
| Hồ sơ `steel` có thêm mã kiểm `sync` | Để nhận ra dữ liệu đã bị bản khác sửa (Y2, L3) |
| GĐ2 có lệnh khôi phục từ `backup` | Bản 2.0 có `backup` nhưng chưa nói cách dùng lại |
| BUG-18: phần ghi ID mới cho bản sao làm ở GĐ2 | GĐ1 chưa có lệnh sửa nào được phép ghi vào bản sao. Đây là điểm C2, cần bạn chốt |

## 3. Điểm trong bản rà soát mà bản 2.0 đã có

| Điểm | Ghi chú |
|---|---|
| L3, trạng thái CHƯA XÁC MINH | Bản 2.0 mục 7 đã ghi, nhưng chỉ ở một câu dưới bảng. Bản 2.1 đưa lên đầu mục và vào từng hàng |
| L2, "mở thang cũ chỉ đọc" | Bản 2.0 mục 5 đã ghi. Bản 2.1 thêm phần còn thiếu về nơi lưu, cấu trúc và thời điểm |
| Y6 và L4, không bắt cả plugin trùng SHA256 | Bản 2.0 chỉ khóa năm file. Bản 2.1 nói thẳng điều này và khóa thêm 11 ảnh |

Không có điểm nào bị bỏ qua. Hai điểm chờ bạn chốt ở LT mục 8: cách hiểu "Không ghi đè dữ liệu cũ" khi người dùng sửa chính thang đó (C1), và phần ghi ID của bản sao làm ở GĐ2 (C2).

## 4. Không thay đổi

- QĐ-1 đến QĐ-4 và ĐK-01 đến ĐK-14: trùng từng ký tự với tin nhắn gốc, xem `DECISIONS_QD_DK.md`.
- Năm việc PD-1 đến PD-5 vẫn nằm ngoài lộ trình, chờ duyệt riêng.
- Quyền phê duyệt của bạn ở mọi cửa giai đoạn.

## 5. File khác được sửa cho khớp

| File | Chỗ sửa |
|---|---|
| `ARCHITECTURE.md` | Thêm `sync`; `backup` gồm cả `free` và bắt đầu từ GĐ2; ID mới cho bản sao chỉ ghi khi sửa |
| `AUDIT_REPORT.md` | Bảng Ruby theo phiên bản; ghi rõ kiểm cú pháp chưa chạy trên Ruby đích |
| `BUG_REPORT.md` | BUG-08 xử lý một phần ở GĐ1; BUG-18 chia GĐ1 và GĐ2; ghi đủ phiên bản Ruby đã dùng |
| `DECISIONS_QD_DK.md` | File mới |

`MODULE_DEPENDENCY.md`, `SOURCE_INVENTORY.md`, `SHA256_MANIFEST.txt` không đổi.
