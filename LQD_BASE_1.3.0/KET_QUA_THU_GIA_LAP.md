# Kết quả thử bộ công cụ 1.3.0 ngoài SketchUp

Ngày 28/12/2026. Ruby 2.7.2 trên Linux, SketchUp giả lập tối giản, plugin 1.30.1 nguyên gốc.
Nhãn: **GIẢ LẬP**. Không phải bằng chứng nghiệm thu. Kết quả lịch sử của 1.2.0 giữ nguyên trong thư mục `LQD_BASE_1.2.0`.

| Bộ thử | Nội dung | Đạt | Không đạt | Chưa đủ bằng chứng |
|---|---|---|---|---|
| `kiem.rb` | Bài cũ: toàn bộ công cụ | 42 | 0 | 0 |
| `kiem3.rb` | Bài cũ: ba điểm của 1.2.0 | 27 | 0 | 0 |
| `ghep.rb` | Bài cũ: ghép đỉnh, ngưỡng 0,01 mm | 7 | 0 | 0 |
| `kiem4.rb` | Bài mới của 1.3.0 | 79 | 0 | 0 |
| **Tổng** | | **155** | **0** | **0** |

Cột "chưa đủ bằng chứng" là của bài thử giả lập. Những yêu cầu chỉ xác minh được trên SketchUp thật nằm ở `BAO_CAO_RA_SOAT_1.3.0.md`.

## Giả lập làm được gì

- **Khóa file:** file đang mở thì không xóa được, bật mặc định cho mọi bài.
- **Ba kiểu danh tính model:** tạo đối tượng `Model` mới, dùng lại cùng một đối tượng `Model`, và nhiều cửa sổ (model cũ vẫn mở).
- **Sự kiện** mở, tạo model được gửi tới phần quan sát, có thể tắt để thử riêng từng dấu hiệu.

## Bài mới (`kiem4.rb`)

| Nhóm | Số bài | Nội dung |
|---|---|---|
| Chuẩn bị | 3 | Lượt đủ 96; BAK-01, BAK-02; BAK-03 đọc đủ 112 SKP (96 chính, 16 `_truoc`) |
| A | 13 | Thiếu `_truoc.skp`, thiếu chữ ký trước, không mở được, sai chữ ký, `modified?` bật sau khi đọc, bật ngay khi mở, SKP đổi sau khi đọc, BAK-01 thiếu file hoặc thiếu bằng chứng, BAK-03 thiếu khóa, thiếu file, thiếu hồ sơ |
| B | 34 | Hai bài h, i x 7 bước x lỗi thường và `Interrupt`; chuyển model giữa chừng ở ba kiểu danh tính; Windows từ chối xóa; không đóng được model; từ chối xóa file ngoài thư mục tạm |
| C | 27 | Chuyển model ở từng nhịp; mở lại đúng đường dẫn, cùng nội dung; bảy kiểu sửa trong và ngoài group; `Interrupt` ở bốn loại việc, từ SIG-02h, giữa BAK-03; lỗi timer; không xóa được file tạm |
| Cuối | 2 | 112 SKP của lượt 96 không đổi SHA256; hàm giao diện gốc đã trả lại |

Các bài kiểm cùng lúc: kết quả, model người dùng còn nguyên, file BASE không đổi, không báo dọn sạch giả, không sót file tạm. Bài C kiểm thêm khóa đã nhả và `@dang_chay` đã bỏ. Mục nào không áp dụng cho một bài thì được kiểm ở bài cuối của bộ.

## Kiểm ngược: gỡ từng lớp bảo vệ

Mỗi lần gỡ một lớp trong bản sao của mã rồi chạy lại `kiem4.rb`. Cả 8 lần đều bị phát hiện.

| Lớp bị gỡ | Bài thử bắt được |
|---|---|
| Kiểm layer gốc của model | 4 bài mở lại cùng đường dẫn |
| Kiểm nội dung bên trong model | Các bài sửa trong và ngoài group |
| BAK-03 đi theo danh sách bắt buộc | 2 bài thiếu `_truoc` |
| `modified?` làm SIG-01 không đạt | 2 bài `modified?` |
| Giải phóng khi gặp `Interrupt` | Bộ thử dừng ngay tại bài `Interrupt` đầu tiên: khóa còn bị giữ |
| Thu hồi model khi lỗi trước lúc trả về | Bộ thử dừng ngay tại bài đó: model tạm còn mở |
| Báo model tạm còn mở | Bộ thử dừng ngay tại bài nhiều cửa sổ |
| BAK-01 kiểm bằng chứng, không chỉ tin cờ | 2 bài BAK-01 |

## Giả lập không chứng minh được

Hành vi thật của SketchUp 2022 trên Windows. Danh sách đầy đủ ở `BAO_CAO_RA_SOAT_1.3.0.md`, mục 5.
