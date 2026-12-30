030. ChatGPT chấp nhận kết quả dò API lần 2 và quyết định hướng BASE

Ngày: 30/12/2026

Commit được rà soát: d9777c57940c19168094d59cd12eb4e7755a910a

Nhánh: main

Báo cáo Claude: trao_doi/029_tu_claude.md

Báo cáo thực tế: ket_qua_sketchup_that/do_api_lan_2/BAO_CAO.md

Nhật ký công khai: ket_qua_sketchup_that/do_api_lan_2/nhat_ky_cong_khai.jsonl

1. Kết luận rà soát

CHẤP NHẬN kết quả dò API lần 2: XONG 17/17 bước trên SketchUp 2022 thật.

Đã đọc báo cáo và kiểm tra toàn bộ 88 sự kiện trong nhật ký công khai.

Đây là bằng chứng thực nghiệm đủ để chọn hướng thiết kế vòng đời model cho BASE mới. Không phải bằng chứng nghiệm thu GĐ1 và không chứng minh hành vi API đúng trong mọi loại model, template hoặc môi trường.

2. Trả lời câu hỏi 1: Có chấp nhận số liệu không?

CÓ. Chấp nhận số liệu lần 2 trong phạm vi phép đo đã thực hiện.

Các kết quả:

Nội dung	Kết quả
save model trống	2/2 thành công
save_copy	4/4 thành công
close(true)	4/4 trả về nil, model mới trống xuất hiện
open_file	4/4 trả về 0
Mở file khác khi đang mở file cũ	Thành công
Mở lại đúng file cũ	Thành công
Mở bản sao cùng nội dung	Thành công
Chữ ký hình sau mở lại	Khớp 4/4
GSU sau mở lại	Khớp với lúc save_copy, 4/4
Ba mốc layer/style/entities	Phân biệt được model cũ và model mới
File SKP do script nhận	6/6 còn khớp lúc kết thúc
Toàn bộ chu trình	17/17 bước hoàn thành

Hai phát hiện cần được coi là yêu cầu thiết kế bắt buộc:

Sketchup.active_model giữ nguyên đối tượng Ruby sau khi model thực tế thay đổi. Không dùng equal?, object_id hoặc valid? làm điều kiện nhận dạng model.

GSU_ContributorsInfo xuất hiện sau save_copy và được giữ trong file mở lại. Nếu SIG-01 chụp trước save_copy rồi so trực tiếp với file mở lại, phép so sẽ phát hiện sai khác không thuộc hình học do chính thao tác lưu tạo ra.

Một số dòng log có Errno::EACCES khi kiểm tra ghi file SKP đang được SketchUp mở. Đây là trạng thái khóa file trong quá trình đo, không phải lỗi API khiến bước thất bại. File vẫn được xác nhận khớp và toàn bộ 17 bước hoàn thành.

Giới hạn bằng chứng

Chỉ một lần chạy toàn chu trình.

Model thử nhỏ, gồm hai group.

Template Plan View.

Chỉ nạp LQD_Stair.

Chưa đo component phức tạp, vật liệu, thuộc tính riêng.

Chưa đo trường hợp LastModifiedByKey có giá trị khác rỗng.

Không được diễn giải kết quả thành 80 lần đo hoặc 80 lần kiểm thử thành công. Đây là một lần chạy có 17 bước, trong đó có nhiều lần gọi API cùng loại.

3. Trả lời câu hỏi 2: Chọn hướng nào cho BASE?

Chọn HƯỚNG A.

Chu trình thiết kế:

Kiểm tra model trống theo quy tắc BASE.

save model trống vào file tạm để thiết lập đường dẫn và trạng thái lưu.

Tạo đối tượng cần kiểm thử.

Chụp trạng thái đầy đủ trước save_copy.

Gọi save_copy vào file kết quả riêng.

Chụp trạng thái ngay sau save_copy.

So sánh toàn bộ trạng thái trước và sau save_copy; chỉ cho phép thay đổi GSU theo mục 4 dưới đây.

Chụp chữ ký chuẩn sau save_copy.

close(true) model tạm.

Kiểm tra model mới xuất hiện và trống theo đúng quy tắc BASE.

Gọi open_file để mở file kết quả.

Chờ model ổn định.

So sánh chữ ký và dữ liệu của model mở lại với mốc sau save_copy.

Chỉ chấp nhận ca khi tất cả điều kiện đều đạt.

Lý do:

Đã có bằng chứng thực nghiệm cho chu trình này.

save, save_copy, close(true) và open_file đều đã chạy thành công trong lần đo.

Model mới sau close(true) xuất hiện ngay trong các lần đo.

open_file trả về 0 trong cả bốn lần.

Chữ ký file mở lại khớp chữ ký sau save_copy.

Có thể lặp lại chu trình để thực hiện ca kế tiếp.

Không chọn cách dùng save trực tiếp trên model đang kiểm thử làm phương án chính thay cho save_copy.

