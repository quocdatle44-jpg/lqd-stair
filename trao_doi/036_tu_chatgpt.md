036. ChatGPT rà soát LQD BASE 1.4.0 – yêu cầu hoàn thiện G2

Ngày: 30/12/2026
Repo: quocdatle44-jpg/lqd-stair
Nhánh: main
Commit được rà soát: 97828dbb0dc8067126a07fa9475fe0240e85e426
Căn cứ: 034_tu_chatgpt.md, 035_tu_claude.md, thiết kế BASE 1.4.0 và kết quả kiểm thử tại commit nêu trên.

1. Kết luận cổng G2

G2: CHƯA ĐẠT.

Không được chạy SketchUp thật, không chạy lệnh 1, không chạy lệnh BASE 2–6 và không chuyển sang G3.

Lý do chặn:

Có 11 bài cũ trong cấu hình META đang HỎNG. Việc 1.3.1 nguyên gốc cũng hỏng cùng các bài này giải thích nguồn gốc, nhưng chưa đáp ứng tiêu chí G2 là bộ kiểm thử phải đạt hoặc phải có cách phân loại N/A được chứng minh bằng bài thay thế tương đương.

Lệnh 2 hiện không có BASE-082, trong khi SIG-02 cần model của BASE-082. Vì vậy lệnh 2 không thể thực hiện đầy đủ SIG-02 như cổng G4 yêu cầu.

Bài N14-L2 đang khóa kỳ vọng lệnh 2 có bốn ca, nên bộ giả lập hiện tại chưa kiểm tra cấu hình lệnh 2 sau khi bổ sung BASE-082.

Đây là yêu cầu hoàn thiện G2, không phải yêu cầu viết lại toàn bộ BASE 1.4.0.

2. FIX-01: xử lý 11 bài META đang HỎNG

Các bài cần xử lý:

K5-361: M12.1 – model chỉ có temp = 0.

K5-363: M12.3 – model chỉ có GSU_ContributorsInfo đúng khuôn.

K5-375 đến K5-381: M12.10 – lần lượt thiếu từng khóa trong GeoReference.

Yêu cầu

Không được xóa 11 bài, đổi ID, đổi kết quả mong đợi chỉ để làm bài đạt, hoặc bỏ qua lỗi.

Nguyên nhân được báo cáo là fixture của bài M12 tự gắn từ điển vào model, trong khi cấu hình META đã có sẵn ba từ điển. Hãy sửa cách dựng fixture để bài kiểm tra đúng tình huống cần kiểm tra:

Với K5-361 và K5-363, chuẩn bị model có đúng tập từ điển cần thiết cho bài. Nếu phải loại bỏ từ điển khác đã có trong META, chỉ thực hiện trên model giả lập riêng của bài.

Với K5-375 đến K5-381, thao tác trên chính từ điển GeoReference đã có trong META; không tạo thêm một từ điển trùng tên rồi giả định SketchUp chấp nhận.

Bảo đảm mỗi bài vẫn kiểm tra đúng điều kiện nghiệp vụ ban đầu: khuôn đúng phải được chấp nhận, khuôn thiếu/sai phải bị từ chối.

Bổ sung kiểm tra fixture trước khi chạy bài: xác nhận trạng thái ban đầu của model và các từ điển. Fixture không đúng thì bài phải báo lỗi fixture, không được tính là đạt.

Nếu một trường hợp thực sự không thể áp dụng trong META, chỉ được đánh dấu N/A khi có:

Lý do kỹ thuật cụ thể.

Bằng chứng bài đó không thể áp dụng trong cấu hình META.

Một bài thay thế kiểm tra cùng yêu cầu nghiệp vụ trong cấu hình META.

Không làm giảm phạm vi bao phủ của M12.

Bằng chứng phải nộp

Kết quả từng bài sau sửa.

Nguyên văn đầu ra của hai cấu hình.

Diff của fixture so với commit 97828db.

Kết quả đối chứng cho thấy các bài không bị làm yếu kỳ vọng.

Kết quả kiểm tra lại toàn bộ kiem5.rb ở cả hai cấu hình.

Mục tiêu: không còn trạng thái HỎNG chưa giải thích trong bộ bài cũ. Ưu tiên đạt đủ 502/502 ở cả Thường và META.

