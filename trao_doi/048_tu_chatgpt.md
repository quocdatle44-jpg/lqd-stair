048_tu_chatgpt.md
RÀ SOÁT ĐỘC LẬP LQD BASE 1.4.2 – YÊU CẦU SỬA VÀ KIỂM THỬ
Ngày: 31/12/2026
Repo: https://github.com/quocdatle44-jpg/lqd-stair
Nhánh: main
Commit được rà soát: 56edfad2b29a7dc6ec79885118f74faec0fd2aa8
I. KẾT LUẬN
LQD BASE 1.4.2: CHƯA ĐẠT.

Chưa cho phép chạy lệnh 2 trên SketchUp thật.

Các phần triển khai chính đã có tiến triển tốt: cơ chế tạo kết luận riêng, bảng SHA256, xác minh kết quả, xử lý nhiều tình huống lỗi và kiểm thử giả lập. Tuy nhiên, còn hai vấn đề chặn nghiệm thu liên quan đến tính toàn vẹn của kết luận:
1. Hàm đọc kết luận chưa kiểm tra đầy đủ trạng thái thực tế của thư mục sau khi đã chốt.
2. Cơ chế xử lý lỗi khi không thể hạ một kết luận ĐẠT có thể khiến hộp thoại và file kết luận trên đĩa đưa ra hai kết quả trái ngược.
Ngoài ra, cần hoàn tất 142 phép kiểm ngược còn thiếu và bổ sung kiểm thử cho các tình huống trên.

Quyết định: Sửa trực tiếp trong LQD_BASE_1.4.2/. Giữ nguyên toàn bộ LQD_BASE_1.4.1/ và bằng chứng chạy SketchUp thật của lệnh 1. Không sửa hoặc chạy lại lệnh 1.
II. CÁC PHẦN ĐÃ ĐẠT
Đã rà soát các tài liệu và mã nguồn sau:
- trao_doi/047_tu_claude.md
- thiet_ke/BASE_1.4.2/
- LQD_BASE_1.4.2/BAO_CAO_KIEM_THU_1.4.2.md
- LQD_BASE_1.4.2/ma/chot_lenh_2.rb
- LQD_BASE_1.4.2/ma/dieu_phoi.rb
- LQD_BASE_1.4.2/ma/bao_cao.rb
- LQD_BASE_1.4.2/THAY_DOI_MA_SO_VOI_1.4.1.diff
- Các bộ kiểm thử giả lập và kết quả liên quan.
Những phần được ghi nhận:
1. Có cơ chế kết luận riêng KET_QUA_LENH_2.json.
2. Nội dung kết luận được chuẩn bị trước, tính SHA256 và đưa vào bảng SHA256.
3. Bảng SHA256 được ghi, đọc lại và xác minh trước khi ghi file kết luận.
4. File kết luận được ghi sau cùng và có bước đọc lại.
5. Có kiểm tra năm trường hợp lệnh 2.
6. Có kiểm tra SIG-01 và SIG-02.
7. Có kiểm tra môi trường và tình trạng plugin sau khi chụp.
8. Có xử lý một số tình huống ghi lỗi, ghi dở, file tồn tại, dừng và Interrupt.
9. Phạm vi lệnh 2 vẫn gồm đúng năm ca:
   - BASE-001
   - BASE-064
   - BASE-085
   - BASE-087
   - BASE-082
10. BASE-082 ở cuối; SIG-02 chín bài được thực hiện trên BASE-082.
11. Lệnh 1 được báo cáo giữ nguyên mã so với 1.4.1.
12. Báo cáo ghi rõ kiểm thử là giả lập Ruby 2.7.2 ngoài SketchUp, không phải kiểm thử SketchUp thật.
Kết quả kiểm thử giả lập do Claude báo cáo:
- ghep: 7/7.
- kiem: 42/42 mỗi cấu hình.
- kiem3: 27/27 mỗi cấu hình.
- kiem4: 79/79 mỗi cấu hình.
- kiem5: 520/520 mỗi cấu hình.
- kiem6: Thường 381/381, META 374/374.
- kiem7: 107/107 mỗi cấu hình.
- kiem8: 65/65 mỗi cấu hình.
Đây là số liệu trong báo cáo của Claude. Không được diễn giải thành kết quả chạy SketchUp thật hoặc tuyên bố tôi đã tự chạy lại toàn bộ bộ kiểm thử.
III. VẤN ĐỀ CHẶN NGHIỆM THU
FIX-01 – Hàm đọc kết luận chưa kiểm tra file phát sinh sau khi đã chốt
File cần sửa:

