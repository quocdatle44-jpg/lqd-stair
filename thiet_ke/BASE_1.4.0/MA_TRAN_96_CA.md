# Ma trận 96 ca BASE

Đi kèm `THIET_KE_LQD_BASE_1.4.0.md`. Bảng sinh tự động từ `LQD_BASE_1.3.1/ma/danh_sach.rb` và `mat_bang.rb`, hai file này **không đổi** ở 1.4.0. ID, mã, thông số lấy nguyên từ đó. Không đổi, không bỏ, không gộp ca nào.

| Nhóm | Số ca | KT mục 3.1 |
|---|---:|---:|
| Cầu thang | 42 | 42 |
| Cầu thang thép đổi thông số | 21 | 21 |
| Lan can | 12 | 12 |
| Lan can tự do | 2 | 2 |
| Chỉnh sửa lan can | 7 | 7 |
| Tái hiện lỗi | 12 | 12 |
| **Tổng** | **96** | **96** |

## Đọc cột "Kết quả mong đợi" thế nào

BASE **ghi lại** hành vi của bản 1.30.1 gốc, không phán xét đúng sai. Cột này chỉ để phát hiện công cụ dựng nhầm ca. Số đo khác cột này, hoặc lỗi không tái hiện, thì **không tự sửa và không tự coi là đạt**: ca đó vào danh sách "Cần giải thích trước khi nghiệm thu".

- Chiều dày tấm bậc thép theo OLD-05: nhập vượt mức thì bản gốc dùng số mặc định. Vì vậy nhập 120 mm ra 40, 5 hoặc 40 mm tùy kiểu.
- Với thang bê tông và Bậc rời, công cụ ghi số đo thật, không đặt trước con số.

## Ký hiệu dùng chung

**Tiền điều kiện**

| Mã | Nội dung |
|---|---|
| TĐ | Lệnh 1 đã đạt trong lần mở SketchUp này. LQD_Stair là extension duy nhất được nạp. Plugin 1.30.1 đúng SHA256 cả 23 file, không có mã lạ. Model nghỉ trống đủ 12 mục, ba mốc khớp, không sự kiện lạ. Mục 4.3 và 4.5 của thiết kế đạt sau ca trước; ca trước gặp L1 thì đủ chín điều của mục 6.2.1. Thư mục ca chưa tồn tại |
| TV | Thư mục mẫu riêng của ca, theo ID, đang trống |

**Dữ liệu chụp**

| Mã | Nội dung |
|---|---|
| C1 | Trạng thái đầy đủ A và B quanh `save_copy`, delta, chữ ký S, chữ ký mở lại R |
| C2 | Hai ảnh; thông số và từng ô đã nhập; nguyên văn `data`, `rail`, `free`; số đo từ hình; nhật ký API, sự kiện, hộp thoại |
| CT | C1 cho bản `_truoc`, chụp ngay trước thao tác sửa |
| CB | Số liệu tái hiện lỗi, trước và sau thao tác |

**Điều kiện đạt**

| Mã | Đạt khi | Không đạt khi |
|---|---|---|
| Đ1 | Plugin dựng xong, không ngoại lệ, mọi ô cần nhập đều được hỏi | Có ngoại lệ, thiếu ô, không ra group |
| Đ2 | SIG-01 đủ S1 đến S8 cho file cuối; đủ file ở BC, đúng SHA256 | Sai bất kỳ bước nào: L2, dừng cả lượt |
| ĐT | Như Đ2 cho `_truoc.skp`; đủ 7 bước của mục 3.2.1, gồm GSU không đổi giữa hai lần `save_copy` | Như trên |
| ĐB | Có kết luận tái hiện hay không, kèm số liệu. "Không tái hiện" vẫn là chụp xong, nhưng phải được giải thích | Không ra kết luận |

**Bằng chứng**

| Mã | File |
|---|---|
| BC | `.skp`, `_iso.png`, `_tren.png`, `_thong_so.json`, `_du_lieu.json`, `_chu_ky.json`, `_delta.json`, `_mo_lai.json`, `_su_kien.jsonl`, `_log.txt`, `_ho_so.json` |
| BCT | `_truoc.skp`, `_truoc_chu_ky.json`; phần của bản `_truoc` trong `_delta.json` và `_mo_lai.json` |

