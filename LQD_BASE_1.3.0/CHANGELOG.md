# Changelog bộ công cụ LQD BASE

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