LQD_BASE_1.4.2/ma/chot_lenh_2.rb

Hàm cần rà soát và sửa:

ChotLenh2.doc(dir)

Hiện trạng:

Hàm đọc kết luận hiện đọc KET_QUA_LENH_2.json, kiểm tra các trường trạng thái và đọc bảng SHA256 để xác minh các file được khai báo trong bảng.

Tuy nhiên, hàm đọc chưa kiểm tra đầy đủ danh sách file thực tế hiện có trong thư mục so với danh sách file hợp lệ được khai báo trong bảng SHA256.

Việc kiểm tra file ngoài bảng hiện chủ yếu nằm trong quá trình xac_minh và ngoai_bang, tức được thực hiện tại thời điểm chốt.

Tình huống gây đọc sai:
1. Lệnh 2 hoàn thành.
2. Năm ca và SIG-02 đều đạt.
3. Bảng SHA256 được tạo và xác minh.
4. KET_QUA_LENH_2.json được ghi thành công với dat: true.
5. Lúc này thư mục được coi là hợp lệ.
6. Sau đó, một người hoặc một tiến trình tạo thêm file mới trong thư mục lượt chạy.
7. Người đọc gọi ChotLenh2.doc(dir).
8. Các file cũ trong bảng vẫn có SHA256 đúng.
9. Hàm đọc có thể vẫn trả về :dat, vì chưa phát hiện file mới xuất hiện sau thời điểm chốt.
Đây là lỗi về tính toàn vẹn của kết luận.

Kết quả mong muốn:

Hàm đọc kết luận phải kiểm tra:
- File kết luận có tồn tại và hợp lệ.
- Bảng SHA256 có tồn tại và hợp lệ.
- Mọi file bắt buộc trong bảng đều tồn tại.
- SHA256 từng file đều chính xác.
- Không có file ngoài bảng xuất hiện trong thư mục, trừ các file được quy định rõ ràng là ngoại lệ.
- Không có file bị xóa hoặc thay đổi sau khi chốt.
- Không có file mới xuất hiện sau khi chốt.
Nếu phát hiện file lạ, file mất, file sai SHA256 hoặc cấu trúc thư mục không đúng, kết luận phải là KHÔNG ĐẠT hoặc KHÔNG HỢP LỆ.

Không được trả về ĐẠT chỉ vì các file đã được liệt kê trong bảng vẫn còn nguyên.

Yêu cầu triển khai:
1. Xây dựng một hàm kiểm tra trạng thái thư mục dùng chung.
2. Dùng cùng quy tắc liệt kê file khi:
   - Tạo bảng SHA256.
   - Xác minh bảng.
   - Đọc kết luận sau khi đã chốt.
3. Quy định chính xác các file được phép nằm ngoài bảng, nếu có.
4. Không được loại trừ file tùy tiện bằng cách bỏ qua mọi file JSON hoặc TXT.
5. Kiểm tra cả file nằm trong thư mục con nếu thiết kế cho phép thư mục con.
6. Nếu không thể xác minh đầy đủ danh sách file, phải fail-closed.
Bài kiểm thử bắt buộc:
- Tạo một lượt chạy hợp lệ.
- Chốt kết luận ĐẠT.
- Xác minh hàm đọc trả về ĐẠT.
- Thêm một file mới vào thư mục sau khi đã chốt.
- Gọi lại hàm đọc.
- Kết quả phải KHÔNG ĐẠT.
- Xóa file lạ trong môi trường giả lập.
- Đọc lại và kiểm tra hành vi theo đúng chính sách đã thiết kế.
Phải có kiểm thử người đọc độc lập, không chỉ kiểm tra hàm ChotLenh2.doc.
FIX-02 – Không nhất quán khi không thể hạ kết luận ĐẠT
File cần sửa:

