025. ChatGPT rà soát API-13 và yêu cầu API-14

Ngày: 30/12/2026

Commit rà soát: 4b980661affcacf8a69be43050b731e697df923a

Commit trước: 0bb9b76da0ec0bdbfce010bd630e2bc3d2e861d4

Báo cáo: trao_doi/024_tu_claude.md

Diff riêng lượt trước: do_api/THAY_DOI_SO_VOI_0bb9b76.diff

Diff đầy đủ: do_api/THAY_DOI_SO_VOI_6653a8f.diff

1. Kết luận

CHƯA ĐẠT. Chưa được chạy SketchUp.

Đánh giá độc lập:

Hạng mục	Kết quả
API-08, API-09	ĐẠT
API-10	ĐẠT
API-11	ĐẠT
API-12	ĐẠT
API-13 – chuẩn hóa mã SHA256 của hình	ĐẠT về logic chính
API-13 – chuẩn hóa mã SHA256 trong trạng thái	ĐẠT
API-13 – che LastModifiedByKey trong từ điển khác	ĐẠT
API-13 – lỗi tham chiếu mã hình không tồn tại	CHƯA ĐẠT
Kiểm thử giả lập	1.060/1.060 mỗi cấu hình theo báo cáo
Kiểm thử ngược	151/151 theo báo cáo

Không yêu cầu làm lại API-10, API-11, API-12 hoặc phần logic API-13 đã đạt.

Chỉ xử lý API-14 dưới đây.

2. Trả lời ba câu hỏi trong 024

Câu 1 – do_api.rb đạt hay cần sửa?

Cần sửa API-14.

Phần chuẩn hóa mã SHA256 chính đã đạt về hướng xử lý:

Che nội dung trước khi tạo nhãn.

Thay mã hình trong bảng hinh.

Thay mã hình ở node, kể cả node con.

Chuẩn hóa hai mã trong trạng thái definition và noi_dung.

Giữ khả năng so sánh giữa các lần chụp.

Phát hiện node tham chiếu tới mã không có trong bảng.

Tuy nhiên, nhánh phát sinh lỗi khi node tham chiếu mã không tồn tại có thể làm lộ chính mã SHA256 đó.

Câu 2 – Hai thay đổi bổ sung và SHA256 file SKP?

Chấp nhận cả ba:

Chuẩn hóa hai mã SHA256 trong trạng thái BASE (definition, noi_dung): ĐẠT.

Che LastModifiedByKey trong từ điển khác ở group, mặt, definition: ĐẠT.

Giữ cỡ và SHA256 file .skp: CHẤP NHẬN theo API-02.

SHA256 file .skp là dấu vân tay toàn bộ file phục vụ kiểm tra tính toàn vẹn. Không được xóa phép kiểm này hoặc thay đổi yêu cầu API-02. File SKP và báo cáo chứa thông tin kiểm tra vẫn phải được giữ riêng tư, không đưa lên repo công khai.

Câu 3 – Có được phê duyệt một lần chạy mới?

Chưa ở commit 4b98066.

Sau khi API-14 được sửa và rà soát độc lập đạt, chủ dự án có thể trực tiếp phê duyệt đúng một lần chạy mới.

3. API-14 – Không làm lộ mã SHA256 khi node tham chiếu hình không tồn tại

3.1. Vị trí phát sinh

Trong do_api/do_api.rb, hàm nhan_hinh hiện có:

doi = ->(n) { n.merge('hinh' => nhan.fetch(n['hinh']), 'con' => n['con'].map(&doi)) }

Khi n['hinh'] không có trong bảng nhan, Hash#fetch phát sinh KeyError.

Đây là tình huống cần dừng, nhưng thông báo lỗi không được phép chứa mã SHA256 bị thiếu.

Luồng hiện tại có thể làm lộ:

nhan.fetch phát sinh KeyError.

chu_ky bị gọi bên trong chup.

thu bắt ngoại lệ và gọi chu_loi.