**Áp dụng cho mọi ca:**

- `GSU_ContributorsInfo` chỉ được ở cấp model, đúng khuôn. Có ở definition, component, group hay nơi khác, kể cả đã có trong A, thì Đ2 không đạt. BASE-087 và BASE-093 có rủi ro này: thiết kế mục 14.2.
- `_su_kien.jsonl` phải đủ cặp dòng trước, sau cho mọi lệnh API. Thiếu một dòng thì Đ2 không đạt.

## Bảng ca

Kích thước tính bằng mm.

### Cầu thang: 7 kiểu x 6 mặt bằng (42 ca, BASE-001 đến BASE-042)

| ID | Mã | Tiền điều kiện | Model đầu vào (mm) | Thao tác | Kết quả mong đợi | Dữ liệu chụp | Điều kiện đạt | Bằng chứng |
|---|---|---|---|---|---|---|---|---|
| BASE-001 | THANG-BANDAN-THANG | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-002 | THANG-BANDAN-L | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-003 | THANG-BANDAN-U | TĐ | Chữ U, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-004 | THANG-BANDAN-XEQUAT | TĐ | Xẻ quạt, 15 bậc, rộng 1000, mặt bậc 270; cao 2475, dày nhập 120 | Dựng "Bản đan", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-005 | THANG-BANDAN-CONG | TĐ | Cong, 12 bậc; cao 1980, dày nhập 120 | Dựng "Bản đan", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-006 | THANG-BANDAN-XOAY30 | TĐ | Thẳng xoay 30°, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-007 | THANG-KHOIDAC-THANG | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Khối đặc", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-008 | THANG-KHOIDAC-L | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Khối đặc", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-009 | THANG-KHOIDAC-U | TĐ | Chữ U, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Khối đặc", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-010 | THANG-KHOIDAC-XEQUAT | TĐ | Xẻ quạt, 15 bậc, rộng 1000, mặt bậc 270; cao 2475, dày nhập 120 | Dựng "Khối đặc", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-011 | THANG-KHOIDAC-CONG | TĐ | Cong, 12 bậc; cao 1980, dày nhập 120 | Dựng "Khối đặc", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-012 | THANG-KHOIDAC-XOAY30 | TĐ | Thẳng xoay 30°, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Khối đặc", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-013 | THANG-GAPKHUC-THANG | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản gấp khúc", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-014 | THANG-GAPKHUC-L | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản gấp khúc", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-015 | THANG-GAPKHUC-U | TĐ | Chữ U, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản gấp khúc", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-016 | THANG-GAPKHUC-XEQUAT | TĐ | Xẻ quạt, 15 bậc, rộng 1000, mặt bậc 270; cao 2475, dày nhập 120 | Dựng "Bản gấp khúc", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-017 | THANG-GAPKHUC-CONG | TĐ | Cong, 12 bậc; cao 1980, dày nhập 120 | Dựng "Bản gấp khúc", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-018 | THANG-GAPKHUC-XOAY30 | TĐ | Thẳng xoay 30°, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản gấp khúc", không lan can | đúng một group `LQD_Stair` | C1, C2 | Đ1, Đ2 | BC |
| BASE-019 | THANG-BACROI-THANG | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bậc rời", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc | C1, C2 | Đ1, Đ2 | BC |
| BASE-020 | THANG-BACROI-L | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bậc rời", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc | C1, C2 | Đ1, Đ2 | BC |
| BASE-021 | THANG-BACROI-U | TĐ | Chữ U, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bậc rời", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc | C1, C2 | Đ1, Đ2 | BC |
| BASE-022 | THANG-BACROI-XEQUAT | TĐ | Xẻ quạt, 15 bậc, rộng 1000, mặt bậc 270; cao 2475, dày nhập 120 | Dựng "Bậc rời", không lan can | đúng một group `LQD_Stair`; 15 tấm bậc | C1, C2 | Đ1, Đ2 | BC |
| BASE-023 | THANG-BACROI-CONG | TĐ | Cong, 12 bậc; cao 1980, dày nhập 120 | Dựng "Bậc rời", không lan can | đúng một group `LQD_Stair`; 12 tấm bậc | C1, C2 | Đ1, Đ2 | BC |
| BASE-024 | THANG-BACROI-XOAY30 | TĐ | Thẳng xoay 30°, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bậc rời", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc | C1, C2 | Đ1, Đ2 | BC |
| BASE-025 | THANG-SATGO-THANG | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc gỗ", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-026 | THANG-SATGO-L | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc gỗ", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-027 | THANG-SATGO-U | TĐ | Chữ U, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc gỗ", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-028 | THANG-SATGO-XEQUAT | TĐ | Xẻ quạt, 15 bậc, rộng 1000, mặt bậc 270; cao 2475, dày nhập 120 | Dựng "Sắt hộp bậc gỗ", không lan can | đúng một group `LQD_Stair`; 15 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-029 | THANG-SATGO-CONG | TĐ | Cong, 12 bậc; cao 1980, dày nhập 120 | Dựng "Sắt hộp bậc gỗ", không lan can | đúng một group `LQD_Stair`; 12 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-030 | THANG-SATGO-XOAY30 | TĐ | Thẳng xoay 30°, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc gỗ", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-031 | THANG-SATLA-THANG | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc thép lá", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 5 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-032 | THANG-SATLA-L | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc thép lá", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 5 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-033 | THANG-SATLA-U | TĐ | Chữ U, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc thép lá", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 5 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-034 | THANG-SATLA-XEQUAT | TĐ | Xẻ quạt, 15 bậc, rộng 1000, mặt bậc 270; cao 2475, dày nhập 120 | Dựng "Sắt hộp bậc thép lá", không lan can | đúng một group `LQD_Stair`; 15 tấm bậc, dày 5 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-035 | THANG-SATLA-CONG | TĐ | Cong, 12 bậc; cao 1980, dày nhập 120 | Dựng "Sắt hộp bậc thép lá", không lan can | đúng một group `LQD_Stair`; 12 tấm bậc, dày 5 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-036 | THANG-SATLA-XOAY30 | TĐ | Thẳng xoay 30°, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc thép lá", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 5 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-037 | THANG-THEPHINH-THANG | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Thép hình", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-038 | THANG-THEPHINH-L | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Thép hình", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-039 | THANG-THEPHINH-U | TĐ | Chữ U, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Thép hình", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-040 | THANG-THEPHINH-XEQUAT | TĐ | Xẻ quạt, 15 bậc, rộng 1000, mặt bậc 270; cao 2475, dày nhập 120 | Dựng "Thép hình", không lan can | đúng một group `LQD_Stair`; 15 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-041 | THANG-THEPHINH-CONG | TĐ | Cong, 12 bậc; cao 1980, dày nhập 120 | Dựng "Thép hình", không lan can | đúng một group `LQD_Stair`; 12 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-042 | THANG-THEPHINH-XOAY30 | TĐ | Thẳng xoay 30°, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Thép hình", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |

