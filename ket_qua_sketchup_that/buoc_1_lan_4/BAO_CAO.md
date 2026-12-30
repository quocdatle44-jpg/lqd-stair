# Lệnh 1 của LQD BASE 1.4.0 trên SketchUp thật: KHÔNG ĐẠT

**SketchUp thật**, 30/12/2026, 18:47:44 đến 18:47:45. Chủ dự án duyệt trực tiếp đúng một lần chạy, tự chọn thư mục, tự bấm OK và tự gõ `DONG`. Không chạy lại. Không chạy lệnh nào khác.

## 1. Kết quả

| Mục | Cần | Đo được |
|---|---|---|
| Chuẩn bị CB-1 đến CB-6 | đạt | **ĐẠT** |
| Để yên | 36/36 | 20/20 lần đã đo không báo sai; 16 lần chưa đo |
| Thay model | 80/80 | **0/80**. Dừng ở MT-TM-01, 79 lần chưa đo |
| Chu trình đầy đủ | đạt | Chưa đo |
| Lệnh API | 252 | 6, đủ 6 cặp dòng trước và sau |

**Bước cuối đạt:** MT-DY-10. **Bước lỗi:** MT-TM-01, phép kiểm file thử. **Lỗi:** `thu_p.skp mất hoặc đổi SHA256`, loại L2.

## 2. Nguyên nhân: lỗi mã của Claude, không phải API

Trong MT-TM-01, mọi cột về API đều đúng: ba mốc đều đổi, `close` trả về `nil`, đúng một sự kiện "tạo mới", đường dẫn rỗng, model sau cùng trống. Sai ở chỗ **công cụ tự xóa file thử P của chính nó** sau khi đóng model.

- `dong_model` xóa tệp của model vừa đóng, trừ các tệp trong danh sách giữ lại. Phép trừ so chuỗi nguyên văn.
- SketchUp trên Windows trả `model.path` với dấu `\`. Danh sách giữ lại dùng dấu `/`. Hai chuỗi không bao giờ bằng nhau, nên P bị xóa.
- Bộ giả lập trả lại đúng chuỗi đã đưa vào, nên không bài nào bắt được. Nhật ký riêng của dò API lần 2 đã có đường dẫn dạng `\`; Claude đã không đưa điểm này vào bộ giả lập.

**Mức chắc chắn:** thông báo gốc không tách "mất" với "đổi", nên đây là suy ra từ mã và kiểm chứng bằng giả lập. Cho giả lập trả đường dẫn dạng `\`, mã 1.4.0 hỏng giống hệt: cùng thông báo, 0/80, 20/36, 6 lệnh API.

Tệp bị xóa là tệp tạm do công cụ tạo và ghi sổ, đã đóng trước khi xóa. Không tệp nào của chủ dự án bị đụng tới.

## 3. Lỗi thứ hai: ghi ra Console

Khi báo lỗi, công cụ gọi `$stdout.puts`. Trong SketchUp thật, `$stdout` là `Sketchup::Console` và `puts` không gọi được từ ngoài (`NoMethodError: private method 'puts'`); `write` thì gọi được. Lỗi này xảy ra sau khi bằng chứng đã ghi và hộp kết quả đã hiện, nên không làm mất kết quả. Nhưng nó chặn việc in lỗi gốc và **danh sách thứ chưa dọn được**; với lệnh 1, danh sách đó chỉ in ra Console, không có ở hộp thoại hay file.

## 4. Dọn dẹp, đo sau khi chạy bằng một script chỉ đọc

| Mục | Kết quả |
|---|---|
| Thư mục tạm của công cụ | Đã xóa, không còn tệp nào |
| Tệp lạ | Không có |
| Model đang mở | Chưa lưu, chưa sửa, 0 đối tượng |
| Phiên, quyền dùng model, lượt đang chạy | Đều đã bỏ |

P, Q, X không còn: P mất ở bước lỗi; Q, X do công cụ dọn khi kết thúc. Vì vậy không kiểm lại được SHA256 của P.

## 5. Điều kiện trước khi chạy

- Bản chạy: các file trong `ma/`, `goc/`, `chay.rb` trên máy khớp `SHA256SUMS.txt` của commit `71becddfce76c203d277e9ecb7db8f1fd7cd3489`. File bài thử và báo cáo không chép sang máy.
- SketchUp 22.0.316, Ruby 2.7.2. Extension đang nạp: chỉ LQD_Stair 1.30.1. Model trống, chưa lưu, chưa sửa. Ổ đĩa đủ chỗ.
- Các extension khác được tắt tạm và template đổi sang Plan View (Millimeters), chủ dự án đồng ý trước. Hộp thoại Curviloft đóng bằng No trước khi gọi công cụ.
- Sau khi chạy đã trả lại: 64 trên 64 extension, template cũ, các file template không đổi.

## 6. Bằng chứng

`bang_chung/`: KET_QUA, MT-CB, MT-DY-01 đến 10, MT-TM-01, nhật ký API. Không có MT-CT và 79 file còn lại vì chưa tới bước đó. Bản công khai đã bỏ SHA256 của từng file SKP và số file rời ở thư mục Plugins; phần còn lại giữ nguyên nội dung.

SHA256 của file `SHA256SUMS.txt` riêng: `b8b548ddb1372dd8ff1966ddbcae7b0de6946c7658b21d03240003ec387a3355`. Mã này chỉ cam kết tính toàn vẹn của chính file đó, không chứng minh nội dung các file là đúng hay đủ. Đã đối chiếu 14 file riêng với bảng: đều khớp.
