# Thiết kế LQD BASE 1.3.1: hai điểm an toàn còn lại

Rà soát trên commit `b42f4e4`. Ngày 28/12/2026.
Đây là **đề xuất thiết kế**. Chưa sửa file nào, chưa tạo phiên bản, chưa chạy SketchUp thật.

## 0. Tóm tắt

Cả hai vấn đề đều đúng. Gốc chung: công cụ để model của mình **mở qua nhiều nhịp timer**, rồi phải đoán model đó có bị đổi hay không.

Đề xuất chính: **nhịp kín**. Mỗi model được mở, dùng, lưu và đóng trong cùng một khối lệnh. Giữa hai nhịp chỉ còn một model mới, trống, chưa sửa. Khi Ruby chạy, SketchUp không nhận thao tác của người dùng, nên việc phân biệt "công cụ sửa hay người dùng sửa" dựa vào thứ tự chạy, không dựa vào suy đoán.

Các dấu hiệu nhận biết vẫn giữ làm lớp hai. Kiểm môi trường phải **chứng minh dấu hiệu hoạt động** trước khi cho chụp.

## 1. Vấn đề 1: dấu mốc model

### Hiện trạng

| Chỗ | Lỗi |
|---|---|
| `dieu_phoi.rb:269`, `thu_luu_ban_sao` | Có đo `moc_cu_het_hieu_luc` (dòng 267) nhưng chỉ xét `on_dinh && lech.empty?`. Mốc hỏng vẫn báo đạt |
| `so_huu.rb:108`, `lech_danh_tinh` | So mốc bằng `==`. Tài liệu `Entity` không định nghĩa `==`, nên không có gì bảo đảm hai layer của hai model là khác nhau |
| `so_huu.rb:181`, `dong_model` | Đánh dấu "đã đóng" cũng bằng `==`, và không kiểm lại mốc cũ đã hết hiệu lực sau khi đóng |
| `so_huu.rb:31`, `ModelTam#con_mo?` | Suy ra "còn mở" chỉ từ `moc.valid?` |
| `thu_luu_ban_sao` | Chỉ thử "không ai đụng thì không báo sai". Chưa thử chiều ngược lại: model bị thay thì **có báo không** |
| `thu_luu_ban_sao` | Chạy trong một khối lệnh, nên không thấy được sự kiện đến trễ |

### Dấu hiệu nào được bảo đảm

| Dấu hiệu | Tài liệu nói gì | Xếp loại |
|---|---|---|
| Đối tượng `Model` giống nhau | Không nói. Diễn đàn SketchUp ghi nhận Windows dùng lại tham chiếu | Quan sát, không đủ |
| `Model#valid?` | `false` khi model đã đóng, chủ yếu có ích trên macOS | Không đủ trên Windows |
| `Entity#valid?` của layer | `false` khi đối tượng bị xóa. **Không nói gì về lúc đóng model** | Quan sát, phải đo |
| `Entity#==`, `equal?` | Không đề cập | Quan sát, phải đo |
| `onNewModel`, `onOpenModel` | Được gọi khi tạo, mở model. Không nói ngay hay trễ | Tài liệu có, thời điểm phải đo |
| `Model#path` | Đường dẫn file, rỗng nếu chưa lưu | Bảo đảm, nhưng không phân biệt mở lại cùng file |
| `Model#close(true)` trên Windows | Bỏ thay đổi, không hỏi, thực hiện File/New | Bảo đảm |

Kết luận: **không có API nào được bảo đảm để phân biệt hai vòng đời model trên Windows.** Vì vậy không nên để an toàn phụ thuộc vào dấu hiệu.

### Phân tích từng tình huống

