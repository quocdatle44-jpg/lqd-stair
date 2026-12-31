# Kiểm thử giả lập cho LQD BASE 1.4.2

Không thay cho SketchUp thật.

| File | Nội dung |
|---|---|
| `gia_lap.rb` | SketchUp giả lập, sửa theo số đo của dò API lần 2 và lệnh 1 của 1.4.0: `model.path` dấu `\`, Console không có `puts` công khai |
| `chung.rb`, `khung.rb` | Phần dùng chung |
| `ghep.rb`, `kiem.rb`, `kiem3.rb`, `kiem4.rb`, `kiem5.rb` | Toàn bộ bài của 1.3.1. Chỗ đổi kỳ vọng có dấu `[1.4.0]` và lý do |
| `kiem6.rb` | Bài N1 đến N14 |
| `kiem7.rb` | Bài S1 đến S6 của 1.4.1 |
| `kiem8.rb` | Bài C1 đến C10 của 1.4.2: chốt và đọc kết luận lệnh 2, `chay.rb`, kiểm môi trường, lỗi Console. C5 và C8-03 cần có `LQD_BASE_1.4.1` nằm cạnh, hoặc đặt `LQD_GOC_141` |
| `kiem_nguoc.py` | Gỡ từng lớp bảo vệ, phải có bài hỏng. Bài bị sập không được tính |

Chạy bằng Ruby 2.7.2. `LQD_META=1` cho mọi model mới mang sẵn ba từ điển như template thật.

```
ruby kiem6.rb <plugin 1.30.1 đã giải nén> <thư mục tạm, SẼ BỊ XÓA> <thư mục LQD_BASE_1.4.2> [nhóm, ví dụ N1,N11]
ruby kiem5.rb <như trên>
ruby ghep.rb <thư mục LQD_BASE_1.4.2>
python3 kiem_nguoc.py <lệnh ruby> <plugin đã giải nén> <thư mục tạm> [lọc theo tên, hoặc CU]
```
