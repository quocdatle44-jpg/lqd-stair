# Báo cáo kiểm thử giả lập LQD BASE 1.4.2, lần 2

Căn cứ: `trao_doi/048_tu_chatgpt.md`, FIX-01 đến FIX-05. So với bản nộp ở commit `56edfad2b29a7dc6ec79885118f74faec0fd2aa8`. Vẫn là phiên bản 1.4.2.

**Mọi kết quả ở đây là GIẢ LẬP**, Ruby 2.7.2 ngoài SketchUp. Không mở SketchUp, không chạy lệnh 1, 2, 3 thật, không chụp BASE 96, không chạy BAK thật, không sửa plugin hay RBZ. Báo cáo lần 1 giữ nguyên.

## 1. Kết quả

| Bộ bài | Thường | META |
|---|---:|---:|
| `ghep` | 7/7 | không áp dụng: không dùng model |
| `kiem` | 42/42 | 42/42 |
| `kiem3` | 27/27 | 27/27 |
| `kiem4` | 79/79 | 79/79 |
| `kiem5` | 520/520 | 520/520 |
| `kiem6`, N1 đến N14 | 381/381 | 374/374 |
| `kiem7`, S1 đến S6 và FIX của 042 | 107/107 | 107/107 |
| **`kiem8`, C1 đến C9** | **123/123** | **123/123** |
| **Tổng** | **1286/1286** | **1272/1272** |

| Kiểm ngược | Thường | META |
|---|---:|---:|
| 230 phép cũ | 230/230 | 57/57; 173 phép CHƯA CHẠY |
| 57 phép "L2" của lệnh 2 (thay 40 phép ở 047) | 57/57 | 57/57 |
| **Tổng** | **287/287** | **114/114; 173 phép CHƯA CHẠY** |

- Không đạt: 0. ID thất bại: không có.
- Không áp dụng, nên không tính là đạt: N3-D1 đến D9 ở META, vì chúng dựng từng dòng của bảng delta GSU từ model chưa có từ điển, còn META đã đặt sẵn từ điển; N5-CK6, CK7 ở Thường, vì model không có tọa độ để thử.
- **Chạy lại đủ 230 phép cũ trên mã 1.4.2** ở cấu hình Thường, không dùng kết quả của 1.4.1.
- **META: 173 phép cũ của `kiem5` và `kiem6` CHƯA CHẠY.** Ở META đã chạy mọi phép của `kiem7` (lệnh 1), mọi phép của `kiem8` (lệnh 2) và 1 phép của `kiem6`. Các bài thử thường của `kiem5`, `kiem6` ở META thì đã chạy đủ và đạt.
- Tất cả chạy trên một bản chụp cố định, mã và bài thử giống bản nộp từng byte.
- Từng bài: `ket_qua_kiem_thu/KET_QUA_TUNG_BAI.md`. Kiểm ngược, có ID: `ket_qua_kiem_thu/kiem_nguoc.txt`. Bảng tình huống chốt: `ket_qua_kiem_thu/bang_chung_C/CHOT_LENH_2_BANG.json`.

## 2. FIX-01: đọc phải kiểm cả thư mục

`ChotLenh2.doc` nay so **danh sách file đang có ở mọi cấp** với bảng SHA256. Lúc lập bảng, lúc xác minh trước khi chốt và lúc đọc dùng chung một hàm liệt kê. Ngoại lệ chỉ gồm `nhat_ky.log` ở gốc và chính bảng được nêu tên.

| Bài | Sau khi đã chốt ĐẠT | Công cụ | Người đọc độc lập |
|---|---|---|---|
| C6-01 | Chưa đụng gì | ĐẠT | ĐẠT |
| C6-02 đến 10 | Thêm file: ở gốc, `.txt`, `.json`, thư mục con, file ẩn, ba cấp, bảng SHA256 khác, `nhat_ky.log` ở thư mục con, bản nháp | KHÔNG HỢP LỆ, nêu tên file | không đạt |
| C6-02 đến 10 | Bỏ đúng file đó đi | ĐẠT, vì thư mục lại khớp bảng | ĐẠT |
| C6-11 | Có liên kết, không phải file thường | KHÔNG HỢP LỆ | không đạt |
| C6-14, 15 | Không đọc được một thư mục con hoặc một file | KHÔNG XÁC MINH ĐƯỢC | |
| C3-10 đến 20 | Đổi, mất, sửa bằng chứng, bảng hoặc file kết luận | không đạt | không đạt |
| C6-18 đến 20 | Gọi lệnh 4, 5, 6 trên lượt đó | Từ chối, không file nào đổi | vẫn ĐẠT |

**Hệ quả cần biết:** kiểm chặt như vậy thì chính lệnh 4, 5, 6 ghi thêm vào lượt đã ĐẠT cũng làm mất hiệu lực. Nên tôi cho ba lệnh đó từ chối lượt này.

## 3. FIX-02: điểm chốt

Kiểm xong tất cả rồi mới chốt, bằng **một lần đổi tên** bản nháp thành `KET_QUA_LENH_2.json`. Trước đó trên đĩa không có file kết luận, nên không bao giờ phải hạ file. Sau đó công cụ không bao giờ sửa file này. Hộp thoại nói đúng điều vừa đọc lại từ đĩa.

