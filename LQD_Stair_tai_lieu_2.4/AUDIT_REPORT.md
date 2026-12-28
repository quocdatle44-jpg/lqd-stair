# AUDIT_REPORT: báo cáo kiểm toán tổng thể LQD Stair 1.30.1

Giai đoạn: GĐ0, chỉ kiểm toán và thiết kế. Ngày: 28/12/2026. Mã nguồn không bị sửa, không có bản plugin mới.

## 1. Kết luận

Plugin đủ nền để phát triển tiếp, không cần viết lại. Trước khi thêm kiểu thang mới, cần sửa năm lỗi có thể xóa hoặc ghi sai dữ liệu của người dùng.

- **Thang sắt đang có ba kiểu, dùng chung một khung hai xương.** Chưa có xương giữa, xương lệch, ziczac thép, console, cột xoắn hay bất kỳ liên kết nào.
- **Chưa sửa được thân thang.** Sau khi dựng, chỉ sửa được lan can và vị trí trụ.
- **Dữ liệu lưu chưa đủ để dựng lại thang sắt.** Không có ID, tiết diện, vật liệu, chiếu nghỉ; vài số đang lưu khác với hình.
- **Có 26 lỗi và rủi ro:** 5 nghiêm trọng, 7 cao, 10 trung bình, 4 thấp. Chi tiết ở `BUG_REPORT.md`.
- **Chưa thể tuyên bố tương thích SketchUp 2022 đến 2026.** Mã đúng cú pháp Ruby của các bản này, nhưng chưa chạy trong bản nào.

## 2. Phạm vi và cách kiểm

| Việc | Đã làm |
|---|---|
| Đọc mã | Toàn bộ 12 file Ruby, 4.499 dòng |
| File khác | 11 ảnh PNG, đã mở và kiểm loại |
| Cú pháp | Cả 12 file qua bộ phân tích mô phỏng ngữ pháp Ruby 2.7, và qua Ruby 3.3.6 thật. Chưa kiểm trên đúng Ruby đích, xem `REGRESSION_TEST_PLAN.md` mục 2.1 và mục 11 |
| Chạy thử | Dùng chính file của plugin với SketchUp giả lập, trên Ruby 3.1.6, 3.2.6 và 3.3.6, cho cùng kết quả |
| Quét quy tắc SketchUp | `rubocop-sketchup` 2.3.0, đặt đích SketchUp 2022: không báo API bị bỏ |
| Tài liệu API | Đọc trang chính thức của các lớp liên quan và ghi chú phát hành 2022 đến 2026 |

Không có file nào không đọc được.

**Chưa làm được:** chạy trong SketchUp thật, vì môi trường này không có SketchUp. Phần Ruby 2.7 chỉ kiểm cú pháp, chưa chạy. Vì vậy mọi kết luận về hình hiển thị, Solid, Undo, Redo, đóng mở file `.skp` đều ghi CHƯA XÁC MINH.

Nhãn căn cứ (MÃ, GIẢ LẬP, TÀI LIỆU, SUY LUẬN, CHƯA XÁC MINH) được định nghĩa ở đầu `BUG_REPORT.md`.

## 3. Luồng hoạt động hiện tại

### 3.1 Tạo cầu thang

1. `PickTool` gom mặt nằm ngang, bỏ qua group tên `LQD_Stair` (`main.rb:530-543`).
2. `chain` xếp thứ tự các mặt theo cạnh chung, dung sai 10 mm (`main.rb:207-223`).
3. Mặt bằng chia sẵn bậc thì mỗi mặt là một bậc; chưa chia thì `expand` chia vế (`main.rb:150-173`, `:698`).
4. `TypeDialog` chọn kiểu, sau đó các hộp `inputbox` hỏi thông số (`main.rb:625-687`).
5. `build_stair` tính cao độ, mở một thao tác, dựng thân, ghi `data`, dựng lan can, ghi `rail`, kết thúc thao tác (`main.rb:407-473`).

### 3.2 Chỉnh sửa cầu thang

Không có luồng sửa thân thang. `build_stair` chỉ được gọi ở một chỗ, lúc dựng mới (`main.rb:705`). `edit.rb` chỉ chứa phần đổi lan can và thư viện mẫu.

### 3.3 Tạo và sửa lan can

1. `Mesh.rail_path` tính đường tay vịn từ `polys`, `segs`, `levels` (`mesh.rb:372-389`).
2. `Rail.build` dựng tay vịn, song, trụ (`rail.rb:870-907`).
3. Khi sửa, `replace_rails` xóa lan can cũ theo tên rồi dựng lại trong một thao tác (`edit.rb:26-50`).
4. `PostTool` cho thêm, xóa, đổi mẫu trụ rồi gọi lại `replace_rails` (`posts.rb:125-128`).

