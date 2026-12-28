# VÍ DỤ GIẢ LẬP, KHÔNG PHẢI KẾT QUẢ BASE: BASE_20261229_003842_21acc2

Nguồn: **GIẢ LẬP. Không phải kết quả trong SketchUp thật: CHƯA XÁC MINH**

SketchUp 22.0.354, Ruby 2.7.2, x86_64-linux, plugin 1.30.1. Bắt đầu 2026-12-29 00:38:42 +0700.

## Cổng kiểm soát

| Mục | Kết quả | Chi tiết |
|---|---|---|
| Môi trường SketchUp 2022 thật trên Windows | KHÔNG ĐẠT | SketchUp 22.0.354, x86_64-linux, GIẢ LẬP. Không phải kết quả trong SketchUp thật: CHƯA XÁC MINH |
| Plugin còn nguyên sau khi chụp | Đạt trong giả lập, không tính |  |
| BASE đủ 96 trường hợp | Đạt trong giả lập, không tính | 96/96 |
| SIG-01 | Đạt trong giả lập, không tính | 96/96 không có khác biệt |
| SIG-02 | Đạt trong giả lập, không tính | 9/9 bài đạt |
| BAK-01 | CHƯA CHẠY | Chưa chạy |
| BAK-02 | CHƯA CHẠY | Chưa chạy |
| BAK-03 | CHƯA CHẠY | Chưa chạy |

Bảng này chỉ báo số đo. Việc nghiệm thu do bạn quyết định.

## Cần giải thích trước khi nghiệm thu

Không có.

## Lỗi của bản gốc 1.30.1

| ID | Lỗi | Tái hiện | Số liệu |
|---|---|---|---|
| BASE-085 | BUG01 | Có | `{"truoc":["LC doi ten","Lan can phải","Lan can phụ của tôi"],"sau":["LC doi ten","Lan can trái","Lan can phải"]}` |
| BASE-086 | BUG02 | Có | `{"B_truoc":["Thanh ngang inox","Phải"],"A":["Gỗ vuông","Trái"],"B_sau":["Gỗ vuông","Trái"]}` |
| BASE-087 | BUG03 | Có | `{"song_truoc":"TV: Song A","o_chon_hien":"Sắt tròn","song_sau":"Sắt tròn"}` |
| BASE-088 | BUG04 | Có | `{"cach_tao":"Che khóa rail khi đọc, không xóa trong model","kieu_that":"Bản đan","cao_that_mm":1980.0,"rail_type":"Thép hình","rail_height_mm":3300.0}` |
| BASE-089 | BUG05 | Có | `{"truoc":true,"sau":false}` |
| BASE-090 | BUG06 | Có | `{"thong_bao_loi":"Không đổi được lan can: Không mở được mẫu TV: khong co mau nay","bang_bao":"Đã cập nhật lan can.","rail_khong_doi":true}` |
| BASE-091 | BUG07 | Có | `{"khe_nho_nhat_mm":36.8,"khe_giua_mm":171.27,"khe_lon_nhat_mm":174.99,"so_tia_trung_khung":225}` |
| BASE-092 | BUG08 | Có | `{"hinh":[17,[40.0]],"rail_steps":21.0,"rail_thick_mm":120.0,"rail_mortar_mm":20.0}` |
| BASE-093 | BUG09 | Có | `{"mau_moi_rong_mm":50.0,"song_truoc_mm":20.0,"song_sau_mm":20.0}` |
| BASE-094 | BUG10 | Có | `{"nhom_con":{"Bậc":17},"rail_type":"Thang xuong ca"}` |
| BASE-095 | BUG11 | Có | `{"cao_tay_vin_mm":[912.6,913.0],"cach_mep_mm":[52.4,52.0],"tru_chinh_tay":[true,false]}` |
| BASE-096 | BUG12 | Có | `{"song":["Sắt tròn","Gỗ vuông","Sắt tròn"]}` |

## Các trường hợp