### Cầu thang thép đổi thông số: 3 kiểu x 7 thay đổi (21 ca, BASE-043 đến BASE-063)

| ID | Mã | Tiền điều kiện | Model đầu vào (mm) | Thao tác | Kết quả mong đợi | Dữ liệu chụp | Điều kiện đạt | Bằng chứng |
|---|---|---|---|---|---|---|---|---|
| BASE-043 | THONGSO-SATGO-CAO | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 3060, dày nhập 120 | Dựng "Sắt hộp bậc gỗ", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-044 | THONGSO-SATGO-SOBAC | TĐ | Thẳng, 19 bậc, rộng 1000, mặt bậc 241,579; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc gỗ", không lan can | đúng một group `LQD_Stair`; 19 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-045 | THONGSO-SATGO-RONG | TĐ | Thẳng, 17 bậc, rộng 1200, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc gỗ", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-046 | THONGSO-SATGO-MATBAC | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 300; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc gỗ", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-047 | THONGSO-SATGO-DAYHOPLE | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 60 | Dựng "Sắt hộp bậc gỗ", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 60 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-048 | THONGSO-SATGO-DAYMUC | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 80 | Dựng "Sắt hộp bậc gỗ", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 80 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-049 | THONGSO-SATGO-DAYVUOT | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 81 | Dựng "Sắt hộp bậc gỗ", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-050 | THONGSO-SATLA-CAO | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 3060, dày nhập 120 | Dựng "Sắt hộp bậc thép lá", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 5 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-051 | THONGSO-SATLA-SOBAC | TĐ | Thẳng, 19 bậc, rộng 1000, mặt bậc 241,579; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc thép lá", không lan can | đúng một group `LQD_Stair`; 19 tấm bậc, dày 5 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-052 | THONGSO-SATLA-RONG | TĐ | Thẳng, 17 bậc, rộng 1200, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc thép lá", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 5 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-053 | THONGSO-SATLA-MATBAC | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 300; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc thép lá", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 5 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-054 | THONGSO-SATLA-DAYHOPLE | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 8 | Dựng "Sắt hộp bậc thép lá", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 8 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-055 | THONGSO-SATLA-DAYMUC | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 12 | Dựng "Sắt hộp bậc thép lá", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 12 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-056 | THONGSO-SATLA-DAYVUOT | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 13 | Dựng "Sắt hộp bậc thép lá", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 5 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-057 | THONGSO-THEPHINH-CAO | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 3060, dày nhập 120 | Dựng "Thép hình", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-058 | THONGSO-THEPHINH-SOBAC | TĐ | Thẳng, 19 bậc, rộng 1000, mặt bậc 241,579; cao 2805, dày nhập 120 | Dựng "Thép hình", không lan can | đúng một group `LQD_Stair`; 19 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-059 | THONGSO-THEPHINH-RONG | TĐ | Thẳng, 17 bậc, rộng 1200, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Thép hình", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-060 | THONGSO-THEPHINH-MATBAC | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 300; cao 2805, dày nhập 120 | Dựng "Thép hình", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-061 | THONGSO-THEPHINH-DAYHOPLE | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 60 | Dựng "Thép hình", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 60 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-062 | THONGSO-THEPHINH-DAYMUC | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 80 | Dựng "Thép hình", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 80 mm | C1, C2 | Đ1, Đ2 | BC |
| BASE-063 | THONGSO-THEPHINH-DAYVUOT | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 81 | Dựng "Thép hình", không lan can | đúng một group `LQD_Stair`; 17 tấm bậc, dày 40 mm | C1, C2 | Đ1, Đ2 | BC |

