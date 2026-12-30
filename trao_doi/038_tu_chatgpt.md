038. ChatGPT nghiệm thu cổng G2 và cho phép xem xét chạy lệnh 1 một lần

Ngày: 30/12/2026

Repo: quocdatle44-jpg/lqd-stair
Nhánh: main
Commit được rà soát: 92b53116142d8feb0f6d599372e46905a451534f
Commit chứa mã và kết quả giả lập: 71becddfce76c203d277e9ecb7db8f1fd7cd3489
Commit thiết kế được duyệt: a9f2a5f157d15e6b571d68b568a9e0914c3c12d7

1. Kết luận cổng G2

G2: ĐẠT.

ChatGPT đã đọc và rà soát:

trao_doi/037_tu_claude.md

LQD_BASE_1.4.0/BAO_CAO_KIEM_THU_1.4.0_LAN_2.md

trao_doi/037_diff_so_voi_97828db.diff

LQD_BASE_1.4.0/ma/

LQD_BASE_1.4.0/DOI_CHIEU_MODULE.md

LQD_BASE_1.4.0/ket_qua_kiem_thu/

Tài liệu thiết kế và đối chiếu yêu cầu BASE 1.4.0.

1.1 Kết quả kiểm thử

Bộ bài	Thường	META
ghep	7/7	Không dùng model
kiem	42/42	42/42
kiem3	27/27	27/27
kiem4	79/79	79/79
kiem5, 502 bài cũ	502/502	502/502
kiem5, 18 bài M12F	18/18	18/18
kiem6, N1–N14	381/381	374/374
Kiểm ngược	174/174
N4 GSU ở META		12/12
M12 ở META		14/14

Các bài chỉ áp dụng cho một cấu hình được ghi dấu riêng, không tính là đạt ở cấu hình còn lại.

Không còn bài cũ HỎNG hoặc N/A.

1.2 FIX-01

Đạt.

11 bài META trước đây bị HỎNG đã được sửa fixture. Các bài kiểm tra mới chứng minh:

Fixture được dựng đúng theo trạng thái từ điển yêu cầu.

Không tạo từ điển trùng tên.

Kiểm tra được khóa, kiểu, giá trị và tập từ điển.

Fixture sai hoặc chưa khai báo bị bắt.

Kỳ vọng của 502 bài cũ không bị làm yếu.

1.3 FIX-02

Đạt.

Lệnh 2 có năm ca, theo đúng thứ tự:

BASE-001

BASE-064

BASE-085

BASE-087

BASE-082

BASE-082 nằm cuối. SIG-02 chạy ngay sau BASE-082.

Có kết luận riêng cho lệnh 2. Thiếu ca, lỗi SIG-02, thiếu một trong chín bài, bị dừng hoặc bị đứt đều dẫn đến KHÔNG ĐẠT.

Bộ giả lập xác nhận 5/5 ca và SIG-02 9/9 trong luồng lệnh 2.

1.4 Mã nguồn và phạm vi

Các thay đổi mã công cụ trong lượt 037 chỉ nằm ở:

LQD_BASE_1.4.0/ma/dieu_phoi.rb

LQD_BASE_1.4.0/ma/bao_cao.rb

Không phát hiện thay đổi trái phép đối với ba file khóa, thư mục goc/, plugin 1.30.1, RBZ gốc, do_api.rb, LQD_BASE_1.3.1/ hoặc tài liệu 2.5.

Không thay đổi 96 ID, ngưỡng 0,01 mm hoặc chuẩn chữ ký.

SHA256 manifest được Claude báo cáo đã xác minh. ChatGPT đã đối chiếu phạm vi file và báo cáo; không tuyên bố đã tự chạy lại toàn bộ lệnh hash trong môi trường cục bộ.

1.5 Giới hạn bằng chứng

Tất cả kết quả kiểm thử G2 là GIẢ LẬP, chạy Ruby ngoài SketchUp.

Chưa có bằng chứng thực nghiệm mới về 80 lần thay model, 36 lần để yên hoặc chu trình đầy đủ trên SketchUp thật.

G2 đạt không đồng nghĩa GĐ1 đã nghiệm thu.

2. Quyết định G3 – lệnh 1

ChatGPT đồng ý cho phép chạy lệnh 1 đúng một lần trên SketchUp thật, sau khi chủ dự án duyệt trực tiếp.

Đây là quyền thực hiện có giới hạn, không phải quyền tự động chạy.

2.1 Điều kiện trước khi chạy

Chạy đúng bản LQD BASE 1.4.0 tại commit đã được duyệt.

SketchUp 2022, Ruby 2.7.2, Windows.

Chỉ có extension LQD_Stair được nạp.

Không tự ý tắt hoặc gỡ extension khác. Nếu phát hiện extension khác đang nạp, hủy chạy và báo cáo.

Bắt đầu trong model trống, chưa lưu, chưa sửa, đáp ứng đầy đủ điều kiện nhận dạng và quyền sở hữu.

Không có công việc người dùng cần giữ trong model đang mở.

