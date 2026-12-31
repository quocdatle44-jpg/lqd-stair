# Báo cáo kiểm thử giả lập LQD BASE 1.4.1, lần 2

Căn cứ: `trao_doi/042_tu_chatgpt.md`, FIX-01 đến FIX-05. So với bản nộp ở commit `621a57c83f054f601c129a222e520daf42e28399`. Vẫn là phiên bản 1.4.1.

**Mọi kết quả ở đây là GIẢ LẬP**, Ruby 2.7.2 ngoài SketchUp. Không mở SketchUp, không chạy lệnh 1, 2, 3, không chụp BASE, không chạy BAK thật, không tạo RBZ. Báo cáo lần 1 giữ nguyên.

## 1. Kết quả

| Bộ bài | Thường, lần 1 | Thường, lần 2 | META, lần 1 | META, lần 2 |
|---|---:|---:|---:|---:|
| `ghep` | 7/7 | 7/7 | không dùng model | không dùng model |
| `kiem` | 42/42 | 42/42 | 42/42 | 42/42 |
| `kiem3` | 27/27 | 27/27 | 27/27 | 27/27 |
| `kiem4` | 79/79 | 79/79 | 79/79 | 79/79 |
| `kiem5` | 520/520 | 520/520 | 520/520 | 520/520 |
| `kiem6`, N1 đến N14 | 381/381 | 381/381 | 374/374 | 374/374 |
| `kiem7`, S1 đến S6 và FIX | 75/75 | 107/107 | 75/75 | 107/107 |
| **Tổng** | 1131 | **1163/1163** | 1117 | **1149/1149** |
| Kiểm ngược, 198 phép của lần 1 | 198/198 | 198/198 | 24/24 | 24/24 |
| Kiểm ngược, 32 phép mới F1 đến F5 | chưa có | 32/32 | chưa có | 32/32 |

- Không đạt: 0. ID thất bại: không có. Chưa chạy: chín bài N3-D1 đến D9 ở META, hai bài N5-CK6, CK7 ở Thường, như trước; bảng ghi "-", không tính là đạt.
- Kiểm ngược ở META chỉ chạy nhóm S và F (56 phép), không chạy lại 174 phép cũ ở META, như lần 1.
- Không bỏ bài, không đổi ID, không đổi kỳ vọng cũ. Bốn bài được mở rộng theo đúng lệnh của 042 (S2-05, S2-07, S3-15, S3-16): mọi điều kiện cũ còn nguyên, chỉ thêm điều kiện.
- Từng bài: `ket_qua_kiem_thu/KET_QUA_TUNG_BAI.md`. Kiểm ngược: `kiem_nguoc.txt`. Bảng FIX-01: `bang_chung_S/FIX01_BANG.json`.
- Mã và bài thử được chạy trên một bản chụp cố định, giống bản nộp từng byte.

## 2. FIX-01: trình tự ghi

Thiết kế viết trước khi sửa mã: `../thiet_ke/BASE_1.4.1/THIET_KE_LQD_BASE_1.4.1.md`, mục 7. Tóm tắt: nội dung `KET_QUA.json` tạo xong trong bộ nhớ, tính SHA256, ghi manifest trước, ghi `KET_QUA.json` **sau cùng**. File này là kết luận có thẩm quyền.

| Bài | Tình huống | `KET_QUA.json` trên đĩa | Manifest | Bộ nhớ, hộp thoại, quyền chụp |
|---|---|---|---|---|
| S3-29 | Mọi bước ghi được | ĐẠT | khớp | ĐẠT |
| **S3-22** | Đo đạt, manifest không ghi được | **KHÔNG ĐẠT**, lý do nêu `SHA256SUMS.txt` | không có | KHÔNG ĐẠT |
| S3-30 | Manifest ghi một phần rồi lỗi | KHÔNG ĐẠT, nói không dùng manifest | phần dở, để nguyên | KHÔNG ĐẠT |
| S3-31 | Manifest ghi "được" nhưng nội dung trên đĩa sai | KHÔNG ĐẠT | sai | KHÔNG ĐẠT |
| S3-32 | `KET_QUA.json` không ghi được từ đầu | không có | có | KHÔNG ĐẠT, lý do nêu `KET_QUA.json` |
| S3-33 | `KET_QUA.json` ghi dở, lần sau ghi được | KHÔNG ĐẠT; phần dở đổi tên `KET_QUA_DO_DANG.txt` | không khớp, có ghi rõ | KHÔNG ĐẠT |
| S3-34 | Đã đủ từng byte nhưng lệnh ghi báo lỗi | ĐẠT | khớp | ĐẠT, vì đọc lại thấy đúng |
| S3-35 | Cả hai không ghi được | không có | không có | KHÔNG ĐẠT, nêu riêng từng lỗi |
| S3-36, 37 | Đã có sẵn file trùng tên | Không ghi đè, để nguyên file có sẵn | | KHÔNG ĐẠT |
| S3-38 | Chạy thêm hai lần | Không file bằng chứng cũ nào đổi SHA256 | | |
| S3-39 | Đang dọn, chưa chốt | | | Chưa được coi là đạt |

