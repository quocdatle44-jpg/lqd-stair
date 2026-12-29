# Báo cáo sửa tiêu chí nhận diện model trống

LQD BASE 1.3.1. Ngày 29/12/2026. So với commit `55b8d246d2c6762ca64ecab0456bdb461b457dfa`.

## 1. Kết luận

- Đã sửa trong đúng một file mã: `ma/model_dau.rb`.
- 155 + 262 + 98 bài cũ và 81 bài M12 đều đạt. 13 lần gỡ lớp bảo vệ mới đều có bài báo hỏng.
- **Tất cả là giả lập, trừ 7 bài `ghep.rb` là Ruby thuần. Bản sửa này chưa chạy trên SketchUp thật.** Bước 1 trên máy thật vẫn đang ở trạng thái KHÔNG ĐẠT cho tới khi được phép chạy lại.

## 2. Căn cứ từ SketchUp thật

Kiểu dữ liệu không đoán. Mình đọc trực tiếp nội dung 19 template gốc chép từ thư mục cài SketchUp 2022 trên máy người dùng. Việc này chỉ đọc file, không chạy SketchUp. 17 file đầu đọc được trọn vẹn, 2 file "3D Printing" chưa đọc được vì phần đọc file tạm của mình không hiểu hết cấu trúc.

| Từ điển ở cấp model | Kết quả trong 17 template |
|---|---|
| `GeoReference` | Có ở cả 17. Đúng 7 khóa. Năm số là số thực, `LocationSource` là chuỗi, `UsesGeoReferencing` là boolean false |
| `GSU_ContributorsInfo` | Có ở cả 17. Đúng 2 khóa. `LastModifiedByKey` là chuỗi, `VersionKey` là số nguyên |
| `temp` | Có ở 13. Một khóa, số nguyên 0. Hai template Urban và hai template Woodworking không có |

- 7 template không có hình người: ba template có style bên trong tên "Construction Documentation" (một trong số đó là Plan View (Millimeters), file `Temp03b - AEC.skp`), hai Urban, hai Woodworking. Từ điển ở cấp model của cả 7 đều khớp khuôn.
- 10 template còn lại có hình người Niraj. `GSU_ContributorsInfo` nằm trong definition đó có 4 khóa, khác bản ở cấp model, và vẫn bị từ chối.

Dữ liệu mở thật trên SketchUp: `ket_qua_kiem_thu/SKETCHUP_THAT_template_AEC.json`.

## 3. Đã sửa gì

| Hàm trong `ma/model_dau.rb` | Thay đổi |
|---|---|
| `KHUON` (mới) | Khuôn của ba từ điển: từng khóa và điều kiện của từng giá trị |
| `xet_tu_dien`, `sai_khuon`, `doc_tu_dien` (mới) | So tên đúng từng chữ, chỉ ở cấp model, đúng tập khóa, đúng kiểu, không có từ điển con. `GeoReference` còn cần `georeferenced? == false` |
| Mục `'thuộc tính'` trong `MUC` | Gọi `xet_tu_dien` thay vì từ chối mọi từ điển. Vẫn xét model, tag, style, vật liệu, scene, definition, đối tượng |
| `thuoc_tinh_model`, `canh_bao_geo` (mới) | Đọc giá trị thật để hiện trong hộp xác nhận. Thiếu một giá trị thì báo lỗi, tức là từ chối |
| `LqdBase.hoi_xac_nhan` | Nhận thêm danh sách từ điển. Hiện bảy giá trị GeoReference, cảnh báo, và tên các từ điển đặt sẵn khác. Hàm này thuộc `LqdBase`, không thuộc `ModelDau` |
| `dau`, `khop?` | So thêm từ điển ở cấp model, cần cho bài 28. Không đổi cách nhận dạng model hay quyền một lần |

Cảnh báo trong hộp xác nhận, ví dụ với template gốc:

> CẢNH BÁO: MODEL CÓ DỮ LIỆU GeoReference:
> - Latitude: 40.018309
> - Longitude: -105.242139
> - LocationSource: Manual
> - GeoReferenceNorthAngle: 0.1557307335588798
> - ModelTranslationX: -18871519.616960514
> - ModelTranslationY: -174402260.58333763
> - UsesGeoReferencing: false
>
> SketchUp báo model chưa bật georeferencing. Công cụ KHÔNG xác định được tọa độ này do template tạo ra hay do bạn thiết lập. Dữ liệu này SẼ MẤT. Hãy tự kiểm tra trước khi đồng ý đóng model không lưu. Không chắc chắn thì bấm Cancel.

Các số này lấy từ model, không viết sẵn trong mã.

**`temp` chỉ nhận số nguyên 0.** Số thực 0.0 và chuỗi "0" bị từ chối, vì template gốc lưu số nguyên.

## 4. Kết quả thử

| Bộ | Loại | Đạt | Hỏng |
|---|---|---|---|
| 155 bài hồi quy | 148 giả lập, 7 Ruby thuần | 155 | 0 |
| 262 bài của 1.3.1 | Giả lập | 262 | 0 |
| M1 đến M11 | Giả lập | 98 | 0 |
| M12: ngoại lệ hợp lệ (bài 1 đến 5) | Giả lập | 5 | 0 |
| M12: sai khuôn phải từ chối (bài 6 đến 22) | Giả lập | 67 | 0 |
| M12: không làm đổi model (bài 23 đến 28) | Giả lập | 9 | 0 |
| SketchUp 2022 với bản sửa này | Kiểm thử SketchUp thật | **CHƯA CHẠY** | |