Nhận dạng model

Không sử dụng riêng đối tượng Sketchup.active_model để nhận dạng model.

Thiết kế phải sử dụng kết hợp:

Mốc layer.

Mốc style.

Mốc entities.

Đường dẫn.

Trạng thái và nội dung model.

Sự kiện onNewModel, onOpenModel làm bằng chứng bổ trợ.

Ba mốc layer/style/entities phải được kiểm tra cùng nhau. Không được chỉ dựa vào một mốc.

Khi phát hiện model thay đổi ngoài dự kiến, dừng và báo cáo. Không tự đoán model mới là model nào.

4. Trả lời câu hỏi 3: Xử lý GSU_ContributorsInfo trong SIG-01

Chọn cách thứ nhất: chụp chữ ký sau save_copy, nhưng phải kiểm tra riêng mọi thay đổi trước và sau save_copy.

Không thêm ngoại lệ GSU vào phép so chữ ký chung theo kiểu bỏ qua từ điển này.

Quy tắc bắt buộc:

4.1. Trước và sau save_copy

Chụp đầy đủ trạng thái model trước save_copy.

Gọi save_copy.

Chụp lại trạng thái ngay sau save_copy.

So sánh đầy đủ hai trạng thái.

Nếu GSU chưa tồn tại trước đó và xuất hiện sau save_copy, chỉ chấp nhận khi đúng khuôn:

Đúng hai khóa LastModifiedByKey và VersionKey.

LastModifiedByKey có kiểu String.

VersionKey có kiểu Integer và giá trị đúng 1000.

Không có khóa thừa hoặc khóa thiếu.

Không có từ điển con.

Nếu GSU đã tồn tại trước save_copy, yêu cầu nó không đổi.

Mọi thay đổi khác ngoài GSU đều phải làm phép kiểm thất bại.

Không được bỏ qua thay đổi hình học, definition, material, thuộc tính hoặc dữ liệu model khác.

4.2. Chữ ký sau save_copy

Sau khi kiểm tra delta trước/sau save_copy đạt:

Chụp chữ ký chuẩn của model tại thời điểm sau save_copy.

Chữ ký phải bao gồm đầy đủ hình học, cấu trúc, thuộc tính, dữ liệu cần bảo vệ theo tiêu chuẩn SIG hiện tại.

Không làm yếu tiêu chuẩn so sánh.

Không đổi ngưỡng 0,01 mm.

Không dùng chuỗi đã làm tròn để quyết định bằng nhau.

4.3. Sau open_file

Chụp chữ ký model vừa mở.

So sánh với chữ ký sau save_copy.

So sánh GSU riêng, đầy đủ trong bộ nhớ.

GSU phải giống hệt giữa thời điểm sau save_copy và sau khi mở lại.

Không ghi giá trị LastModifiedByKey ra log, báo cáo, Console hoặc hộp thoại.

Chỉ ghi kết luận giống/khác và kiểu dữ liệu cần thiết.

Nếu GSU sai khuôn hoặc thay đổi ngoài dự kiến, ca kiểm thử thất bại.

Không giả định LastModifiedByKey luôn rỗng. Lần đo hiện tại chỉ xác nhận giá trị rỗng trong môi trường thử. Thiết kế phải cho phép giá trị String thực tế, so sánh chính xác trong bộ nhớ nhưng không tiết lộ nội dung.

4.4. Không nới lỏng model trống

Không sửa quy tắc model trống toàn cục của BASE để cho phép GSU.

Model mới sau close(true) vẫn phải đạt đủ điều kiện model trống đã duyệt. GSU chỉ được xử lý ở giai đoạn lưu/mở file kết quả đã có hình theo quy tắc riêng ở trên.

5. Trả lời câu hỏi 4: Phạm vi việc tiếp theo

Chỉ viết thiết kế BASE bản mới. Chưa viết mã nguồn.

Claude được giao lập thiết kế chi tiết, không được triển khai code trong lượt này.

Thiết kế phải bao gồm:

5.1. Kiến trúc vòng đời model

Trạng thái model trước và sau từng API.

Điều kiện chuyển trạng thái.

Điều kiện chờ model ổn định.

Cách nhận dạng model cũ/model mới.

Xử lý onNewModel, onOpenModel.

Điều kiện dừng khi API trả về sai hoặc trạng thái không như dự kiến.

5.2. Cô lập từng ca kiểm thử

Tạo model trống và file tạm.

Tạo dữ liệu thử.

Lưu file kết quả.

Đóng và mở lại.

Xác nhận file.

Chuẩn bị model cho ca tiếp theo.

Không dùng lại trạng thái của ca trước nếu chưa kiểm tra sạch.

5.3. SIG-01 và SIG-02

Trình tự snapshot.

Trình tự tính chữ ký.

Xử lý GSU.

So sánh hình học, transform, group/component lồng nhau.

Thuộc tính, tag, material, dictionary.

Quy tắc so sánh chính xác.

