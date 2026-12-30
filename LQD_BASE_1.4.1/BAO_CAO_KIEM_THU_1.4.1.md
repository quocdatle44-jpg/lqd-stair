# Báo cáo kiểm thử giả lập LQD BASE 1.4.1

Căn cứ: `trao_doi/040_tu_chatgpt.md`. **Mọi kết quả ở đây là GIẢ LẬP**, Ruby 2.7.2 ngoài SketchUp. Không mở SketchUp, không chạy lệnh 1, 2, 3, không chụp BASE, không chạy BAK thật, không tạo RBZ.

Kết quả giả lập của 1.4.0 cũng từng đạt hết, rồi hỏng ngay trên máy thật. Bảng dưới chỉ cho biết mã đúng với những hành vi đã đo và đã đưa vào bộ giả lập.

## 1. Kết quả

| Bộ bài | 1.4.0, Thường | 1.4.1, Thường | 1.4.0, META | 1.4.1, META |
|---|---:|---:|---:|---:|
| `ghep` | 7/7 | 7/7 | không dùng model | không dùng model |
| `kiem` | 42/42 | 42/42 | 42/42 | 42/42 |
| `kiem3` | 27/27 | 27/27 | 27/27 | 27/27 |
| `kiem4` | 79/79 | 79/79 | 79/79 | 79/79 |
| `kiem5` | 520/520 | 520/520 | 520/520 | 520/520 |
| `kiem6`, N1 đến N14 | 381/381 | 381/381 | 374/374 | 374/374 |
| `kiem7`, S1 đến S6 | chưa có | 75/75 | chưa có | 75/75 |
| **Tổng** | 1056 | **1131/1131** | 1042 | **1117/1117** |
| Kiểm ngược, 174 phép cũ | 174/174 | **174/174** | | |
| Kiểm ngược, 24 phép mới | | **24/24** | | **24/24** |

- Không đạt: 0. ID thất bại: không có. Chưa chạy: chín bài N3-D1 đến D9 ở META, hai bài N5-CK6, CK7 ở Thường, như 1.4.0; bảng ghi "-", không tính là đạt.
- Không bỏ bài, không đổi ID, không đổi kỳ vọng của bài cũ. ID và tên bài đã so tự động với bảng của 1.4.0.
- Từng bài: `ket_qua_kiem_thu/KET_QUA_TUNG_BAI.md`. Nguyên văn: `nguyen_van/`. Kiểm ngược: `kiem_nguoc.txt`. Bảng S-1, S-3: `bang_chung_S/`.
- SHA256 của mã và kết quả: `SHA256SUMS.txt`.

## 2. S-1 và S-5

Trích `bang_chung_S/S1_BANG.json`. Các dòng S1-12 đến S1-15 lấy từ **trọn lệnh 1** trong giả lập, danh sách giữ lại viết theo bốn cách; mỗi cách có P, Q, X.

| Bài | Đường dẫn trong danh sách giữ | `model.path` hoặc đường dẫn hỏi | Chuẩn hóa hai phía | `giu_tep?` | Vào danh sách xóa | Còn sau đó |
|---|---|---|---|---|---|---|
| S1-01 | `<tạm>/thu_p.skp` | `<tạm>\thu_p.skp` | trùng | có | không | còn |
| S1-02 | `<tạm>\thu_p.skp` | `<tạm>/thu_p.skp` | trùng | có | không | còn |
| S1-03 | `<tạm>/THU_P.SKP` | `<tạm>\thu_p.skp` | trùng | có | không | còn |
| S1-04 | `<tạm>/con/.././thu_p.skp` | `<tạm>\thu_p.skp` | trùng | có | không | còn |
| S1-05 | `<tạm>/thu_p.skp` | `<tạm>\con\..\.\thu_p.skp` | trùng | có | không | còn |
| S1-06 | `<tạm>/thu_p.skp` | `thu_p2.skp`, `thu_p.skb`, `con/thu_p.skp` | khác | không | có | đã dọn |
| S1-12 | P, Q, X viết bằng `/` | dấu `\` | trùng | có | không | còn, 80/80 |
| S1-13 | P, Q, X viết bằng `\` | dấu `\` | trùng | có | không | còn, 80/80 |
| S1-14 | P, Q, X viết hoa | dấu `\` | trùng | có | không | còn, 80/80 |
| S1-15 | P, Q, X có `.` và `..` | dấu `\` | trùng | có | không | còn, 80/80 |

Bị từ chối xóa, nêu đúng lý do: tệp lạ, tệp ngoài thư mục tạm (S1-08), đường dẫn không chuẩn hóa được (S1-09, S1-10), tệp đang mở (S1-11). Tệp nháp không trong danh sách giữ được dọn ngay sau khi đóng (S1-17).

**Bỏ S-1 thì hỏng:** S1-16 trả lại phép so nguyên văn của 1.4.0. Kết quả: dừng ở MT-TM-01, 0/80, 20/36, 6 lệnh API, `thu_p.skp không tồn tại`, đúng các con số của lần chạy thật.

**Bộ giả lập mới trên mã 1.4.0 nguyên bản:** nhóm N14 hỏng, kèm lỗi `private method 'puts' called for #<Sketchup::Console>` như ở Ruby Console thật.

## 3. S-2

