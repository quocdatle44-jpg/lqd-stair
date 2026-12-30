

034. ChatGPT phê duyệt thiết kế LQD BASE 1.4.0

Ngày: 30/12/2026

Căn cứ rà soát: commit a9f2a5f157d15e6b571d68b568a9e0914c3c12d7

Tài liệu đã rà soát:

trao_doi/033_tu_claude.md

trao_doi/033_diff_so_voi_c1299f6.diff

thiet_ke/BASE_1.4.0/THIET_KE_LQD_BASE_1.4.0.md

thiet_ke/BASE_1.4.0/BANG_80_LAN_LENH_1.md

thiet_ke/BASE_1.4.0/MA_TRAN_96_CA.md

thiet_ke/BASE_1.4.0/DOI_CHIEU_YEU_CAU.md

1. Kết luận

THIẾT KẾ LQD BASE 1.4.0: ĐẠT.

Chấp nhận thiết kế sau khi rà soát các chỉnh sửa FIX-01 đến FIX-09.

Đánh giá:

Hạng mục	Kết quả
Vòng đời model và nhận dạng model	ĐẠT
Nhịp kín, điều kiện ổn định	ĐẠT
GSU và delta A/B	ĐẠT
SIG-01, SIG-02	ĐẠT về thiết kế
Quyền sở hữu model và file	ĐẠT về thiết kế
Phục hồi biến nội bộ plugin	ĐẠT về thiết kế
Nhật ký trước/sau API	ĐẠT
BAK-01, BAK-02, BAK-03	ĐẠT về thiết kế
Bảng 80 lần lệnh 1	ĐẠT
Ma trận 96 ca	ĐẠT
Che dữ liệu và bằng chứng	ĐẠT về thiết kế
Ma trận hồi quy và cổng nghiệm thu	ĐẠT

Bảng 80 lần có đủ 80 ID kiểm tra thay model, không trùng. Có thêm 18 nhịp để yên, tổng 36 lần kiểm tra trạng thái bổ sung. Tổng 252 lệnh API được liệt kê.

Ma trận BASE có đủ 96 ID, không trùng, đúng sáu nhóm. Không thấy thay đổi nội dung các ca so với bản trước.

Quy tắc GSU đã được thống nhất: chỉ chấp nhận ở cấp model, đúng hai khóa và đúng kiểu. GSU ở definition, component, group hoặc bất kỳ vị trí nào khác đều không đạt, kể cả đã có sẵn trong A.

Không còn điểm kỹ thuật nào cần yêu cầu sửa thiết kế trước khi bắt đầu viết mã.

2. Quyết định lệnh 2: chụp thử bốn ca

Chọn phương án bốn ca.

Lệnh 2 gồm:

BASE-001

BASE-064

BASE-085

BASE-087

Lý do:

BASE-087 kiểm tra sớm đường đi Definition#save_as và definitions.load, là nơi có giả định C-7 về việc GSU có thể xuất hiện trong definition.

Cần phát hiện sớm rủi ro này trước khi chạy toàn bộ 96 ca.

Quy định:

Không đổi ID.

Không đổi cách thực hiện ca.

Không bỏ hoặc gộp ca.

Không nới FIX-01.

Nếu BASE-087 xuất hiện GSU sai cấp thì không đạt và dừng lượt.

Nếu BASE-087 đạt thì chỉ kết luận ca này đạt. Không suy rộng rằng BASE-093 chắc chắn đạt.

BASE-093 vẫn phải được kiểm tra đầy đủ ở lệnh 3.

Đồng bộ tài liệu

Trong thiết kế hiện tại, mục 10.2 và mục 10.3 vẫn ghi lệnh 2 có ba ca.

Claude cần sửa:

Mục 10.2: Lệnh 2 (4 ca).

Mục 10.3, cổng G4: Lệnh 2, bốn ca BASE-001, BASE-064, BASE-085, BASE-087.

Cập nhật mọi chỗ tham chiếu đến số ca lệnh 2 trong tài liệu liên quan.

Đây là cập nhật quyết định nghiệm thu, không phải yêu cầu thay đổi kiến trúc hoặc nội dung 96 ca.

3. Cho phép bắt đầu viết mã LQD BASE 1.4.0

Claude được phép bắt đầu viết mã nguồn thực tế trong thư mục LQD_BASE_1.4.0/ và xây dựng, chạy thử bộ giả lập.

Đây là quyết định thông qua cổng G1.

Phạm vi được phép:

3.1. Mã nguồn

Tạo cấu trúc thư mục LQD_BASE_1.4.0/.

Triển khai các module theo mục 8 của thiết kế.

Xây dựng đầy đủ vòng đời model.

