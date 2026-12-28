# Báo cáo rà soát LQD BASE 1.3.0

Bản gốc rà soát: 1.2.0, commit `8821436`. Ngày: 28/12/2026.
Trạng thái: **chưa nghiệm thu, chưa chạy trên SketchUp 2022 thật, chưa được sửa mã plugin, chưa vào GĐ2.**

Cách phân loại:
- **ĐẠT**: đã có trong mã và đạt bài thử giả lập, không phụ thuộc hành vi riêng của SketchUp thật.
- **CHƯA ĐỦ BẰNG CHỨNG**: đã có trong mã và đạt giả lập, nhưng kết luận phụ thuộc SketchUp thật.
- **CHƯA ĐẠT**: chưa làm được.

## 1. Cơ chế nhận biết model và giới hạn của API

| API | Điều đã biết | Hệ quả |
|---|---|---|
| `Sketchup.active_model` | Trên Windows chỉ có một model. Diễn đàn SketchUp cho biết đối tượng `Model` có thể được dùng lại sau File > New hoặc Open | So đối tượng là cần, không đủ |
| `Model#valid?` | Tài liệu: trả `false` khi model đã đóng, chủ yếu có ích trên macOS | Không đủ trên Windows |
| `Model#guid` | Tài liệu: đổi sau khi model được sửa và lưu | Không dùng làm danh tính |
| `AppObserver` | Tài liệu: báo khi tạo, mở model; `onActivateModel` chỉ có ý nghĩa trên Mac. Không nói sự kiện đến ngay hay trễ | Chỉ là dấu hiệu bổ sung |
| Model ngoài màn hình | Không tìm thấy cách mở hay đóng một model mà không qua model đang active | Mọi lần đọc lại phải mở model thật |

Cơ chế đã chọn (`ma/so_huu.rb`): lệch **một** dấu hiệu là dừng, để nguyên model đang mở.

1. Đúng phiên làm việc. Hết lượt là bỏ quyền sở hữu, lượt sau nhận lại từ đầu.
2. Không có sự kiện mở hay tạo model ngoài dự kiến.
3. Đúng đối tượng `Sketchup::Model`.
4. Layer gốc giữ từ lúc mở vẫn còn hiệu lực và vẫn là layer gốc của model đang mở. Dấu hiệu này bắt được trường hợp đối tượng `Model` bị dùng lại.
5. Đúng đường dẫn.
6. Không có group hay component nào đang mở để sửa.
7. Vân tay toàn bộ nội dung không đổi: mọi group, component, đỉnh, cạnh, mặt, tag, vật liệu, thuộc tính, `persistent_id`.

Không ghi gì vào model để đánh dấu. Vân tay không gồm camera, style và cảnh.

Phương án fail-safe: khi kiểm môi trường, công cụ tự mở và đóng một model thử, rồi ghi lại các dấu hiệu trên hoạt động thế nào vào `moi_truong.json` (`dac_tinh_model`). Dấu hiệu không ổn định thì từ chối chụp. Sai lệch dẫn tới dừng nhầm, không dẫn tới đóng nhầm.

## 2. Nhiệm vụ A

| # | Yêu cầu | Kết quả | Ở đâu |
|---|---|---|---|
| A1 | Giữ cơ chế lưu và đọc lại `.skp`, `_truoc.skp` | ĐẠT | `doc_lai`, `kiem_mo_lai` |
| A2 | `CO_TRUOC` phải có SKP, chữ ký, kết quả đọc lại | ĐẠT | `skp_can`, `doc_lai`, `ly_do_sig01`. So với chữ ký đã ghi ra file |
| A3 | Thiếu, không mở được, sai chữ ký, SHA256 đổi: không đạt | ĐẠT | `loi_doc_lai`. SHA256 so với lúc vừa lưu |
| A4 | BAK-03 không bỏ qua `_truoc.skp` | ĐẠT | `bak03`, `bak03_mot_ca`: đi theo danh sách 96, không đi theo hồ sơ |
| A5 | `modified?` làm SIG-01 không đạt | CHƯA ĐỦ BẰNG CHỨNG | `loi_doc_lai`. Bật ngay khi mở cũng không đạt. SketchUp thật có tự bật cờ khi mở hay không thì chưa biết |
| A6 | BAK-01 kiểm đủ artifact và bằng chứng SIG-01 | ĐẠT | `bak01`, `thieu_sig01`: tính lại từ số liệu, đối chiếu SHA256 |
| A7 | Đọc lại không đổi file nguồn | ĐẠT | Chỉ mở bản sao tạm, file nguồn chỉ đọc, kiểm SHA256 sau khi đọc |