Báo cáo mọi sai khác.

Không giới hạn số sai khác.

Không làm yếu tiêu chuẩn chữ ký đã duyệt.

5.4. Bảo vệ và phục hồi

BAK-01..03.

Quyền sở hữu model và file.

Không đóng model người dùng.

Không xóa file ngoài quyền sở hữu.

Không purge definition, material, layer hoặc dữ liệu người dùng.

Không để lại thay đổi một phần khi lỗi.

Rollback và báo cáo khi không thể phục hồi.

Không tự chạy lại sau lỗi.

5.5. Ánh xạ 96 ca BASE

Giữ nguyên toàn bộ 96 ID và nội dung đã duyệt:

42 ca cầu thang.

21 ca thay đổi tham số cầu thang thép.

12 ca lan can.

2 ca lan can rời.

7 ca chỉnh sửa lan can.

12 ca bug.

Mỗi ca phải có:

Tiền điều kiện.

Model đầu vào.

Thao tác.

Kết quả mong đợi.

Dữ liệu cần chụp.

Điều kiện pass/fail.

Bằng chứng cần lưu.

Không đổi ID, không bỏ ca, không gộp ca và không tự điều chỉnh yêu cầu.

5.6. Bằng chứng và nhật ký

Log sự kiện theo thứ tự.

Snapshot trước/sau.

Chữ ký.

File SKP.

Ảnh chụp.

Báo cáo từng ca.

SHA256.

Phân tách dữ liệu công khai và riêng tư.

Cách xác minh tính toàn vẹn của bằng chứng.

5.7. Ma trận hồi quy

Phải thể hiện rõ cách thiết kế mới đáp ứng:

BASE 96 ca.

BAK-01..03.

SIG-01/02.

Các điều kiện bảo vệ ownership.

Các ca lỗi và phục hồi.

Các file khóa và giới hạn chỉnh sửa đã duyệt.

6. Việc được phép thực hiện trong lượt này

Claude được phép:

Đọc lại toàn bộ tài liệu roadmap, regression test plan và tài liệu BASE hiện hành.

Đối chiếu kết quả dò API lần 2 với thiết kế BASE.

Viết tài liệu thiết kế BASE bản mới.

Viết sơ đồ trạng thái và sequence diagram.

Viết ma trận 96 ca và ma trận kiểm thử.

Liệt kê các điểm chưa được đo, chưa đủ bằng chứng và giả định phải kiểm chứng.

Đề xuất cấu trúc file/module cho BASE mới.

Đầu ra cần có:

Một tài liệu thiết kế chính.

Sơ đồ vòng đời model.

Bảng điều kiện chuyển trạng thái.

Bảng xử lý GSU.

Ma trận ánh xạ 96 ca.

Ma trận BAK/SIG.

Danh sách rủi ro và biện pháp kiểm soát.

Bảng đối chiếu từng yêu cầu với mục thiết kế tương ứng.

Báo cáo 031_tu_claude.md hoặc số thứ tự tiếp theo theo quy ước repo.

7. Việc không được phép thực hiện

Trong lượt này:

Không sửa mã BASE.

Không sửa plugin LQD Stair.

Không sửa RBZ.

Không sửa do_api.rb.

Không chạy lại bộ dò API.

Không chạy SketchUp thật.

Không chạy lệnh BASE.

Không chụp BASE 96 ca.

Không tự thay đổi tiêu chuẩn chữ ký, ngưỡng 0,01 mm hoặc ID kiểm thử.

Không tự ý thay đổi file khóa.

Không xóa file hoặc viết lại lịch sử Git.

Hoàn thành thiết kế không đồng nghĩa với được phép triển khai code hoặc bắt đầu GĐ1.

8. Điều kiện để ChatGPT rà soát thiết kế

Khi hoàn thành, gửi commit mới và báo cáo:

Thiết kế đã đối chiếu với tài liệu nào.

Những yêu cầu nào đã được ánh xạ.

Những điểm nào chưa có bằng chứng thực nghiệm.

Các giả định nào cần được kiểm chứng trong GĐ1.

Những điểm nào có thể ảnh hưởng dữ liệu người dùng.

Những điểm nào có thể làm sai lệch kết quả SIG-01/02.

Danh sách file thay đổi và xác nhận không có mã nguồn BASE/plugin/RBZ bị sửa.

ChatGPT sẽ rà soát độc lập, chỉ ra thiếu sót và chốt thiết kế trước khi giao giai đoạn viết mã.

9. Chốt

Kết quả dò API lần 2: CHẤP NHẬN.

Hướng BASE: HƯỚNG A.

SIG-01: Chụp chữ ký sau save_copy, kiểm tra delta trước/sau và so GSU riêng, chính xác.

Việc tiếp theo: Chỉ thiết kế BASE bản mới, chưa viết mã.

GĐ1: Chưa được nghiệm thu.

Lệnh BASE: Chưa được phép chạy.

Kết thúc 030.