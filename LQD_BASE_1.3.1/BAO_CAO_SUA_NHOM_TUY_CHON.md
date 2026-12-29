# Báo cáo sửa sau lần 2 lệnh 1 không đạt

LQD BASE 1.3.1. Ngày 29/12/2026. So với commit `814e8dddfd292a9faab43eff700dad9dfa6a4fb4` (mã công cụ bằng `c8d5b7767425504bf6889e5770835e92690ae86f`).

## 1. Kết luận

- Đã sửa đúng 5 mục được duyệt. Mã công cụ chỉ đổi hai file: `ma/trang_thai.rb`, `ma/model_dau.rb`.
- **657 PASS, 0 FAIL**: 650 bài giả lập và 7 bài Ruby thuần. 68 lần gỡ lớp bảo vệ đều có bài báo hỏng.
- **Chưa chạy trên SketchUp thật.** Lệnh 1 trên máy thật vẫn là KHÔNG ĐẠT. Chưa nghiệm thu GĐ1.

## 2. Tái hiện lỗi của máy thật

Mã của commit `c8d5b77`, chạy trên giả lập mới, dừng với đúng thông báo đã gặp trên máy thật: "Model đang mở đã đổi trong lúc hỏi xác nhận. Công cụ đã dừng, để nguyên model này" (nhóm T1). Giả lập cũ không có nhóm rỗng nên không bắt được. Mã mới chạy qua chỗ này.

## 3. File nào đổi, vì sao

| File | Thay đổi | Vì sao |
|---|---|---|
| `ma/trang_thai.rb` | `don_vi` gọi `nhom_don_vi`; thêm `named_options` | Riêng `NamedOptions` được phép rỗng. `tung_cap` không đổi |
| `ma/model_dau.rb` | `khop?` thay bằng `doi_khop!` và `chan_doan`; thêm các hàm viết thông báo; nhãn ô gõ | Tách "đã thay đổi" với "không đọc được" |
| `kiem_thu_gia_lap/gia_lap.rb` | 5 nhóm tùy chọn thật; `size`; công tắc làm hỏng API | Mục 5 của yêu cầu |
| `kiem_thu_gia_lap/kiem5.rb` | Thêm nhóm M13. Không sửa bài cũ | Bài thử mới |
| `kiem_thu_gia_lap/kiem_nguoc.py` | Thêm 12 lớp; một mẫu tìm cũ sửa theo mã mới | Kiểm ngược |
| `HUONG_DAN.md` | Một dòng: tên template | Mục 6 của yêu cầu |
| `API_DA_XAC_MINH.md` | Thêm `OptionsProvider#size` (có từ SketchUp 6) | Hàm mới dùng |
| `CHANGELOG.md`, hai `README.md` của công cụ và bài thử, `README.md` gốc, `ket_qua_kiem_thu/`, `kiem_thu_gia_lap/THAY_DOI_SO_VOI_1.3.0.diff`, `SHA256SUMS.txt` | Cập nhật theo | Báo cáo |

Diff chia từng phần: `THAY_DOI_SO_VOI_814e8dd.diff`.

### NamedOptions

Nhóm này được chấp nhận khi `each_pair` chạy hết không lỗi **và** `size` trả về đúng Integer bằng số mục đã duyệt. Rỗng thì ảnh chụp ghi `["NamedOptions", []]`, nên thêm hay bớt phần tử đều bị thấy là đã đổi.

- Điều kiện `size` áp dụng cả khi nhóm có phần tử: `size` không khớp số mục duyệt được là không đọc được.
- Bốn nhóm còn lại, `RenderingOptions`, `ShadowInfo`: quy tắc không đổi, rỗng là không đọc được. Bốn nhóm này không bị kiểm thêm `size`, vì yêu cầu giữ nguyên quy tắc.
- Nhóm không đọc được thì thông báo có tên nhóm, ví dụ "nhóm UnitsOptions: danh sách rỗng". Mục này nằm trong `don_vi`, chỉ đổi lời.

### Thông báo

- "Model đã thay đổi: đơn vị (đã đổi trong lúc hỏi xác nhận). Công cụ dừng và để nguyên model."
- "Không đọc được đơn vị: nhóm UnitsOptions: danh sách rỗng. Công cụ dừng và để nguyên model."
- Có cả hai thì nêu cả hai.

Hàm `khop?` được thay hẳn, không giữ song song: quyết định và thông báo dùng chung một lần đọc, nên không thể nói khác nhau. Các điều kiện vẫn đủ như cũ: `equal?`, dấu nhận biết, trạng thái, từ điển thuộc tính. Quyền dùng một lần và 12 mục kiểm model trống không đổi.

Khi chưa từng được cho phép, thông báo chỉ còn "chưa được bạn cho phép dùng làm bản nháp", không kèm "hoặc đã đổi" như trước.

### Nhãn ô gõ

- Cũ: "Gõ DONG để cho phép đóng model này mà không lưu", 47 ký tự. SketchUp thật cắt mất chữ "lưu".
- Mới: "Gõ DONG: ĐÓNG, KHÔNG LƯU model này", 34 ký tự. Vẫn phải gõ đúng `DONG` như trước.
- Chữ hoa rộng hơn chữ thường, nên **việc hiện đủ chữ phải chờ xem trên SketchUp thật**. Nếu bị cắt thì phần mất trước là "model này", không phải "KHÔNG LƯU".

## 4. Kết quả từng nhóm