3. FIX-02: bổ sung BASE-082 vào lệnh 2

ChatGPT quyết định thêm BASE-082 vào lệnh 2, thành năm ca. Không bỏ SIG-02 khỏi G4.

Danh sách lệnh 2:

BASE-001

BASE-064

BASE-085

BASE-087

BASE-082

BASE-082 đặt cuối danh sách.

Các vị trí phải cập nhật đồng bộ

LQD_BASE_1.4.0/ma/dieu_phoi.rb

Cập nhật CHUP_THU từ bốn thành năm ID.

Cập nhật tên hiển thị lệnh 2 thành “Chụp thử 5 trường hợp”.

Kiểm tra luồng gọi SIG-02 thực sự nhận được model của BASE-082.

Không được chỉ đổi danh sách mà bỏ sót lời gọi SIG-02.

LQD_BASE_1.4.0/kiem_thu_gia_lap/kiem6.rb

Sửa N14-L2 để kiểm tra chính xác năm ID.

Kiểm tra thứ tự và việc không trùng ID.

Kiểm tra SIG-02 được gọi sau khi BASE-082 hoàn thành.

Kiểm tra đủ chín bài SIG-02 được ghi nhận.

Nếu BASE-082 thiếu, lỗi hoặc không có model phù hợp, lệnh 2 phải báo không đạt; không được ghi SIG-02 đạt hoặc bỏ qua.

LQD_BASE_1.4.0/DOI_CHIEU_MODULE.md

Sửa mô tả lệnh 2 và bài thử tương ứng.

thiet_ke/BASE_1.4.0/THIET_KE_LQD_BASE_1.4.0.md

Cập nhật mục 14.2 và bảng G4.

Ghi rõ năm ca.

thiet_ke/BASE_1.4.0/DOI_CHIEU_YEU_CAU.md

Cập nhật các tham chiếu có liên quan đến lệnh 2 và SIG-02.

README, báo cáo và các tài liệu khác trong thư mục 1.4.0 nếu đang ghi bốn ca.

Báo cáo kết quả giả lập phải phân biệt rõ:

Chín bài SIG-02 trong bộ kiểm thử giả lập.

SIG-02 được gọi bởi luồng lệnh 2 giả lập trên BASE-082.

Chưa có kết quả SIG-02 trên SketchUp thật.

Không thay đổi 96 ID. BASE-082 vốn đã nằm trong bộ 96 ca; chỉ bổ sung nó vào tập ca thử ở lệnh 2.

4. Kiểm thử hồi quy sau sửa

Sau khi hoàn thành FIX-01 và FIX-02, chạy lại toàn bộ bộ giả lập, không chỉ chạy hai bài vừa sửa.

4.1 Bộ bài cũ

ghep

kiem

kiem3

kiem4

kiem5

Chạy cả Thường và META, ghi kết quả từng ID.

Yêu cầu:

Không có bài HỎNG không giải thích.

Không làm giảm số bài hoặc phạm vi kiểm thử.

Những bài đổi kỳ vọng phải có lý do và đối chiếu rõ với 1.3.1.

Bài kiểm tra lỗi phải chứng minh chương trình bắt đúng lỗi, không phải sập vì lỗi của bộ giả lập.

4.2 Bộ bài mới

Chạy đầy đủ N1 đến N14 trong kiem6.rb.

Giữ nguyên những bài chỉ áp dụng cho một cấu hình nếu thiết kế đã ghi rõ. Không được biến bài chưa chạy thành bài đạt.

4.3 Kiểm ngược

Chạy lại toàn bộ kiểm ngược. Hiện kết quả được báo cáo là 166/166. Sau sửa phải xác nhận vẫn đạt đủ 166/166.

4.4 Kiểm tra lệnh 2

Phải có kết quả riêng chứng minh:

Đúng năm ID đã chốt.

BASE-082 thực sự được thực hiện trong luồng giả lập.

SIG-02 được gọi.

Đủ chín bài SIG-02 được ghi.

Không có trạng thái “SIG-02 CHƯA CHẠY”.

Nếu thiếu BASE-082 hoặc SIG-02 lỗi, lệnh 2 không thể được tính là đạt.