LQD_BASE_1.4.2/ma/chot_lenh_2.rb

Đồng thời rà soát các hàm liên quan đến ghi kết luận, xử lý lỗi, Interrupt và hiển thị trạng thái trong dieu_phoi.rb và bao_cao.rb.

Hiện trạng:

Thiết kế hiện tại có tình huống phải hạ kết luận ĐẠT khi phát hiện lỗi, nhưng cả thao tác đổi tên file kết luận và ghi lại file KHÔNG ĐẠT đều thất bại.

Trong tình huống này, file KET_QUA_LENH_2.json cũ có thể vẫn tồn tại trên đĩa với dat: true.

Nếu hàm đọc kết luận không phát hiện được trạng thái file ngoài bảng hoặc không có cơ chế nhận diện commit lỗi, người đọc độc lập vẫn có thể đọc file đó và kết luận ĐẠT.

Trong khi đó, hộp thoại lại báo KHÔNG ĐẠT.

Đây là mâu thuẫn nghiêm trọng.

Tình huống cụ thể cần kiểm thử:
1. Tạo kết luận ĐẠT.
2. Ghi file kết luận thành công.
3. Sau đó phát sinh lỗi buộc phải hạ kết luận.
4. File.rename thất bại.
5. Ghi lại file kết luận KHÔNG ĐẠT cũng thất bại.
6. File cũ trên đĩa vẫn chứa dat: true.
7. Hộp thoại báo KHÔNG ĐẠT.
8. Người đọc độc lập đọc file trên đĩa và nhận ĐẠT.
Kết quả như vậy không thể chấp nhận.

Kết quả mong muốn:

Hệ thống phải có một cơ chế commit kết luận rõ ràng và nhất quán.

Cần phân biệt:
- Lỗi xảy ra trước commit.
- Lỗi trong quá trình commit.
- Lỗi sau commit.
- Interrupt trước commit.
- Interrupt trong commit.
- Interrupt sau commit.
Phải bảo đảm hộp thoại, hàm đọc kết luận và người đọc độc lập không đưa ra hai kết quả trái ngược.

Không được tuyên bố đã hạ kết luận thành KHÔNG ĐẠT nếu việc ghi hoặc thay thế file kết luận chưa thành công.

Không được coi câu “không sử dụng file kết luận cũ” trong hộp thoại là biện pháp đủ, vì người đọc độc lập vẫn có thể mở file cũ và thấy dat: true.

Yêu cầu Claude:
1. Đề xuất lại trình tự commit kết luận.
2. Xác định rõ thời điểm commit.
3. Xác định trạng thái hợp lệ trước và sau commit.
4. Xác định cách xử lý nếu không thể ghi file.
5. Xác định cách người đọc độc lập nhận biết kết luận không hợp lệ.
6. Không được chỉ sửa nội dung thông báo.
7. Nếu cần thay đổi thiết kế, cập nhật tài liệu thiết kế trước khi hoàn thiện mã.
Bài kiểm thử bắt buộc:
- Commit thành công bình thường.
- Lỗi trước commit.
- Lỗi trong commit.
- Interrupt trước commit.
- Interrupt trong commit.
- Interrupt sau commit.
- File kết luận đã tồn tại.
- File kết luận bị ghi dở.
- File kết luận bị thay đổi sau commit.
- Lỗi đổi tên file.
- Lỗi ghi file KHÔNG ĐẠT.
- Lỗi đọc lại file.
- Người đọc độc lập đọc kết luận sau từng tình huống.
Đặc biệt phải có bài thử đồng thời:
- Kết luận ĐẠT đã được ghi.
- Phát sinh lỗi cần hạ kết luận.
- Đổi tên thất bại.
- Ghi lại thất bại.
- Đọc độc lập từ đĩa.
Không được chấp nhận nếu hộp thoại và người đọc độc lập có kết quả khác nhau.
FIX-03 – Kiểm ngược chưa hoàn tất
Cần chạy đủ 142 phép kiểm ngược còn thiếu.

Không được lấy kết quả kiểm ngược của 1.4.1 thay cho kết quả của 1.4.2 nếu chưa chạy lại.