## 3. Nhiệm vụ B

| # | Yêu cầu | Kết quả | Ở đâu |
|---|---|---|---|
| B1 | Theo dõi từng model tạm | CHƯA ĐỦ BẰNG CHỨNG | `ModelTam`: đối tượng, layer gốc, đường dẫn, trạng thái |
| B2 | Chỉ đóng model của công cụ | CHƯA ĐỦ BẰNG CHỨNG | `dong_model`, nơi duy nhất gọi `close` |
| B3 | Không đóng chỉ vì trùng đường dẫn hoặc ID | CHƯA ĐỦ BẰNG CHỨNG | `lech_danh_tinh` |
| B4 | Không đóng được thì không xóa file, nêu tên, không đạt, không báo sạch | ĐẠT | `Sig02#don`, `xoa_tam`: `model_tam_con_mo`, `chua_xoa_duoc`, `da_don_sach` |
| B5 | `mo_ban_sao` lỗi sau khi đã mở | ĐẠT | `thu_hoi` |
| B6 | Bài h, i dọn riêng trong `ensure` | ĐẠT | `Sig02#mot_bai` |
| B7 | Giữ lỗi gốc | ĐẠT | `don`, `thu_hoi` không ném lỗi; sự cố khi dọn ghi riêng |
| B8 | Không xóa file BASE hoặc kết quả | ĐẠT | `xoa_tam` từ chối file ngoài thư mục tạm |
| B9 | Thử với file bị khóa | CHƯA ĐỦ BẰNG CHỨNG | Giả lập có khóa file. SketchUp thật khóa thế nào thì chưa biết |

## 4. Nhiệm vụ C

| # | Yêu cầu | Kết quả | Ở đâu |
|---|---|---|---|
| C1 | Danh tính không chỉ dựa vào đường dẫn, ID ngoài cùng; theo dõi bên trong group; không tự nhận lại; không chắc thì dừng | CHƯA ĐỦ BẰNG CHỨNG | `lech_danh_tinh`, `lech_so_huu`, `trong_luc_sua`, `ChuKy.van_tay` |
| C2 | Kiểm trước mọi lần đóng | CHƯA ĐỦ BẰNG CHỨNG | `dong_model` |
| C3a | Nhả khóa, bỏ `@dang_chay` ở mọi đường thoát | ĐẠT | `chay_hang`, `giai_phong` |
| C3b | Không đóng nhầm, không xóa file đang dùng | CHƯA ĐỦ BẰNG CHỨNG | `giai_phong`, `xoa_tam` |
| C3c | Không nuốt lỗi, không báo xong giả | ĐẠT | `bao_dut`: ghi nhật ký, ghi không đạt, `Interrupt` được ném tiếp |
| C3d | Thử `Interrupt` qua `chay_sig02` lên `chay_hang` | ĐẠT | `kiem4.rb` |

Không có yêu cầu nào ở mức CHƯA ĐẠT.

Hai điểm cần nói rõ:
- Yêu cầu C1 ghi "đề xuất và giải thích giới hạn trước khi triển khai". Phần giải thích ở mục 1 được viết cùng lúc với mã, chưa có vòng duyệt riêng ở giữa. Nếu cơ chế không được chấp nhận thì cần sửa lại `ma/so_huu.rb`.
- `Interrupt` giữa lúc công cụ đang sửa model: công cụ cố nhận lại nội dung. Không nhận lại được thì để model đó mở và nêu tên, không đóng.

## 5. Chỉ xác minh được trên SketchUp 2022 thật

