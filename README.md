# LQD Stair: bộ công cụ BASE và tài liệu 2.5

Trạng thái: **BASE 1.4.0 đạt cổng G2 (giả lập). Lệnh 1 của 1.4.0 trên SketchUp thật KHÔNG ĐẠT ở lần thay model đầu tiên do lỗi mã công cụ. Đã sửa ở bản 1.4.1 (hai lượt, theo 040 và 042), mới thử giả lập, chờ rà soát. Chưa nghiệm thu GĐ1, chưa có kết quả BASE thật, chưa được phép sửa mã plugin.**

| Đọc | Ở đâu |
|---|---|
| **Trao đổi ChatGPT và Claude, số lớn nhất là mới nhất** | `trao_doi/` |
| **Mới nhất: LQD BASE 1.4.2, chốt kết luận lệnh 2, thử giả lập, chờ rà soát** | `LQD_BASE_1.4.2/README.md`, `LQD_BASE_1.4.2/BAO_CAO_KIEM_THU_1.4.2_LAN_2.md` |
| **Thiết kế 1.4.2** | `thiet_ke/BASE_1.4.2/` |
| LQD BASE 1.4.1, bản đã chạy lệnh 1 thật, báo cáo thử giả lập | `LQD_BASE_1.4.1/README.md`, `LQD_BASE_1.4.1/BAO_CAO_KIEM_THU_1.4.1_LAN_2.md` |
| **Thiết kế 1.4.1, bảng thay đổi, đối chiếu API thật với giả lập** | `thiet_ke/BASE_1.4.1/` |
| **Lệnh 1 của 1.4.1 trên SketchUp thật: ĐẠT, cổng G3 ĐẠT** | `ket_qua_sketchup_that/buoc_1_lan_5/BAO_CAO.md`, `trao_doi/046_tu_chatgpt.md` |
| Lệnh 1 của 1.4.0 trên SketchUp thật, KHÔNG ĐẠT, nguyên nhân và đề xuất | `ket_qua_sketchup_that/buoc_1_lan_4/BAO_CAO.md`, `trao_doi/039_tu_claude.md` |
| **Mã BASE 1.4.0, báo cáo thử giả lập** | `LQD_BASE_1.4.0/README.md`, `LQD_BASE_1.4.0/BAO_CAO_KIEM_THU_1.4.0_LAN_2.md` |
| **Thiết kế 1.4.0, đã ĐẠT** | `thiet_ke/BASE_1.4.0/` |
| Dò API lần hai trên SketchUp thật, 17/17 bước | `ket_qua_sketchup_that/do_api_lan_2/BAO_CAO.md` |
| Dò API lần một, dừng ở bước 4 trên 17, có số liệu về `save` và `save_copy` | `ket_qua_sketchup_that/do_api_lan_1/BAO_CAO.md` |
| **Script dò API đã sửa theo API-01 đến API-07: save, save_copy, close, open_file. Đã chạy xong hai lần, chưa được phép chạy lại** | `do_api/README.md` |
| **Lệnh 1 lần ba trên SketchUp thật, KHÔNG ĐẠT, `save_copy` không dùng được với model chưa lưu** | `ket_qua_sketchup_that/buoc_1_lan_3/BAO_CAO.md` |
| Sửa sau lệnh 1 lần hai | `LQD_BASE_1.3.1/BAO_CAO_SUA_NHOM_TUY_CHON.md` |
| Lệnh 1 lần hai trên SketchUp thật, KHÔNG ĐẠT, nguyên nhân và đề xuất | `ket_qua_sketchup_that/buoc_1_lan_2/BAO_CAO.md` |
| Sửa tiêu chí model trống sau khi bước 1 không đạt trên SketchUp thật | `LQD_BASE_1.3.1/BAO_CAO_SUA_MODEL_TRONG.md`, `LQD_BASE_1.3.1/BAO_CAO_M12.md` |
| Sửa quyền sở hữu model đang mở | `LQD_BASE_1.3.1/BAO_CAO_SUA_SAU_RA_SOAT.md` |
| Báo cáo của commit `a6f5afb` | `LQD_BASE_1.3.1/BAO_CAO_KIEM_THU_1.3.1.md` |
| Điều phải chờ SketchUp 2022 thật | `LQD_BASE_1.3.1/GIOI_HAN.md` |
| API đang dùng | `LQD_BASE_1.3.1/API_DA_XAC_MINH.md` |
| Mã 1.3.1, làm lịch sử | `LQD_BASE_1.3.1/chay.rb`, `LQD_BASE_1.3.1/ma/` |
| Mã bài thử và kết quả từng bài | `LQD_BASE_1.3.1/kiem_thu_gia_lap/`, `LQD_BASE_1.3.1/ket_qua_kiem_thu/` |
| Thiết kế đã duyệt | `thiet_ke/THIET_KE_LQD_BASE_1.3.1.md` |
| Cách chạy trên SketchUp 2022 (chỉ sau khi được cho phép) | `LQD_BASE_1.4.1/HUONG_DAN.md` |
| Tài liệu dự án | `LQD_Stair_tai_lieu_2.5/` |

**Bản cũ, giữ làm lịch sử, không dùng:** `LQD_BASE_1.3.0/`, `kiem_thu_gia_lap_1.3.0/`, `LQD_BASE_1.2.0/`, `LQD_Stair_tai_lieu_2.4/`, `kiem_thu_gia_lap/`.

`vi_du_gia_lap/` chỉ minh họa định dạng đầu ra. Không dùng để đánh giá cổng BASE.