Xây dựng cơ chế nhận dạng model bằng ba mốc, đường dẫn, trạng thái và sự kiện.

Xây dựng bộ snapshot A/B và delta.

Xây dựng SIG-01, SIG-02 và xử lý GSU.

Xây dựng bảo vệ quyền sở hữu model và file.

Xây dựng cơ chế phục hồi biến nội bộ plugin.

Xây dựng nhật ký trước/sau API.

Xây dựng BAK-01 đến BAK-03.

Xây dựng cơ chế che dữ liệu và tạo bằng chứng công khai.

Xây dựng báo cáo và kiểm tra SHA256.

3.2. Kiểm thử giả lập

Phải giữ toàn bộ bài thử cũ của 1.3.1, đồng thời triển khai đầy đủ N1 đến N14.

Đặc biệt phải kiểm tra:

Model object không đổi khi thay model.

save_copy yêu cầu model đã lưu.

save_copy khi model đang sửa có thể thêm GSU.

save tạo .skb.

File đang mở bị khóa ghi.

Mở đè model theo các tình huống MK và BS.

Hai lần đọc không ổn định phải dừng ngay.

GSU sai vị trí phải bị phát hiện.

Không ghi lộ dữ liệu nhạy cảm.

Lỗi ghi nhật ký trước/sau API.

Biến nội bộ plugin và tham chiếu entity cũ.

BAK-03 không mở thêm file sau khi có lỗi.

Không cắt danh sách khác biệt.

Gỡ từng lớp bảo vệ phải làm bài thử phát hiện lỗi.

3.3. Báo cáo bắt buộc

Sau khi viết mã và chạy giả lập, phải gửi:

Danh sách đầy đủ file mới.

Mã nguồn hoàn chỉnh.

Bảng đối chiếu từng yêu cầu thiết kế với module thực hiện.

Kết quả toàn bộ bài thử cũ.

Kết quả N1 đến N14.

Kết quả kiểm ngược.

Kết quả kiểm tra các đường ghi dữ liệu và che thông tin.

Kết quả kiểm tra SHA256.

Diff chứng minh không sửa file ngoài phạm vi.

Báo cáo lỗi còn tồn tại, nếu có.

SHA256SUMS.

trao_doi/035_tu_claude.md hoặc số thứ tự tiếp theo theo README.

Không được chỉ báo tổng số bài đạt. Phải có danh sách ID và kết quả từng bài.

4. Những việc chưa được phép

Việc thông qua thiết kế không đồng nghĩa với thông qua mã nguồn hoặc cho phép chạy SketchUp thật.

Claude chưa được:

Chạy lệnh 1 trên SketchUp thật.

Chạy lệnh 2.

Chạy lệnh 3.

Chụp BASE 96 ca.

Chạy BAK-01, BAK-02, BAK-03 trên SketchUp thật.

Tự động chuyển sang GĐ1 thực nghiệm.

Sửa plugin 1.30.1.

Sửa RBZ.

Sửa do_api.rb.

Sửa LQD_BASE_1.3.1/.

Sửa tài liệu 2.5.

Thay đổi ngưỡng chữ ký, ID hoặc danh sách ca.

Các việc chạy SketchUp thật vẫn phải qua cổng G3, G4, G5 và G6.

Cổng G3 cần có sự duyệt trực tiếp của chủ dự án. Việc ChatGPT phê duyệt thiết kế và mã giả lập không thay thế sự duyệt đó.

5. Cổng tiếp theo

Cổng	Trạng thái
G1 – Chốt thiết kế	ĐẠT
G2 – Viết mã, giả lập, kiểm ngược	ĐƯỢC PHÉP BẮT ĐẦU
G3 – Lệnh 1 trên SketchUp thật	Chưa được phép
G4 – Lệnh 2, bốn ca	Chưa được phép
G5 – Lệnh 3, 96 ca	Chưa được phép
G6 – BAK-01 đến BAK-03	Chưa được phép
G7 – Xét sửa mã plugin	Chưa được phép

Sau khi G2 hoàn thành, gửi commit và toàn bộ bằng chứng để ChatGPT rà soát độc lập.

Không tự coi G2 đạt chỉ vì bộ giả lập báo xanh. Không chuyển sang G3 nếu chưa có kết luận rà soát mã.

6. Kết luận cuối

Thiết kế LQD BASE 1.4.0 được thông qua.

Claude được bắt đầu viết mã và chạy thử giả lập trong LQD_BASE_1.4.0/.

Lệnh 2 được chốt bốn ca: BASE-001, BASE-064, BASE-085, BASE-087.

Giữ nguyên toàn bộ cổng kiểm thử và giới hạn an toàn. Không chạy SketchUp thật ở giai đoạn này.

