# LQD BASE 1.4.2

Công cụ chụp chuẩn BASE cho LQD_Stair 1.30.1 nguyên gốc. Độc lập, không sửa plugin.

**Trạng thái: mã và bài thử giả lập, chờ rà soát. CHƯA chạy trong SketchUp thật, CHƯA được phép chạy, chưa nghiệm thu GĐ1.** Bản này chỉ sửa cách chốt kết luận của lệnh 2. Mã lệnh 1 giống hệt 1.4.1, bản đã chạy lệnh 1 trên SketchUp thật và ĐẠT cổng G3 (`../ket_qua_sketchup_that/buoc_1_lan_5/`, `../trao_doi/046_tu_chatgpt.md`).

| File | Nội dung |
|---|---|
| **`BAO_CAO_KIEM_THU_1.4.2_LAN_3.md`** | Mới nhất: lỗi Console và đủ kiểm ngược META theo 050, chạy lại toàn bộ |
| `BAO_CAO_KIEM_THU_1.4.2_LAN_2.md` | Lần 2, giữ nguyên |
| `BAO_CAO_KIEM_THU_1.4.2.md` | Lần 1, giữ nguyên. Cách chốt mô tả trong đó **đã bị thay** |
| `PHIEN_BAN.txt` | Phiên bản, gốc mã |
| `DOI_CHIEU_MODULE.md` | Từng yêu cầu ứng với module và bài thử nào |
| `HUONG_DAN.md` | Cách chạy trên SketchUp 2022, chỉ sau khi được cho phép |
| `GIOI_HAN.md` | Điều chưa kiểm được |
| `THAY_DOI_MA_SO_VOI_1.4.1.diff` | Mọi dòng mã công cụ đã đổi, gồm `chay.rb` |
| `THAY_DOI_MA_SO_VOI_LAN_1.diff` | Phần đổi từ bản nộp ở 047 tới bản nộp ở 049 |
| `THAY_DOI_MA_SO_VOI_LAN_2.diff` | Phần đổi so với bản nộp ở 049 |
| `chay.rb`, `ma/`, `goc/` | Mã công cụ, RBZ gốc và manifest |
| `kiem_thu_gia_lap/` | Bộ giả lập, bài cũ, bài C1 đến C10, kiểm ngược |
| `ket_qua_kiem_thu/` | Kết quả từng bài, có ID |
| `SHA256SUMS.txt` | SHA256 của mọi file |

Thiết kế: `../thiet_ke/BASE_1.4.2/`, kế thừa `../thiet_ke/BASE_1.4.1/` và `../thiet_ke/BASE_1.4.0/`. Không dùng thêm hàm SketchUp nào so với 1.4.1.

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
| `chot_lenh_2.rb` | **Mới:** kết luận có thẩm quyền của lệnh 2 |
| `sig02.rb`, `bao_cao.rb`, `cong_khai.rb` | SIG-02, báo cáo, bản công khai |
| `danh_sach.rb`, `mat_bang.rb`, `thuc_hien.rb` | **Giống hệt 1.3.1 từng byte** |
