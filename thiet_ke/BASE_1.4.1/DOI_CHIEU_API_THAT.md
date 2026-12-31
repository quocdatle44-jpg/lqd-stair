# Đối chiếu hành vi API thật với bộ giả lập (S-6)

Nguồn thật: **DÒ2** là `ket_qua_sketchup_that/do_api_lan_2/` (17 bước). **L1** là `ket_qua_sketchup_that/buoc_1_lan_4/` (6 lệnh API). SketchUp 22.0.316, Ruby 2.7.2, Windows.

Bài ghi S là ở `kiem7.rb`, N ở `kiem6.rb`. **Bộ giả lập do Claude viết. Khớp bảng này không có nghĩa là tương đương SketchUp thật**; mỗi hành vi mới đo một hoặc vài lần, với model rất nhỏ.

## A. Đã đo, và bộ giả lập nay làm giống

| # | Hành vi thật | Bằng chứng | Bộ giả lập 1.4.0 | Khác biệt | Nay, và bài xác nhận |
|---|---|---|---|---|---|
| 1 | `model.path` trả dấu `\` dù đưa vào dấu `/` | DÒ2 nhật ký: `<thư mục chạy>\p1.skp` | Trả lại nguyên chuỗi đưa vào | **Có. Che mất lỗi S-1** | Luôn trả `\`: S5-01, S5-03 |
| 2 | `$stdout` là `Sketchup::Console`: `write` gọi được, `puts` là hàm riêng | L1, lỗi hiện ở Ruby Console | Là IO thường, `puts` gọi được | **Có. Che mất lỗi S-2** | S2-01, S6-10 |
| 3 | `save` model trống: `true`, `modified?` false, chỉ đường dẫn đổi, không sự kiện | DÒ2 bước 1, 15; L1 lệnh 1 | Giống | Không | S6-02 |
| 4 | `save` sinh `.skb` 0 byte cạnh tệp | DÒ2, `p1.skb`, `p2.skb` | Giống | Không | S6-02 |
| 5 | `save_copy` khi model chưa lưu: báo lỗi `Model must be saved before copying.` | `buoc_1_lan_3/BAO_CAO.md` | Giống | Không | S6-01, N1-SC-7 |
| 6 | `save_copy`: `true`, đường dẫn model không đổi, không sự kiện, không `.skb` | DÒ2 bước 2, 4, 6; L1 lệnh 2, 3 | Giống | Không | S6-03 |
| 7 | `save_copy` khi đang sửa: thêm `GSU_ContributorsInfo` hai khóa, `modified?` vẫn true | DÒ2 bước 4; L1 lệnh 3, MT-CB | Giống | Không | S6-04, N3 |
| 8 | `save_copy` khi chưa sửa: không thêm từ điển | DÒ2 bước 2; L1 CB-2 | Giống | Không | S6-03 |
| 9 | `close(true)`: `nil`, model mới trống có ngay, `modified?` false, đường dẫn rỗng | DÒ2 bước 8, 11, 14, 16; L1 lệnh 4, 6 | Giống | Không | S6-05 |
| 10 | `close` sinh đúng một `onNewModel`, tới **trước khi** lệnh trả về | DÒ2; L1: sự kiện ở 68,789 ms, lệnh xong ở 68,8 ms | Giống | Không | S6-05 |
| 11 | `open_file`: trả `0`, `modified?` false | DÒ2 bước 9, 10, 12, 13; L1 lệnh 5 | Giống | Không | S6-08 |
| 12 | `open_file` sinh đúng một `onOpenModel` trước khi trả về; không có `onActivateModel` | DÒ2; L1 lệnh 5 | Giống | Không | S6-08 |
| 13 | Mở đè khi tệp khác đang mở, mở lại đúng tệp, mở bản sao: `0`, một sự kiện | DÒ2 bước 10, 12, 13, mỗi kiểu một lần | Giống | Không. Chưa đo trong **một nhịp liền** | N14-MK, N14-BS |
| 14 | Đối tượng `active_model` không đổi khi thay model | DÒ2: `object_id` 520 suốt; L1 `object_id_doi` false | Giống | Không | S6-06, N2-10 |
| 15 | Layer, style, entities: hết khớp sau mỗi lần thay model, còn khớp sau `save`, `save_copy` | DÒ2 điều 6; L1 `moc_cu_con_khop` | Giống | Không | S6-02, 04, 06 |
| 16 | Tệp của model đang mở bị khóa ghi | DÒ2 điều 9 | Giống | Không | S6-09 |
| 17 | Tệp được nhả ngay khi `close` xong, xóa được trong cùng nhịp | L1: tệp nháp `.skp`, `.skb` xóa được ngay sau lệnh 4 (CB-6 đạt) | Giống | Không | S6-07, S1-17 |
| 18 | Tệp mở lại giống hệt lúc `save_copy` | DÒ2 điều 3 | Giống | Không | N1-OPEN, kiem4 nhóm A |
| 19 | Model mới từ template Plan View mang ba từ điển đặt sẵn | DÒ2 bước đầu | Cấu hình META | Không | Mọi bài ở META |
| 20 | Phiên bản 22.0.316 | DÒ2, L1 | 22.0.354 | Có, không ảnh hưởng | S6-11 |

## B. Đã thấy hoặc đã biết, nhưng bộ giả lập CHƯA làm giống

| # | Hành vi thật | Bằng chứng | Bộ giả lập | Rủi ro còn lại |
|---|---|---|---|---|
| 21 | `Sketchup.temp_dir` trả tên ngắn kiểu 8.3 (có `~`), dấu `/` | Đo chỉ đọc sau L1 | Thư mục `/tmp` thường | `chuan_path` không đổi tên ngắn thành tên dài. Ở L1, `model.path` giữ đúng dạng của đường dẫn đưa vào (`path_dung` đúng), nên hai phía khớp. SketchUp trả tên dài ở lệnh khác thì công cụ **dừng**, không xóa nhầm. Mới thấy ở `save`, `save_copy`, `open_file` |
| 22 | Lỗi ném ra trong timer: SketchUp in ra Console rồi chạy tiếp | L1 | Lỗi văng ra ngoài hàng đợi, bài thử thấy ngay | Giả lập nghiêm hơn. Không dựa vào việc này |
| 23 | Hộp thoại chặn luồng, nhưng timer cũ có thể được gọi lại | Tài liệu, chưa đo | Có bài riêng cho gọi lại (E3), không tự động | Như 1.4.0 |
| 24 | Thời gian: `close`, `open_file` 65 đến 87 ms; `save_copy` 7 đến 16 ms | DÒ2, L1 | Gần như tức thì | Tổng thời gian lệnh 1 chưa đo |
| 25 | Diệt virus hoặc dịch vụ khác giữ tệp vừa đóng | Chưa thấy | Gài được: S3-03, S3-09 | Thử xóa lại 5 lần, và lần cuối phiên. Vẫn còn thì KHÔNG ĐẠT |
| 26 | Lỗi khi dọn tệp ngoài `Errno::EACCES` | Chưa đo | Gài `EACCES`, xóa im lặng không thành, `IOError` | Mọi `SystemCallError` đều được ghi loại; lỗi khác thành KHÔNG XÁC ĐỊNH |
| 27 | Windows: `File.exist?`, `File.directory?` trả false khi thiếu quyền; `File.lstat` nêu loại lỗi | Tài liệu Ruby, chưa đo trên máy thật | Gài cả ba hàm cùng lúc: S3-23, 24, 40, 41; S4-11 đến S4-14 | Công cụ chỉ tin `Errno::ENOENT`. Windows trả lỗi khác thì dừng, không kết luận sạch |
| 28 | Windows có thể báo thiếu quyền trong lúc chờ xóa hẳn một tệp | Tài liệu, chưa đo | Gài: S3-42 | Hỏi lại tối đa 5 lần trong khoảng 1 giây; vẫn không rõ thì KHÔNG XÁC ĐỊNH |
| 29 | Interrupt trong timer của SketchUp, và hộp thoại ngay sau đó | Chưa đo | Interrupt văng ra khỏi hàng đợi: S3-15, S3-25 | Chưa biết SketchUp thật xử lý Interrupt được ném lại ra sao. Bằng chứng và hộp thoại đã xong trước lúc đó |

## C. Chưa có số đo thật nào

- 79 lần thay model còn lại, 16 lần để yên, chu trình đầy đủ của lệnh 1.
- C-1 (gọi liền nhau trong một nhịp) mới có 6 lệnh. C-12 (mở đè trong một nhịp) chưa có. C-2 đến C-11: như `thiet_ke/BASE_1.4.0/`, mục 11.
- `CuaRa.console` bằng `write` chưa chạy trong SketchUp thật; mới biết `$stdout.respond_to?(:write)` là true.
- `File.lstat`, `File.rename` và trình tự chốt mới chưa chạy trong SketchUp thật.
- Mọi hành vi với model lớn, component, vật liệu, plugin LQD_Stair đang dựng thang.

## D. Đối chứng: bộ giả lập mới có bắt được lỗi cũ không

| Mã | Bộ giả lập | Lệnh 1 |
|---|---|---|
| 1.4.0 | cũ | 80/80, đạt. **Che mất lỗi** |
| 1.4.0 | mới | Hỏng, kèm lỗi `private method 'puts'` như ở Ruby Console thật |
| 1.4.1 bỏ S-1 | mới | Dừng ở MT-TM-01, 0/80, 20/36, 6 lệnh API: đúng số của máy thật (S1-16) |
| 1.4.1 | mới | 80/80, 36/36, 252 lệnh |
