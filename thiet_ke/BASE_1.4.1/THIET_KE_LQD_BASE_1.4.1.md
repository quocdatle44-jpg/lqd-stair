# Thiết kế LQD BASE 1.4.1

| | |
|---|---|
| Ngày | 30/12/2026 |
| Trạng thái | Mã và thử giả lập, chờ ChatGPT rà soát. Chưa chạy trên SketchUp thật, chưa được phép chạy |
| Căn cứ giao việc | `trao_doi/040_tu_chatgpt.md`, `trao_doi/042_tu_chatgpt.md` (FIX-01 đến FIX-05, mục 7 đến 11) |
| Kế thừa | `thiet_ke/BASE_1.4.0/`, còn hiệu lực trọn vẹn, trừ các điểm ghi dưới đây |
| Gốc mã | `LQD_BASE_1.4.0/` ở commit `71becddfce76c203d277e9ecb7db8f1fd7cd3489`, đúng bản đã chạy trên SketchUp thật. 58 file khớp `SHA256SUMS.txt` của nó trước khi sửa |
| Đi kèm | `BANG_THAY_DOI.md`, `DOI_CHIEU_API_THAT.md` |

Không đổi: 96 ID, năm ca của lệnh 2, bảng 80 lần, 36 lần để yên, 252 lệnh API, chuẩn chữ ký, ngưỡng 0,01 mm, khuôn model trống, quy tắc GSU, điều kiện sở hữu model.

## 1. Lý do

Lệnh 1 của 1.4.0 trên SketchUp thật dừng ở MT-TM-01 (`ket_qua_sketchup_that/buoc_1_lan_4/BAO_CAO.md`).

| Quan sát thật | Suy ra |
|---|---|
| Sau `close` ở MT-TM-01, phép kiểm báo `thu_p.skp mất hoặc đổi SHA256` | Công cụ tự xóa P: phép so đường dẫn không chuẩn hóa. Suy từ mã, và giả lập hỏng giống hệt. **Nhật ký thật không ghi trực tiếp lệnh xóa P** |
| `$stdout.puts` báo `private method` | Lỗi thật, thấy trực tiếp ở Ruby Console |

## 2. S-1: danh sách giữ lại

