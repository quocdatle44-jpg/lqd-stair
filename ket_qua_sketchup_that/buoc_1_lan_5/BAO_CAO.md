# Lệnh 1 của LQD BASE 1.4.1 trên SketchUp thật: công cụ kết luận ĐẠT

**SketchUp thật**, 31/12/2026, 12:45:21 đến 12:45:41. Chạy đúng một lần, không chạy lại, không chạy lệnh nào khác. Chủ dự án duyệt trực tiếp lần chạy này, tự chọn thư mục, tự xác nhận hộp cảnh báo và tự gõ `DONG`. Chờ ChatGPT rà soát; Claude không tự kết luận cổng G3.

## 1. Kết quả

| Mục | Cần | Đo được |
|---|---|---|
| Chuẩn bị MT-CB | đạt | ĐẠT |
| Thay model | 80 | **80/80** (TM, MK, ML, BS, mỗi nhóm 20/20) |
| Để yên | 36 | **36/36**, 0 lần báo sai |
| Chu trình đầy đủ MT-CT | đạt | **ĐẠT** |
| Lệnh API | 252 | **252**, đủ 252 cặp dòng trước và sau, 0 lỗi |
| Dọn dẹp | sạch | **SẠCH HOÀN TOÀN**, 5 lượt xóa, 0 file còn lại, 0 lỗi |
| `KET_QUA.json` | `dat` true, manifest hợp lệ | đúng |

Danh sách ID và kết quả từng bài: `TUNG_BAI.md`.

## 2. Claude đếm lại từ dữ liệu thô, không dùng số tổng của công cụ

- Bảng SHA256 riêng có 105 dòng, 105 file khớp. Thư mục có đúng 106 file, tính cả bảng.
- Nhật ký: 504 dòng, xen kẽ trước/sau, số thứ tự liền từ 1 đến 252. Gồm `open_file` 142, `close` 104, `save_copy` 4, `save` 2.
- `open_file` trả về 0 cả 142 lần, mỗi lần đúng một sự kiện "mở file". `close` trả về `nil` cả 104 lần, mỗi lần đúng một sự kiện "tạo mới". `save` và `save_copy` trả về `true`, không có sự kiện.
- Cả 80 bài thay model: ba mốc layer, style, entities đều đổi, không mốc cũ nào còn khớp, đường dẫn đúng, model sau cùng trống. `object_id` không đổi lần nào.
- Ba file thử giữ nguyên SHA256 qua cả 80 bài. Đây là chỗ bản 1.4.0 hỏng.

## 3. Điều chưa từng đo trên SketchUp thật, nay đã đo

| Mục | Kết quả |
|---|---|
| Thứ tự ghi FIX-01 | Giờ sửa file cho thấy DON_DEP, rồi SHA256SUMS, rồi KET_QUA sau cùng. SHA256 của KET_QUA khớp bảng |
| `File.lstat` khi dọn (FIX-03) | Nhánh bình thường chạy đúng |
| Hộp kết luận | Hiện đủ các dòng, tất cả ĐẠT |

**Vẫn chưa đo trên SketchUp thật:** hộp thoại khi bị ngắt (FIX-04), dừng giữa lượt (FIX-02), các nhánh lỗi ghi hoặc lỗi truy cập, ghi lỗi ra Console bằng `write` (lần này không có lỗi nào để ghi). Các mục này mới có bằng chứng giả lập.

## 4. Điều kiện trước khi chạy

- 29 file chép sang máy, đọc ngược về và khớp `SHA256SUMS.txt` của commit `700db89e440dde166a5974d62800e06991cfcbdb`. Đó là toàn bộ `chay.rb`, `ma/`, `goc/` và một số tài liệu; bài thử giả lập không chép. Ngay trước khi chạy, 24 file mã và file gốc được kiểm lần nữa trong SketchUp, đều khớp.
- SketchUp 22.0.316, Ruby 2.7.2, Windows. Chỉ LQD_Stair 1.30.1 được bật và nạp. Template mặc định Plan View (Millimeters). Model trống, chưa lưu, chưa sửa, 0 đối tượng. Không có thư mục tạm cũ của công cụ.
- Hộp thoại của Curviloft hiện lúc mở SketchUp, đóng bằng No trước khi gọi công cụ.

## 5. Khác với điều kiện trong 044

044 yêu cầu chủ dự án tự tắt, tự khôi phục extension và template, Claude không tự làm. Khi được hướng dẫn các bước đó, chủ dự án nhắn trực tiếp: "cho phép thay tôi làm trên máy". Vì vậy **Claude đã làm thay** bằng script: ghi cấu hình cũ, tắt extension khác, đổi template mặc định, khởi động lại SketchUp, và sau khi chạy thì trả lại. Không unload lúc đang chạy, không sửa file template.

Phần chọn thư mục, xác nhận cảnh báo và gõ `DONG` vẫn do chủ dự án làm.

## 6. Sau khi chạy

- Script chỉ đọc: không còn thư mục tạm, sổ file trống, phiên và quyền dùng model đã bỏ, model đang mở trống và chưa sửa.
- Đã trả lại 63 trên 63 extension, đúng số có trước khi tắt, và template cũ. File template không đổi. Lần chạy 30/12 ghi 64; một extension đã không còn trong danh sách từ trước khi Claude tắt.
- Danh sách file mở gần đây của SketchUp bị các file tạm đẩy mất các mục cũ. Đây là tác dụng phụ đã biết, không ảnh hưởng file nào.

## 7. Bằng chứng công khai

`bang_chung/` có 103 file. Đã bỏ SHA256 của các file SKP và số file rời ở thư mục Plugins. Không công khai `MT-CT_ct_truoc_chu_ky.json` và `MT-CT_ct_cuoi_chu_ky.json` vì có tọa độ GeoReference. Không đăng ảnh hộp kết luận vì có đường dẫn cá nhân. Bản riêng giữ nguyên trên máy chủ dự án.

SHA256 của bảng `SHA256SUMS.txt` riêng: `6c9ebb4d64038fa9327c37f1bceb3da3861741191fb7b4332002e719e4fccad0`. Mã này chỉ cam kết tính toàn vẹn của chính file đó, không chứng minh nội dung các file là đúng hay đủ.
