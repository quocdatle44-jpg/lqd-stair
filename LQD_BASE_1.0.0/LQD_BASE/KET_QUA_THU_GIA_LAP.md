# Kết quả thử bộ công cụ ngoài SketchUp

Ngày 28/12/2026. Ruby 2.7.2 trên Linux, SketchUp giả lập tối giản, plugin 1.30.1 nguyên gốc.
Nhãn: **GIẢ LẬP**. Không thay cho kết quả trong SketchUp thật, mọi mục vẫn là CHƯA XÁC MINH.

| Kiểm tra | Kết quả |
|---|---|
| Cú pháp mọi file bằng Ruby 2.7.2 | Không lỗi |
| Chụp đủ 96 trường hợp | 96/96 |
| SIG-01 | 96/96 |
| SIG-02 | 7/7 |
| BAK-01, BAK-02, BAK-03 | Đạt |
| BUG-01 đến BUG-12 | Tái hiện đủ 12 |
| Chụp lượt thứ hai rồi đối chiếu | 96/96 trùng, hai thư mục riêng |
| Ai ghi thuộc tính vào model | Chỉ các file của plugin, công cụ không ghi lần nào |
| File plugin, RBZ, bộ công cụ trước và sau khi chạy | SHA256 không đổi |

Tình huống xấu đã thử, công cụ xử lý đúng:

- Từ chối chụp khi một file plugin bị sửa, có file lạ, sai phiên bản SketchUp, hoặc model đang mở đã sửa.
- Dừng giữa chừng rồi chạy tiếp: các ca đã xong không đổi.
- Ca bị lỗi: các ca khác vẫn chạy, chạy lại được, bản lỗi được giữ.
- Sao lưu lần hai vào cùng chỗ: không ghi đè.
- Model trong bản sao lưu bị sửa: BAK-03 chỉ đúng ca đó. Thiếu một ảnh: BAK-01 báo.
- Khác biệt không khai báo: NGOÀI Ý MUỐN. Khác biệt đã khai báo đúng giá trị: CHỦ ĐÍCH.
- SketchUp bỏ qua phép dời 0,02 mm: ghi CHƯA ĐỦ BẰNG CHỨNG, không ghi đạt.

Giả lập **không** chứng minh được:

- Đóng, mở model và chụp ảnh liên tục trong SketchUp 2022 trên Windows.
- Hình do SketchUp thật tạo ra có giữ nguyên sau khi lưu và mở lại hay không.
- Thời gian chạy và bộ nhớ.
