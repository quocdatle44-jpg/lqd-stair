# Đối chiếu yêu cầu 030 với thiết kế 1.4.0

Số ở cột cuối là mục trong `THIET_KE_LQD_BASE_1.4.0.md`. P-x là dòng ở mục 2.

| Mục 030 | Yêu cầu | Thiết kế |
|---|---|---|
| 2 | Không dùng `equal?`, `object_id`, `valid?` của model để nhận dạng | 3.4, P-3 |
| 2 | Chữ ký chụp trước `save_copy` rồi so với file mở lại là sai | 5.2, P-2 |
| 2 | File bị khóa ghi khi đang mở không phải lỗi API | 1.2 (Đ-12) |
| 2 | Không coi là 80 lần đo; nêu đủ giới hạn bằng chứng | 1.2, 11 |
| 3 | Chọn hướng A, đủ 14 bước của chu trình | 4.1, 3.2 |
| 3 | Kiểm model trống theo quy tắc BASE | 3.2, 5.4 |
| 3 | `save` model trống vào file tạm | 3.2, 4.1 |
| 3 | Chụp trạng thái trước và sau `save_copy`, so toàn bộ | 5.1, 5.3 |
| 3 | Chữ ký chuẩn sau `save_copy` | 5.2 |
| 3 | `close(true)`, kiểm model mới trống | 3.2 |
| 3 | `open_file` mở file kết quả | 4.1 (mở bản chép, chờ chốt ở 14) |
| 3 | Chờ model ổn định | 3.3 |
| 3 | Không dùng `save` trực tiếp thay `save_copy` | 3.2, 8 |
| 3 | Nhận dạng bằng ba mốc cùng lúc, đường dẫn, nội dung, sự kiện bổ trợ | 3.4, 3.5 |
| 3 | Model đổi ngoài dự kiến: dừng, báo cáo, không đoán | 3.4, 6.2 |
| 4 | Không thêm ngoại lệ GSU vào bộ so chung | 5.3, 12.2 |
| 4.1 | GSU xuất hiện: đúng khuôn mới chấp nhận | 5.3 |
| 4.1 | GSU đã có: phải không đổi | 5.3, 4.2 |
| 4.1 | Mọi thay đổi khác đều không đạt | 5.3 |
| 4.2 | Chữ ký đủ theo tiêu chuẩn SIG hiện tại, không yếu đi | 5.1, 8 |
| 4.2 | Ngưỡng 0,01 mm; không dùng chuỗi làm tròn để quyết định | 5.1 |
| 4.3 | So chữ ký mở lại với chữ ký sau `save_copy` | 5.2 (S4) |
| 4.3 | So GSU riêng, đầy đủ, trong bộ nhớ, giống hệt | 5.2 (S5), 5.4 |
| 4.3 | Không ghi giá trị `LastModifiedByKey` ra đâu; chỉ ghi kết luận và kiểu | 5.6 |
| 4.3 | Không giả định `LastModifiedByKey` rỗng | 5.4, 11 (C-4) |
| 4.4 | Không nới quy tắc model trống | 5.3, 5.4, 8 |
| 5.1 | Trạng thái trước và sau từng API | 3.2 |
| 5.1 | Điều kiện chuyển trạng thái | 3.2 |
| 5.1 | Điều kiện chờ ổn định | 3.3 |
| 5.1 | Nhận dạng model cũ, model mới | 3.4 |
| 5.1 | Xử lý `onNewModel`, `onOpenModel` | 3.5 |
| 5.1 | Điều kiện dừng khi API sai hoặc trạng thái sai | 3.2, 6.2 |
| 5.2 | Tạo model trống, file tạm, dữ liệu thử, lưu, đóng, mở lại, xác nhận | 4.1, 4.2, 4.4 |
| 5.2 | Chuẩn bị ca tiếp theo; không dùng lại trạng thái chưa kiểm sạch | 4.3 |
| 5.3 | Trình tự snapshot và tính chữ ký | 5.1, 5.2 |
| 5.3 | Xử lý GSU | 5.3, 5.4 |
| 5.3 | So hình, phép biến đổi, group và component lồng nhau, thuộc tính, tag, vật liệu, từ điển | 5.1 |
| 5.3 | Báo cáo mọi sai khác, không giới hạn số lượng | 7.2, P-6 |
| 5.3 | SIG-02 | 5.5 |
| 5.4 | BAK-01 đến BAK-03 | 6.4 |
| 5.4 | Quyền sở hữu model và file | 6.1 |
| 5.4 | Không đóng model người dùng | 6.1, 6.2, 12.1 |
| 5.4 | Không xóa file ngoài quyền sở hữu | 4.4, 6.1 |
| 5.4 | Không purge dữ liệu người dùng | 4.3, 6.1 |
| 5.4 | Không để lại thay đổi một phần khi lỗi | 6.2 |
| 5.4 | Rollback, báo cáo khi không phục hồi được | 6.3 |
| 5.4 | Không tự chạy lại sau lỗi | 6.2 |
| 5.5 | Đủ 96 ca, 7 mục mỗi ca, không đổi ID | `MA_TRAN_96_CA.md` |
| 5.6 | Nhật ký sự kiện theo thứ tự | 7.1 |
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

Tổng: 59 yêu cầu, yêu cầu nào cũng có mục tương ứng. Hai chỗ thiết kế khác câu chữ của 030 và cần chốt:

- Mở **bản chép** của file kết quả thay vì chính file đó (mục 4.1).
- "Chờ model ổn định" là điều kiện kiểm hai lần liên tiếp, không phải chờ theo thời gian (mục 3.3).
