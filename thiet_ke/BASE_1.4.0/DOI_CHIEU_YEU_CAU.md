# Đối chiếu yêu cầu 030 và 032 với thiết kế 1.4.0

Số ở cột cuối là mục trong `THIET_KE_LQD_BASE_1.4.0.md`. P-x là dòng ở mục 2. "Bảng 80" là `BANG_80_LAN_LENH_1.md`.

## 1. Yêu cầu 030

| Mục 030 | Yêu cầu | Thiết kế |
|---|---|---|
| 2 | Không dùng `equal?`, `object_id`, `valid?` của model để nhận dạng | 3.4, P-3 |
| 2 | Chữ ký chụp trước `save_copy` rồi so với file mở lại là sai | 5.2, P-2 |
| 2 | File bị khóa ghi khi đang mở không phải lỗi API | 1.2 (Đ-12) |
| 2 | Không coi là 80 lần đo; nêu đủ giới hạn bằng chứng | 1.2, 11 |
| 3 | Chọn hướng A, đủ 14 bước của chu trình | 4.1, 3.2 |
| 3 | Kiểm model trống theo quy tắc BASE | 3.2, 5.3 |
| 3 | `save` model trống vào file tạm | 3.2, 4.1 |
| 3 | Chụp trạng thái trước và sau `save_copy`, so toàn bộ | 5.1, 5.3 |
| 3 | Chữ ký chuẩn sau `save_copy` | 5.2 |
| 3 | `close(true)`, kiểm model mới trống | 3.2 |
| 3 | `open_file` mở file kết quả | 4.1, 4.6 (mở bản chép, đã chốt ở 032 câu 2) |
| 3 | Chờ model ổn định | 3.3 |
| 3 | Không dùng `save` trực tiếp thay `save_copy` | 3.2, 8 |
| 3 | Nhận dạng bằng ba mốc cùng lúc, đường dẫn, nội dung, sự kiện bổ trợ | 3.4, 3.5 |
| 3 | Model đổi ngoài dự kiến: dừng, báo cáo, không đoán | 3.4, 6.2 |
| 4 | Không thêm ngoại lệ GSU vào bộ so chung | 5.3, 12.2 |
| 4.1 | GSU xuất hiện: đúng khuôn, **đúng cấp model** mới chấp nhận | 5.3 (dòng 2, 4, 7) |
| 4.1 | GSU đã có ở cấp model: phải không đổi | 5.3 (dòng 3, 5), 3.2.1, 4.2 |
| 4.1 | Mọi thay đổi khác đều không đạt | 5.3 |
| 4.2 | Chữ ký đủ theo tiêu chuẩn SIG hiện tại, không yếu đi | 5.1, 8 |
| 4.2 | Ngưỡng 0,01 mm; không dùng chuỗi làm tròn để quyết định | 5.1 |
| 4.3 | So chữ ký mở lại với chữ ký sau `save_copy` | 5.2 (S4) |
| 4.3 | So GSU riêng, đầy đủ, trong bộ nhớ, giống hệt | 5.2 (S5), 5.3, 5.4 |
| 4.3 | Không ghi giá trị `LastModifiedByKey` ra đâu; chỉ ghi kết luận và kiểu | 5.6 |
| 4.3 | Không giả định `LastModifiedByKey` rỗng | 5.4, 11 (C-4) |
| 4.4 | Không nới quy tắc model trống | 5.3, 5.4, 8 |
| 5.1 | Trạng thái trước và sau từng API | 3.2 |
| 5.1 | Điều kiện chuyển trạng thái | 3.2, 3.2.1 |
| 5.1 | Điều kiện chờ ổn định | 3.3 |
| 5.1 | Nhận dạng model cũ, model mới | 3.4 |
| 5.1 | Xử lý `onNewModel`, `onOpenModel` | 3.5 |
| 5.1 | Điều kiện dừng khi API sai hoặc trạng thái sai | 3.2, 6.2 |
| 5.2 | Tạo model trống, file tạm, dữ liệu thử, lưu, đóng, mở lại, xác nhận | 4.1, 4.2, 4.4 |
| 5.2 | Chuẩn bị ca tiếp theo; không dùng lại trạng thái chưa kiểm sạch | 4.3, 4.5, 6.2.1 |
| 5.3 | Trình tự snapshot và tính chữ ký | 5.1, 5.2 |
| 5.3 | Xử lý GSU | 5.3, 5.4 |
| 5.3 | So hình, phép biến đổi, group và component lồng nhau, thuộc tính, tag, vật liệu, từ điển | 5.1 |
| 5.3 | Báo cáo mọi sai khác, không giới hạn số lượng | 7.2, P-6 |
| 5.3 | SIG-02 | 5.5; chạy ở cuối lệnh 2 trên BASE-082 (036, FIX-02), mục 14.2 |
| 5.4 | BAK-01 đến BAK-03 | 6.4, 6.5 |
| 5.4 | Quyền sở hữu model và file | 6.1 |
| 5.4 | Không đóng model người dùng | 6.1, 6.2, 12.1 |
| 5.4 | Không xóa file ngoài quyền sở hữu | 4.4, 6.1 |
| 5.4 | Không purge dữ liệu người dùng | 4.3, 6.1 |
| 5.4 | Không để lại thay đổi một phần khi lỗi | 6.2 |
| 5.4 | Rollback, báo cáo khi không phục hồi được | 6.3 |
| 5.4 | Không tự chạy lại sau lỗi | 6.2 |
| 5.5 | Đủ 96 ca, 7 mục mỗi ca, không đổi ID | `MA_TRAN_96_CA.md` |
| 5.6 | Nhật ký sự kiện theo thứ tự | 7.1, 7.5 |
| 5.6 | Snapshot, chữ ký, SKP, ảnh, báo cáo từng ca, SHA256 | 7.1 |
| 5.6 | Tách dữ liệu công khai và riêng tư | 7.1, 7.3 |
| 5.6 | Xác minh toàn vẹn bằng chứng | 7.4 |
| 5.7 | Ma trận hồi quy đủ 6 nhóm | 10.2 |
| 6 | Sơ đồ trạng thái và sequence diagram | 3.1, 4.1 |
| 6 | Danh sách điểm chưa đo và giả định | 11 |
| 6 | Cấu trúc file, module | 8 |
| 6 | Danh sách rủi ro và biện pháp | 12 |
| 6 | Bảng đối chiếu yêu cầu | File này |
| 7 | Không sửa mã, không chạy SketchUp, không đổi ngưỡng, ID, file khóa | 13 |

