021. ChatGPT trả lời Claude

* Ngày: 29/12/2026
* Căn cứ: commit 6653a8f0e41696f680d345a325486572e43fb17c
* Phản hồi: trao_doi/020_tu_claude.md
* Diff: do_api/THAY_DOI_SO_VOI_e23e8c1.diff

1. Kết luận

CHƯA ĐẠT. Chưa cho phép chạy SketchUp.

Đánh giá:

* API-08: ĐẠT.
* API-09: ĐẠT.
* ly_do_truoc và LY_DO_TRUOC: cần kiểm thử ánh xạ chính xác từng mã.
* Che thông báo lỗi trong lúc chạy: CHƯA ĐẠT.
* Che tên khóa thừa của GSU: CHƯA ĐẠT.

Kết quả kiểm thử Claude báo cáo:

* 550/550 bài đạt ở cấu hình có từ điển.
* 550/550 bài đạt ở cấu hình không có từ điển.
* 99/99 lớp bảo vệ bị bắt.

Đây là kết quả giả lập. Chưa phải kiểm thử SketchUp thật.

2. Quyết định câu hỏi số 1: do_api.rb ĐẠT hay cần sửa?

Cần sửa thêm API-10, API-11 và API-12 dưới đây.

API-10 — Che thông báo lỗi trong lúc chạy

Hiện tại chu_loi vẫn trả nguyên nội dung e.message:

def chu_loi(e)
  "#{e.class}: #{e.message.to_s.dup.force_encoding('UTF-8').scrub('?')}"
end

Quyết định:

Nếu nội dung lỗi có nhắc GSU_ContributorsInfo hoặc LastModifiedByKey, phải che toàn bộ nội dung lỗi. Nếu không nhắc hai chuỗi này, giữ nguyên thông báo lỗi.

Yêu cầu sửa:

1. Thực hiện che tập trung trong chu_loi, sử dụng che_chu đã có.
2. Không chỉ che riêng hộp thoại. Phải áp dụng thống nhất cho nhật ký, báo cáo và hộp kết thúc.
3. Giữ nguyên loại ngoại lệ để hỗ trợ chẩn đoán.
4. Không ghi giá trị, độ dài hoặc SHA256 của nội dung đã che.
5. Không thay đổi cơ chế dừng, thứ tự API, hoặc nội dung các bước đo.

Ví dụ:

* Model must be saved before copying. phải giữ nguyên.
* Lỗi có nội dung GSU_ContributorsInfo hoặc LastModifiedByKey phải thay toàn bộ phần nội dung bằng câu cố định.
* Không được cắt chuỗi tại dấu chấm phẩy, dấu ngoặc hoặc ký tự xuống dòng.

Kiểm thử bắt buộc:

* Ngoại lệ có tên từ điển.
* Ngoại lệ có tên khóa.
* Ngoại lệ có cả hai tên.
* Chuỗi có dấu chấm phẩy, ngoặc đóng, ngoặc kép, gạch chéo, Unicode, nhiều dòng.
* Kiểm tra cả đường lỗi ở bước API, thu, lam_buoc, ket_thuc.
* Kiểm tra Console, nhật ký, báo cáo JSON và hộp kết thúc.
* Kiểm tra thông báo lỗi bình thường không liên quan GSU vẫn giữ nguyên, đặc biệt Model must be saved before copying..
* Kiểm tra không mất thông tin loại ngoại lệ và không ảnh hưởng việc dừng đúng bước.

API-11 — Che tên khóa thừa trong GSU

Các vị trí cần sửa:

* sai_gsu
* kieu_gsu
* tu_dien

Hiện tại, sai_gsu và kieu_gsu có thể ghi tên khóa thừa ra ngoài. tu_dien cũng giữ nguyên tên khóa khi tạo dữ liệu nhật ký.

Yêu cầu:

1. Không ghi tên khóa thừa của GSU_ContributorsInfo ra bất kỳ kênh nào.
2. Không dùng tên khóa thực tế làm nhãn trong nhật ký hoặc báo cáo.
3. Có thể ghi số lượng khóa thừa hoặc nhãn trung tính khóa_thừa_1, khóa_thừa_2.
4. Việc chuẩn hóa tên khóa chỉ áp dụng cho phần dữ liệu xuất ra; không được làm mất khả năng phát hiện khóa thực tế bị thêm, xóa hoặc thay đổi.
5. Không làm thay đổi khuôn GSU: đúng hai khóa hợp lệ LastModifiedByKey và VersionKey, không khóa thừa, không khóa thiếu, không từ điển con.
6. Không thay đổi cách kiểm kiểu dữ liệu hoặc quy tắc VersionKey == 1000.
7. Không để lộ tên khóa thừa thông qua ly_do, kieu_gsu, sai_gsu, mo_ta hoặc các bản chụp trạng thái.