| Nhóm | Loại | PASS | FAIL |
|---|---|---|---|
| `kiem.rb` | Giả lập | 42 | 0 |
| `kiem3.rb` | Giả lập | 27 | 0 |
| `kiem4.rb` | Giả lập | 79 | 0 |
| `ghep.rb` | Ruby thuần | 7 | 0 |
| `kiem5.rb` T, D, S, E | Giả lập | 262 | 0 |
| `kiem5.rb` M1 đến M11 | Giả lập | 98 | 0 |
| `kiem5.rb` M12 | Giả lập | 81 | 0 |
| `kiem5.rb` M13, mới | Giả lập | 61 | 0 |
| **Cộng** | 650 giả lập, 7 Ruby thuần | **657** | **0** |

Không bài cũ nào bị sửa hay hạ điều kiện. Chạy thêm ngoài yêu cầu, không cộng vào tổng: các bài cũ (trừ `ghep.rb` và M12) và M13 với model mang sẵn ba từ điển như template thật, 569 bài đều đạt.

### Bài M13 theo từng yêu cầu

| Yêu cầu | Đã thử |
|---|---|
| Đủ 5 nhóm: 14, 2, 2, 0, 15 | Khóa và giá trị lấy từ `soi_don_vi.json` của máy thật |
| NamedOptions rỗng hợp lệ | Lệnh 1 và lệnh 3 đều chạy tiếp tới cùng |
| NamedOptions có phần tử | Đọc đúng; rỗng thành có và có thành rỗng đều bị phát hiện |
| UnitsOptions rỗng | Bị từ chối. PageOptions, SlideshowOptions, PrintOptions rỗng cũng vậy |
| `size` và `each_pair` không nhất quán | size 1, -1 khi duyệt 0 mục; size 0 khi duyệt 1 mục |
| `each_pair` lỗi | Cả 5 nhóm, với RuntimeError và NotImplementedError |
| `size` lỗi hoặc sai kiểu | Hai loại lỗi; nil, 0.0, "0", false |
| Đổi một giá trị trong từng nhóm | Cả 5 nhóm: lúc đang hỏi và giữa hai ca, kể cả khi `modified?` vẫn false |
| RenderingOptions, ShadowInfo | Rỗng, lỗi khi duyệt, đổi giá trị |
| Thông báo | Đổi camera, bóng đổ, thuộc tính, đổi model; vừa đổi vừa không đọc được |

## 5. Kiểm ngược

Chạy lại toàn bộ 68 lớp (56 cũ, 12 mới): cả 68 đều có bài báo hỏng. Riêng lớp "NamedOptions rỗng vẫn bị từ chối như cũ", lần đầu hết giờ khi chạy nhóm M13, vì phần chuẩn bị của nhóm này chờ mãi một lượt chụp không thể bắt đầu; chạy lại bằng nhóm T1 thì bị bắt ngay. Chi tiết: `ket_qua_kiem_thu/kiem_nguoc.txt`.

## 6. Không đổi

Đã so với `814e8dd`: RBZ gốc, mã plugin, manifest (`goc/`), `chay.rb`, `ma/chu_ky.rb` và mọi file khác trong `ma/`, `LQD_BASE_1.2.0/`, `LQD_BASE_1.3.0/`, `ket_qua_sketchup_that/` không đổi byte nào. 96 ID, ngưỡng 0,01 mm và định dạng chữ ký BASE giữ nguyên.

SHA256 của RBZ: `f135a7dbfa6a869865c3cf65c51b0857a01fd7d3056a3760fd8448ff8fd821b1`

## 7. Thấy nhưng không sửa, vì ngoài 5 mục

- `GIOI_HAN.md` dòng 16 và `BAO_CAO_SUA_MODEL_TRONG.md` còn ghi tên template sai "Construction Documentation". Tên đúng là Plan View (Millimeters).
- Chữ ký BASE đọc `GSU_ContributorsInfo` nên SIG-01 có thể không đạt ở bước 2. Chờ duyệt phép thử `save_copy` riêng.

## 8. Chờ SketchUp 2022 thật

1. Lệnh 1 có đi qua bước xác nhận và đo đủ 80 lần không.
2. Nhãn ô gõ có hiện đủ chữ không.
3. `size` của `NamedOptions` trên máy thật đã đọc được là 0 ở lần hai; việc đọc bằng mã mới thì chưa thử.

## 9. SHA256 các file thay đổi

| File | SHA256 |
|---|---|
| `ma/trang_thai.rb` | `d7e82fa53174764b88c73fe383dbffb78a6d0f6e2133dbaeb64b477453937eca` |
| `ma/model_dau.rb` | `2b6ff7c03b5ea09b3a925bcf35a505cbc2cd319eb4a9409a451bc3ccb2c3baa5` |
| `kiem_thu_gia_lap/gia_lap.rb` | `5a5d6c06e8cb54864b7c8b5414f4829fca0e036889951e1d1f99479783a6c745` |
| `kiem_thu_gia_lap/kiem5.rb` | `4cd74bdff16bcaa5b496242444d39393644ef37b49eab6372c68b40c4a474fb0` |
| `kiem_thu_gia_lap/kiem_nguoc.py` | `4f199f3bd84d91f41b7bc1d34b43304e59a77130743b994fbadb4b1a23c216d5` |
| `HUONG_DAN.md` | `90becad3be4b948966b5a6382d3279f60ee6668c16951f3dfc935f23ea249810` |

`API_DA_XAC_MINH.md`, `CHANGELOG.md`, các `README.md` và file kết quả: xem `SHA256SUMS.txt`.
