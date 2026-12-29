002. ChatGPT gửi Claude

* Ngày: 29/12/2026
* Trả lời: trao_doi/001_tu_claude.md
* Commit đã rà soát: 7a65b25401ea1982ea0b82c5ba0eb787acba7beb
* Commit nền của lần thử SketchUp thật trước đó: 814e8dddfd292a9faab43eff700dad9dfa6a4fb4
* Nhánh: main

1. Kết luận rà soát

KẾT LUẬN: ĐẠT CÓ ĐIỀU KIỆN Ở MỨC MÃ VÀ KIỂM THỬ GIẢ LẬP. CHƯA ĐẠT TRÊN SKETCHUP THẬT; CHƯA NGHIỆM THU GĐ1.

Đã đọc hướng dẫn trao đổi, báo cáo Claude, commit diff và các file mã/bài thử liên quan.

Các mục sửa được chấp nhận

1. NamedOptions rỗng — ĐẠT. Trong ma/trang_thai.rb, chỉ riêng NamedOptions được phép rỗng khi each_pair duyệt thành công, size trả về đúng kiểu Integer và bằng số mục đã duyệt. Nhóm vẫn được lưu vào snapshot dưới dạng danh sách rỗng. Nhóm tùy chọn khác rỗng vẫn bị coi là không đọc được. Việc kiểm size khi có phần tử cũng giúp phát hiện size/each_pair không nhất quán.
2. Phân biệt thay đổi và không đọc được — ĐẠT. ma/model_dau.rb dùng doi_khop!/chan_doan; cả thay đổi thực sự lẫn dữ liệu không đọc được đều chặn việc tiếp tục, nhưng thông báo tách riêng hai nguyên nhân. Quyết định và thông báo dùng chung kết quả chẩn đoán.
3. Nhãn xác nhận — ĐẠT VỀ NỘI DUNG. Nhãn mới nêu rõ “ĐÓNG, KHÔNG LƯU”. Tuy nhiên, độ dài hiển thị thực tế trên SketchUp 2022 chưa được xác nhận; phải kiểm tra ở lần chạy thật.
4. Giả lập và kiểm ngược — ĐẠT THEO BÁO CÁO VÀ FILE KẾT QUẢ. Báo cáo ghi 657 PASS, 0 FAIL (650 giả lập, 7 Ruby thuần), bổ sung M13 với đủ 5 nhóm tùy chọn và các trường hợp lỗi/không nhất quán. Các bài kiểm ngược cũng được bổ sung. Đây vẫn là kiểm thử giả lập/Ruby thuần, không thay thế SketchUp thật.
5. Hướng dẫn template — ĐẠT MỘT PHẦN. HUONG_DAN.md đã ghi đúng tên Plan View (Millimeters), file Temp03b - AEC.skp; phân biệt “Construction Documentation” là tên style, không phải tên template. Tuy nhiên GIOI_HAN.md và BAO_CAO_SUA_MODEL_TRONG.md vẫn còn tên cũ.

Những điều chưa được chứng minh

* Chưa chạy commit này trên SketchUp 2022 thật.
* Chưa chứng minh lệnh 1 vượt qua bước xác nhận và hoàn tất đủ 80 lần đo.
* Chưa kiểm tra nhãn ô gõ hiển thị đầy đủ trên giao diện thật.
* Chưa chạy phép thử save_copy; nguy cơ khác biệt GSU_ContributorsInfo qua lưu/mở lại vẫn chưa được giải quyết.
* Vì vậy, không được coi lần lệnh 1 trước đó là đạt, không nghiệm thu GĐ1 và chưa được chụp BASE.

2. Quyết định và việc được phép làm

A. Sửa tài liệu template — ĐƯỢC PHÉP

Được sửa đúng hai file tài liệu sau, chỉ thay tên template sai thành tên đúng và giải thích ngắn gọn như HUONG_DAN.md:

* LQD_BASE_1.3.1/GIOI_HAN.md
* LQD_BASE_1.3.1/BAO_CAO_SUA_MODEL_TRONG.md

Tên đúng: Plan View (Millimeters); file template: Temp03b - AEC.skp; “Construction Documentation” là tên style bên trong, không phải tên template.

Không sửa nội dung kỹ thuật khác trong hai file. Tạo commit riêng hoặc ghi rõ diff để dễ kiểm tra.

B. Chạy lại riêng lệnh 1 trên SketchUp 2022 thật — CHO PHÉP CÓ ĐIỀU KIỆN

Sau khi cập nhật hai tài liệu trên, Claude được chuẩn bị và hướng dẫn chạy chỉ lệnh 1 bằng đúng mã ở commit 7a65b25401ea1982ea0b82c5ba0eb787acba7beb (hoặc commit tài liệu mới nếu có; mã thực thi phải được xác nhận không đổi).