### Lan can: 8 mẫu, 2 kiểu góc, 2 cách đặt trụ cuối (12 ca, BASE-064 đến BASE-075)

| ID | Mã | Tiền điều kiện | Model đầu vào (mm) | Thao tác | Kết quả mong đợi | Dữ liệu chụp | Điều kiện đạt | Bằng chứng |
|---|---|---|---|---|---|---|---|---|
| BASE-064 | LANCAN-MAU1 | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan", lan can hai bên: Sắt vuông + vòng oval | đúng một group `LQD_Stair`; có "Lan can trái", "Lan can phải" | C1, C2 | Đ1, Đ2 | BC |
| BASE-065 | LANCAN-MAU2 | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan", lan can hai bên: Sắt mỹ thuật + gỗ | đúng một group `LQD_Stair`; có "Lan can trái", "Lan can phải" | C1, C2 | Đ1, Đ2 | BC |
| BASE-066 | LANCAN-MAU3 | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan", lan can hai bên: Con tiện gỗ cổ điển | đúng một group `LQD_Stair`; có "Lan can trái", "Lan can phải" | C1, C2 | Đ1, Đ2 | BC |
| BASE-067 | LANCAN-MAU4 | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan", lan can hai bên: Gỗ vuông hiện đại | đúng một group `LQD_Stair`; có "Lan can trái", "Lan can phải" | C1, C2 | Đ1, Đ2 | BC |
| BASE-068 | LANCAN-MAU5 | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan", lan can hai bên: Sắt + tay vịn gỗ tròn | đúng một group `LQD_Stair`; có "Lan can trái", "Lan can phải" | C1, C2 | Đ1, Đ2 | BC |
| BASE-069 | LANCAN-MAU6 | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan", lan can hai bên: Kính + tay vịn gỗ | đúng một group `LQD_Stair`; có "Lan can trái", "Lan can phải" | C1, C2 | Đ1, Đ2 | BC |
| BASE-070 | LANCAN-MAU7 | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan", lan can hai bên: Kính + tay vịn inox | đúng một group `LQD_Stair`; có "Lan can trái", "Lan can phải" | C1, C2 | Đ1, Đ2 | BC |
| BASE-071 | LANCAN-MAU8 | TĐ | Chữ L, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan", lan can hai bên: Inox thanh ngang | đúng một group `LQD_Stair`; có "Lan can trái", "Lan can phải" | C1, C2 | Đ1, Đ2 | BC |
| BASE-072 | LANCAN-GOC-GAPDUNG | TĐ | Xẻ quạt, 15 bậc, rộng 1000, mặt bậc 270; cao 2475, dày nhập 120 | Dựng "Bản đan", lan can hai bên: Gỗ vuông hiện đại, Gấp đứng | đúng một group `LQD_Stair`; có "Lan can trái", "Lan can phải" | C1, C2 | Đ1, Đ2 | BC |
| BASE-073 | LANCAN-GOC-UONMEM | TĐ | Xẻ quạt, 15 bậc, rộng 1000, mặt bậc 270; cao 2475, dày nhập 120 | Dựng "Bản đan", lan can hai bên: Gỗ vuông hiện đại, Uốn mềm | đúng một group `LQD_Stair`; có "Lan can trái", "Lan can phải" | C1, C2 | Đ1, Đ2 | BC |
| BASE-074 | LANCAN-TRUCUOI-MATBAC | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan", lan can hai bên: Sắt mỹ thuật + gỗ, Trên mặt bậc | đúng một group `LQD_Stair`; có "Lan can trái", "Lan can phải" | C1, C2 | Đ1, Đ2 | BC |
| BASE-075 | LANCAN-TRUCUOI-TRENSAN | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan", lan can hai bên: Sắt mỹ thuật + gỗ, Trên sàn | đúng một group `LQD_Stair`; có "Lan can trái", "Lan can phải" | C1, C2 | Đ1, Đ2 | BC |