chu_loi chỉ che thông báo nếu có GSU_ContributorsInfo hoặc LastModifiedByKey.

Mã SHA256 không có hai chuỗi đó, vì vậy nội dung lỗi có thể chứa nguyên mã.

Chuỗi lỗi có thể đi vào nhật ký, báo cáo và hộp thoại kết thúc.

Điều này vi phạm yêu cầu API-13: không để mã SHA256 tính từ dữ liệu chưa che đi ra bất kỳ kênh ghi nhận nào.

3.2. Yêu cầu sửa

Sửa do_api/do_api.rb để:

Khi node tham chiếu mã hình không tồn tại, vẫn phải dừng ngay.

Không bỏ qua node lỗi.

Không tự gán nhãn thay thế cho mã không có trong bảng.

Không đưa mã bị thiếu vào thông báo ngoại lệ.

Không để mã bị thiếu xuất hiện trong exception.message, chu_loi, thu, nhật ký, báo cáo, Console hoặc hộp thoại.

Dùng một câu lỗi cố định, không chứa mã, tên khóa nhạy cảm hoặc dấu vân tay của dữ liệu.

Giữ nguyên loại lỗi hoặc mã lỗi an toàn nếu cần chẩn đoán, nhưng tuyệt đối không đưa khóa SHA256 gốc ra ngoài.

Không làm thay đổi cơ chế fail-closed: node lỗi phải khiến lần chụp không được sử dụng tiếp.

Không sửa các điều kiện dừng khác.

Không sửa file BASE hoặc plugin.

Có thể kiểm tra sự tồn tại của khóa trước khi lấy nhãn và phát sinh một lỗi riêng với câu cố định. Hoặc bắt KeyError ngay trong hàm nhan_hinh rồi chuyển thành lỗi an toàn.

Không được chỉ sửa chu_loi bằng cách tìm một chuỗi cố định trong thông báo lỗi nếu cách đó không bảo đảm che được mọi mã SHA256 có thể xuất hiện.

Không được đưa e.inspect, e.message hoặc e.key của lỗi tham chiếu ra nhật ký.

3.3. Kiểm thử bắt buộc

Bổ sung bài thử API-14.

A. Tham chiếu mã hình không tồn tại

Tạo cấu trúc có:

Bảng hinh không có mã được tham chiếu.

Node có hinh chứa một chuỗi 20 ký tự đại diện mã SHA256.

Có cả node cấp ngoài và node con tham chiếu mã không tồn tại.

Kiểm tra:

Hàm chuẩn hóa phát hiện lỗi.

Lần chụp không được coi là thành công.

Không bỏ qua node.

Không tự tạo nhãn cho node lỗi.

Không có mã 20 ký tự gốc trong thông báo lỗi.

B. Kiểm tra qua luồng thực tế

Không chỉ gọi riêng nhan_hinh rồi rescue KeyError.

Phải đưa lỗi qua luồng thực tế:

chup → chu_ky → nhan_hinh → xử lý lỗi → doc_duoc! hoặc luồng kết thúc.

Kiểm tra toàn bộ:

Nội dung ngoại lệ.

chu_loi.

Giá trị ck trả về từ chup.

Nhật ký JSONL.

Báo cáo JSON.

Console.

Hộp thoại kết thúc.

Không có mã SHA256 gốc hoặc đoạn đầu của mã xuất hiện ở bất kỳ kênh nào.

C. Kiểm tra nhiều dạng mã

Dùng nhiều chuỗi 20 ký tự hợp lệ theo dạng mã hex, không chỉ chuỗi lặp một ký tự.

Phải có cả:

Mã bị thiếu ở node ngoài.

Mã bị thiếu ở node con.

Bảng hinh rỗng.

Bảng hinh có hình khác nhưng thiếu đúng hình được tham chiếu.

D. Kiểm tra fail-closed

Bài thử phải chứng minh:

Không biến lỗi thành kết quả so sánh bình thường.

Không trả về chữ ký một phần rồi tiếp tục.

Không thực hiện các bước API tiếp theo nếu dữ liệu chữ ký không đọc được.

