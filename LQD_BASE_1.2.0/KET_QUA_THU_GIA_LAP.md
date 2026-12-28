# Kết quả thử bộ công cụ 1.2.0 ngoài SketchUp

Ngày 28/12/2026. Ruby 2.7.2 trên Linux, SketchUp giả lập tối giản, plugin 1.30.1 nguyên gốc.
Nhãn: **GIẢ LẬP**. Không phải bằng chứng nghiệm thu. Mọi mục vẫn là CHƯA XÁC MINH trong SketchUp 2022 thật.

## Ba điểm bổ sung (bản 1.2.0)

| Điểm | Đã sửa | Ở đâu | Bài thử giả lập |
|---|---|---|---|
| A. Kiểm SKP sau khi lưu | Mọi SKP của từng ca, kể cả `_truoc.skp`, được mở lại từ bản sao, so chữ ký và SHA256. SIG-01, BAK-01, BAK-03 đều tính cả `_truoc`. Bản sao thử lúc kiểm môi trường cũng phải mở lại được | `dieu_phoi.rb`: `kiem_mo_lai`, `doc_lai`, `thu_luu_ban_sao`; `danh_sach.rb`: `CO_TRUOC` | File hỏng: ca đó LỖI. File mở được nhưng khác nội dung: SIG-01 không đạt |
| B. Dọn dẹp SIG-02h, i | Mỗi bài có `ensure` riêng: đóng model tạm, xóa SKP tạm, kiểm đã xóa. Dọn không sạch thì bài không đạt. Lỗi gốc không bị che | `sig02.rb`: `mot_bai`, `don` | Gài lỗi thường và ngắt đột ngột ở 6 bước: 12/12 lần dọn sạch ngay. Windows không cho xóa: KHÔNG ĐẠT, nêu tên file |
| C. Quyền sở hữu model | Chỉ một nơi gọi `close`. Trước mỗi nhịp và trước khi đóng, kiểm đường dẫn và `persistent_id` các đối tượng ngoài cùng. Không khớp thì dừng cả lượt, không đóng, không sửa. SIG-02 chỉ sửa model nằm trong thư mục tạm | `dieu_phoi.rb`: `kiem_so_huu!`, `cap_nhat_so_huu!`, `chi_model_tam!`, `dong_model` | Đổi sang model khác ở từng nhịp: 0 lần bị đóng hay sửa. Vẽ thêm vào model đang chụp, đổi model giữa bài SIG-02h: đều dừng đúng |

Giới hạn của điểm C: nếu người dùng sửa **bên trong** một group của model thử thì dấu nhận biết không đổi. Đó vẫn là model của công cụ, không phải model của người dùng.

## Sáu điểm rà soát (bản 1.1.0)

| Điểm | Đã sửa | Bài thử giả lập |
|---|---|---|
| 1. Lưu SKP | Bỏ `model.save`. `save_copy` lỗi thì dừng cả lượt. Kiểm model đang mở không bị đổi đường dẫn. Thử `save_copy` trước khi chụp | Hỏng từ đầu: từ chối chụp. Hỏng ở ca 3: dừng, giữ đúng 2 ca đã xong |
| 2. Hộp thoại | Khóa chống chạy chồng. Ghi nhớ hàm gốc trước khi thay từng hàm, trả lại từng hàm. Chỉ trả lời thay cho file của LQD_Stair. Khóa giữa hai cửa sổ SketchUp | Plugin khác gọi: tới hàm gốc. Lỗi khi đang thay hàm thứ hai, ngắt đột ngột, chạy chồng: đều trả lại đủ |
| 3. Thuộc tính lạ | Thêm bài h: ghi thật vào SKP tạm, lưu, đóng, mở lại, đọc, xóa. Bài g giữ lại, ghi rõ chỉ thử bộ so sánh | Đúng một khác biệt, đúng khóa và giá trị; SKP tạm đã xóa; file BASE không đổi |
| 4. Dời 0,02 mm | Thêm bài i: dời trên SKP tạm, lưu, mở lại, đo lại độc lập với bộ so sánh. Ngưỡng 0,01 mm giữ nguyên | Khi giả lập SketchUp bỏ qua phép dời: ghi CHƯA ĐỦ BẰNG CHỨNG, không đạt |
| 5. Ghép đỉnh | Thay ghép tham lam bằng ghép một-một tối đa, rồi đối chiếu cạnh và mặt. Quá nhiều đỉnh sát nhau thì báo "Chưa kết luận", tính là không đạt. Áp dụng cả cho group trùng tên, trùng chỗ | 300 lần đảo thứ tự cụm đỉnh: 0 báo nhầm. 200 lần đổi nối cạnh trong cụm: 0 sót. 200 lần dời 0,0101 mm: 0 sót |
| 6. File plugin | Kiểm cả thư mục `LQD_Stair` và thư mục `Plugins`, tìm bản cài thứ hai, kiểm nơi định nghĩa mọi hàm LQD_Stair. Kiểm lại sau khi chụp | Sáu kiểu file lạ hoặc chèn mã: đều từ chối |

Thư mục `Plugins` chứa cả plugin khác của người dùng, nên công cụ chỉ chặn file có liên quan tới LQD_Stair. Danh sách đầy đủ được ghi vào `moi_truong.json`.

## Chạy lại toàn bộ

| Kiểm tra | Kết quả |
|---|---|
| Chụp 96 trường hợp, SIG-01 | 96/96 |
| SIG-02 | 9/9 bài |
| BAK-01, BAK-02, BAK-03 | Đạt trong giả lập |
| Chụp lượt thứ hai rồi đối chiếu | 96/96 trùng |
| File plugin, RBZ, bộ công cụ trước và sau | SHA256 không đổi |

Giả lập **không** chứng minh được: `save_copy` chạy với model chưa từng lưu trong SketchUp 2022 (tài liệu API không nói rõ), đóng mở model liên tục trên Windows, hình thật giữ nguyên sau khi lưu, SketchUp có giữ phép dời 0,02 mm hay không, `persistent_id` và cờ `modified?` có ổn định giữa các nhịp trên Windows hay không. Nếu không ổn định, công cụ sẽ dừng nhầm chứ không đóng nhầm.