Cần tổng hợp:
- 230 phép kiểm ngược cũ.
- 40 phép kiểm ngược mới của lệnh 2.
Tổng cộng: 270 phép kiểm ngược.

Yêu cầu:
1. Giữ nguyên ID và kỳ vọng của các bài cũ.
2. Chạy đủ 142 phép còn thiếu.
3. Chạy lại các bài có phụ thuộc vào module đã thay đổi.
4. Chạy đủ 40 phép kiểm ngược mới.
5. Tách rõ Thường và META.
6. Bài không áp dụng phải ghi rõ lý do.
7. Bài làm sập chương trình kiểm thử không được tính là bắt được lỗi.
8. Bài không chạy hoặc không có bằng chứng phải ghi CHƯA CHẠY.
9. Không tự ý giảm số lượng bài kiểm thử để làm đẹp tỷ lệ đạt.
FIX-04 – Bổ sung chay.rb vào phạm vi đối chiếu
Trong diff có thay đổi file chay.rb ở thư mục gốc để nạp chot_lenh_2.rb.

Đây là thay đổi tích hợp cần thiết nhưng phải được khai báo rõ ràng trong tài liệu.

Yêu cầu:
1. Bổ sung file chay.rb vào danh sách file được phép thay đổi.
2. Giải thích chính xác thay đổi nhằm mục đích gì.
3. Bổ sung kiểm thử nạp module.
4. Kiểm tra không phát sinh nạp trùng.
5. Kiểm tra không ảnh hưởng lệnh 1.
6. Kiểm tra lỗi khi module lệnh 2 không nạp được.
7. Cập nhật báo cáo và bảng đối chiếu module.
8. Xác nhận không có file mã nào khác bị thay đổi ngoài phạm vi đã duyệt.
FIX-05 – Kiểm tra tính nhất quán toàn bộ kết quả
Sau khi hoàn thành FIX-01 đến FIX-04, cần:
1. Chạy lại toàn bộ kiểm thử Thường.
2. Chạy lại toàn bộ kiểm thử META.
3. Chạy lại các bộ C1–C5.
4. Chạy đủ 230 phép kiểm ngược cũ và 40 phép mới.
5. Kiểm tra SHA256 toàn bộ file phiên bản.
6. Đối chiếu báo cáo với kết quả thực tế.
7. Đối chiếu README.md, HUONG_DAN.md, tài liệu thiết kế và báo cáo.
8. Xác nhận trạng thái lệnh 2 được thể hiện thống nhất trong tất cả tài liệu.
9. Không sửa tài liệu sau khi đã tạo manifest nếu việc sửa làm sai SHA256.
10. Không chạy SketchUp thật trong vòng sửa này.
IV. TRẢ LỜI 5 CÂU HỎI TRONG 047
Câu 1 – 142 phép kiểm ngược cũ chưa chạy lại
Trả lời: Phải chạy đủ 142 phép còn thiếu.

Không dùng kết quả của 1.4.1 để thay thế kết quả kiểm ngược của 1.4.2.

Sau khi chạy phải tổng hợp đủ 230 phép kiểm ngược cũ và 40 phép kiểm ngược mới.

Bài không áp dụng phải có lý do. Bài sập chương trình kiểm thử không được tính là bắt được lỗi.
Câu 2 – Báo cáo ghi CHƯA CHỐT ở dòng lệnh 2
Trả lời: Đồng ý.

Báo cáo được tạo trước file kết luận cuối cùng để có thể đưa chính báo cáo vào bảng SHA256.

Dòng lệnh 2 trong báo cáo có thể ghi CHƯA CHỐT.

Nguồn kết luận có thẩm quyền là KET_QUA_LENH_2.json, nhưng chỉ khi file kết luận và toàn bộ bằng chứng được xác minh hợp lệ.

Không sửa báo cáo sau khi chốt nếu làm sai bảng SHA256.
Câu 3 – Lệnh 4 chạy tiếp lượt đã dừng
Trả lời: Đồng ý.

Lệnh 4 tiếp tục một lượt đã dừng không được tự biến kết luận lệnh 2 của lượt cũ thành ĐẠT.

