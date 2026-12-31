# LQD BASE 1.4.1

Công cụ chụp chuẩn BASE cho LQD_Stair 1.30.1 nguyên gốc. Độc lập, không sửa plugin.

**Trạng thái: mã và bài thử giả lập, chờ rà soát. CHƯA chạy trong SketchUp thật, CHƯA được phép chạy, chưa nghiệm thu GĐ1.** Bản 1.4.0 đã chạy lệnh 1 một lần trên SketchUp thật và KHÔNG ĐẠT; bản này sửa các lỗi lộ ra từ lần đó (`../trao_doi/040_tu_chatgpt.md`, `../trao_doi/042_tu_chatgpt.md`).

| File | Nội dung |
|---|---|
| **`BAO_CAO_KIEM_THU_1.4.1_LAN_2.md`** | Mới nhất: FIX-01 đến FIX-05 theo 042, kết quả chạy lại toàn bộ |
| `BAO_CAO_KIEM_THU_1.4.1.md` | Lần 1, giữ nguyên: bằng chứng S-1 đến S-6 |
| `PHIEN_BAN.txt` | Phiên bản, gốc mã |
| `DOI_CHIEU_MODULE.md` | Từng yêu cầu ứng với module và bài thử nào |
| `HUONG_DAN.md` | Cách chạy trên SketchUp 2022, chỉ sau khi được cho phép |
| `GIOI_HAN.md` | Điều chưa kiểm được |
| `THAY_DOI_MA_SO_VOI_1.4.0.diff` | Mọi dòng mã công cụ đã đổi |
| `chay.rb`, `ma/`, `goc/` | Mã công cụ, RBZ gốc và manifest (giống hệt 1.4.0) |
| `kiem_thu_gia_lap/` | Bộ giả lập, bài cũ, bài S1 đến S6, kiểm ngược |
| `ket_qua_kiem_thu/` | Kết quả từng bài, có ID |
| `SHA256SUMS.txt` | SHA256 của mọi file |

Thiết kế: `../thiet_ke/BASE_1.4.1/`, kế thừa `../thiet_ke/BASE_1.4.0/`. Báo cáo của 1.4.0 ở `../LQD_BASE_1.4.0/`. Hàm SketchUp đang dùng: như `../LQD_BASE_1.3.1/API_DA_XAC_MINH.md`, thêm `Model#save`, `Model#tools`, `Tools#active_tool_name` (đều từ SketchUp 6.0) và hai hằng `Model::LOAD_STATUS_*`; đã xem trong `SketchUp/ruby-api-stubs` ngày 30/12/2026.

## Module

| File trong `ma/` | Việc |
|---|---|
| `cua_ra.rb` | Cửa ra duy nhất: che rồi mới ghi. Loại lỗi L1 đến L5 |
| `gsu.rb` | Quy tắc GSU, quét mọi nơi |
| `chup_trang_thai.rb` | Trạng thái đầy đủ A, B; so tuyệt đối; xét delta |
| `api_model.rb` | Nơi duy nhất gọi `save`, `save_copy`, `close`, `open_file`; nhật ký trước, sau |
| `vong_doi.rb` | Trạng thái, ba mốc, sự kiện, nhận dạng, mở, đóng |
| `tep_tam.rb` | Sổ tệp tạm, danh sách giữ lại, sổ và kết luận dọn dẹp |
| `bien_plugin.rb` | Chụp, trả lại, xác nhận biến của plugin |
| `thu_moi_truong.rb` | Lệnh 1 |
| `dieu_phoi.rb` | Hàng đợi, chụp ca, SIG-01, BAK-01 đến BAK-03 |
| `sig02.rb`, `bao_cao.rb`, `cong_khai.rb` | SIG-02, báo cáo, bản công khai |
| `danh_sach.rb`, `mat_bang.rb`, `thuc_hien.rb` | **Giống hệt 1.3.1 từng byte** |
