# Báo cáo sửa sau rà soát: model đang mở của người dùng

LQD BASE 1.3.1. Ngày 29/12/2026. So với commit `a6f5afb72fc7f855a4389d3a144e39bf7842e2cf`.

## 1. Kết luận

- **Phát hiện của bên rà soát là đúng, và mình đã tái hiện được.** Chạy mã cũ trên một model chưa lưu, `modified? == false`, có một group và một vật liệu: kiểm môi trường báo đạt, group bị `clear!`, model bị đóng không lưu, không hỏi câu nào.
- Đã sửa. Model đang mở chỉ được dùng khi trống thật **và** người dùng gõ `DONG`.
- 155 bài hồi quy, 262 bài của 1.3.1 và 92 bài mới đều đạt. Tất cả là giả lập, trừ 7 bài `ghep.rb` là Ruby thuần.
- **Chưa chạy SketchUp thật, chưa chụp BASE, chưa nghiệm thu GĐ1, chưa bắt đầu GĐ2.**

Trong giả lập, một số bài hồi quy có chạy đủ 96 trường hợp. Đó là bài thử của mã, không phải chụp BASE.

## 2. Vì sao vẫn phải đóng model đang mở

Phương án ưu tiên là giữ nguyên model đang mở. Mình không tìm được cách làm vậy với P2: SketchUp trên Windows chỉ có một model mỗi cửa sổ, nên `Sketchup.open_file` hay `close` đều thay mất model đó. Kiểm môi trường và mỗi ca BASE đều cần mở file. Vì vậy dùng phương án thứ hai: kiểm trống và xin phép.

## 3. Đã sửa gì

| Trước | Nay |
|---|---|
| Chỉ kiểm đường dẫn rỗng và `modified?` | Kiểm 12 mục trong `ma/model_dau.rb`. Một mục có dữ liệu hoặc không đọc được là từ chối |
| Không hỏi | Hộp cảnh báo nói rõ model sẽ bị đóng không lưu, rồi ô gõ `DONG`. Ô để trống sẵn, nên nhấn Enter hai lần là hủy |
| `bat_dau_phien!` tự nhận model đang mở | Phải có quyền do bước xác nhận cấp. Quyền dùng một lần, cho đúng model đó, và model phải còn y nguyên |
| Giữa kiểm môi trường và ca BASE đầu tiên không kiểm lại | Kiểm model nghỉ rồi mới chuyển quyền. Người dùng chỉ bị hỏi một lần |
| `don_template` xóa nhân vật mẫu của template | Không xóa gì. Đã bỏ hết `clear!` và `purge_unused`. Hàm này nay chỉ kiểm model còn trống |
| Model mới sinh ra từ template mặc định không được kiểm | Mọi model trống đều qua cùng phép kiểm. Template có dữ liệu thì dừng |

12 mục: file, cờ sửa, đối tượng ngoài cùng, definition (gồm hình bên trong group và component), vật liệu, tag và thư mục tag, scene, style, thuộc tính ở mọi nơi đọc được, trục, vị trí địa lý, group đang mở.

**Mục không phân biệt được:** tên, mô tả, style đang chọn, camera, đơn vị, kiểu hiển thị, bóng đổ. Model nào cũng có giá trị ở các mục này, nên nếu coi chúng là dữ liệu thì không model nào chạy được. Công cụ không từ chối, mà nói rõ trong hộp xác nhận là chúng sẽ mất, kèm tên, mô tả và style cụ thể. **Đây là điểm cần bên rà soát xem có chấp nhận không.**

Hệ quả: template có sẵn của SketchUp thường có hình người nên sẽ bị từ chối. Người dùng phải tạo template trống một lần, các bước ở `HUONG_DAN.md` mục 1.

## 4. Kết quả thử

| Bộ | Loại | Đạt | Hỏng | Từng bài, trong `ket_qua_kiem_thu/` |
|---|---|---|---|---|
| 155 bài hồi quy: kiem.rb | Giả lập | 42 | 0 | `cu_kiem_tren_1.3.1.txt` |
| 155 bài hồi quy: kiem3.rb | Giả lập | 27 | 0 | `cu_kiem3_tren_1.3.1.txt` |
| 155 bài hồi quy: ghep.rb | Ruby thuần | 7 | 0 | `cu_ghep_tren_1.3.1.txt` |
| 155 bài hồi quy: kiem4.rb | Giả lập | 79 | 0 | `cu_kiem4_tren_1.3.1.txt` |
| 262 bài của 1.3.1: kiem5.rb, nhóm T, D, S, E | Giả lập | 262 | 0 | `moi_kiem5_tren_1.3.1.txt` |
| Bài mới về model đang mở: kiem5.rb, nhóm M | Giả lập | 92 | 0 | `sua_model_dau_kiem5_nhom_M.txt` |
| SketchUp 2022 | Kiểm thử SketchUp thật | **CHƯA CHẠY** | | CHỜ SKETCHUP 2022 THẬT |