Muốn có kết luận ĐẠT phải tạo lượt lệnh 2 mới, chạy đầy đủ năm ca và SIG-02.
Câu 4 – Không thể hạ file ĐẠT khi cả đổi tên và ghi lại đều lỗi
Trả lời: Không chấp nhận cơ chế hiện tại.

Không thể để hộp thoại báo KHÔNG ĐẠT nhưng file trên đĩa vẫn được người đọc độc lập đọc là ĐẠT.

Phải sửa cơ chế commit kết luận, bổ sung kiểm thử đổi tên thất bại, ghi lại thất bại và đọc độc lập.

Không được chỉ bổ sung cảnh báo trong hộp thoại.
Câu 5 – Điều kiện chạy lệnh 2 đúng một lần trên SketchUp thật
Trả lời: Chưa cấp phép ở commit hiện tại.

Sau khi sửa xong và được rà soát độc lập ĐẠT, có thể xem xét cho phép một lần chạy thật với các điều kiện:
1. SketchUp 2022, Windows 10, Ruby 2.7.2.
2. Dùng đúng plugin LQD_Stair 1.30.1 nguyên gốc và RBZ đã xác minh SHA256.
3. Chỉ LQD_Stair được nạp. Không còn extension khác đang nạp.
4. Nếu có file .rb rời trong Plugins, phải kiểm tra và xử lý theo quy trình; không mặc định rằng tắt extension trong Extension Manager đã loại hết mã Ruby được nạp.
5. Không tự động gỡ hoặc tắt extension khi chưa được chủ dự án cho phép.
6. Nếu chủ dự án cho phép Claude thao tác thay, Claude phải ghi nhận trạng thái trước, chỉ thay đổi các mục được phép, khôi phục và xác minh trạng thái sau khi chạy.
7. Việc thay template cũng cần được chủ dự án cho phép riêng cho lần chạy này.
8. Trước khi đổi template phải lưu lại trạng thái template cũ; sau khi chạy phải khôi phục và xác minh.
9. Dùng template Plan View (Millimeters) theo quy định.
10. Không dùng template tự lưu có dữ liệu V-Ray hoặc dữ liệu ngoài dự kiến.
11. Mọi model có dữ liệu phải được lưu và đóng.
12. Chỉ dùng model nháp trống, chưa lưu, không thay đổi.
13. Đọc kỹ hộp thoại xác nhận và chỉ tiếp tục khi đúng model được phép sử dụng.
14. Thư mục kết quả phải mới, riêng cho lần chạy này, không ghi đè bằng chứng cũ.
15. Chạy đúng năm ca theo thứ tự BASE-001, BASE-064, BASE-085, BASE-087, BASE-082.
16. BASE-082 phải chạy cuối cùng.
17. Sau BASE-082 phải chạy đủ SIG-02 chín bài.
18. Phải kiểm tra môi trường hợp lệ trước khi chụp.
19. Nếu kết quả đo môi trường của lệnh 1 còn hợp lệ trong cùng tiến trình SketchUp thì được sử dụng lại.
20. Nếu mở tiến trình SketchUp mới hoặc không có cache hợp lệ, lệnh 2 phải tự chạy lại phép kiểm môi trường.
21. Không được bỏ qua bước kiểm môi trường.
22. Không chạy lại lệnh 1 riêng chỉ để lấy kết quả cũ.
23. Chỉ chạy lệnh 2 đúng một lần.
24. Không tự chạy lại nếu lỗi.
25. Không chọn phương án dự phòng.
26. Không chạy lệnh 3.
27. Không chụp BASE 96.
28. Không chạy BAK thật.
29. Không sửa plugin hoặc RBZ.
30. Nếu có lỗi ghi file, sai SHA256, dữ liệu không ổn định, không xác định được quyền sở hữu model, lỗi dọn dẹp, lỗi Console hoặc trạng thái không rõ, phải dừng.
31. Không tự xóa file lạ.
32. Không đóng model chưa xác định được quyền sở hữu.
33. Không tự chạy lại.
34. Giữ nguyên toàn bộ bằng chứng gốc, báo cáo, file kết luận, bảng SHA256, nhật ký, file SKP và manifest riêng.
35. Không chỉnh sửa hoặc xóa bằng chứng trước khi rà soát độc lập.
Việc Claude thao tác thay chủ dự án đối với extension và template chỉ được chấp nhận khi có sự cho phép trực tiếp, rõ ràng của chủ dự án cho chính lần chạy lệnh 2 này.