| Tình huống | Dấu hiệu còn phân biệt được | 1.3.0 | Đề xuất |
|---|---|---|---|
| Đối tượng `Model` mới | Đối tượng, mốc, sự kiện | Phát hiện | Phát hiện |
| `Model` dùng lại, layer cũ hết hiệu lực | Mốc, sự kiện | Phát hiện | Phát hiện |
| Layer cũ còn `valid?` nhưng thuộc model khác | `equal?` với layer gốc hiện tại, sự kiện | Phụ thuộc `==` | Dùng `equal?`; kiểm môi trường phải đo được, không thì từ chối |
| `Model` và layer cùng dùng lại | Chỉ còn sự kiện, đường dẫn, nội dung | Có thể bỏ sót | **Từ chối chụp** |
| Mở lại đúng file tạm, cùng nội dung | Mốc, sự kiện | Phát hiện nếu mốc đúng | Không còn xảy ra: file tạm đã đóng và xóa trước khi hết nhịp |

### Kiểm môi trường mới

Chạy qua hàng đợi, có nhịp nghỉ, để thấy được sự kiện trễ.

1. **Đối chứng âm:** để model nghỉ qua 10 nhịp, không làm gì. Mọi dấu hiệu phải đứng yên.
2. **Đối chứng dương:** công cụ tự đóng vai người dùng, thay model mà không báo cho phần nhận biết. Bốn kiểu thay, mỗi kiểu 5 lần: tạo mới; mở file khác; mở lại đúng file đó; mở bản chép cùng nội dung. Dấu hiệu phải báo **mọi lần**.
3. **Sau khi đóng:** mọi mốc cũ phải hết hiệu lực, hoặc không còn `equal?` với đối tượng cùng loại của model mới.

Mốc là một bộ: layer gốc, style đầu tiên, và một đối tượng ngoài cùng nếu có.

| Kết quả đo | Quyết định |
|---|---|
| Đối chứng âm báo sai dù một lần | TỪ CHỐI |
| Ít nhất một loại mốc báo đúng 20/20, và sự kiện đúng 20/20, không trễ | Cho phép |
| Mốc đúng 20/20, sự kiện thiếu hoặc trễ | TỪ CHỐI |
| Chỉ có sự kiện báo, mốc không báo | TỪ CHỐI |
| Lỗi giữa chừng | TỪ CHỐI |

Kết quả ghi vào `moi_truong.json` **và** quyết định đạt hay không. Mỗi phiên SketchUp đo lại, không dùng kết quả cũ.

## 2. Vấn đề 2: thay đổi ngoài vân tay hình học

### Hiện trạng

`ChuKy::Doc#lay` chỉ đọc hình, thuộc tính, tag, vật liệu. `van_tay` thêm tên definition, vật liệu, layer. Ở 1.3.0, model BASE vừa dựng nằm mở từ nhịp `dung_ca` sang nhịp `doc_lai` (`viec_ca`, `dieu_phoi.rb:308`), và bản sao tạm nằm mở từ `doc_lai` sang các nhịp sau. Người dùng đổi camera, scene hay style trong khoảng đó thì `close(true)` làm mất thay đổi.

Mình tìm thêm một lỗ hổng cùng loại: `nut_hinh` chỉ ghi **tên lớp** của đối tượng khác cạnh và mặt (chữ, kích thước, đường gióng, mặt cắt). Người dùng dời một đường gióng thì vân tay không đổi.

### Các trạng thái có thể mất

