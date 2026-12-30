# LQD BASE 1.4.0

Công cụ chụp chuẩn BASE cho LQD_Stair 1.30.1 nguyên gốc. Độc lập, không sửa plugin.

**Trạng thái: mã và bài thử giả lập, chờ rà soát (cổng G2). CHƯA chạy trong SketchUp thật, CHƯA được phép chạy, chưa nghiệm thu GĐ1.**

| File | Nội dung |
|---|---|
| **`BAO_CAO_KIEM_THU_1.4.0_LAN_2.md`** | Mới nhất: sửa theo 036, kết quả chạy lại toàn bộ |
| `BAO_CAO_KIEM_THU_1.4.0.md` | Lần 1, giữ nguyên. Kết quả, lỗi tìm thấy, chỗ bài cũ đổi kỳ vọng, điều chưa chắc |
| `DOI_CHIEU_MODULE.md` | Từng yêu cầu thiết kế ứng với module và bài thử nào |
| `HUONG_DAN.md` | Cách chạy trên SketchUp 2022, chỉ sau khi được cho phép |
| `GIOI_HAN.md` | Điều chưa kiểm được |
| `chay.rb`, `ma/`, `goc/` | Mã công cụ, RBZ gốc và manifest |
| `kiem_thu_gia_lap/` | Bộ giả lập, bài cũ, bài N1 đến N14, kiểm ngược |
| `ket_qua_kiem_thu/` | Kết quả từng bài, có ID |
| `SHA256SUMS.txt` | SHA256 của mọi file |

Thiết kế: `../thiet_ke/BASE_1.4.0/`. Hàm SketchUp đang dùng: như `../LQD_BASE_1.3.1/API_DA_XAC_MINH.md`, thêm `Model#save`, `Model#tools`, `Tools#active_tool_name` (đều từ SketchUp 6.0) và hai hằng `Model::LOAD_STATUS_*`; đã xem trong `SketchUp/ruby-api-stubs` ngày 30/12/2026.

## Module

| File trong `ma/` | Việc |
|---|---|
| `cua_ra.rb` | Cửa ra duy nhất: che rồi mới ghi. Loại lỗi L1 đến L5 |
| `gsu.rb` | Quy tắc GSU, quét mọi nơi |
| `chup_trang_thai.rb` | Trạng thái đầy đủ A, B; so tuyệt đối; xét delta |
| `api_model.rb` | Nơi duy nhất gọi `save`, `save_copy`, `close`, `open_file`; nhật ký trước, sau |
| `vong_doi.rb` | Trạng thái, ba mốc, sự kiện, nhận dạng, mở, đóng |
| `tep_tam.rb` | Sổ tệp tạm |
| `bien_plugin.rb` | Chụp, trả lại, xác nhận biến của plugin |
| `thu_moi_truong.rb` | Lệnh 1 |
| `dieu_phoi.rb` | Hàng đợi, chụp ca, SIG-01, BAK-01 đến BAK-03 |
| `sig02.rb`, `bao_cao.rb`, `cong_khai.rb` | SIG-02, báo cáo, bản công khai |
| `danh_sach.rb`, `mat_bang.rb`, `thuc_hien.rb` | **Giống hệt 1.3.1 từng byte** |