- Bảng đủ input, mong đợi, thực tế, PASS/FAIL và bằng chứng của từng bài: `BAO_CAO_M12.md`.
- Bài 1 đến 27 giữ đúng số trong yêu cầu; một số tách thành nhiều bài con, ví dụ thiếu từng khóa một.
- Không bài cũ nào bị xóa, sửa điều kiện đạt hay hạ tiêu chuẩn.
- **Chạy thêm ngoài yêu cầu:** các bài cũ (trừ `ghep.rb`) chạy lại lần nữa với mọi model giả lập mới mang sẵn ba từ điển như template thật. 508 bài đều đạt. Lần chạy đầu, `kiem3.rb` dừng giữa chừng và `kiem4.rb` hỏng 1 bài, do phần giả lập ghi từ điển bằng đúng hàm mà các bài đó cố ý làm hỏng. Đã sửa phần giả lập, không sửa bài. Kết quả: `ket_qua_kiem_thu/chay_lai_voi_model_giong_template_that.txt`.
- Một số bài chạy đủ 96 trường hợp trong giả lập. Đó là bài thử của mã, không phải chụp BASE.

## 5. Kiểm ngược

| Gỡ lớp bảo vệ | Số bài hỏng |
|---|---|
| Chấp nhận cả khi không nằm ở model | 5 |
| So tên gần đúng thay vì đúng hẳn | 4 |
| Bỏ qua khóa thừa | 3 |
| Bỏ qua khóa thiếu | 9 |
| Không kiểm georeferenced? | 2 |
| Không kiểm UsesGeoReferencing | 4 |
| Nhận NaN và Infinity | 15 |
| Nhận temp khác 0 | 2 |
| Bỏ qua từ điển con | 1 |
| Bỏ cảnh báo GeoReference | 3 |
| Hiện tọa độ mẫu thay vì tọa độ thật | 1 |
| Đếm VRayInfo là từ điển đặt sẵn | 1 |
| Chấp nhận theo tên, không xem nội dung | 5 |

- Chạy lại thêm 4 lớp cũ có liên quan (bước hỏi, kiểm lại sau khi hỏi, hai dòng cảnh báo cũ): cả 4 đều có bài báo hỏng. 37 lớp cũ còn lại không chạy lại, vì mã của chúng không đổi.
- Dòng đầu bảng chỉ tính các bài đã có kết quả khi hết 400 giây, nên số thật có thể lớn hơn. `kiem_nguoc.py` được sửa để giữ lại kết quả đã có thay vì bỏ hết khi quá giờ.

## 6. Từng file thay đổi

| File | Thay đổi |
|---|---|
| `ma/model_dau.rb` | Như mục 3 |
| `kiem_thu_gia_lap/kiem5.rb` | Thêm nhóm M12. Hàm chụp trạng thái model của khung thử chấp nhận giá trị NaN |
| `kiem_thu_gia_lap/gia_lap.rb` | Từ điển con; chế độ `LQD_META=1` |
| `kiem_thu_gia_lap/kiem_nguoc.py` | Thêm 13 lớp, sửa một mẫu tìm theo mã mới, giữ kết quả khi quá giờ |
| `HUONG_DAN.md` | Cách chuẩn bị model nháp mới; ba từ điển; tọa độ |
| `GIOI_HAN.md`, `API_DA_XAC_MINH.md`, `CHANGELOG.md`, `README.md`, `kiem_thu_gia_lap/README.md` | Cập nhật |
| `ket_qua_kiem_thu/`, `BAO_CAO_M12.md`, `THAY_DOI_SO_VOI_55b8d24.diff`, `SHA256SUMS.txt` | Kết quả và diff |

Không đổi: mọi file khác trong `ma/`, `chay.rb`, `goc/`, chữ ký BASE, 0,01 mm, 96 ID, plugin, RBZ, `LQD_BASE_1.2.0/`, `LQD_BASE_1.3.0/`. Cú pháp mọi file trong `ma/` đã kiểm bằng đúng Ruby 2.7.2. Mọi hàm SketchUp đang dùng đều có trong tài liệu của bản 2022 trở về trước.

## 7. Chưa kiểm chứng trên SketchUp thật

1. Toàn bộ bản sửa này.
2. Model **mới tạo** từ template Plan View (Millimeters), khi V-Ray và khoảng 60 plugin khác đang bật. Mới thử mở một bản chép.
3. 80 lần đo dấu hiệu nhận biết model, vì lần chạy trước dừng trước khi đo.
4. **Rủi ro cho bước 2:** chữ ký BASE có đọc từ điển ở cấp model. Nếu `save_copy` đổi `GSU_ContributorsInfo` (người sửa cuối), SIG-01 sẽ không đạt. Chữ ký không thuộc phạm vi lần này nên mình không sửa, chỉ báo trước.

Danh sách đầy đủ: `GIOI_HAN.md`.

## 8. Chạy lại riêng bước 1, chỉ sau khi được cho phép

1. Lưu và đóng mọi bản vẽ. Chép bộ công cụ mới đè lên bản cũ trên máy.
2. Window > Preferences > Template: chụp màn hình template đang chọn, rồi chọn Plan View (Millimeters) (file `Temp03b - AEC.skp`; "Construction Documentation" là tên style bên trong, không phải tên template).
3. Tắt SketchUp, mở lại, tạo model mới từ template đó. Không vẽ gì.
4. Mở Ruby Console, chạy `load '<thư mục công cụ>/chay.rb'`, chọn lệnh 1. Không chọn lệnh khác.
5. Chụp màn hình hộp cảnh báo. So tọa độ với giá trị của template gốc. Đúng thì bấm OK và gõ `DONG`; khác thì bấm Cancel và dừng.
6. Không đụng vào SketchUp cho tới khi có hộp kết quả. Chụp màn hình, lưu nội dung Ruby Console.
7. Chọn lại template cũ.

Dừng ngay nếu có dòng KHÔNG ĐẠT, lỗi, hoặc hộp thoại lạ.