| Điều cần biết | Nếu khác dự kiến | Xem ở đâu |
|---|---|---|
| Layer gốc cũ hết hiệu lực sau khi đóng model | `false` là mất dấu hiệu 4, phải dừng xem lại | `dac_tinh_model.moc_cu_het_hieu_luc` |
| Đối tượng `Model` có bị dùng lại không | Không ảnh hưởng nếu dấu hiệu 4 hoạt động | `dac_tinh_model.dung_lai_doi_tuong_model` |
| Vân tay có ổn định khi không ai đụng vào không | Từ chối chụp hoặc dừng nhầm | `dac_tinh_model.van_tay_on_dinh` |
| Sự kiện mở model đến ngay hay trễ | Trễ thì dừng nhầm | `dac_tinh_model.su_kien` |
| `modified?` sau khi mở file và sau khi tạo model mới | SIG-01 không đạt, hoặc dừng | `_ho_so.json` |
| `save_copy` với model chưa từng lưu | Từ chối chụp | Kiểm môi trường |
| SketchUp có giữ phép dời 0,02 mm không | SIG-02 ghi CHƯA ĐỦ BẰNG CHỨNG | `SIG-02_*.json` |
| Thời gian chạy khi kiểm vân tay ở mỗi nhịp | Chỉ chậm hơn | `giay` trong hồ sơ |

## 6. File thay đổi so với 1.2.0

| File | Lý do |
|---|---|
| `ma/so_huu.rb` (mới) | Danh tính model, sổ model tạm, mở, đóng, xóa file tạm. Phần này trước nằm trong `dieu_phoi.rb` |
| `ma/dieu_phoi.rb` | Hàng đợi có `ensure`; SIG-01, BAK-01, BAK-03 theo danh sách bắt buộc; SIG-02 ghi kết quả khi bị ngắt |
| `ma/sig02.rb` | Dọn dẹp theo sổ model tạm |
| `ma/chu_ky.rb` | Thêm `van_tay`. Hình của component dùng chung chỉ đọc một lần cho nhanh. Tiêu chuẩn so khớp không đổi |
| `ma/bao_cao.rb` | Báo lý do SIG-01 không đạt |
| `ma/moi_truong.rb`, `chay.rb` | Số phiên bản; nạp `so_huu.rb` |
| `HUONG_DAN.md`, `KET_QUA_THU_GIA_LAP.md`, `vi_du_gia_lap/` | Cập nhật theo bản mới |

Không đổi: `ma/danh_sach.rb` (ID BASE-001 đến BASE-096), `ma/thuc_hien.rb`, `ma/giao_dien.rb`, `ma/mat_bang.rb`, `ma/ghi.rb`, `goc/`.

## 7. SHA256

```
a8b76ca8283a3d236b60d1df39fdebef1f0f823680ecfc5912920319fc42f1c9  chay.rb
72cba945a1a1abb1bdcb7578f7f003a6d1f252872065162fd23883e439d13649  ma/bao_cao.rb
76d695485b6ebe2395871bc26e3244def753f674640d6b5e63b3f85e85137250  ma/chu_ky.rb
a7b548afb61cc8f6ad68bc63fbe061c4d5f0bdf3ede8949deabad5481bc79643  ma/danh_sach.rb
db866b434bfcdc7a89ee64a1a755d8357ae912fea87618a7137e6ece33fa9bf3  ma/dieu_phoi.rb
eafaf9c64ec36fac7ee567bc998aaad63891d4c91667aa58002eb7c317005d09  ma/ghi.rb
6e8df672f7583fdb99c4eedc3ed3e6cb83c27a79a815744907e01958d8d6bd9f  ma/giao_dien.rb
edd619e64005ef5997c5c1080655e838196b353ab835b769f5ca1ea4d44b034b  ma/mat_bang.rb
67d3c79d18bcc0955cdc92dd324980233ab80f12ea042f177613df92dbf8518b  ma/moi_truong.rb
c4d2a58127b0ecb2e24e5880d2c7795030e2ae3064231b053bdc5535c650f238  ma/sig02.rb
f9f00e76ace4d858bc1e264af20db40ea80d449b33fc6379e8eb0198502c47bc  ma/so_huu.rb
0564fa9bdbfb77c812df8412be53adad2f12352bbb332cc01953c9d882780cb7  ma/thuc_hien.rb
f135a7dbfa6a869865c3cf65c51b0857a01fd7d3056a3760fd8448ff8fd821b1  goc/LQD_Stair_v1_30_1.rbz
069f5f5626e2781ec7bb75f284a1f788ece5ca8c057a25a014460e5bbd1748fe  goc/SHA256_MANIFEST.txt
```

RBZ gốc và 23 file plugin bên trong trùng `SHA256_MANIFEST.txt`. Ngưỡng `NG_DINH = 0.01` mm không đổi.

## 8. Dừng ở đây

Chờ rà soát độc lập. Báo cáo này không cho phép chạy SketchUp 2022, không cho phép vào GĐ2, không phải nghiệm thu.
