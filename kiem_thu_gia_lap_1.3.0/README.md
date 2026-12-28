# Kiểm thử giả lập cho LQD BASE 1.3.0

Không phải một phần của công cụ. Không thay cho SketchUp thật.

- `gia_lap.rb`: SketchUp giả lập, có khóa file đang mở và ba kiểu danh tính model.
- `kiem.rb`, `kiem3.rb`, `ghep.rb`: bài cũ. `kiem.rb` và `ghep.rb` giữ nguyên. `kiem3.rb` chỉ đổi cách tạo model người dùng và cách giả lập lỗi xóa file cho khớp `gia_lap.rb` mới; nội dung kiểm không đổi.
- `kiem4.rb`: bài mới của 1.3.0.
- `ket_qua/`: kết quả từng bài.

Chạy: `ruby kiem4.rb <thư mục plugin 1.30.1 đã giải nén> <thư mục tạm để thử, SẼ BỊ XÓA> <thư mục LQD_BASE_1.3.0>`