Mỗi bài từ S3-22 đến S3-37 đều so bốn nơi. Không có trường hợp nào `dat` true trên đĩa mà hộp thoại báo KHÔNG ĐẠT.

## 3. FIX-02 đến FIX-05

| Mục | Kết quả | Bài |
|---|---|---|
| FIX-02 | Người dùng dừng: đủ ba file, manifest khớp, `trang_thai` CHƯA HOÀN THÀNH, `dat` false, có lý do và số việc đã làm. Hộp thoại nêu cùng số. Không có quyền chụp | S3-16, 27, 28 |
| FIX-03 | Không stat, không liệt kê, `rmdir` thất bại, không đọc được metadata: không trường hợp nào kết luận sạch hay kết luận là mất. Tệp không rõ thì không thử xóa | S3-23, 24, 40, 41, 42; S4-11 đến S4-16 |
| FIX-04 | Interrupt: ghi đủ bằng chứng, hiện hộp thoại, rồi ném lại đúng Interrupt gốc. Hộp thoại hỏng thì lỗi gốc vẫn còn | S3-15, 25, 26 |
| FIX-05 | Lỗi Console có trong `KET_QUA.json`, và ở `DUT`, nhật ký với lượt chụp. Chỉ có loại lỗi và số lần. Phiên sau được đặt lại | S2-05, 07, 10, 11, 12 |

## 4. Tự tìm ra thêm trong lượt này

| Điểm | Xử lý |
|---|---|
| `ma/vong_doi.rb` ghi "đã xóa bản chép" vào hồ sơ ca bằng `!File.exist?`, nên không kiểm được cũng thành "đã xóa" | Sửa, cùng nguyên tắc FIX-03 |
| `dang_ky` ghi sổ một tệp khi không rõ nó đã có sẵn chưa, nên về sau có thể xóa nhầm | Từ chối ghi sổ (S4-15) |
| Trước khi dọn dẹp xong, bộ nhớ đã ghi là môi trường đạt | Chỉ ghi sau khi chốt (S3-39) |
| Hai phép kiểm ngược mới lần đầu làm bài thử sập | Không tính là bắt được. Sửa bài thử rồi chạy lại |

## 5. Giới hạn còn lại

- Chưa có số đo thật nào cho trình tự ghi mới, `File.lstat` trên Windows, hộp thoại khi Interrupt, và ghi Console bằng `write`. Xem `../thiet_ke/BASE_1.4.1/DOI_CHIEU_API_THAT.md`, dòng 21 đến 29 và phần C.
- Một trường hợp FIX-01 không loại trừ được: lệnh ghi báo lỗi, đọc lại cũng lỗi, đổi tên cũng lỗi, trong khi file thật ra đã đủ. Khi đó hộp thoại báo KHÔNG ĐẠT, nói không dùng file đó, và không cho chụp.
- Lỗi Console xảy ra sau khi đã chốt `KET_QUA.json` không ghi lại được vào file.
- Lượt **chụp** gặp Interrupt vẫn không hiện hộp thoại, vì bài cũ khóa kỳ vọng đó (`kiem4` nhóm C, `kiem5`). Bằng chứng vẫn ghi đủ.
- Lượt chụp ghi kết luận lệnh 2 (`CHUP_THU`) trước manifest của lượt, tức cùng kiểu trình tự mà FIX-01 vừa sửa cho lệnh 1. Chưa sửa vì ngoài phạm vi 042.
- Một số phép kiểm ngược nhóm M13 chạm hạn 15 phút của mỗi phép, nên chỉ tính những bài đã có kết quả.