### Lan can tự do (2 ca, BASE-076 đến BASE-077)

| ID | Mã | Tiền điều kiện | Model đầu vào (mm) | Thao tác | Kết quả mong đợi | Dữ liệu chụp | Điều kiện đạt | Bằng chứng |
|---|---|---|---|---|---|---|---|---|
| BASE-076 | TUDO-PHANG | TĐ | Đường qua (0, 0, 0) (2000, 0, 0) (2000, 1500, 0) | Vẽ lan can tự do | đúng một group lan can tự do, khóa `free` có mặt | C1, C2 | Đ1, Đ2 | BC |
| BASE-077 | TUDO-DOC | TĐ | Đường qua (0, 0, 0) (1000, 0, 0) (3500, 0, 1500) (4500, 0, 1500) | Vẽ lan can tự do | đúng một group lan can tự do, khóa `free` có mặt | C1, C2 | Đ1, Đ2 | BC |

### Chỉnh sửa lan can (7 ca, BASE-078 đến BASE-084)

| ID | Mã | Tiền điều kiện | Model đầu vào (mm) | Thao tác | Kết quả mong đợi | Dữ liệu chụp | Điều kiện đạt | Bằng chứng |
|---|---|---|---|---|---|---|---|---|
| BASE-078 | DOILC-BANDAN | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản đan" với mẫu "Sắt mỹ thuật + gỗ", lưu `_truoc`, rồi đổi: song Gỗ vuông, không song xen kẽ, tay vịn Gỗ chữ nhật 60x50, cao 1000 | thân thang giữ nguyên; `rail.song` là "Gỗ vuông" | C1, C2, CT | Đ1, Đ2, ĐT | BC, BCT |
| BASE-079 | DOILC-KHOIDAC | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Khối đặc" với mẫu "Sắt mỹ thuật + gỗ", lưu `_truoc`, rồi đổi: song Gỗ vuông, không song xen kẽ, tay vịn Gỗ chữ nhật 60x50, cao 1000 | thân thang giữ nguyên; `rail.song` là "Gỗ vuông" | C1, C2, CT | Đ1, Đ2, ĐT | BC, BCT |
| BASE-080 | DOILC-GAPKHUC | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bản gấp khúc" với mẫu "Sắt mỹ thuật + gỗ", lưu `_truoc`, rồi đổi: song Gỗ vuông, không song xen kẽ, tay vịn Gỗ chữ nhật 60x50, cao 1000 | thân thang giữ nguyên; `rail.song` là "Gỗ vuông" | C1, C2, CT | Đ1, Đ2, ĐT | BC, BCT |
| BASE-081 | DOILC-BACROI | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Bậc rời" với mẫu "Sắt mỹ thuật + gỗ", lưu `_truoc`, rồi đổi: song Gỗ vuông, không song xen kẽ, tay vịn Gỗ chữ nhật 60x50, cao 1000 | thân thang giữ nguyên; `rail.song` là "Gỗ vuông" | C1, C2, CT | Đ1, Đ2, ĐT | BC, BCT |
| BASE-082 | DOILC-SATGO | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc gỗ" với mẫu "Sắt mỹ thuật + gỗ", lưu `_truoc`, rồi đổi: song Gỗ vuông, không song xen kẽ, tay vịn Gỗ chữ nhật 60x50, cao 1000 | thân thang giữ nguyên; `rail.song` là "Gỗ vuông" | C1, C2, CT | Đ1, Đ2, ĐT | BC, BCT |
| BASE-083 | DOILC-SATLA | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Sắt hộp bậc thép lá" với mẫu "Sắt mỹ thuật + gỗ", lưu `_truoc`, rồi đổi: song Gỗ vuông, không song xen kẽ, tay vịn Gỗ chữ nhật 60x50, cao 1000 | thân thang giữ nguyên; `rail.song` là "Gỗ vuông" | C1, C2, CT | Đ1, Đ2, ĐT | BC, BCT |
| BASE-084 | DOILC-THEPHINH | TĐ | Thẳng, 17 bậc, rộng 1000, mặt bậc 270; cao 2805, dày nhập 120 | Dựng "Thép hình" với mẫu "Sắt mỹ thuật + gỗ", lưu `_truoc`, rồi đổi: song Gỗ vuông, không song xen kẽ, tay vịn Gỗ chữ nhật 60x50, cao 1000 | thân thang giữ nguyên; `rail.song` là "Gỗ vuông" | C1, C2, CT | Đ1, Đ2, ĐT | BC, BCT |

