# Changelog bộ công cụ LQD BASE

## 1.3.1, sửa sau lần 2 lệnh 1 không đạt (commit 814e8dd), 29/12/2026
- Lệnh 1 lần hai trên SketchUp 2022 thật dừng vì nhóm tùy chọn `NamedOptions` vốn có 0 mục bị coi là không đọc được. Nay riêng nhóm này được phép rỗng, khi duyệt không lỗi và `size` đúng là số nguyên bằng số mục đã duyệt. Mọi danh sách rỗng khác vẫn là không đọc được.
- Thông báo tách riêng "Model đã thay đổi" và "Không đọc được", nêu tên mục. Có loại nào cũng vẫn dừng.
- Rút ngắn nhãn ô gõ `DONG`.
- Giả lập có đủ 5 nhóm tùy chọn như máy thật.
- Sửa tên template trong hướng dẫn: Plan View (Millimeters).

## 1.3.1, sửa tiêu chí model trống sau commit 55b8d24, 29/12/2026
- Bước 1 trên SketchUp 2022 thật không đạt: template gốc của SketchUp có sẵn từ điển thuộc tính, nên model trống nào cũng bị từ chối.
- Bỏ qua đúng ba từ điển ở cấp model khi khớp từng khóa và kiểu: `temp`, `GeoReference`, `GSU_ContributorsInfo`. Mọi từ điển khác, kể cả V-Ray, vẫn bị từ chối.
- Hộp xác nhận hiện đủ bảy giá trị GeoReference thật kèm cảnh báo.
- Quyền dùng model mất hiệu lực nếu từ điển ở cấp model đổi sau khi hỏi.
- Hướng dẫn dùng template gốc không có hình người, không tự tạo template.

## 1.3.1, bổ sung cảnh báo sau commit 3d9adde, 29/12/2026
- Hộp xác nhận model đang mở cảnh báo rõ hai loại dữ liệu công cụ không kiểm tra được và sẽ mất: hệ phân loại (classification) đã nạp, hình watermark trong style. Cảnh báo hiện trước ô gõ `DONG`.
- Chỉ đổi lời thông báo. Không đổi logic.

## 1.3.1, sửa sau rà soát commit a6f5afb, 29/12/2026
- Sửa lỗi có thể làm mất dữ liệu: công cụ từng coi model người dùng đang mở là của mình, xóa đối tượng, dọn definition, vật liệu, tag, rồi đóng không lưu, chỉ dựa vào đường dẫn rỗng và `modified? == false`.
- Model đang mở phải trống thật (12 mục) và người dùng phải gõ `DONG`. Áp dụng cho lệnh 1, 2, 3, 4, 6.
- Quyền dùng model chỉ có giá trị một lần, cho đúng model đã xác nhận và còn y nguyên.
- Bỏ hẳn `clear!` và `purge_unused`. Template mặc định có dữ liệu thì dừng, không xóa.
- Hướng dẫn, README và thông báo nói đúng model nào bị đóng.

## 1.3.1, 29/12/2026
- Nhịp kín: mỗi trường hợp mở, dùng và đóng mọi model trong một nhịp. Không model tạm nào sống qua nhịp.
- Giữa hai nhịp chỉ có model nghỉ. So 16 mục trạng thái trước mỗi nhịp; lệch hoặc không đọc được thì dừng, không đóng.
- Nhận biết model bằng `equal?` và `valid?` trên ba loại mốc, cộng sự kiện. Mâu thuẫn thì từ chối đóng. Bỏ hẳn `==`.
- Kiểm môi trường quyết định có được chụp: 4 tình huống x 20 lần, đối chứng âm riêng. Không đạt thì không tạo thư mục kết quả.
- Sau khi đóng, mốc cũ phải hết hiệu lực mới được coi là đã đóng.
- Lỗi gốc và lỗi dọn dẹp ghi riêng trong `DUT_xx.json`. Lỗi khi viết báo cáo cuối không còn im lặng.
- Sửa lỗi có từ 1.3.0: sau khi đóng model, cửa sổ nhận sự kiện để ngỏ tới nhịp sau, nên việc người dùng tạo model mới trong khoảng đó không bị ghi là sự kiện lạ.
- Lệnh 8 đổi tên thành "Dừng sau trường hợp đang chạy".

## 1.3.0, 28/12/2026
- SIG-01, BAK-01, BAK-03 đi theo danh sách SKP bắt buộc; `modified?` bật làm SIG-01 không đạt.
- Nhận biết model bằng bảy dấu hiệu độc lập, gồm nội dung bên trong group. Không chắc thì dừng, không đóng.
- Sổ model tạm; không xóa file của model còn mở; không báo dọn sạch giả.
- Hàng đợi giải phóng khóa và trạng thái ở mọi đường thoát, kể cả `Interrupt`.
- Kiểm môi trường ghi lại đặc tính nhận biết model của SketchUp đang chạy.

## 1.2.0, 28/12/2026
- Đọc lại mọi SKP đã lưu; SIG-02h, i tự dọn dẹp; kiểm quyền sở hữu model.

## 1.1.0, 28/12/2026
- Bỏ `model.save`; khóa phần thay hộp thoại; SIG-02h, i; ghép đỉnh không phụ thuộc thứ tự; kiểm hai cấp thư mục plugin.

## 1.0.0, 28/12/2026
- Bản đầu.