| ID | Mã | Mô tả | Trạng thái | SIG-01 |
|---|---|---|---|---|
| BASE-001 | THANG-BANDAN-THANG | Bản đan, Thẳng | ĐÃ CHỤP | ĐẠT |
| BASE-002 | THANG-BANDAN-L | Bản đan, Chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-003 | THANG-BANDAN-U | Bản đan, Chữ U | ĐÃ CHỤP | ĐẠT |
| BASE-004 | THANG-BANDAN-XEQUAT | Bản đan, Xẻ quạt | ĐÃ CHỤP | ĐẠT |
| BASE-005 | THANG-BANDAN-CONG | Bản đan, Cong | ĐÃ CHỤP | ĐẠT |
| BASE-006 | THANG-BANDAN-XOAY30 | Bản đan, Thẳng xoay 30° | ĐÃ CHỤP | ĐẠT |
| BASE-007 | THANG-KHOIDAC-THANG | Khối đặc, Thẳng | ĐÃ CHỤP | ĐẠT |
| BASE-008 | THANG-KHOIDAC-L | Khối đặc, Chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-009 | THANG-KHOIDAC-U | Khối đặc, Chữ U | ĐÃ CHỤP | ĐẠT |
| BASE-010 | THANG-KHOIDAC-XEQUAT | Khối đặc, Xẻ quạt | ĐÃ CHỤP | ĐẠT |
| BASE-011 | THANG-KHOIDAC-CONG | Khối đặc, Cong | ĐÃ CHỤP | ĐẠT |
| BASE-012 | THANG-KHOIDAC-XOAY30 | Khối đặc, Thẳng xoay 30° | ĐÃ CHỤP | ĐẠT |
| BASE-013 | THANG-GAPKHUC-THANG | Bản gấp khúc, Thẳng | ĐÃ CHỤP | ĐẠT |
| BASE-014 | THANG-GAPKHUC-L | Bản gấp khúc, Chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-015 | THANG-GAPKHUC-U | Bản gấp khúc, Chữ U | ĐÃ CHỤP | ĐẠT |
| BASE-016 | THANG-GAPKHUC-XEQUAT | Bản gấp khúc, Xẻ quạt | ĐÃ CHỤP | ĐẠT |
| BASE-017 | THANG-GAPKHUC-CONG | Bản gấp khúc, Cong | ĐÃ CHỤP | ĐẠT |
| BASE-018 | THANG-GAPKHUC-XOAY30 | Bản gấp khúc, Thẳng xoay 30° | ĐÃ CHỤP | ĐẠT |
| BASE-019 | THANG-BACROI-THANG | Bậc rời, Thẳng | ĐÃ CHỤP | ĐẠT |
| BASE-020 | THANG-BACROI-L | Bậc rời, Chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-021 | THANG-BACROI-U | Bậc rời, Chữ U | ĐÃ CHỤP | ĐẠT |
| BASE-022 | THANG-BACROI-XEQUAT | Bậc rời, Xẻ quạt | ĐÃ CHỤP | ĐẠT |
| BASE-023 | THANG-BACROI-CONG | Bậc rời, Cong | ĐÃ CHỤP | ĐẠT |
| BASE-024 | THANG-BACROI-XOAY30 | Bậc rời, Thẳng xoay 30° | ĐÃ CHỤP | ĐẠT |
| BASE-025 | THANG-SATGO-THANG | Sắt hộp bậc gỗ, Thẳng | ĐÃ CHỤP | ĐẠT |
| BASE-026 | THANG-SATGO-L | Sắt hộp bậc gỗ, Chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-027 | THANG-SATGO-U | Sắt hộp bậc gỗ, Chữ U | ĐÃ CHỤP | ĐẠT |
| BASE-028 | THANG-SATGO-XEQUAT | Sắt hộp bậc gỗ, Xẻ quạt | ĐÃ CHỤP | ĐẠT |
| BASE-029 | THANG-SATGO-CONG | Sắt hộp bậc gỗ, Cong | ĐÃ CHỤP | ĐẠT |
| BASE-030 | THANG-SATGO-XOAY30 | Sắt hộp bậc gỗ, Thẳng xoay 30° | ĐÃ CHỤP | ĐẠT |
| BASE-031 | THANG-SATLA-THANG | Sắt hộp bậc thép lá, Thẳng | ĐÃ CHỤP | ĐẠT |
| BASE-032 | THANG-SATLA-L | Sắt hộp bậc thép lá, Chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-033 | THANG-SATLA-U | Sắt hộp bậc thép lá, Chữ U | ĐÃ CHỤP | ĐẠT |
| BASE-034 | THANG-SATLA-XEQUAT | Sắt hộp bậc thép lá, Xẻ quạt | ĐÃ CHỤP | ĐẠT |
| BASE-035 | THANG-SATLA-CONG | Sắt hộp bậc thép lá, Cong | ĐÃ CHỤP | ĐẠT |
| BASE-036 | THANG-SATLA-XOAY30 | Sắt hộp bậc thép lá, Thẳng xoay 30° | ĐÃ CHỤP | ĐẠT |
| BASE-037 | THANG-THEPHINH-THANG | Thép hình, Thẳng | ĐÃ CHỤP | ĐẠT |
| BASE-038 | THANG-THEPHINH-L | Thép hình, Chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-039 | THANG-THEPHINH-U | Thép hình, Chữ U | ĐÃ CHỤP | ĐẠT |
| BASE-040 | THANG-THEPHINH-XEQUAT | Thép hình, Xẻ quạt | ĐÃ CHỤP | ĐẠT |
| BASE-041 | THANG-THEPHINH-CONG | Thép hình, Cong | ĐÃ CHỤP | ĐẠT |
| BASE-042 | THANG-THEPHINH-XOAY30 | Thép hình, Thẳng xoay 30° | ĐÃ CHỤP | ĐẠT |
| BASE-043 | THONGSO-SATGO-CAO | Sắt hộp bậc gỗ, chiều cao 3060 mm | ĐÃ CHỤP | ĐẠT |
| BASE-044 | THONGSO-SATGO-SOBAC | Sắt hộp bậc gỗ, 19 bậc | ĐÃ CHỤP | ĐẠT |
| BASE-045 | THONGSO-SATGO-RONG | Sắt hộp bậc gỗ, rộng 1200 mm | ĐÃ CHỤP | ĐẠT |
| BASE-046 | THONGSO-SATGO-MATBAC | Sắt hộp bậc gỗ, mặt bậc 300 mm | ĐÃ CHỤP | ĐẠT |
| BASE-047 | THONGSO-SATGO-DAYHOPLE | Sắt hộp bậc gỗ, dày 60 mm, hợp lệ | ĐÃ CHỤP | ĐẠT |
| BASE-048 | THONGSO-SATGO-DAYMUC | Sắt hộp bậc gỗ, dày 80 mm, đúng mức | ĐÃ CHỤP | ĐẠT |
| BASE-049 | THONGSO-SATGO-DAYVUOT | Sắt hộp bậc gỗ, dày 81 mm, vượt mức | ĐÃ CHỤP | ĐẠT |
| BASE-050 | THONGSO-SATLA-CAO | Sắt hộp bậc thép lá, chiều cao 3060 mm | ĐÃ CHỤP | ĐẠT |
| BASE-051 | THONGSO-SATLA-SOBAC | Sắt hộp bậc thép lá, 19 bậc | ĐÃ CHỤP | ĐẠT |
| BASE-052 | THONGSO-SATLA-RONG | Sắt hộp bậc thép lá, rộng 1200 mm | ĐÃ CHỤP | ĐẠT |
| BASE-053 | THONGSO-SATLA-MATBAC | Sắt hộp bậc thép lá, mặt bậc 300 mm | ĐÃ CHỤP | ĐẠT |
| BASE-054 | THONGSO-SATLA-DAYHOPLE | Sắt hộp bậc thép lá, dày 8 mm, hợp lệ | ĐÃ CHỤP | ĐẠT |
| BASE-055 | THONGSO-SATLA-DAYMUC | Sắt hộp bậc thép lá, dày 12 mm, đúng mức | ĐÃ CHỤP | ĐẠT |
| BASE-056 | THONGSO-SATLA-DAYVUOT | Sắt hộp bậc thép lá, dày 13 mm, vượt mức | ĐÃ CHỤP | ĐẠT |
| BASE-057 | THONGSO-THEPHINH-CAO | Thép hình, chiều cao 3060 mm | ĐÃ CHỤP | ĐẠT |
| BASE-058 | THONGSO-THEPHINH-SOBAC | Thép hình, 19 bậc | ĐÃ CHỤP | ĐẠT |
| BASE-059 | THONGSO-THEPHINH-RONG | Thép hình, rộng 1200 mm | ĐÃ CHỤP | ĐẠT |
| BASE-060 | THONGSO-THEPHINH-MATBAC | Thép hình, mặt bậc 300 mm | ĐÃ CHỤP | ĐẠT |
| BASE-061 | THONGSO-THEPHINH-DAYHOPLE | Thép hình, dày 60 mm, hợp lệ | ĐÃ CHỤP | ĐẠT |
| BASE-062 | THONGSO-THEPHINH-DAYMUC | Thép hình, dày 80 mm, đúng mức | ĐÃ CHỤP | ĐẠT |
| BASE-063 | THONGSO-THEPHINH-DAYVUOT | Thép hình, dày 81 mm, vượt mức | ĐÃ CHỤP | ĐẠT |
| BASE-064 | LANCAN-MAU1 | Mẫu Sắt vuông + vòng oval, thang chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-065 | LANCAN-MAU2 | Mẫu Sắt mỹ thuật + gỗ, thang chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-066 | LANCAN-MAU3 | Mẫu Con tiện gỗ cổ điển, thang chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-067 | LANCAN-MAU4 | Mẫu Gỗ vuông hiện đại, thang chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-068 | LANCAN-MAU5 | Mẫu Sắt + tay vịn gỗ tròn, thang chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-069 | LANCAN-MAU6 | Mẫu Kính + tay vịn gỗ, thang chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-070 | LANCAN-MAU7 | Mẫu Kính + tay vịn inox, thang chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-071 | LANCAN-MAU8 | Mẫu Inox thanh ngang, thang chữ L | ĐÃ CHỤP | ĐẠT |
| BASE-072 | LANCAN-GOC-GAPDUNG | Góc xẻ: Gấp đứng | ĐÃ CHỤP | ĐẠT |
| BASE-073 | LANCAN-GOC-UONMEM | Góc xẻ: Uốn mềm | ĐÃ CHỤP | ĐẠT |
| BASE-074 | LANCAN-TRUCUOI-MATBAC | Trụ cuối: Trên mặt bậc | ĐÃ CHỤP | ĐẠT |
| BASE-075 | LANCAN-TRUCUOI-TRENSAN | Trụ cuối: Trên sàn | ĐÃ CHỤP | ĐẠT |
| BASE-076 | TUDO-PHANG | Lan can tự do, Đường phẳng | ĐÃ CHỤP | ĐẠT |
| BASE-077 | TUDO-DOC | Lan can tự do, Đường dốc | ĐÃ CHỤP | ĐẠT |
| BASE-078 | DOILC-BANDAN | Bản đan: dựng rồi đổi mẫu và chiều cao lan can | ĐÃ CHỤP | ĐẠT |
| BASE-079 | DOILC-KHOIDAC | Khối đặc: dựng rồi đổi mẫu và chiều cao lan can | ĐÃ CHỤP | ĐẠT |
| BASE-080 | DOILC-GAPKHUC | Bản gấp khúc: dựng rồi đổi mẫu và chiều cao lan can | ĐÃ CHỤP | ĐẠT |
| BASE-081 | DOILC-BACROI | Bậc rời: dựng rồi đổi mẫu và chiều cao lan can | ĐÃ CHỤP | ĐẠT |
| BASE-082 | DOILC-SATGO | Sắt hộp bậc gỗ: dựng rồi đổi mẫu và chiều cao lan can | ĐÃ CHỤP | ĐẠT |
| BASE-083 | DOILC-SATLA | Sắt hộp bậc thép lá: dựng rồi đổi mẫu và chiều cao lan can | ĐÃ CHỤP | ĐẠT |
| BASE-084 | DOILC-THEPHINH | Thép hình: dựng rồi đổi mẫu và chiều cao lan can | ĐÃ CHỤP | ĐẠT |
| BASE-085 | LOI-BUG01 | Xóa nhầm group của người dùng có tên bắt đầu bằng "Lan can" | ĐÃ CHỤP | ĐẠT |
| BASE-086 | LOI-BUG02 | Bảng lan can của thang A ghi đè lên thang B | ĐÃ CHỤP | ĐẠT |
| BASE-087 | LOI-BUG03 | Thiếu mẫu trong thư viện thì tự đổi sang mẫu đầu danh sách | ĐÃ CHỤP | ĐẠT |
| BASE-088 | LOI-BUG04 | Thang không có khóa rail bị ghi kiểu và chiều cao của thang khác | ĐÃ CHỤP | ĐẠT |
| BASE-089 | LOI-BUG05 | Sửa lan can tự do xóa sạch mọi vật trong group | ĐÃ CHỤP | ĐẠT |
| BASE-090 | LOI-BUG06 | Báo "Đã cập nhật lan can" khi thao tác đã bị hủy | ĐÃ CHỤP | ĐẠT |
| BASE-091 | LOI-BUG07 | Chiếu nghỉ thang sắt không có khung đỡ | ĐÃ CHỤP | ĐẠT |
| BASE-092 | LOI-BUG08 | Lưu số bậc và chiều dày khác với hình đã dựng | ĐÃ CHỤP | ĐẠT |
| BASE-093 | LOI-BUG09 | Ghi đè mẫu nhưng SketchUp trước 2023 vẫn dùng mẫu cũ | ĐÃ CHỤP | ĐẠT |
| BASE-094 | LOI-BUG10 | Tên kiểu lạ âm thầm thành thang "Bậc rời" | ĐÃ CHỤP | ĐẠT |
| BASE-095 | LOI-BUG11 | Bấm Áp dụng làm tròn số đo và mất vị trí trụ chỉnh tay | ĐÃ CHỤP | ĐẠT |
| BASE-096 | LOI-BUG12 | Công cụ trụ ghi lại thông số cũ | ĐÃ CHỤP | ĐẠT |