- Một hàm duy nhất, `giu_tep?(f)`, trả lời "tệp này có phải giữ không". So hai phía sau khi qua cùng `chuan_path`, tức `MoiTruong.chuan` đã có: đổi `\` thành `/`, `File.expand_path`, chữ thường.
- `dong_model` không đưa tệp phải giữ vào danh sách xóa. `xoa_tam` kiểm lại lần nữa bằng cùng hàm.
- Quyền xóa không đổi: chỉ tệp do phiên tạo, có trong sổ, nằm trong thư mục tạm của phiên, không phải tệp của model đang mở.
- Không chuẩn hóa được đường dẫn, ở phía nào cũng vậy: không xóa.

## 3. S-2: Console

Ghi bằng `$stdout.write`, mỗi thông báo xuống dòng đúng một lần, vẫn qua hàm che trước. Console lỗi thì ghi nhận rồi đi tiếp, không ném lỗi, nên không che lỗi gốc.

## 4. S-3: kết quả dọn dẹp

**Sổ dọn dẹp.** Mỗi lần gọi `xoa_tam` có tệp để xét thì ghi một mục: số thứ tự, giờ, bước, tên tệp đã xóa, tệp còn lại kèm lý do và loại lỗi.

**Kết luận** lấy từ tình trạng sau lần dọn cuối cùng, đúng một trong ba:

| Trạng thái | Khi nào | Lệnh 1 |
|---|---|---|
| SẠCH HOÀN TOÀN | Thư mục tạm đã xóa hẳn và không có lỗi nào khác | Được xét đạt |
| CÒN FILE CHƯA DỌN | Còn tệp hoặc thư mục tạm | KHÔNG ĐẠT |
| KHÔNG XÁC ĐỊNH | Chưa dọn tới nơi, hoặc có lỗi khi dọn | KHÔNG ĐẠT |

Tệp bị giữ tạm thời rồi xóa được ở lần sau: kết luận là sạch, lịch sử vẫn nêu lần chưa xóa được.

**Trình tự mới của lệnh 1:** đo, dọn dẹp, ghi `DON_DEP.json`, gộp vào kết luận, ghi `SHA256SUMS.txt`, ghi `KET_QUA.json` sau cùng (mục 7), rồi mới hiện hộp thoại. Ở 1.4.0, `KET_QUA.json` ghi trước khi dọn khi đo xong bình thường. Ba nơi lấy cùng một dữ liệu nên không thể nói khác nhau.

- Áp cho cả bốn cách kết thúc: đạt, lỗi, `Interrupt`, người dùng dừng.
- Không ghi được `DON_DEP.json` hoặc `KET_QUA.json`: KHÔNG ĐẠT, và hộp thoại nêu rõ.
- `KHONG_DAT_SAU_KHI_DON.json` của 1.4.0 bỏ, vì `KET_QUA.json` nay đã gồm kết quả dọn dẹp.
- File bằng chứng chỉ có tên tệp; thư mục tạm được thay bằng `<tạm>`.
- Cùng lỗi này có ở hai nơi khác nhận kết quả đứt lượt, nên sửa luôn: kết luận của lệnh 2 và BAK-03.

**`DON_DEP.json`:** `dat`, `trang_thai`, `thoi_diem`, `ket_qua_xoa` (từng lần), `file_con_lai` (`ten`, `ly_do`, `loi`), `loi`, `nguon`, `ghi_chu`. Mỗi lần chạy một thư mục riêng, không ghi đè.

## 5. S-4: ba loại lỗi tệp thử

`không tồn tại`; `còn nhưng SHA256 đã đổi`; `không đọc được để tính SHA256 (loại lỗi)`. Tệp mất đúng lúc đang đọc được báo là không tồn tại. Nhiều tệp thì nêu riêng từng tệp. Vẫn là L2, vẫn dừng.

## 6. S-5, S-6: bộ giả lập

- `Model#path` luôn trả dấu `\`, ở trong lớp Model, không có cờ tắt. Hàm file của Linux được làm cho hiểu cả hai kiểu dấu, như Windows.
- `$stdout` là một đối tượng `Sketchup::Console` có `write` công khai, `puts` riêng tư.
- `DOI_CHIEU_API_THAT.md` đối chiếu từng hành vi đã đo với bộ giả lập, và nêu chỗ **chưa** mô phỏng.

## 7. FIX-01: trình tự ghi kết luận

**File có thẩm quyền:** `KET_QUA.json`. Đây là file ghi **sau cùng**; việc nó xuất hiện đầy đủ là điểm chốt. Chỉ được đọc là ĐẠT khi có đủ: file tồn tại, đọc được, `dat` là true, và SHA256 của nó khớp dòng `KET_QUA.json` trong `SHA256SUMS.txt`. Thiếu file là chưa đạt.

**Tránh vòng lặp SHA:** `KET_QUA.json` không chứa SHA256 của manifest. Nội dung của nó được tạo xong **trong bộ nhớ**, tính SHA256 trên đúng các byte đó, đưa vào manifest, rồi ghi manifest trước.

| Bước | Việc | Lỗi ở bước này |
|---|---|---|
| 1 | Ghi `DON_DEP.json` | Kết luận thành KHÔNG ĐẠT, lý do riêng. Đi tiếp |
| 2 | Tạo nội dung `KET_QUA.json` trong bộ nhớ, tính SHA256 | |
| 3 | Ghi `SHA256SUMS.txt`: mọi file đã có, và dòng của `KET_QUA.json`. Đọc lại, so từng byte | Lúc này **chưa có** `KET_QUA.json` trên đĩa. Kết luận thành KHÔNG ĐẠT, lý do "KHÔNG GHI ĐƯỢC SHA256SUMS.txt". Tạo lại nội dung với `dat` false, sang bước 4. Manifest dở dang, nếu có, để nguyên và được ghi rõ là không dùng |
| 4 | Ghi `KET_QUA.json`. Đọc lại, so từng byte | Xem dưới |
| 5 | Hộp thoại, lấy từ cùng dữ liệu trong bộ nhớ | FIX-04 |