### 3.4 Lưu thông số và nhận diện

Từ điển thuộc tính `LQD_Stair` gắn vào group thang:

| Khóa | Nội dung | Ghi ở |
|---|---|---|
| `data` | `polys`, `segs`, `levels`, đơn vị inch | `main.rb:461-462` |
| `rail` | Mọi tùy chọn lúc dựng, gồm cả `type`, `height`, `steps`, `thick`, `base` | `edit.rb:16-18` |
| `free` | Các điểm của lan can tự do | `free_rail.rb:243` |

Thang được nhận diện khi là `Group` và có khóa `data` hoặc `free` (`edit.rb:6-9`). Các phần bên trong chỉ nhận diện bằng tên.

### 3.5 Xóa, thay thế và Undo

| Lệnh | Phạm vi xóa | Bảo vệ hiện có |
|---|---|---|
| `replace_rails` | Group con có tên bắt đầu "Lan can" | `make_unique`, hủy thao tác khi lỗi |
| `replace_free` | Toàn bộ group lan can tự do | `make_unique`, hủy thao tác khi lỗi |
| `delete_item` | File mẫu trong thư viện | Hỏi xác nhận |

Mỗi lần dựng hoặc sửa nằm trong một `start_operation`. Theo tài liệu API, các thao tác không lồng nhau được: mở thao tác mới sẽ tự kết thúc thao tác đang mở. Module cập nhật mới phải tuân theo điều này.

### 3.6 Group và Component

- Mỗi bậc và mỗi thanh thép là một group riêng. Khung thép thang L 17 bậc có 51 group con không tên (GIẢ LẬP).
- Song và trụ có sẵn dùng chung definition, co giãn theo chiều cao (`rail.rb:784-801`, `:854-866`).
- 35 tổ hợp gồm 7 kiểu và 5 mặt bằng đều cho từng khối kín cạnh (GIẢ LẬP). SketchUp có nhận là Solid không: CHƯA XÁC MINH.

## 4. Bảy tình huống rủi ro

| Tình huống | Trả lời ngắn |
|---|---|
| Xóa nhầm đối tượng người dùng | Có: BUG-01, BUG-05 |
| Xóa nhầm cấu kiện của thang khác | Không thấy đường xóa chéo, nhưng lan can thang khác có thể bị thay nhầm: BUG-02 |
| Mất dữ liệu khi sửa | Có: BUG-03, BUG-04, BUG-11, BUG-12 |
| Hình nhân đôi sau nhiều lần cập nhật | Không, sau 30 lần thử. Có, nếu lan can bị đổi tên: BUG-01 |
| Undo, Redo không chính xác | Mã gói đúng một thao tác. Kết quả thật CHƯA XÁC MINH |
| Đổi thông số nhiều lần | Hình đúng sau 10 lần, còn definition thừa: BUG-23 |
| Đóng và mở lại file | Thuộc tính đủ cho lan can, phụ thuộc thư viện ngoài file: BUG-03. File thật CHƯA XÁC MINH |

Cách tái hiện từng lỗi ở `BUG_REPORT.md`, mục 2 đến 5.

## 5. Hệ thống cầu thang sắt hiện tại

Ba kiểu, khai trong một bảng thông số (`frame.rb:22-29`):

| Kiểu | Xương dọc | Bậc mặc định | Dày tối đa |
|---|---|---|---|
| Sắt hộp bậc gỗ | Hai hộp 50x100 | Tấm gỗ 40 mm | 80 mm |
| Sắt hộp bậc thép lá | Hai hộp 50x100 | Tấm thép 5 mm | 12 mm |
| Thép hình | Hai chữ I 120x64 | Tấm gỗ 40 mm | 80 mm |

1. **Xương thang:** luôn hai xương dưới bậc, lùi mép 100 mm, không nhập được. Hộp dựng thành khối đặc, không lưu chiều dày thành ống.
2. **Bậc:** một tấm phẳng có mũi, dựng bằng `floating_tread` (`main.rb:389-405`).
3. **Chiếu nghỉ:** cùng tấm với bậc, không khung. Khoảng hở tới xương 173,6 mm ở thang thử (BUG-07).
4. **Liên kết:** chưa có. Đà 40x40 và trụ 40x40 chỉ cắm vào xương 10 mm (`frame.rb:97-119`).
5. **Lan can:** dùng chung với thang bê tông, đầy đủ và sửa được.
6. **Cơ chế dựng:** xương quét tiết diện theo đường mũi bậc hạ xuống (`frame.rb:77-96`).
7. **Sửa sau khi tạo:** chưa có cho thân thang.