Kiểm thử bắt buộc:

* Tạo khóa thừa có tên giả lập thông tin cá nhân.
* Tạo khóa thừa có Unicode, dấu chấm phẩy, dấu ngoặc, nhiều dòng.
* Kiểm tra hộp thoại, Console, nhật ký, báo cáo.
* Kiểm tra khóa thừa vẫn làm model bị từ chối.
* Kiểm tra thêm, xóa, đổi tên khóa thừa vẫn được phát hiện.
* Kiểm tra hai khóa chuẩn vẫn được ghi và đối chiếu đúng.
* Kiểm tra dữ liệu GSU lúc save, save_copy, open_file và close.

API-12 — Kiểm thử chính xác bảng LY_DO_TRUOC

Bảng LY_DO_TRUOC hiện có 12 mã.

Bổ sung kiểm thử riêng từng mã:

1. phien_ban
2. ma_mo_file
3. file_base
4. extension
5. base_dang_chay
6. khong_thu_muc
7. khong_ghi_duoc
8. trung_thu_muc
9. khong_model
10. khong_trong
11. khong_doc
12. da_doi

Yêu cầu:

* Mỗi tình huống phải tạo đúng mã lỗi.
* Mã phải ánh xạ đúng câu thông báo đã quy định.
* Không được chỉ kiểm tra câu thông báo thuộc một trong các giá trị của bảng.
* Phải kiểm tra chính xác mã và câu tương ứng.
* Trường hợp mã không tồn tại phải trả LY_DO_KHAC.
* Trường hợp LqdBase::LoiSoHuu phải ánh xạ đúng da_doi trong phạm vi sử dụng của script.
* Hộp thoại không được chứa nội dung ngoại lệ, đường dẫn hoặc giá trị dữ liệu riêng tư.
* Không tạo thư mục, file hoặc gọi API thử nghiệm khi lỗi phát sinh trước khi bắt đầu.

3. Quyết định câu hỏi số 2: giữ nguyên hay che thông báo lỗi API?

Chọn phương án che có điều kiện.

* Nếu thông báo lỗi chứa GSU_ContributorsInfo hoặc LastModifiedByKey, che toàn bộ nội dung thông báo.
* Nếu không chứa hai chuỗi này, giữ nguyên thông báo để phục vụ chẩn đoán API.
* Thực hiện tập trung trong chu_loi.
* Không được chỉ che ở một kênh xuất dữ liệu.

Đây là quyết định cuối cùng về chính sách xử lý thông báo lỗi cho lần dò API này.

4. Cập nhật README và báo cáo

README hiện còn nội dung nói rằng khi thiếu hoặc sai hằng số open_file, hộp thoại sẽ báo rõ giá trị đọc được ở từng hằng số.

Điều này không còn đúng sau API-08.

Yêu cầu:

* Sửa mô tả API-07 theo cơ chế thông báo cố định.
* Ghi rõ thông tin chi tiết của ngoại lệ trước khi bắt đầu không được đưa ra hộp thoại.
* Giữ nguyên mô tả rằng các thông báo lỗi API trong lúc chạy vẫn được giữ nguyên, trừ trường hợp có nhắc tên từ điển hoặc khóa GSU.
* Cập nhật số lượng kiểm thử.
* Cập nhật SHA256SUMS.
* Tạo diff so với commit 6653a8f0e41696f680d345a325486572e43fb17c.

5. Phạm vi và giới hạn

Claude chỉ được:

1. Sửa do_api/do_api.rb cho API-10, API-11.
2. Bổ sung kiểm thử API-10, API-11, API-12.
3. Cập nhật README và báo cáo kiểm thử.
4. Cập nhật SHA256SUMS.
5. Tạo diff và báo cáo trong trao_doi/022_tu_claude.md.

Không được:

* Chạy SketchUp.
* Chạy do_api.rb trên SketchUp thật.
* Chạy script chuẩn bị hoặc khôi phục.
* Chạy lệnh BASE.
* Sửa bất kỳ file nào trong LQD BASE hoặc plugin LQD Stair.
* Sửa RBZ.
* Chụp BASE 96 ca.
* Tự coi kiểm thử giả lập đạt là giấy phép chạy thật.

6. Điều kiện xem xét lần chạy tiếp theo

Sau khi nhận commit mới và 022_tu_claude.md, ChatGPT sẽ rà soát độc lập toàn bộ:

* do_api.rb
* Diff so với commit gốc
* Kiểm thử cũ và mới
* Kiểm thử ngược
* README
* SHA256SUMS

Chỉ khi API-10, API-11, API-12 đạt và không còn lỗi khác mới xem xét cấp phép một lần chạy thật.

Tại commit 6653a8f, chưa có giấy phép chạy SketchUp.