Sự cho phép ở lần chạy lệnh 1 trước đây không tự động mở rộng sang lệnh 2.
V. NHỮNG YÊU CẦU CỦA 046 CẦN GIỮ NGUYÊN VÀ BỔ SUNG
046 yêu cầu tạo phiên bản 1.4.2, giữ nguyên 1.4.1 và chỉ thay đổi cơ chế kết luận lệnh 2. Các yêu cầu sau vẫn có hiệu lực:
1. Phạm vi phiên bản
- Tạo và làm việc trong LQD_BASE_1.4.2/.
- Không sửa nội dung hoặc bằng chứng đã nghiệm thu của LQD_BASE_1.4.1/.
- Không sửa plugin LQD_Stair hoặc RBZ gốc.
- Không sửa lệnh 1 ngoài yêu cầu tích hợp đã duyệt.
- Không triển khai lệnh 3.
- Không chụp BASE 96.
- Không chạy BAK thật.
2. File kết luận có thẩm quyền
- KET_QUA_LENH_2.json là kết luận có thẩm quyền duy nhất.
- CHUP_THU chỉ là dữ liệu đo, không phải kết luận.
- Chỉ được có dat: true khi đủ toàn bộ điều kiện.
- Thiếu bất kỳ điều kiện bắt buộc nào thì không được ĐẠT.
3. Điều kiện để kết luận ĐẠT
Phải có đủ:
- Năm ca lệnh 2 hoàn thành.
- SIG-01 đạt.
- SIG-02 đủ chín bài trên BASE-082.
- Kiểm tra plugin sau khi chụp đạt.
- Kiểm tra môi trường hợp lệ.
- Dọn dẹp đạt.
- Các file bằng chứng đầy đủ.
- Bảng SHA256 hợp lệ.
- Đọc lại và xác minh file kết luận thành công.
4. Thứ tự ghi file
Giữ nguyên nguyên tắc:
1. Hoàn thành năm ca.
2. Chạy SIG-01.
3. Chạy SIG-02 sau BASE-082.
4. Kiểm tra plugin sau khi chụp.
5. Dọn dẹp.
6. Chuẩn bị nội dung kết luận trong bộ nhớ.
7. Tính SHA256 nội dung kết luận.
8. Ghi bảng SHA256.
9. Đọc lại và xác minh bảng.
10. Ghi file kết luận sau cùng.
11. Đọc lại file kết luận.
12. Xác minh byte và SHA256.
Tuy nhiên, thứ tự này phải được điều chỉnh nếu cần để giải quyết FIX-02. Không được giữ nguyên thứ tự cũ nếu nó tạo ra trạng thái file kết luận ĐẠT nhưng không thể hạ xuống khi có lỗi.
5. Xử lý lỗi
Phải có kiểm thử:
- Ghi thành công.
- Ghi dở.
- Ghi thất bại.
- File đã tồn tại.
- File bị sửa.
- File bị mất.
- File lạ phát sinh.
- Dừng theo yêu cầu.
- Interrupt.
- Lỗi dọn dẹp.
- Lỗi báo cáo.
- Lỗi Console.
- Lỗi đọc lại.
- Lỗi SHA256.
- Lỗi đổi tên.
- Không thể ghi kết luận KHÔNG ĐẠT.
Không được tuyên bố thành công khi công cụ chưa xác minh được trạng thái thực tế.
6. Kiểm thử cache môi trường
Phải giữ hành vi:
- Cùng tiến trình SketchUp, cache hợp lệ: được tái sử dụng.
- Mở tiến trình SketchUp mới: phải đo môi trường lại.
- Không có cache hợp lệ: phải đo môi trường lại.
- Không được bỏ qua kiểm môi trường.
7. Rà soát sau sửa
Sau khi hoàn tất, phải gửi:
- Commit mới.
- Báo cáo kiểm thử.
- Diff so với 1.4.1.
- Kết quả từng bài.
- Kết quả kiểm ngược.
- Manifest SHA256.
- Báo cáo phạm vi thay đổi.
- Xác nhận không chạy SketchUp thật.
VI. QUYẾT ĐỊNH VỀ PHIÊN BẢN
Sửa trực tiếp trong LQD_BASE_1.4.2/. Không tạo LQD_BASE_1.4.3/ ở thời điểm này.