| Lúc | Bài | Kết quả ở hộp thoại, công cụ và người đọc độc lập |
|---|---|---|
| Bình thường | C7-01, 02 | ĐẠT |
| Lỗi trước điểm chốt | C2-02 đến 04, 06, 12, 13, 18; C3-05 | KHÔNG ĐẠT |
| Lỗi trước điểm chốt, không ghi được gì | C2-05, 07, 14, 15; C7-11 | CHƯA CHỐT |
| Đổi tên lỗi nhất thời | C7-03 | ĐẠT sau khi thử lại |
| Đổi tên lỗi cả đợt đầu | C7-04 | KHÔNG ĐẠT |
| Đổi tên lỗi mãi | C7-05 | CHƯA CHỐT, không nói là đã ghi KHÔNG ĐẠT |
| Đổi tên xong nhưng báo lỗi | C2-08 | ĐẠT |
| File kết luận có sẵn | C2-09, 10; C7-23 | KHÔNG ĐẠT, file để nguyên |
| **ĐẠT đã ghi, rồi có lỗi, đổi tên hỏng, ghi lại hỏng** | **C7-06, 07, 08** | **Cả ba cùng không đạt** |
| ĐẠT đã ghi, rồi bằng chứng đổi, ghi được file thu hồi | C3-06, 07, 08 | KHÔNG ĐẠT, kể cả khi file lạ được dọn đi |
| ĐẠT đã ghi, rồi không đọc lại được và không ghi được | C7-09 | Hộp thoại nói KHÔNG XÁC MINH ĐƯỢC, không khẳng định bên nào |
| Interrupt trước điểm chốt | C4-05, 06; C7-12, 13, 16, 18 | CHƯA HOÀN THÀNH hoặc CHƯA CHỐT; ném lại |
| Interrupt tại điểm chốt | C7-13, C4-07, C7-14 | Chưa đổi tên: không đạt. Đã đổi tên: giữ ĐẠT |
| Interrupt sau điểm chốt | C4-08; C7-15, 17 | Giữ ĐẠT; ném lại |
| Sửa file kết luận sau khi chốt | C3-11, 16 đến 19; C7-19 | không đạt |

Người đọc độc lập nằm trong bài thử: tự đọc file, liệt kê thư mục bằng lệnh `find` của hệ điều hành, tính SHA256 riêng, không gọi mã công cụ, không biết gì về file thu hồi hay bản nháp. C7-21 kiểm trên mọi tình huống đã thử: không lần nào một bên ra đạt mà bên kia không.

## 4. FIX-03 đến FIX-05

| Mục | Kết quả |
|---|---|
| FIX-03 | Chạy đủ 230 phép cũ và 57 phép mới trên mã 1.4.2 ở Thường; META như ở mục 1. Bài sập không được tính. Bảng nối 40 phép của 047 với 57 phép nay: `../thiet_ke/BASE_1.4.2/BANG_THAY_DOI.md` |
| FIX-04 | `chay.rb` đã vào danh sách file đổi và diff. C8-00 đến C8-07: nạp đủ, đúng thứ tự, không nạp trùng, không cảnh báo hằng, lệnh 1 vẫn 80/80, 36/36, 252. Module thiếu, hỏng cú pháp hoặc ném lỗi: báo lỗi, không có bảng lệnh; đặt lại file thì nạp được |
| FIX-05 | Chạy lại toàn bộ Thường và META trên cùng một bản chụp. SHA256 lập sau cùng, sau khi đã xong mọi tài liệu |

**File mã khác 1.4.1:** `chay.rb`, `ma/chot_lenh_2.rb` (mới), `ma/dieu_phoi.rb`, `ma/bao_cao.rb`, `ma/moi_truong.rb` (chỉ số phiên bản). Mọi file còn lại giống hệt từng byte (C5-01, C5-03, C8-03).

## 5. Việc phát sinh khi thử

| Việc | Xử lý |
|---|---|
| 5 bài mới viết sai ở lần chạy đầu: gài nhầm chỗ, thiếu thư viện, đếm cả thư mục của nhóm trước, thiếu biến | Sửa bài thử, không sửa mã |
| 3 phép kiểm ngược mới không bắt được | Bài thử còn thiếu. Thêm C7-23, C8-00, siết C2-08. Chạy lại đều bắt được |

## 6. Giới hạn

- Lệnh 2 **chưa từng chạy trên SketchUp thật**. SIG-01, SIG-02 và năm ca chỉ có kết quả giả lập.
- Phép đổi tên, thử lại khi file bị giữ, và cách liệt kê mới chưa được đo trên Windows. Bộ giả lập chạy trên Linux.
- Các nhánh lỗi, dừng, bị ngắt đều chưa có bằng chứng thật.
- Các trường hợp còn lại: thiết kế, mục 10. Đáng chú ý nhất: chỉ nhìn `dat: true` bằng mắt mà không kiểm bảng thì vẫn có thể hiểu nhầm nếu thư mục bị đổi **sau** khi chốt.
- Lỗi Console được ghi vào kết luận nhưng không làm lệnh 2 KHÔNG ĐẠT, giống lệnh 1 (C7-20).
