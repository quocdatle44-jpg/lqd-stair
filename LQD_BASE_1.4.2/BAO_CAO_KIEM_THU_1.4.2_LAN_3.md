# Báo cáo kiểm thử giả lập LQD BASE 1.4.2, lần 3

Căn cứ: `trao_doi/050_tu_chatgpt.md`. So với bản nộp ở commit `b569fbc1fdc4b8e1f3bb483978cf4cfcf89e51dc`. Vẫn là phiên bản 1.4.2.

**Mọi kết quả ở đây là GIẢ LẬP**, Ruby 2.7.2 ngoài SketchUp, trên Linux. Không mở SketchUp, không chạy lệnh 1, 2, 3 thật, không chụp BASE 96, không chạy BAK thật, không sửa plugin, RBZ, template hay extension. Báo cáo lần 1 và lần 2 giữ nguyên.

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
| **`kiem8`, C1 đến C10** | **144/144** | **144/144** |
| **Tổng** | **1307/1307** | **1293/1293** |

| Kiểm ngược | Thường | META |
|---|---:|---:|
| KN-001 đến KN-287, các phép của 049 | 287/287 | 287/287 |
| Trong đó 173 phép ở META còn thiếu theo 049 | | 173/173 |
| KN-288 đến KN-300, 13 phép mới về Console | 13/13 | 13/13 |
| **Tổng** | **300/300** | **300/300** |

| Mục | Danh sách |
|---|---|
| ID thất bại | Không có |
| ID CHƯA CHẠY | Không có |
| ID làm sập chương trình thử | Không phép nào được tính nhờ sập. 18 phép làm sập thêm một chỗ trong nhóm **sau khi** đã có bài báo HỎNG đúng nghĩa, nên vẫn tính là bắt được nhờ bài đó: KN-009, KN-016, KN-026, KN-027, KN-050, KN-117, KN-149, KN-150, KN-161, KN-169, KN-182, KN-199, KN-210, KN-214, KN-215, KN-216, KN-296, KN-297 |
| ID không áp dụng | N3-D1 đến D9 ở META: dựng từng dòng của bảng delta GSU từ model chưa có từ điển, còn META đã đặt sẵn. N5-CK6, CK7 ở Thường: model không có tọa độ để thử. `ghep` ở META. Không tính là đạt |
| Bài bị giảm | Không có. Số bài mỗi bộ cũ bằng ở 049; `kiem8` tăng từ 123 lên 144 |

Mã đã đổi so với 049 nên **mọi con số trên đều chạy lại từ đầu**, trên một bản chụp cố định giống bản nộp từng byte. Không dùng lại kết quả của 049 hay 1.4.1. Từng bài: `ket_qua_kiem_thu/KET_QUA_TUNG_BAI.md`. Từng phép: `ket_qua_kiem_thu/kiem_nguoc.txt`. Kết quả thô: `ket_qua_kiem_thu/kiem_nguoc_tho/`, `ket_qua_kiem_thu/nguyen_van/`.

## 2. Lỗi Console

Thiết kế mục 8. Rà mọi nơi gọi Console thì thấy một điều chưa nêu ở 049: **ở lượt bình thường, công cụ không ghi dòng nào ra Console**, nên "không có lỗi Console" chưa chứng minh Console còn tốt. Vì vậy riêng lệnh 2 nay ghi thử một dòng ở từng mốc bắt buộc.