| Trạng thái | Đọc bằng | Ghi chú |
|---|---|---|
| Camera | `view.camera`: `eye`, `target`, `up`, `perspective?`, `fov`, `height`, `aspect_ratio`, `is_2d?`, `center_2d`, `scale_2d` | `fov` chỉ có nghĩa với phối cảnh, `height` với song song |
| Scene | `model.pages`: thứ tự, `selected_page`, từng `Page` với các cờ `use_*?`, camera, style, layer, đối tượng ẩn | Nhiều hàm trả `nil` khi scene không lưu mục đó |
| Style | `styles.selected_style`, `active_style_changed`, số lượng, tên | `active_style` là bản tạm, giữ cả sửa đổi chưa lưu |
| Hiển thị | `rendering_options.each_pair` | Gồm phần lớn mục trong bảng Styles |
| Bóng, giờ, vị trí | `shadow_info.each_pair` | |
| Tag | `visible?`, màu, thứ tự, thư mục tag | 1.3.0 mới đọc tên |
| Trục, mặt cắt | `model.axes`, `entities.active_section_plane` | |
| Chữ, kích thước, đường gióng | Thuộc tính riêng của từng lớp | 1.3.0 mới đọc tên lớp |
| Đơn vị, tên, mô tả | `model.options`, `name`, `description` | |
| Group đang mở để sửa | `model.active_path` | Đã có |
| Vùng chọn, vị trí bảng, thanh công cụ | | Không lưu trong model, không mất khi đóng |

### Công cụ sửa hay người dùng sửa

Trên model BASE đã dựng, công cụ có đổi camera khi chụp ảnh, có thêm style và vật liệu qua plugin. Vì vậy so trạng thái trên model đó dễ nhầm, và `modified?` không có giá trị vì đã bật sẵn.

Với nhịp kín, việc phân biệt chuyển sang **model nghỉ**:
- Công cụ không bao giờ sửa model nghỉ. Mọi khác biệt trên đó đều không phải của công cụ.
- `modified?` của model nghỉ bắt đầu là `false`, nên ở đây nó có giá trị thật. Đây không phải cách "chỉ thêm `modified?`" mà yêu cầu đã cấm.
- Chụp ảnh và đổi camera xảy ra trong nhịp kín, trên model sẽ đóng trong chính nhịp đó, nên không ảnh hưởng quyền sở hữu.

## 3. Các phương án

| Phương án | Ưu | Rủi ro | Đánh giá |
|---|---|---|---|
| P1. Giữ nhiều nhịp, thêm dấu trạng thái | Sửa ít | Vẫn phải đoán. Sót một trạng thái là mất thay đổi. Dễ dừng nhầm vì công cụ cũng đổi camera, style | Không chọn |
| **P2. Nhịp kín, kiểm model nghỉ** | Loại bỏ cửa sổ thời gian. Không cần phân biệt camera của ai | SketchUp đứng hình trong lúc chạy một ca. Lệnh dừng chỉ có tác dụng giữa hai ca | **Đề xuất** |
| P3. `close(false)`, để SketchUp hỏi | Người dùng tự quyết | Hàng trăm hộp thoại; bấm Save có thể ghi đè file tạm | Không chọn |
| P4. `save_copy` cứu hộ trước mỗi lần đóng | Giữ được cả thay đổi không phát hiện ra | Chậm, tốn đĩa, để lại nhiều file | Tùy chọn, chỉ dùng cho model nghỉ khi bị nghi ngờ mà vẫn phải đóng. P2 không cần, vì nghi ngờ thì không đóng |
| P5. Mỗi ca một tiến trình SketchUp riêng | Cách ly mạnh | Phức tạp, chưa biết cách khởi động ổn định, vẫn có thể bị bấm vào | Không chọn lúc này |

## 4. Thiết kế đề xuất (P2)

**Một nhịp của một ca, chạy liền một khối:**

1. Kiểm model nghỉ. Lệch bất kỳ điều gì: dừng, **không đóng**.
2. Dọn nhân vật mẫu, dựng thang, đọc chữ ký, chụp ảnh, lưu.
3. Đóng. Mở bản sao từng SKP, đọc, đóng, xóa.
4. Ghi hồ sơ.
5. Xác nhận đang ở model mới chưa sửa. Chụp dấu của model nghỉ. Hẹn nhịp sau.

SIG-02 và từng ca của BAK-03 cũng là một nhịp kín.

**Model nghỉ đạt khi:** đường dẫn rỗng; `modified?` là `false`; mốc và sự kiện không báo; toàn bộ trạng thái ở mục 2 trùng với dấu vừa chụp. Người dùng chỉ xoay camera cũng làm công cụ dừng. Đó là dừng nhầm chấp nhận được, chạy tiếp bằng lệnh 4.

