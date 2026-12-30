# Lệnh 1, lần hai, trên SketchUp 2022 thật

Ngày 29/12/2026. Công cụ: LQD BASE 1.3.1, commit `c8d5b7767425504bf6889e5770835e92690ae86f`. SketchUp 22.0.316, Ruby 2.7.2, Windows 10.

## Kết luận

**KHÔNG ĐẠT.** Công cụ dừng sau khi gõ `DONG`, trước khi đóng model. Chưa đo lần nào trong 80 lần. Công cụ không đóng model nào. Chưa chụp BASE, chưa nghiệm thu GĐ1.

## Đã đạt trên máy thật

- Phép kiểm model trống: 0 dữ liệu, 0 mục không đọc được.
- `AttributeDictionary#attribute_dictionaries` chạy được.
- Hộp cảnh báo hiện đủ. Bảy giá trị GeoReference khớp template gốc (`anh2_canh_bao_da_che.jpg`).
- Ba mốc layer, style, entities ổn định khi đọc lại: `equal?` là true.

## Nguyên nhân

Thông báo là "Model đang mở đã đổi trong lúc hỏi xác nhận" (`anh3_ket_qua.jpg`). Model không đổi. Đọc lại ngay và sau 3 giây đều cho cùng kết quả: không mục nào đổi, một mục không đọc được là `don_vi: danh sách rỗng` (`soi_lech.json`).

`model.options` có 5 nhóm (`soi_don_vi.json`): UnitsOptions 14 mục, PageOptions 2, SlideshowOptions 2, PrintOptions 15, **NamedOptions 0**.

`ma/trang_thai.rb` dòng 70 coi danh sách rỗng là không đọc được, nên `khop?` luôn trả false. Lỗi có từ `a6f5afb`. Giả lập không bắt được vì model giả lập không có nhóm rỗng.

## Đề xuất, chưa sửa mã

1. `ma/trang_thai.rb`, chỉ mục `don_vi`: chấp nhận nhóm rỗng khi `each_pair` chạy không lỗi và `size` trả về đúng 0. Ghi nhóm đó là rỗng để vẫn phát hiện nếu sau này có thêm mục. UnitsOptions rỗng vẫn là không đọc được. RenderingOptions và ShadowInfo giữ quy tắc cũ. File này trước đây ngoài phạm vi, nên cần duyệt.
2. `ma/model_dau.rb`: thông báo phân biệt "đã đổi" với "không đọc được", và nêu tên mục.
3. `ma/model_dau.rb`: nhãn ô gõ bị SketchUp cắt, mất chữ "lưu" ở cuối (`anh2b_go_DONG.jpg`). Rút ngắn nhãn.
4. Giả lập có đủ 5 nhóm tùy chọn như máy thật, thêm bài thử, chạy lại toàn bộ hồi quy.

## Liên quan tới bước 2

- Model **mới** từ template gốc chỉ có `temp` và `GeoReference`, không có `GSU_ContributorsInfo`. Khi **mở** bản chép của chính template đó thì có. Vì vậy chữ ký trước khi lưu và sau khi mở lại nhiều khả năng khác nhau, SIG-01 có thể hỏng ở mọi ca. Đây là suy luận, cần phép thử `save_copy` riêng.
- Chữ ký đọc từ điển cấp model ở `ma/chu_ky.rb` dòng 20 (`thuoc_tinh_model`), không phải ở `ma/model_dau.rb`.
- Khi bật đủ plugin, SketchUp hỏi lưu một model mới từ template Architectural dù không ai vẽ. Khi chỉ còn LQD_Stair, model mới từ template Plan View có `modified?` là false. Hai lần dùng hai template khác nhau, nên chưa kết luận chắc do plugin.

## Khác với quy trình đã duyệt

- Chủ máy cho phép Claude thao tác thay. Claude tự gõ `DONG` sau khi đối chiếu bảy giá trị, trên model Claude vừa tạo và chưa vẽ gì. Điều này khác điều kiện "không để Claude tự xác nhận".
- Không đổi tên thư mục Plugins. Thay vào đó tắt 63 extension bằng `SketchupExtension#uncheck`, chỉ giữ LQD_Stair, rồi khởi động lại. File `.rb` rời trong Plugins vẫn được nạp. Một file của Fredo6 bật hộp thoại, đã đóng trước khi chạy lệnh 1.
- Template trong giao diện tên là **Plan View (Millimeters)**, file `Temp03b - AEC.skp`. "Construction Documentation" là tên style bên trong; hướng dẫn trong `c8d5b77` ghi sai tên này.
- Sau khi lệnh 1 dừng, có chạy ba script chỉ đọc. Không chạy lại lệnh 1.

## Khôi phục

Template cũ và cả 64 extension đã trở lại, kiểm bằng số liệu sau khi khởi động lại SketchUp. Kích thước và ngày sửa của các file template không đổi. So `anh1_template_truoc_da_che.jpg` với `anh4_template_sau_khoi_phuc_da_che.jpg`.

Kết quả đầy đủ có danh sách plugin trên máy, nên không đưa lên repo công khai.