| Tình huống ở 050 | Bài | File kết luận, hộp thoại, người đọc độc lập | Nhật ký chung |
|---|---|---|---|
| Console bình thường | C10-01 | ĐẠT | LỆNH 2 ĐẠT |
| Trước khi chạy năm ca | C10-02 | KHÔNG ĐẠT, không chụp ca nào | LỆNH 2 KHÔNG ĐẠT |
| Lúc lệnh 2 tự đo môi trường, sau đó ghi lại được | C10-03 | KHÔNG ĐẠT, không chụp ca nào | như trên |
| Trong quá trình chụp, chỉ hỏng một lần | C10-05 | KHÔNG ĐẠT, dừng sau ca đó | như trên |
| Ở SIG-02, ở nhịp cuối | C10-06, 07 | KHÔNG ĐẠT dù mọi phép đo đều đạt | như trên |
| Khi lập kết luận | C10-08, 10, 11; C7-20 | KHÔNG ĐẠT; không ghi được gì thì CHƯA CHỐT | như trên |
| Ngay trước điểm chốt | C10-09 | KHÔNG ĐẠT; bản nháp ĐẠT không được đổi tên | như trên |
| Khi ghi nhật ký, sau điểm chốt | C10-12, 13 | Giữ ĐẠT; hộp thoại có dòng LƯU Ý | không ghi được |
| Khi xuất thông báo, sau điểm chốt | C10-14, 15 | Giữ ĐẠT trên đĩa | ghi rõ hộp thoại và Console hỏng |
| Nhật ký, hộp thoại và Console cùng hỏng | C10-16 | Giữ ĐẠT trên đĩa, không ném lỗi | không ghi được |
| Phiên kế tiếp, Console đã bình thường | C10-04, 19 | ĐẠT; lượt hỏng trước vẫn KHÔNG ĐẠT | LỆNH 2 ĐẠT |

Sau điểm chốt, file kết luận không bao giờ bị sửa, đổi tên hay ghi lại (C10-12, 13 so từng byte). Cơ chế chốt một lần và thu hồi không đổi.

## 3. File và hàm đã sửa so với 049

| File | Hàm | Lý do |
|---|---|---|
| `ma/chot_lenh_2.rb` | `chay`, `mot_dot`, `chot`; thêm `xet_console`, `cau_console` | Lỗi Console thành lý do KHÔNG ĐẠT trước điểm chốt |
| `ma/dieu_phoi.rb` | `chup`, `chay_tiep`; thêm `kem_console`, `thu_console!` | Ghi thử ở từng mốc của lệnh 2, hỏng thì dừng |
| `ma/dieu_phoi.rb` | `xet_chup_thu`, `ket_lenh_2`, `ghi_nhat_ky`, `bao_an_toan` | Báo rõ lỗi ở thao tác phụ sau điểm chốt |

Diff: `THAY_DOI_MA_SO_VOI_LAN_2.diff`. So với 1.4.1 vẫn chỉ khác năm file: `chay.rb`, `ma/chot_lenh_2.rb`, `ma/dieu_phoi.rb`, `ma/bao_cao.rb`, `ma/moi_truong.rb` (C5-01 đến C5-03, C8-03). Lệnh 1 giống hệt từng byte và vẫn chỉ ghi lại lỗi Console như trước.

## 4. Lỗi phát hiện khi thử

| Việc | Loại | Xử lý |
|---|---|---|
| C10-21 lần đầu đếm sai số nơi gọi Console (7 thay vì 8) | Lỗi bài thử | Sửa con số, đối chiếu lại với bảng trong thiết kế |
| Phép "L2 Không đối chiếu file với hồ sơ" không áp được vì dòng kế bên đã đổi | Lỗi bài thử | Trỏ lại, cùng lớp bảo vệ, cùng ID và kỳ vọng |
| Bài C7-20 kỳ vọng ĐẠT khi có lỗi Console | Kỳ vọng cũ trái với 050 | Đổi thành KHÔNG ĐẠT, dấu `[050]` |

Không phát hiện lỗi mã nào khác.

## 5. Chưa kiểm chứng trên SketchUp thật

| Mục | Mới có |
|---|---|
| Toàn bộ lệnh 2: năm ca, SIG-01, SIG-02, cách chốt | Ruby độc lập |
| Ghi thử Console ở từng mốc, và mọi nhánh Console hỏng. `Sketchup::Console#write` mới chỉ được đo là gọi được | Ruby độc lập |
| Đổi tên file, thử lại khi file bị giữ, trên Windows | Ruby độc lập, Linux |
| Mọi nhánh lỗi, dừng, bị ngắt | Ruby độc lập |

Các trường hợp còn lại: thiết kế, mục 11.

**Claude không tự kết luận LQD BASE 1.4.2 ĐẠT.** Báo cáo này chỉ để rà soát độc lập.