Console giả lập có `write` công khai, `puts` riêng tư (S2-01 thử chính điều này). Một dòng, nhiều dòng, UTF-8, byte hỏng, Console lỗi giữa chừng, che trước khi ghi: S2-02 đến S2-06. Lệnh 1 lỗi đúng lúc Console cũng hỏng: lỗi gốc và kết quả dọn dẹp vẫn đủ ở file và hộp thoại (S2-07). `private method 'puts'` không còn (S2-08).

## 4. S-3

Mỗi bài so ba nơi: `DON_DEP.json`, `KET_QUA.json`, hộp thoại cuối.

| Bài | Tình huống | Trạng thái | Kết luận |
|---|---|---|---|
| S3-01 | Dọn sạch bình thường | SẠCH HOÀN TOÀN | ĐẠT |
| S3-03 | `thu_p.skp` bị khóa | CÒN FILE: `thu_p.skp` (không xóa được, `Errno::EACCES`) | KHÔNG ĐẠT |
| S3-04 | Lệnh xóa không báo lỗi, tệp vẫn còn | CÒN FILE: `thu_q.skp` (không xóa được) | KHÔNG ĐẠT |
| S3-05 | Lỗi gốc trước khi dọn, có tệp bị khóa | CÒN 2 FILE, một đang mở, một bị khóa; giữ lỗi gốc | KHÔNG ĐẠT |
| S3-06, 07 | Lỗi gốc sau khi đã dọn một phần | CÒN FILE; lịch sử nêu tệp đã xóa và tệp còn | KHÔNG ĐẠT |
| S3-08 | Có tệp lạ | CÒN FILE, không xóa tệp lạ | KHÔNG ĐẠT |
| S3-09 | Bị khóa tạm thời, lần sau xóa được | SẠCH, lịch sử nêu lần chưa xóa được | ĐẠT |
| S3-10, 11 | Lỗi trong khi dọn | KHÔNG XÁC ĐỊNH | KHÔNG ĐẠT |
| S3-12, 13 | Không ghi được `DON_DEP.json` | Hộp thoại nêu "KHÔNG GHI ĐƯỢC" | KHÔNG ĐẠT |
| S3-14 | Không ghi được `KET_QUA.json` | Hộp thoại nêu rõ | KHÔNG ĐẠT |
| S3-15, 16 | `Interrupt`; người dùng dừng | Vẫn có `DON_DEP.json` | KHÔNG ĐẠT; đã dừng |
| S3-17 | Chưa dọn sạch rồi định chụp | Không chụp, không tạo lượt | KHÔNG ĐẠT |
| S3-18 | Không đóng được model thử | CÒN FILE (đang được mở), không thử xóa | KHÔNG ĐẠT |
| S3-19 | Không lộ thư mục máy trong hai file | | |
| S3-20 | BAK-03 đứt, còn tệp tạm | Nêu ở file và hộp thoại | KHÔNG ĐẠT |
| S3-21 | Chưa chạy tới bước dọn | KHÔNG XÁC ĐỊNH | KHÔNG ĐẠT |

Mẫu ba trạng thái: `bang_chung_S/DON_DEP_mau_*.json`.

## 5. S-4 và S-6

S-4: S4-01 đến S4-10, gồm tệp mất, đổi, không đọc được, mất đúng lúc đang đọc, ba tệp ba tình trạng, và hai trường hợp gài giữa lệnh 1.

S-6: `../thiet_ke/BASE_1.4.1/DOI_CHIEU_API_THAT.md`. 20 hành vi đã khớp, 6 hành vi chưa mô phỏng được nêu riêng, và phần chưa có số đo thật nào.

## 6. Lỗi tự tìm ra trong lượt này

| Lỗi | Xử lý |
|---|---|
| Ở 1.4.0, nếu ghi `KET_QUA.json` thất bại khi lệnh 1 đứt thì **không có hộp thoại nào hiện ra** | Hộp thoại nay luôn hiện, nêu rõ file nào không ghi được (S3-13, S3-14) |
| Kết luận của lệnh 2 và BAK-03 cũng không nhận được kết quả dọn dẹp khi lượt đứt | Đã truyền (S3-20) |
| Đường dẫn không hợp lệ làm hàm lấy tên tệp sập | Đã sửa trước khi chốt (S1-10) |
| Một phép kiểm ngược mới lần đầu bị sập thay vì bị bắt | Sửa bài S2 để thu được lỗi, rồi chạy lại toàn bộ |

## 7. Phạm vi và giới hạn

- File đã sửa và lý do: `../thiet_ke/BASE_1.4.1/BANG_THAY_DOI.md`. Diff mã: `THAY_DOI_MA_SO_VOI_1.4.0.diff`.
- Giống 1.4.0 từng byte: `danh_sach.rb`, `mat_bang.rb`, `thuc_hien.rb`, `chu_ky.rb`, `goc/` và các file khác nêu trong bảng.
- Hồi quy và kiểm ngược chạy trên một bản chụp cố định của mã; bản nộp có `ma/`, `kiem_thu_gia_lap/*.rb`, `kiem_nguoc.py` giống hệt bản chụp đó.
- Một số phép kiểm ngược nhóm M13 chạm hạn 15 phút của mỗi phép, nên chỉ tính những bài đã có kết quả; phép đó vẫn phải có bài hỏng mới được tính là bị bắt.
- Chưa có số đo thật cho 79 lần thay model còn lại, 16 lần để yên, chu trình đầy đủ, và cách ghi Console mới.
