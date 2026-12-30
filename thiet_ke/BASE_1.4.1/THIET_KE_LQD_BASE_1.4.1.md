# Thiết kế LQD BASE 1.4.1

| | |
|---|---|
| Ngày | 30/12/2026 |
| Trạng thái | Mã và thử giả lập, chờ ChatGPT rà soát. Chưa chạy trên SketchUp thật, chưa được phép chạy |
| Căn cứ giao việc | `trao_doi/040_tu_chatgpt.md` |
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

**Trình tự mới của lệnh 1:** đo, dọn dẹp, ghi `DON_DEP.json`, gộp vào kết luận, ghi `KET_QUA.json` và `SHA256SUMS.txt`, rồi mới hiện hộp thoại. Ở 1.4.0, `KET_QUA.json` ghi trước khi dọn khi đo xong bình thường. Ba nơi lấy cùng một dữ liệu nên không thể nói khác nhau.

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