"Bậc rời" không phải thang sắt: chỉ là các tấm bậc, không khung và không liên kết.

## 6. Danh sách tính năng cầu thang sắt

Trạng thái: **Đang có** là dùng được như hiện nay; **Cần nâng cấp** là có một phần; **Chưa có** là không thấy trong mã.

### A. Kết cấu xương

| Tính năng | Trạng thái | Hiện nay | Làm ở |
|---|---|---|---|
| Hai xương hộp hai bên | Cần nâng cấp | Có, dưới bậc, chỉ 50x100 | GĐ3 |
| Một xương giữa | Chưa có | | GĐ3 |
| Hai xương lệch, một xương lệch bên | Chưa có | Khoảng lùi cố định 100 mm | GĐ3 |
| Xương ziczac, răng cưa, bản gấp khúc | Chưa có cho thép | `Mesh.zigzag` có cho bê tông, tính kín với bản 3 đến 12 mm (GIẢ LẬP) | GĐ3 |
| Xương console | Chưa có | | GĐ6 |
| Dầm hộp | Cần nâng cấp | Một cỡ 50x100 | GĐ3 |
| Dầm chữ I | Cần nâng cấp | Một cỡ 120x64 | GĐ3 |
| Dầm chữ U, chữ H | Chưa có | | GĐ3 |

### B. Cấu tạo bậc

| Tính năng | Trạng thái | Hiện nay | Làm ở |
|---|---|---|---|
| Bậc gỗ | Cần nâng cấp | Tấm phẳng một màu | GĐ3 |
| Bậc thép tấm | Cần nâng cấp | Tấm phẳng, không gấp mép | GĐ3 |
| Bậc thép gân | Chưa có | | GĐ3 |
| Bậc kết hợp gỗ và thép | Chưa có | Chỉ có bậc gỗ đặt trên khung thép | GĐ3 |
| Bậc đá, vật liệu hoàn thiện | Chưa có cho thang sắt | Đá và vữa chỉ cho thang bê tông; thang sắt bị ép về 0 (`main.rb:416`) | GĐ3 |

### C. Chiếu nghỉ

| Tính năng | Trạng thái | Hiện nay | Làm ở |
|---|---|---|---|
| Chiếu nghỉ thép | Cần nâng cấp | Một tấm như bậc thường | GĐ4 |
| Khung đỡ chiếu nghỉ | Chưa có | | GĐ4 |
| Dầm phụ | Chưa có | | GĐ4 |
| Liên kết với xương thang | Chưa có | | GĐ4 |

### D. Hình dạng cầu thang

Hình dạng đến từ mặt bằng người dùng vẽ, không nhập bằng thông số.

| Tính năng | Trạng thái | Hiện nay | Làm ở |
|---|---|---|---|
| Thang thẳng | Đang có | | GĐ3 thêm kiểu mới |
| Thang chữ L, chữ U | Cần nâng cấp | Dựng được, chiếu nghỉ thiếu khung | GĐ4 |
| Thang cong | Cần nâng cấp | Dựng được nếu vẽ sẵn từng bậc (GIẢ LẬP, 12 bậc) | GĐ5 |
| Thang xẻ quạt | Cần nâng cấp | Dựng được, trụ đỡ lệch xương ở góc trong | GĐ5 |
| Thang xoắn | Cần nâng cấp | Dưới một vòng dựng được với hai xương biên; không có cột giữa | GĐ7 |

### E. Liên kết

| Tính năng | Trạng thái | Làm ở |
|---|---|---|
| Bản mã, tai liên kết | Chưa có | GĐ3 bản tối thiểu, GĐ6 đầy đủ |
| Bu lông, mối hàn, gối đỡ | Chưa có | GĐ6 |
| Liên kết console | Chưa có | GĐ6 |

## 7. Tương thích SketchUp 2022 đến 2026

Bảng này chỉ nói điều mã và tài liệu cho thấy. Chạy thật ở mọi phiên bản: **CHƯA XÁC MINH**.

