# Giới hạn chưa xác minh được

Mọi mục dưới đây: **CHỜ SKETCHUP 2022 THẬT**. Bài thử giả lập không trả lời được, vì phần giả lập do chính mình viết theo tài liệu.

| # | Điều chưa biết | Nếu thực tế khác dự kiến thì sao |
|---|---|---|
| 1 | SketchUp có chặn thao tác của người dùng trong lúc một nhịp Ruby đang chạy không. Chỉ có ý kiến trên diễn đàn, không có tài liệu | Danh tính vẫn được kiểm ở các bước trong nhịp và trước khi đóng. Nhưng plugin gốc có thể đang vẽ khi model bị thay giữa chừng: xem mục 2 |
| 2 | Hộp thoại của plugin khác bật lên **trong lúc LQD_Stair đang dựng thang** | Công cụ kiểm trước và sau khi dựng, không kiểm được từng lệnh bên trong plugin. Model lạ sẽ không bị đóng hay lưu, nhưng có thể bị vẽ thêm vào. Nên tắt plugin khác trước khi chụp |
| 3 | `Layer`, `Style`, `Entities` cũ có hết hiệu lực khi model đóng không, và đọc lại có ra cùng đối tượng Ruby không | Kiểm môi trường đo 80 lần. Không loại nào đạt thì từ chối chụp |
| 4 | Sự kiện mở, tạo model có đến ngay trong lệnh gọi không | Đến trễ hoặc không đến thì từ chối chụp |
| 5 | 80 lần đo đạt không có nghĩa lần thứ 81 cũng đạt | Sau mỗi lần đóng, mốc cũ được kiểm lại. Còn hiệu lực thì dừng |
| 6 | `close(true)` có đưa về model mới, đường dẫn trống, chưa sửa không, nhất là khi dùng template riêng | Không đúng thì dừng ngay ở kiểm môi trường, chưa chụp gì |
| 7 | SketchUp có tự đổi camera, style, kiểu hiển thị của model mới sau khi nhịp kết thúc không | Công cụ sẽ dừng nhầm vì tưởng có người đổi. Không mất gì, nhưng không chụp được; cần gửi lại nguyên văn thông báo |
| 8 | Thay đổi nào bật `modified?`, thay đổi nào không | Công cụ không dựa riêng vào cờ này; bài S6 thử cả khi cờ vẫn `false` |
| 9 | Đọc trạng thái có làm bật `modified?` không | Bật thì dừng hoặc ca đó không đạt SIG-01 |
| 10 | Windows nhả file SKP nhanh tới đâu sau khi đóng | Thử xóa 5 lần. Còn thì ghi tên file và báo CHƯA dọn sạch |
| 11 | Tình huống "mở lại đúng file cũ" được đo theo cách đóng rồi mở lại. Mở lại file **đang mở** không được đo, vì SketchUp có thể hiện hộp thoại | Trong lúc chụp, công cụ không bao giờ mở file đang mở |
| 12 | SketchUp có giữ phép dời 0,02 mm sau khi lưu và mở lại không | Không giữ thì SIG-02 ghi CHƯA ĐỦ BẰNG CHỨNG. Ngưỡng 0,01 mm giữ nguyên |
| 13 | Thời gian chạy thật. Kiểm môi trường mở file thử 140 lần | Chưa có số đo. Xem thời gian ở bước 1 và 2 trước khi chạy đủ 96 |
| 14 | Model **mới tạo** từ template gốc, khi V-Ray và plugin khác đang bật, có bị ghi thêm thuộc tính không. Mới thử mở một bản chép template gốc: 5 giây sau chưa bị ghi gì | Công cụ từ chối hoặc dừng, và nêu tên từ điển. Không mất gì |
| 15 | Đọc trạng thái có tự sửa model đang mở không | Được so lại sau khi hỏi xác nhận; khác là dừng trước khi can thiệp |
| 16 | Model mới từ template Plan View (Millimeters) (file `Temp03b - AEC.skp`; "Construction Documentation" là tên style bên trong, không phải tên template) có đạt đủ 12 mục không | Mới biết qua nội dung file template và một bản chép mở trên máy thật; chưa thử với model mới |
| 17 | `AttributeDictionary#attribute_dictionaries` có chạy như tài liệu trên SketchUp 2022 không. Dùng để tìm từ điển con | Báo lỗi thì tính là không đọc được, công cụ từ chối |
| 18 | `save_copy` có đổi `GSU_ContributorsInfo` (người sửa cuối) hay `GeoReference` không. Chữ ký BASE có đọc từ điển ở cấp model | Đổi thì SIG-01 không đạt ở bước 2. Chữ ký BASE không được sửa trong lần này |
| 19 | Bản SketchUp 2022 khác, hoặc template tiếng khác, có đặt sẵn khóa khác không | Công cụ từ chối và nêu khóa thừa hoặc thiếu |

**Không kiểm được khi xét model trống:** hệ phân loại (classification) đã nạp, hình watermark trong style. Camera, đơn vị, kiểu hiển thị, bóng đổ, tên, mô tả luôn có giá trị nên không biết ai đặt; hộp xác nhận nói rõ là sẽ mất.

**Không so được bằng API:** hình watermark của style, cỡ cửa sổ SketchUp.
