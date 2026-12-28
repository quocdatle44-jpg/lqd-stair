# LQD BASE 1.3.1

Công cụ chụp chuẩn BASE cho LQD_Stair 1.30.1 nguyên gốc. Độc lập, không sửa plugin.

**Trạng thái: chưa chạy trong SketchUp thật, chưa nghiệm thu, chờ rà soát độc lập.** Mọi kết quả kiểm thử trong thư mục này là giả lập, chạy bằng Ruby 2.7.2 ngoài SketchUp.

| File | Nội dung |
|---|---|
| `BAO_CAO_KIEM_THU_1.3.1.md` | Đã làm gì, kết quả thử, lỗi tìm thấy, điều chưa chắc |
| `HUONG_DAN.md` | Cách chạy trên SketchUp 2022, chỉ sau khi được cho phép |
| `GIOI_HAN.md` | Những điều phải chờ SketchUp thật |
| `API_DA_XAC_MINH.md` | Từng hàm SketchUp đang dùng và phiên bản đầu tiên có hàm |
| `CHANGELOG.md` | Thay đổi theo phiên bản |
| `chay.rb`, `ma/`, `goc/` | Mã công cụ, RBZ gốc và manifest |
| `kiem_thu_gia_lap/` | Mã bài thử |
| `ket_qua_kiem_thu/` | Kết quả từng bài |
| `vi_du_gia_lap/` | Ví dụ định dạng đầu ra, không phải kết quả BASE |
| `SHA256SUMS.txt` | SHA256 của mọi file |

## Phần mới nằm ở đâu

- `ma/so_huu.rb`: nhịp kín, model nghỉ, quyền sở hữu, nơi duy nhất đóng và mở model.
- `ma/trang_thai.rb`: đọc và so trạng thái ngoài hình học.
- `ma/thu_moi_truong.rb`: đo dấu hiệu nhận biết model, quyết định có được chụp không.
- `ma/dieu_phoi.rb`: hàng đợi, xử lý lỗi, chụp.