| Phiên bản | Ruby | Điểm ảnh hưởng tới plugin |
|---|---|---|
| 2022 | 2.7.2, suy từ ghi chú phát hành API, khớp diễn đàn | Nạp lại mẫu cùng đường dẫn trả về mẫu cũ (BUG-09) |
| 2023 | 2.7.7, chỉ theo diễn đàn SketchUp | Lỗi nạp lại mẫu đã được sửa trong API |
| 2024 | 3.2.2 | Phần tính toán chạy được trên Ruby 3.2.6 (GIẢ LẬP), không thay cho 3.2.2 |
| 2025 | 3.2.2, suy từ ghi chú phát hành API | Tọa độ màn hình đổi sang điểm ảnh logic. Bốn công cụ chuột cần thử trên màn hình phóng to |
| 2026 | 3.2.2, suy từ ghi chú phát hành API | Bản 2026.0 trên Windows có lỗi `onKeyDown` không nhận phím Enter, sửa ở 2026.1. Plugin dùng `onReturn` để dựng, có bị ảnh hưởng không: CHƯA XÁC MINH. `Group#manifold?` bị đánh dấu lỗi thời từ 2026.2 |

Điểm chung:

- Mẫu `.skp` lưu ở bản mới có thể không mở được ở bản cũ (BUG-22).
- Gói không có chữ ký số. Người dùng đặt chính sách nạp extension chặt có thể không nạp được: CHƯA XÁC MINH.
- Kiểm Solid bằng `ComponentDefinition#manifold?` chỉ có từ 2026.2. Bản cũ hơn phải dùng `Group#manifold?`.

## 8. Đề xuất ưu tiên

1. Chụp chuẩn bản gốc trong SketchUp thật, là bước đầu của GĐ1.
2. GĐ1: ngăn ghi sai dữ liệu, thêm ID và hồ sơ thông số.
3. Đầu GĐ2: sửa bốn lỗi xóa nhầm, áp nhầm và mất mẫu.
4. GĐ2: sửa được thân thang, có phục hồi khi lỗi.
5. Từ GĐ3: thêm kiểu thang mới.

## 9. Điểm đã được duyệt ngày 28/12/2026

Nguyên văn ở `DEVELOPMENT_ROADMAP.md` mục 1.

| Điểm | Quyết định |
|---|---|
| Sửa lỗi trong file lan can (BUG-01, 02, 03, 05, 06, 11, 12) | Cho sửa ở GĐ2, chỉ nhận diện, quyền sở hữu, xóa, cập nhật và thông báo. BUG-09 vượt giới hạn này nên chờ duyệt riêng |
| Ba kiểu sắt cũ: chiếu nghỉ hở và trụ lệch | Giữ nguyên hình và cách dựng, chỉ tránh lỗi ở kiểu mới |
| Dầm thép hộp hai bên cần liên kết, nhưng liên kết đầy đủ ở GĐ6 | Làm bản mã và tai đỡ tối thiểu ngay ở GĐ3 |
| Console nằm trong nhóm xương, nhưng cần liên kết tường | Đưa vào GĐ6, sau khi có liên kết tường |

## 10. Đối chiếu tiêu chí nghiệm thu GĐ0

| Tiêu chí | Kết quả | Ở đâu |
|---|---|---|
| Đọc và kiểm toàn bộ mã | Đạt | Mục 2, `SOURCE_INVENTORY.md` |
| Xác định cấu trúc plugin | Đạt | `SOURCE_INVENTORY.md`, `MODULE_DEPENDENCY.md` |
| Xác định luồng tạo và sửa | Đạt | Mục 3, `ARCHITECTURE.md` |
| Xác định rủi ro làm hỏng dữ liệu | Đạt về mã; hành vi trong SketchUp CHƯA XÁC MINH | `BUG_REPORT.md` |
| Phân biệt chức năng có và chưa có | Đạt | Mục 5, mục 6 |
| Thiết kế kiến trúc mở rộng | Đạt | `ARCHITECTURE.md` |
| Kế hoạch triển khai và kiểm thử | Đạt | `DEVELOPMENT_ROADMAP.md`, `REGRESSION_TEST_PLAN.md` |
| Bàn giao đủ tài liệu | Đạt, đủ 8 file | Thư mục này |

Quyền nghiệm thu thuộc về bạn. Chưa có việc nào của GĐ1 được bắt đầu.

## 11. Nguồn tài liệu

- https://ruby.sketchup.com/file.ReleaseNotes.html
- https://ruby.sketchup.com/Sketchup/Model.html
- https://ruby.sketchup.com/Sketchup/DefinitionList.html
- https://ruby.sketchup.com/Sketchup/ComponentDefinition.html
- https://ruby.sketchup.com/Sketchup/Group.html
- https://ruby.sketchup.com/Sketchup/Entity.html
- https://forums.sketchup.com/t/ruby-version/218319