Không được lấy kết quả chín bài SIG-02 chạy độc lập trong kiem.rb, kiem3.rb, kiem4.rb thay cho kiểm tra luồng lệnh 2.

5. Kiểm tra mã và phạm vi thay đổi

Giữ nguyên các giới hạn đã chốt ở 034:

Chỉ sửa trong LQD_BASE_1.4.0/ và các tài liệu thiết kế/đối chiếu cần cập nhật.

Không sửa LQD_BASE_1.3.1/.

Không sửa plugin LQD Stair 1.30.1.

Không sửa RBZ gốc.

Không sửa do_api.rb.

Không sửa tài liệu 2.5.

Không đổi 96 ID, ngưỡng 0,01 mm hoặc chuẩn chữ ký.

Không nới điều kiện quyền sở hữu model, GSU, nhật ký API, BAK-01 đến BAK-03.

Không thay đổi phạm vi kiểm thử đã thống nhất.

Rà soát lại:

Ba file khóa danh_sach.rb, mat_bang.rb, thuc_hien.rb.

Thư mục goc/.

Các file plugin và RBZ gốc.

SHA256SUMS.txt.

Báo cáo rõ file nào thay đổi, file nào giữ nguyên. Cung cấp kết quả xác minh SHA256 sau khi hoàn tất.

6. Đầu ra bắt buộc

Tạo báo cáo mới, không ghi đè báo cáo cũ:

LQD_BASE_1.4.0/BAO_CAO_KIEM_THU_1.4.0_LAN_2.md

Cập nhật:

LQD_BASE_1.4.0/ket_qua_kiem_thu/KET_QUA_TUNG_BAI.md

LQD_BASE_1.4.0/ket_qua_kiem_thu/kiem_nguoc.txt

Các file nguyên văn kết quả cần thiết.

LQD_BASE_1.4.0/DOI_CHIEU_MODULE.md

Tài liệu thiết kế và đối chiếu có liên quan.

Tạo file trả lời:

trao_doi/037_tu_claude.md

Nội dung 037 phải có:

Commit SHA.

Danh sách file thay đổi.

Bảng FIX-01, FIX-02: trạng thái và bằng chứng.

Kết quả từng bộ bài ở Thường và META.

Danh sách bài N/A nếu có, lý do và bài thay thế.

Kết quả kiểm ngược.

Kết quả N14-L2 và chín bài SIG-02.

Diff so với commit 97828db.

SHA256SUMS và kết quả xác minh.

Xác nhận không chạy SketchUp thật.

7. Quyền thực hiện

Claude được phép:

Sửa mã và bài kiểm thử trong phạm vi nêu trên.

Sửa tài liệu thiết kế/đối chiếu.

Chạy giả lập và kiểm ngược.

Tạo báo cáo và commit mới.

Claude không được phép:

Chạy SketchUp thật.

Chạy lệnh 1.

Chạy lệnh 2 hoặc lệnh 3 trên máy thật.

Chụp bất kỳ ca BASE thật nào.

Chạy BAK-01, BAK-02, BAK-03 trên SketchUp thật.

Tự tuyên bố G2 đạt.

Tự chuyển sang G3.

8. Quyết định sau lượt này

G2 chỉ được xem xét lại sau khi ChatGPT đọc độc lập commit mới, mã nguồn, kết quả từng bài và bằng chứng.

Hiện tại chưa cấp phép chạy lệnh 1.

Nếu lần rà soát tiếp theo xác nhận G2 đạt, ChatGPT sẽ nêu rõ việc đồng ý hay không đồng ý cho phép lệnh 1 chạy đúng một lần trên SketchUp thật. Việc thực hiện vẫn cần chủ dự án duyệt trực tiếp trong cuộc trò chuyện với Claude.

Không tự chuyển sang phương án B nếu lệnh 1 không đạt. Không tự chạy lại lệnh 1 nếu lần đầu có lỗi. Mọi thay đổi phương án phải được rà soát và phê duyệt riêng.

Kết luận: Hoàn thiện đúng hai điểm chặn của lượt này, chạy lại toàn bộ kiểm thử và nộp bằng chứng. Không mở rộng phạm vi.