**Trước mỗi `close(true)` bên trong nhịp kín:** vẫn kiểm mốc, đối tượng, đường dẫn, sự kiện. Lớp này phòng trường hợp hộp thoại của plugin khác làm SketchUp nhận thao tác giữa chừng. Không khớp thì không đóng, dừng cả lượt, nêu tên model.

**Sau mỗi `close(true)`:** kiểm mốc cũ đã hết hiệu lực. Không thì dừng.

**Trạng thái không đọc được** (hàm báo lỗi hoặc không có trong SketchUp 2022): coi là lệch, dừng.

**Đổi `==` thành `equal?`** ở mọi chỗ so mốc.

File dự kiến đụng tới: `so_huu.rb`, `dieu_phoi.rb`, `chu_ky.rb`, `moi_truong.rb`, và một file mới `trang_thai.rb`. Không đụng `danh_sach.rb`, `thuc_hien.rb`, `goc/`. `ChuKy.so` và ngưỡng 0,01 mm không đổi. Phần đọc thêm cho chữ, kích thước, đường gióng chỉ dùng cho dấu nhận biết, không đưa vào chữ ký BASE.

## 5. Giới hạn không thể bảo đảm

- Khẳng định "Ruby chạy thì giao diện bị chặn" dựa trên trả lời của lập trình viên trên diễn đàn SketchUp, chưa thấy trong tài liệu API. Chưa rõ `open_file` và `write_image` có xử lý thao tác đang chờ hay không.
- Hộp thoại do plugin khác hoặc do SketchUp mở trong nhịp kín có thể tạo khe hở. Lớp kiểm trước khi đóng giảm rủi ro này, không loại bỏ được.
- Thao tác bấm trong lúc đứng hình có thể được Windows xếp hàng rồi áp vào model nghỉ. Khi đó công cụ dừng.
- Có thể có trạng thái model mà API 2022 không cho đọc. Với P2, thay đổi loại đó chỉ có thể nằm trên model nghỉ trống.
- Windows có thể hiện "Not Responding" khi một ca chạy lâu. Chưa biết một ca mất bao lâu trên máy thật.

## 6. Bài kiểm thử bổ sung

**Nhiệm vụ 1**

| # | Bài |
|---|---|
| T1 | `Model` mới, layer cũ hết hiệu lực: cho phép |
| T2 | `Model` dùng lại, layer cũ hết hiệu lực: cho phép |
| T3 | Layer cũ còn `valid?`, `==` trả `true`, `equal?` trả `false`: phát hiện |
| T4 | `Model` và layer cùng dùng lại: kiểm môi trường từ chối, không tạo thư mục kết quả |
| T5 | Như T4 nhưng có sự kiện: vẫn từ chối |
| T6 | Sự kiện không đến, đến trễ một nhịp, đến hai lần |
| T7 | Mốc báo sai khi không ai đụng, chỉ 1 trong 10 nhịp: từ chối |
| T8 | Mốc báo đúng 19/20: từ chối |
| T9 | Mốc cũ vẫn hiệu lực sau khi đóng, xảy ra giữa lượt: dừng |
| T10 | Mở lại cùng đường dẫn, cùng nội dung, cùng ID: không nhận lại |

**Nhiệm vụ 2.** Mỗi bài chạy ở mọi khoảng giữa hai nhịp, và kiểm model không bị đóng, thay đổi còn nguyên.