### Tái hiện BUG-01 đến BUG-12 (12 ca, BASE-085 đến BASE-096)

| ID | Mã | Tiền điều kiện | Model đầu vào (mm) | Thao tác | Kết quả mong đợi | Dữ liệu chụp | Điều kiện đạt | Bằng chứng |
|---|---|---|---|---|---|---|---|---|
| BASE-085 | LOI-BUG01 | TĐ | 1 thang Bản đan, lan can hai bên. Công cụ thêm group "Lan can phụ của tôi" vào thang, đổi tên "Lan can trái" thành "LC doi ten" | Mở bảng lan can, bấm Áp dụng | Tái hiện: group phụ bị xóa, "LC doi ten" còn, có thêm "Lan can trái" mới | C1, C2, CT, CB | Đ1, Đ2, ĐT, ĐB | BC, BCT |
| BASE-086 | LOI-BUG02 | TĐ | Thang A (lan can trái, Gỗ vuông hiện đại) và thang B (lan can phải, Inox thanh ngang), cách nhau 3000 mm | Mở bảng với A, chọn B, bấm Áp dụng | Tái hiện: B nhận song và bên lan can của A | C1, C2, CT, CB | Đ1, Đ2, ĐT, ĐB | BC, BCT |
| BASE-087 | LOI-BUG03 | TĐ, TV | Thang Bản đan dùng song "TV: Song A" trong thư viện riêng của lượt | Sau khi lưu `_truoc`, xóa file mẫu trong thư viện riêng, mở bảng, bấm Áp dụng | Tái hiện: song bị đổi sang mẫu khác | C1, C2, CT, CB | Đ1, Đ2, ĐT, ĐB | BC, BCT |
| BASE-088 | LOI-BUG04 | TĐ | Thang A Bản đan cao 1980 mm, rồi thang Thép hình cao 3300 mm. Khóa `rail` của A bị che khi đọc, không xóa trong model | Mở bảng với A, bấm Áp dụng | Tái hiện: `rail.type` của A không còn là "Bản đan" | C1, C2, CT, CB | Đ1, Đ2, ĐT, ĐB | BC, BCT |
| BASE-089 | LOI-BUG05 | TĐ | Lan can tự do 2000 mm. Công cụ thêm group "Đồ của tôi" vào trong | Mở bảng, bấm Áp dụng | Tái hiện: group "Đồ của tôi" mất | C1, C2, CT, CB | Đ1, Đ2, ĐT, ĐB | BC, BCT |
| BASE-090 | LOI-BUG06 | TĐ | 1 thang Bản đan, lan can hai bên | Mở bảng, chọn song "TV: khong co mau nay", bấm Áp dụng. Plugin báo lỗi và hủy thao tác | Tái hiện: `rail` không đổi mà bảng vẫn báo "Đã cập nhật" | C1, C2, CT, CB | Đ1, Đ2, ĐT, ĐB | BC, BCT |
| BASE-091 | LOI-BUG07 | TĐ | Thang Sắt hộp bậc gỗ, chữ L, không lan can | Bắn tia từ dưới chiếu nghỉ (Bậc 9) xuống khung thép, lưới 20 mm | Tái hiện: khe nhỏ nhất lớn hơn 1 mm | C1, C2, CB | Đ1, Đ2, ĐB | BC |
| BASE-092 | LOI-BUG08 | TĐ | Mặt bằng thẳng chia sẵn 17 bậc, Sắt hộp bậc gỗ, để nguyên số mặc định | Dựng | Tái hiện: `rail.steps` khác số tấm bậc thật, `rail.thick` khác chiều dày thật | C1, C2, CB | Đ1, Đ2, ĐB | BC |
| BASE-093 | LOI-BUG09 | TĐ, TV | Mẫu "Song A" rộng 20 mm trong thư viện riêng, thang dùng mẫu đó | Sau khi lưu `_truoc`, ghi đè mẫu thành 50 mm, mở bảng, bấm Áp dụng | Tái hiện: song trong thang vẫn rộng 20 mm | C1, C2, CT, CB | Đ1, Đ2, ĐT, ĐB | BC, BCT |
| BASE-094 | LOI-BUG10 | TĐ | Mặt bằng thẳng 17 bậc | Dựng với tên kiểu "Thang xuong ca" | Tái hiện: ra 17 tấm bậc rời, `rail.type` vẫn là tên lạ | C1, C2, CB | Đ1, Đ2, ĐB | BC |
| BASE-095 | LOI-BUG11 | TĐ | Thang Bản đan, tay vịn cao 912,6 mm, lùi mép 52,4 mm, thêm một trụ chỉnh tay | Mở bảng, bấm Áp dụng, không sửa gì | Tái hiện: tay vịn thành 913 mm và vị trí trụ chỉnh tay mất | C1, C2, CT, CB | Đ1, Đ2, ĐT, ĐB | BC, BCT |
| BASE-096 | LOI-BUG12 | TĐ | 1 thang Bản đan, lan can hai bên, công cụ trụ đang mở | Đổi song ở bảng thành "Gỗ vuông", bấm Áp dụng, rồi Enter ở công cụ trụ | Tái hiện: song quay về mẫu cũ | C1, C2, CT, CB | Đ1, Đ2, ĐT, ĐB | BC, BCT |