| Bài bắt buộc | Nhóm bài |
|---|---|
| 1. Model trống, xác nhận | M1 |
| 2. Group từ template | M2 |
| 3. Hình học | M3 |
| 4. Definition và instance | M4 |
| 5. Text, Dimension, ConstructionLine | M5, thêm điểm gióng, ảnh, mặt cắt |
| 6. Attribute Dictionary | M6: ở model, tag, style, đối tượng |
| 7. Scene, dữ liệu template | M7: scene, vật liệu, tag, style, trục, vị trí địa lý, mục không đọc được. M10: template mặc định có dữ liệu |
| 8. Hủy xác nhận | M8: 6 cách hủy x 5 lối vào |
| 9. Model còn valid, không đổi | Mọi bài từ chối, xem dưới |
| 10. Kiểm môi trường và ca BASE đầu tiên | Hai lối vào riêng. M2 đến M8 thử thêm: chụp khi chưa kiểm, chạy tiếp, BAK-03 |

**Cách chứng minh model không bị đụng tới.** Mỗi bài từ chối kiểm cùng lúc: model còn `valid?` và vẫn đang mở; chữ ký BASE, trạng thái và toàn bộ dữ liệu của đối tượng model trùng từng byte trước và sau; bộ đếm đặt ở tầng SketchUp giả lập cho thấy không có lệnh `clear!`, `purge_unused`, `erase_entities`, `close`, `open_file`, `save_copy` hay thêm hình, ghi thuộc tính nào được gọi; không có thư mục kết quả hay file tạm mới. Bài M1 là đối chứng: cùng cách đo, khi được cho phép thì thấy model bị đóng.

## 5. Kiểm ngược

Gỡ 41 lớp bảo vệ, cả 41 lần đều có bài hỏng. 15 lớp mới:

| Gỡ lớp bảo vệ | Số bài hỏng |
|---|---|
| Có dữ liệu vẫn đi tiếp tới bước hỏi | 2 |
| Không xét đối tượng ngoài cùng | 2 |
| Không xét definition | 2 |
| Không xét vật liệu | 1 |
| Không xét scene | 1 |
| Không xét thuộc tính | 4 |
| Mục không đọc được coi như trống | 2 |
| Không hỏi người dùng | 2 |
| Bỏ bước gõ chữ, chỉ còn nút OK | 20 |
| Không kiểm lại model sau khi hỏi | 4 |
| Phiên bắt đầu không cần quyền | 2 |
| Quyền dùng lại được nhiều lần | 1 |
| Chuyển quyền mà không kiểm model nghỉ | 1 |
| Template có dữ liệu vẫn dùng | 8 |
| Quay lại cách dọn template của commit a6f5afb | 9 |

## 6. Thay đổi ở khung thử

Không xóa bài nào, không đổi điều kiện đạt của bài nào.

| Thay đổi | Lý do |
|---|---|
| `kiem.rb`, `kiem3.rb`, `kiem4.rb`, `kiem5.rb` nhóm T, D, S, E: trả lời sẵn "có" cho bước hỏi | Các bài này thử việc khác. Phép kiểm model trống vẫn chạy thật. Bước hỏi thật được thử ở nhóm M |
| `vao_nhip`, `do_mt` và ba chỗ gọi thẳng `bat_dau_phien!`: thêm `xin_model_dau!` ở trước | Bắt đầu phiên nay cần quyền |
| Bài S3 "chọn style khác": thêm style rồi mới chọn | Xem dòng dưới |
| `gia_lap.rb`: model mới có 1 style thay vì 2 | Model mới có 2 style nay bị từ chối. Số 2 trước đây là do mình tự đặt |
| `gia_lap.rb`: thêm `georeferenced?`, `MB_OKCANCEL`, template có dữ liệu | Để thử phần mới |
| `kiem_nguoc.py`: bài quá giờ không còn được tính là bắt được lỗi; "không chặn khi chưa đọc được" chuyển sang nhóm M7k | Cách đếm cũ có thể báo nhầm. Lớp bảo vệ này nay bị bước hỏi che mất nên cần bài thử trực tiếp |

## 7. Phạm vi

- Mã đổi: `ma/model_dau.rb` (mới), `ma/so_huu.rb`, `ma/thu_moi_truong.rb`, `ma/dieu_phoi.rb`, `ma/moi_truong.rb`, `chay.rb`. Diff: `THAY_DOI_SO_VOI_a6f5afb.diff`.
- Không đổi: logic T4/T5, cách dùng `equal?` và `valid?`, cơ chế đóng cửa sổ nhận sự kiện, chữ ký BASE, ngưỡng 0,01 mm, 96 ID, plugin, RBZ, `LQD_BASE_1.2.0/`, `LQD_BASE_1.3.0/`.

## 8. Chưa chắc

1. Model trống trên máy thật có thể mang sẵn thuộc tính, ví dụ do plugin khác ghi vào. Khi đó công cụ từ chối và nêu tên.
2. Các bước tạo template trống chưa được làm thử trên SketchUp 2022.
3. Hệ phân loại đã nạp và hình watermark trong style không được kiểm.

Danh sách đầy đủ: `GIOI_HAN.md`.