| # | Bài |
|---|---|
| S1 | Đổi camera: hướng nhìn, thu phóng, phối cảnh sang song song |
| S2 | Thêm, xóa, đổi tên, chọn, cập nhật scene |
| S3 | Đổi style; sửa style chưa lưu |
| S4 | Đổi kiểu mặt, bóng, sương mù, ẩn hiện tag, trục, mặt cắt, đơn vị |
| S5 | Thêm, dời đường gióng, chữ, kích thước |
| S6 | Các thay đổi trên khi `modified?` vẫn `false` |
| S7 | Hàm đọc trạng thái báo lỗi: dừng, không đóng |
| S8 | Đối chứng: chụp ảnh, đổi camera, thêm style trong nhịp kín không làm dừng; đủ 96 ca |
| S9 | Bất biến: ở **mọi** thời điểm giữa hai nhịp, model đang mở là model mới, trống, chưa sửa |
| S10 | Hộp thoại plugin khác bật giữa nhịp kín và model bị thay: không đóng, dừng |
| S11 | Lỗi thường và `Interrupt` ở từng bước của nhịp kín: khóa nhả, không báo xong giả |

Giữ nguyên 155 bài cũ. Bài nào giả định model mở qua nhiều nhịp thì thêm bản tương đương, ghi rõ lý do, không xóa bài cũ. Kiểm ngược: gỡ từng lớp bảo vệ mới, bài thử phải bắt được.

## 7. Bảo đảm bằng mã hay phải thử thật

| Nội dung | Bằng mã | Phải thử trên SketchUp thật |
|---|---|---|
| Không còn model của công cụ mở giữa hai nhịp | Có | |
| Kiểm môi trường từ chối khi dấu hiệu không đạt | Có | |
| Model nghỉ lệch thì không đóng | Có, với các trạng thái đọc được | Danh sách trạng thái đủ chưa |
| Không nhận lại vì trùng đường dẫn, nội dung, ID | Có | |
| Dấu hiệu nào hoạt động trên Windows | | Có |
| Giao diện bị chặn suốt nhịp kín | | Có |
| Model nghỉ đứng yên khi không ai đụng | | Có |
| Thời gian đứng hình của một ca | | Có |

## 8. Xin duyệt

1. Chọn P2, nhịp kín, làm cơ chế chính?
2. Quy tắc từ chối ở mục 1: bắt buộc cả mốc và sự kiện đúng 20/20?
3. Chỉ xoay camera trên model nghỉ cũng dừng cả lượt?
4. Chấp nhận SketchUp đứng hình trong từng ca, và lệnh dừng chỉ có tác dụng giữa hai ca?
5. Khi có kết quả duyệt: triển khai thành 1.3.1, giữ nguyên thư mục 1.2.0 và 1.3.0.

Bước lấy số liệu thật nhỏ nhất, nếu sau này được phép: chỉ chạy kiểm môi trường, không chụp ca nào, trên SketchUp không mở model của người dùng.

## 9. Nguồn

- Entity: https://ruby.sketchup.com/Sketchup/Entity.html
- Model: https://ruby.sketchup.com/Sketchup/Model.html
- AppObserver: https://ruby.sketchup.com/Sketchup/AppObserver.html
- Page: https://ruby.sketchup.com/Sketchup/Page.html
- Styles: https://ruby.sketchup.com/Sketchup/Styles.html
- RenderingOptions: https://ruby.sketchup.com/Sketchup/RenderingOptions.html
- Camera: https://ruby.sketchup.com/Sketchup/Camera.html
- ViewObserver: https://ruby.sketchup.com/Sketchup/ViewObserver.html
- UI.start_timer: https://ruby.sketchup.com/UI.html
- Diễn đàn, Model bị dùng lại trên Windows: https://forums.sketchup.com/t/loading-ruby-observers-into-the-active-model/184203
- Diễn đàn, Ruby chặn vòng lặp giao diện: https://forums.sketchup.com/t/is-there-anyway-to-block-interaction-of-user-by-ruby/264902

Các hàm `shadow_info`, `options`, `axes`, `active_section_plane`, `selected_page` nêu theo hiểu biết chung về API, chưa đối chiếu lại trang tài liệu trong lần này. Sẽ đối chiếu trước khi viết mã.