**Lỗi ở bước 4:**
1. Đọc lại file. Nếu đủ và đúng từng byte thì đã chốt, coi như ghi được.
2. Không thì kết luận thành KHÔNG ĐẠT, lý do riêng "KHÔNG GHI ĐƯỢC KET_QUA.json".
3. Phần dở dang được **đổi tên** thành `KET_QUA_DO_DANG.txt`, giữ nguyên nội dung. Không xóa, không ghi đè. Riêng khi lỗi là `EEXIST`, file có sẵn không do lần chốt này tạo, nên để nguyên và dừng ở đây.
4. Thử ghi `KET_QUA.json` một lần nữa với `dat` false. Không được thì không có `KET_QUA.json`, hộp thoại nêu rõ.

`trang_thai` và `dat` là hai khóa cuối của file, nên một file ghi dở không bao giờ có `dat` true ở cấp ngoài cùng.

**Không ghi đè:** mọi file vẫn mở bằng `File::EXCL`. Không sửa file của lần chạy trước; mỗi lần chạy một thư mục.

**Trường hợp còn lại không loại trừ được:** ghi báo lỗi, rồi đọc lại cũng lỗi, rồi đổi tên cũng lỗi, trong khi thật ra file đã đủ. Khi đó hộp thoại báo KHÔNG ĐẠT và nêu "không dùng KET_QUA.json trong thư mục này"; công cụ không cho chụp.

## 8. FIX-02: người dùng dừng

Đi qua đúng trình tự mục 7. `trang_thai` là CHƯA HOÀN THÀNH, `dat` false, có lý do dừng, số lần thay model, để yên, lệnh API đã làm (`da_lam`), kết quả dọn dẹp. Hộp thoại nêu cùng các số đó. Không cấp quyền chụp.

## 9. FIX-03: không xác minh được thì không kết luận

Một hàm, `trang_thai_tep(path)`, dùng `File.lstat`, trả một trong ba:

| Trả về | Khi nào |
|---|---|
| có | `lstat` đọc được |
| không | **Chỉ** khi lỗi đúng là `Errno::ENOENT` |
| không rõ, kèm loại lỗi | Mọi lỗi khác |

| Chỗ | Khi không rõ |
|---|---|
| `xoa_tam` | Không thử xóa; tệp nằm trong danh sách còn lại, kèm loại lỗi |
| `tep_trong_tam`, `tep_la` | Ném lỗi bằng chứng (L2), không trả danh sách rỗng |
| `don_tam`, trước và sau `Dir.rmdir` | KHÔNG XÁC ĐỊNH |
| `loi_tep` | Loại lỗi thứ tư: "không xác minh được còn hay mất" |
| `dang_ky` | Từ chối ghi sổ, vì tệp có thể đã có sẵn |
| Cờ "đã xóa bản chép" trong hồ sơ ca (`vong_doi.rb`) | Không ghi là đã xóa |

Có bất kỳ tệp nào không rõ thì trạng thái dọn dẹp là KHÔNG XÁC ĐỊNH, kèm tên tệp.

## 10. FIX-04: Interrupt

Thứ tự: giải phóng, ghi bằng chứng và manifest, hiện hộp thoại, rồi mới ném lại đúng Interrupt gốc. Hộp thoại lỗi thì ghi nhận ra Console và đi tiếp, không thay lỗi gốc.

Áp cho **lệnh 1**. Lượt chụp gặp Interrupt vẫn ghi file `DUT` và nhật ký nhưng không hiện hộp thoại, đúng như bài cũ đang khóa (`kiem4` nhóm C, `kiem5`). Muốn đổi thì phải đổi kỳ vọng bài cũ, nên cần quyết định riêng.

## 11. FIX-05: lỗi Console

Lưu loại lỗi và số lần, đặt lại khi bắt đầu phiên. Khi lượt đứt, lỗi gốc được in ra Console **trước** khi ghi bằng chứng, nên Console hỏng thì kịp có mặt ở `KET_QUA.json` (`loi_console`) và, với lượt chụp, ở file `DUT` và `nhat_ky.log`. Chỉ ghi loại lỗi, không ghi nội dung. Lỗi Console xảy ra sau khi đã chốt `KET_QUA.json` không ghi lại được.