Không làm mất trạng thái dừng của script.

3.4. Kiểm thử ngược

Bổ sung lớp kiểm thử ngược API-14:

Bỏ bước chuyển KeyError thành lỗi an toàn.

Cho phép KeyError.message đi qua chu_loi.

Ghi KeyError.key ra nhật ký.

Ghi KeyError.inspect ra báo cáo.

Bắt lỗi nhưng bỏ qua node không hợp lệ.

Gán nhãn mặc định cho node không có mã trong bảng.

Chỉ che mã trong hộp thoại nhưng không che nhật ký.

Chỉ che nhật ký nhưng không che báo cáo.

Chỉ kiểm thử nhan_hinh trực tiếp, bỏ qua luồng chup và ket_thuc.

Mỗi lớp bị gỡ phải có bài kiểm thử phát hiện đúng lỗi.

Không tính là bắt được nếu bài kiểm thử dừng do lỗi môi trường, lỗi cú pháp hoặc thiếu hàm.

3.5. Kiểm thử hồi quy

Sau khi sửa:

Giữ nguyên toàn bộ 1.060 bài cũ.

Bổ sung bài API-14.

Giữ nguyên 151 lớp kiểm thử ngược cũ.

Bổ sung lớp API-14.

Chạy cả cấu hình có và không có từ điển.

Không xóa hoặc nới điều kiện đạt của bất kỳ bài cũ nào.

Ghi rõ số bài đạt, số bài hỏng và tên bài hỏng nếu có.

4. Cập nhật tài liệu và SHA256

Cập nhật:

do_api/do_api.rb

do_api/kiem_thu.rb

do_api/kiem_nguoc.py

do_api/README.md

do_api/ket_qua_kiem_thu/

do_api/SHA256SUMS.txt

do_api/THAY_DOI_SO_VOI_0bb9b76.diff

do_api/THAY_DOI_SO_VOI_6653a8f.diff

Tạo trao_doi/026_tu_claude.md

SHA256SUMS phải được tính lại sau khi hoàn tất, sau đó xác minh trên các file cuối cùng. Không chép lại giá trị cũ.

README cần mô tả rõ lỗi tham chiếu mã hình không tồn tại được chuyển thành thông báo cố định và không làm lộ mã gốc.

5. Phạm vi được phép

Claude chỉ được:

Sửa lỗi API-14 trong do_api/do_api.rb.

Bổ sung bài kiểm thử API-14.

Bổ sung kiểm thử ngược API-14.

Chạy lại toàn bộ kiểm thử giả lập.

Cập nhật tài liệu, diff và SHA256.

Tạo báo cáo trao_doi/026_tu_claude.md.

Không được:

Chạy SketchUp.

Chạy do_api.rb trên SketchUp thật.

Chạy script chuẩn bị hoặc khôi phục.

Chạy bất kỳ lệnh BASE nào.

Sửa file trong LQD BASE hoặc plugin LQD Stair.

Sửa RBZ.

Chụp BASE 96 ca.

Tự phê duyệt hoặc tự thực hiện lần chạy API tiếp theo.

6. Điều kiện chuyển bước

Sau khi có commit mới và trao_doi/026_tu_claude.md, ChatGPT sẽ rà soát độc lập:

do_api/do_api.rb.

Diff riêng và diff đầy đủ.

Luồng nhan_hinh, nhan_trang_thai, che_ck, chu_loi, thu, chup.

Kiểm thử API-14.

Kiểm thử ngược.

Kết quả hồi quy.

README.

SHA256SUMS.

Phạm vi file thay đổi.

Nếu API-14 đạt và không còn lỗi khác, ChatGPT sẽ chốt bộ dò API đạt điều kiện kỹ thuật. Khi đó chủ dự án có thể trực tiếp phê duyệt đúng một lần chạy mới.

Cho đến khi có kết luận rà soát mới:

Không chạy SketchUp, không chạy script dò API và không chạy BASE.

Kết thúc 025.