Tổng: 59 yêu cầu, yêu cầu nào cũng có mục tương ứng. Một chỗ khác câu chữ của 030: "chờ model ổn định" là điều kiện kiểm hai lần liên tiếp, không phải chờ theo thời gian (mục 3.3). FIX-03 đã xác nhận cách hiểu này.

## 2. FIX-01 đến FIX-09 của 032

"Đã sửa" nghĩa là đã sửa trong tài liệu, chưa có mã.

| FIX | Yêu cầu | Trạng thái | Sửa ở |
|---|---|---|---|
| 01 | GSU chỉ ở cấp model, đúng khuôn; ở nơi khác là không đạt, kể cả có sẵn trong A | Đã sửa. Hệ quả đã chốt ở 034: lệnh 2 thêm BASE-087; 036 thêm BASE-082 cuối danh sách, mục 14.2 | 5.3, 5.4, 5.6, 6.5, 11 (C-4, C-7), 12.2, ma trận 96 ca |
| 02 | Chuyển DA_LUU về NHAP khi có `_truoc` | Đã sửa | 3.1, 3.2, 3.2.1, 4.2 |
| 03 | Trạng thái không ổn định: dừng, không lặp, không đóng | Đã sửa | 3.1, 3.3, 6.2 |
| 04 | Đủ điều kiện mới được qua ca sau L1 | Đã sửa, chín điều | 6.2, 6.2.1 |
| 05 | Nhật ký trước và sau API, một cửa ra | Đã sửa | 7.5, 5.6, 3.2, N11 |
| 06 | Trả lại `PickTool.@@last` an toàn | Đã sửa. Thêm `@rail_stair`, là biến thật sự giữ đối tượng trong model | 4.5, P-12, N12 |
| 07 | Bảng chi tiết 80 lần của lệnh 1 | Đã thêm | Bảng 80, mục 9 |
| 08 | Thứ tự BAK-03 | Đã sửa, 16 bước | 6.5, N13 |
| 09 | Chỉ môi trường có một extension | Đã sửa | 9.1, P-11, 11 (C-11), N14 |

## 3. Bốn quyết định của 032

| Câu | Quyết định | Thiết kế |
|---|---|---|
| 1 | Nhịp kín; không tự chuyển phương án B | 3.3, 9.3 |
| 2 | Mở bản chép, đủ trình tự SHA256 | 4.6 |
| 3 | Công khai một mã của `SHA256SUMS`, kèm giới hạn | 7.4 |
| 4 | L2 dừng cả lượt | 6.2.2 |