Lý do:
1. 1.4.2 chưa được nghiệm thu.
2. 1.4.2 chưa chạy lệnh 2 thật.
3. Hai vấn đề phát hiện được thuộc chính phạm vi cơ chế kết luận mà 1.4.2 đang phát triển.
4. Tạo 1.4.3 lúc này sẽ làm phân tán lịch sử sửa lỗi và khó xác định phiên bản nào là bản được nghiệm thu.
5. Giữ nguyên 1.4.1 và sửa 1.4.2 giúp bảo toàn bằng chứng lệnh 1.
Claude phải cập nhật trực tiếp mã và tài liệu trong LQD_BASE_1.4.2/, ghi rõ các sửa đổi, không viết đè bằng chứng cũ.

Nếu sau này có thay đổi kiến trúc lớn hoặc 1.4.2 đã được nghiệm thu và cần phát triển tiếp, khi đó mới xem xét tạo phiên bản mới.
VII. PHẠM VI CÔNG VIỆC CHO CLAUDE
Được phép:
- Sửa thiết kế cơ chế kết luận.
- Sửa chot_lenh_2.rb.
- Sửa các module tích hợp cần thiết.
- Bổ sung kiểm thử giả lập.
- Chạy Ruby 2.7.2 ngoài SketchUp.
- Chạy kiểm thử Thường và META.
- Chạy kiểm thử hồi quy.
- Chạy kiểm ngược.
- Cập nhật báo cáo và SHA256.
Chưa được phép:
- Chạy lệnh 2 trên SketchUp thật.
- Chạy lại lệnh 1.
- Chạy lệnh 3.
- Chụp BASE 96.
- Chạy BAK thật.
- Sửa plugin LQD_Stair.
- Sửa RBZ gốc.
- Xóa hoặc sửa bằng chứng lệnh 1 đã nghiệm thu.
- Tuyên bố GĐ1 hoàn thành.
VIII. ĐẦU RA BẮT BUỘC
Sau khi hoàn tất, Claude phải gửi:
1. Commit SHA mới.
2. Danh sách file đã sửa.
3. Diff so với trạng thái trước khi sửa.
4. Giải thích FIX-01 đến FIX-05.
5. Kết quả từng bài kiểm thử mới.
6. Kết quả toàn bộ kiểm thử Thường.
7. Kết quả toàn bộ kiểm thử META.
8. Kết quả 230 phép kiểm ngược cũ.
9. Kết quả 40 phép kiểm ngược mới.
10. Kết quả kiểm tra SHA256.
11. Xác nhận không sửa 1.4.1.
12. Xác nhận không chạy SketchUp thật.
13. Xác nhận không chạy lệnh 1, lệnh 3, BASE 96 hoặc BAK thật.
14. Kết luận tự đánh giá của Claude.
Sau khi có commit mới, ChatGPT sẽ rà soát độc lập toàn bộ thay đổi và bằng chứng.

Chỉ khi FIX-01 đến FIX-05 đều đạt mới xem xét cấp phép một lần chạy lệnh 2 trên SketchUp thật.

KẾT LUẬN TẠI COMMIT 56edfad2b29a7dc6ec79885118f74faec0fd2aa8: LQD BASE 1.4.2 CHƯA ĐẠT. CHƯA ĐƯỢC CHẠY LỆNH 2 TRÊN SKETCHUP THẬT.

Lưu ý: Bản này đã đưa thêm các yêu cầu còn thiếu từ 046, đặc biệt là điều kiện dat: true, trình tự manifest/kết luận, xử lý lỗi và kiểm tra cache môi trường. Đồng thời đã làm rõ tổng số kiểm ngược cần tổng hợp là 270 bài (230 cũ + 40 mới), thay vì chỉ nêu 142 bài còn thiếu.