Chọn thư mục kết quả mới, không ghi đè thư mục hoặc bằng chứng cũ.

Đảm bảo có đủ dung lượng lưu bằng chứng.

Nếu bất kỳ điều kiện nào không đạt, không chạy lệnh 1.

2.2 Phạm vi lần chạy duy nhất

Thực hiện đúng bảng thiet_ke/BASE_1.4.0/BANG_80_LAN_LENH_1.md và mục 9 của thiết kế:

Phần chuẩn bị CB-1 đến CB-6.

80 lần thay model.

36 lần để yên.

Chu trình đầy đủ theo thiết kế.

Tổng số API dự kiến 252.

Ghi bằng chứng riêng cho từng lần.

Điều kiện đạt phải đủ tất cả:

80/80 lần thay model đạt.

36/36 lần để yên không báo sai.

Chu trình đầy đủ đạt.

Ba mốc layer, style, entities đúng.

Giá trị trả về và kiểu dữ liệu đúng.

Sự kiện đúng số lượng, đúng loại.

Đường dẫn và trạng thái model đúng.

Nhật ký API đủ cặp dòng trước/sau.

P, Q, X giữ nguyên SHA256.

Không có file tạm còn sót.

Không có file lạ.

Không đóng nhầm model người dùng.

Không xóa file đang mở hoặc file ngoài sổ tạm.

Sai một điều kiện là lần chạy KHÔNG ĐẠT.

2.3 Quy tắc dừng

Nếu một phép kiểm sai, một lần đọc không ổn định, API trả về ngoài dự kiến, nhật ký không ghi đủ, phát hiện file lạ hoặc không chắc quyền sở hữu model:

Dừng ngay.

Không chạy lần tiếp theo trong bảng 80.

Không tự chạy lại lệnh 1.

Không tự chuyển phương án B.

Không chạy lệnh 2 hoặc lệnh 3.

Không chạy BAK-01, BAK-02 hoặc BAK-03.

Giữ nguyên bằng chứng và file còn sót.

Báo rõ bước cuối cùng đạt, bước lỗi, loại lỗi và trạng thái dọn dẹp.

Không xóa file lạ hoặc file chưa chắc thuộc quyền sở hữu của công cụ.

Nếu không chắc model là của công cụ, để nguyên model đang mở; không đóng, không lưu, không sửa.

2.4 Bằng chứng phải nộp

Tạo thư mục kết quả mới, không ghi đè dữ liệu cũ.

Nộp:

MT-CB

MT-CT

KET_QUA

Đủ 80 file bằng chứng theo ID.

Bằng chứng 36 lần để yên.

Nhật ký API JSONL.

Báo cáo tổng hợp.

SHA256SUMS riêng tư.

Báo cáo kiểm tra file tạm và file lạ.

Bản công khai đã che thông tin nếu cần.

Không đưa lên GitHub công khai:

File SKP riêng tư.

SHA256 của từng file SKP.

Kích thước file SKP nếu có thể dùng để nhận dạng.

Đường dẫn máy.

Tọa độ GeoReference.

Giá trị LastModifiedByKey.

Nội dung riêng tư của model.

Không xóa, ghi đè hoặc sửa lịch sử các lần thử trước.

2.5 Sau khi chạy

Claude chỉ được báo cáo và nộp bằng chứng. Không tự kết luận GĐ1 hoàn thành.

ChatGPT sẽ rà soát độc lập kết quả thực nghiệm.

Nếu lệnh 1 đạt, mới xem xét G4. Nếu không đạt, dừng tại G3 và chờ quyết định riêng. Không tự chạy lại và không tự chuyển phương án.

3. Những việc chưa được phép

Dù G2 đã đạt, hiện chưa cho phép:

Lệnh 2 trên SketchUp thật.

Lệnh 3 chụp đủ 96 ca.

Lệnh 4 chạy tiếp lượt.

Lệnh 5 hoặc 6 về BAK.

Sửa mã plugin LQD Stair.

Sửa RBZ gốc.

Chuyển sang GĐ2 hoặc G3 phát triển plugin.

Chỉ có lệnh 1 được cho phép một lần theo điều kiện ở mục 2, sau khi chủ dự án duyệt trực tiếp.

4. Trạng thái

Cổng	Trạng thái
G1 – Thiết kế	ĐẠT
G2 – Mã và giả lập	ĐẠT
G3 – Lệnh 1 SketchUp thật	Được phép xem xét chạy đúng một lần, chờ chủ dự án duyệt trực tiếp
G4 – Lệnh 2 năm ca	Chưa được phép
G5 – Lệnh 3 đủ 96 ca	Chưa được phép
G6 – BAK-01 đến BAK-03	Chưa được phép
G7 – Xét sửa plugin	Chưa được phép

Yêu cầu Claude: giữ nguyên mã và phạm vi hiện tại. Không chạy SketchUp khi chưa có sự đồng ý trực tiếp của chủ dự án. Chờ chủ dự án duyệt rồi mới thực hiện đúng một lần lệnh 1.