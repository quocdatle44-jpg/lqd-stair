# Kiểm thử giả lập cho LQD BASE 1.3.1

Không cần để chạy công cụ. Không thay cho SketchUp thật.

- `gia_lap.rb`: SketchUp giả lập. So với 1.3.0 có thêm camera, scene, style, hiển thị, bóng, trục, mặt cắt, đơn vị, chữ, kích thước, đường gióng; các chế độ dùng lại mốc và sự kiện đến trễ, thiếu, trùng.
- `kiem.rb`, `kiem3.rb`, `kiem4.rb`, `ghep.rb`: 155 bài cũ. Phần đã chỉnh nằm trong `THAY_DOI_SO_VOI_1.3.0.diff`.
- `kiem5.rb`: 262 bài mới của 1.3.1. Mã bài T, S theo thiết kế; D, E, F theo lệnh triển khai.
  Nhóm M1 đến M11: 98 bài về model đang mở của người dùng, thêm sau rà soát.
  Nhóm M12: 81 bài về ba từ điển đặt sẵn. Phải gọi riêng bằng `M12`, và nó ghi thêm bảng `M12.md` vào thư mục tạm.
  Nhóm M13: 61 bài về nhóm tùy chọn, thông báo và nhãn ô gõ. Gọi riêng bằng `M13`.
- Đặt biến môi trường `LQD_META=1` để mọi model giả lập mới mang sẵn ba từ điển như template thật.
- `kiem_nguoc.py`: gỡ từng lớp bảo vệ trong bản chép rồi chạy bài thử.

Chạy bằng Ruby 2.7.2:

```
ruby kiem5.rb <thư mục plugin 1.30.1 đã giải nén> <thư mục tạm, SẼ BỊ XÓA> <thư mục LQD_BASE_1.3.1> [nhóm bài, ví dụ T,S1]
ruby ghep.rb <thư mục LQD_BASE_1.3.1>
python3 kiem_nguoc.py <lệnh ruby> <thư mục plugin đã giải nén> <thư mục tạm>
```

Ghi kết quả ra ngoài thư mục công cụ, vì `kiem.rb` kiểm cả việc thư mục công cụ không bị đổi.
