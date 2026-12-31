# Bảng thay đổi LQD BASE 1.4.1 → 1.4.2

## Danh sách đầy đủ file mã khác 1.4.1

| File | Sửa gì | Vì sao | Bài chứng minh |
|---|---|---|---|
| `chay.rb` | Thêm `chot_lenh_2` vào danh sách nạp; hai dòng chú thích đổi số phiên bản | `dieu_phoi.rb`, `bao_cao.rb` cần module này | C8-00 đến C8-07 |
| `ma/chot_lenh_2.rb` | **Mới.** Lập bảng, chốt bằng một lần đổi tên, đọc lại, thu hồi; cách đọc duy nhất `ChotLenh2.doc`; xét Console | 046 câu 2; 048 FIX-01, FIX-02; 050 mục IV | C1 đến C4, C6, C7, C10 |
| `ma/dieu_phoi.rb` | Lệnh 2 kết thúc qua `ket_lenh_2`; tách `so_lieu_lenh_2`, giữ nguyên điều kiện cũ, thêm điều kiện kiểm môi trường; lệnh 4, 5, 6 từ chối lượt lệnh 2 đã ĐẠT; không ghi `DUT` vào lượt đã ĐẠT; ghi thử Console ở từng mốc của lệnh 2 | Như trên | C4, C6-18 đến 20, C7-17, C10, N14-L2 |
| `ma/bao_cao.rb` | Dòng "Lệnh 2" lấy từ `ChotLenh2.doc`; thêm nhãn trạng thái | Như trên | C1-07, C1-08, C6-21 |
| `ma/moi_truong.rb` | Chỉ số phiên bản | Nhận diện phiên bản | C5-02 |

**Mọi file còn lại trong `ma/`, gồm toàn bộ mã lệnh 1, và `goc/` giống hệt 1.4.1 từng byte** (C5-01, C5-03).

## Đổi so với bản nộp ở 047 (commit 56edfad)

| Trước | Nay |
|---|---|
| Ghi thẳng file kết luận, rồi xác minh, hỏng thì hạ | Xác minh xong mới chốt, bằng một lần đổi tên. Không bao giờ hạ |
| File hỏng đổi thành `KET_QUA_LENH_2_DO_DANG.txt`, ghi lại | Bỏ. File kết luận đã chốt không bị sửa. Không đọc lại ra đạt thì ghi thêm file thu hồi |
| `doc` chỉ xét file có trong bảng | `doc` so cả thư mục với bảng |
| Bảng miễn mọi `SHA256SUMS*` | Chỉ miễn đúng bảng được nêu tên |
| Hộp thoại lấy từ bộ nhớ | Hộp thoại lấy từ lần đọc lại đĩa. Thêm CHƯA CHỐT, KHÔNG HỢP LỆ, KHÔNG XÁC MINH ĐƯỢC |
| Lệnh 4, 5, 6 ghi được vào lượt lệnh 2 đã ĐẠT | Từ chối |

## Đổi so với bản nộp ở 049 (commit b569fbc)

| File, hàm | Trước | Nay |
|---|---|---|
| `chot_lenh_2.rb` `chay`, `xet_console`, `mot_dot` | Lỗi Console chỉ lưu ở `loi_console` | Thành lý do KHÔNG ĐẠT; ghi thử khi lập kết luận; xét lần cuối ngay trước khi đổi tên |
| `dieu_phoi.rb` `chup`, `chay_tiep`, `kem_console`, `thu_console!` | Không ghi thử Console | Lệnh 2 ghi thử trước ca đầu và sau từng nhịp, hỏng thì dừng; lấy cả lỗi lúc tự đo môi trường |
| `dieu_phoi.rb` `xet_chup_thu`, `ket_lenh_2`, `ghi_nhat_ky`, `bao_an_toan` | Thao tác phụ hỏng thì im lặng | Báo ở hộp thoại hoặc nhật ký chung, nói rõ kết luận không đổi |

Hai hàm `ghi_nhat_ky` và `bao_an_toan` nay trả về có làm được hay không; hành vi với các lệnh khác không đổi.

## Bài thử

Không sửa bài, kỳ vọng, ID hay số bài nào của `ghep`, `kiem`, `kiem3` đến `kiem7`.

`kiem8.rb` tăng từ 65 lên 144 bài. Mọi ID C của 047 còn nguyên. Bài có dấu `[048]` đổi kỳ vọng vì cách chốt đã đổi: C1-02, C1-08, C2-05 đến C2-08, C2-11, C2-14, C2-15, C2-18, C3-06 đến C3-08, C4-07.

Theo 050: thêm nhóm C10 (21 bài); C7-20 đổi kỳ vọng từ ĐẠT thành KHÔNG ĐẠT, dấu `[050]`.

**Kiểm ngược:** từ 287 lên 300 phép. KN-001 đến KN-287 giữ nguyên ID, tên và kỳ vọng; một phép ("L2 Không đối chiếu file với hồ sơ") trỏ lại vì dòng kế bên đã đổi. KN-288 đến KN-300 là 13 phép về Console. Bảng dưới là đợt 048.

230 phép cũ giữ nguyên lớp bảo vệ; một phép trỏ lại từ 047 ("Luôn báo Xong dù còn file tạm"). 40 phép "L2" của 047 thay bằng 57 phép:

| | Số phép |
|---|---:|
| Giữ nguyên tên và lớp bảo vệ | 25 |
| Cùng lớp bảo vệ, trỏ vào cách chốt mới, đổi tên cho đúng nội dung | 11 |
| Bỏ, vì đoạn mã bị gỡ không còn tồn tại | 4 |
| Thêm | 21 |

| Phép của 047 | Nay là |
|---|---|
| Bước số đo hoặc báo cáo lỗi mà không hạ kết luận | ... không hạ kết quả |
| Bảng lỗi mà không hạ kết luận | Hỏng trước điểm chốt mà không hạ kết quả |
| Ghi file kết luận trước bảng SHA256 | Chốt trước khi lập bảng SHA256 |
| Không ghi lại KHÔNG ĐẠT | Chỉ chốt một đợt, không ghi KHÔNG ĐẠT khi hỏng |
| Không liệt kê lại được thì bỏ qua | Đọc: không liệt kê được thì coi là khớp |
| Không tìm file ngoài bảng | Đọc: bỏ qua file ngoài bảng, như bản ở 047 |
| Không đọc lại xác minh sau cùng | Hộp thoại lấy từ bộ nhớ, không đọc lại đĩa |
| Không đối chiếu bảng với đĩa trước khi ghi kết luận | Không xác minh thư mục trước khi chốt |
| Ngắt giữa lúc chốt không hạ kết luận | Ngắt trước điểm chốt không ghi chưa hoàn thành |
| Đã ghi đủ mà vẫn báo lỗi | Đã đổi tên xong mà vẫn coi là hỏng |
| Đụng vào file có sẵn không do mình tạo | Không kiểm file có sẵn ngay trước khi đổi tên |
| Bảng lỗi mà vẫn dùng nội dung ĐẠT đã tạo; File hỏng để nguyên tên; Ghi đè file dở dang cũ; Không nói không dùng file kết luận | **Bỏ**: cách chốt mới không còn ghi lại hay hạ file, nên không có đoạn mã nào để gỡ |