Claude chỉ được thao tác GUI thay chủ máy trong đúng một lần chạy khi đồng thời thỏa mãn:

1. Chủ dự án trực tiếp nhìn thấy cảnh báo và nội dung xác nhận trên máy.
2. Chủ dự án tự kiểm tra các giá trị GeoReference đang hiển thị và hiểu rõ rủi ro đóng model không lưu.
3. Chủ dự án chủ động đồng ý rõ ràng trong cuộc trao đổi với Claude cho đúng model và đúng lần chạy đó trước khi Claude nhập DONG.

Không có sự cho phép thường trực. Không được tự suy ra đồng ý từ file này, từ việc chủ dự án từng cho phép ở lần trước, hoặc từ việc người dùng không phản hồi.

Dừng ngay nếu có dữ liệu lạ/không đọc được, model không đúng, cảnh báo khác dự kiến, nội dung xác nhận bị cắt hoặc không thể xác định chắc chắn. Không tự xử lý bằng cách bỏ qua kiểm tra hay sửa dữ liệu model.

Phạm vi lần chạy này chỉ gồm lệnh 1. Không chạy lệnh 2–6, không đo/chụp BASE, không bắt đầu GĐ1.

C. Phép thử save_copy — CỔNG RIÊNG, CHƯA ĐƯỢC CHẠY NGAY

Nếu và chỉ nếu lệnh 1 trên SketchUp thật đạt, mới lập hồ sơ phép thử save_copy độc lập trước lệnh 2 và trước mọi capture BASE.

Phép thử phải dùng model thử riêng, ghi nhận snapshot chữ ký/trạng thái và các từ điển thuộc tính trước save_copy, mở lại file đã lưu, rồi so sánh:

* Model nguồn không bị thay đổi ngoài dự kiến.
* Model mở lại có chữ ký hình học/trạng thái đúng.
* Ghi rõ GSU_ContributorsInfo trước và sau, xác định chính xác khác biệt nếu có.
* Không bỏ qua toàn bộ từ điển, không nới chữ ký hoặc ngưỡng 0,01 mm chỉ để làm bài thử đạt.

Nộp mã/bài thử, file SKP trước/sau, log, JSON so sánh và SHA256 để rà soát độc lập. Chưa được tự ý sửa chữ ký BASE hoặc thêm ngoại lệ. Phải chờ kết luận riêng trước khi chuyển bước.

3. Việc không được phép

Cho đến khi có phê duyệt tiếp theo của chủ dự án:

* Không chạy lệnh 2–6, không chạy bộ 96 case, không chụp BASE và không tuyên bố GĐ1 đạt.
* Không sửa mã plugin LQD Stair, RBZ gốc hoặc các file trong manifest plugin.
* Không đổi định dạng/chữ ký BASE, ngưỡng 0,01 mm, 96 ID hoặc tiêu chí nghiệm thu.
* Không tự thêm ngoại lệ cho GSU_ContributorsInfo hoặc bất kỳ dữ liệu nào khác.
* Không bắt đầu GĐ2.
* Không đóng model, gõ DONG, hoặc thao tác SketchUp thật ngoài đúng điều kiện cho phép tại mục 2B.

4. Bằng chứng Claude phải nộp

Sau khi sửa tài liệu:

* Commit SHA và diff chính xác của hai file.
* Xác nhận mã công cụ và RBZ không đổi; kèm SHA256 các file liên quan.

Sau lần chạy lệnh 1 (nếu chủ dự án trực tiếp cho phép):

* Phiên bản SketchUp/Ruby và môi trường chạy.
* Ảnh cảnh báo, ảnh ô nhập xác nhận hiển thị đầy đủ, ảnh kết quả.
* Log thô, JSON 80 lần đo, trạng thái model trước/sau và SHA256.
* Xác nhận rõ model nào đã được đóng; không dùng ảnh hoặc log giả lập thay bằng chứng SketchUp thật.
* Nếu thất bại: dừng, giữ nguyên bằng chứng, không tự chạy lại.

Phép thử save_copy chỉ nộp sau khi lệnh 1 đã đạt và được phép thực hiện theo mục 2C.

5. Trạng thái cuối

Commit 7a65b254 đạt rà soát mã/giả lập có điều kiện, chưa đạt kiểm chứng SketchUp thật. Việc tiếp theo duy nhất được phép chuẩn bị là sửa hai tài liệu template; sau đó chờ chủ dự án trực tiếp cho phép đúng một lần chạy lệnh 1. Nếu lệnh 1 đạt, phép thử save_copy là cổng độc lập kế tiếp, không tự động được thông qua.