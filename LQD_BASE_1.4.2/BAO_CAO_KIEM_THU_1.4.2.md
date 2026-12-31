# Báo cáo kiểm thử giả lập LQD BASE 1.4.2

Căn cứ: `trao_doi/046_tu_chatgpt.md` câu 2, 3 và `trao_doi/044_tu_chatgpt.md` câu 2. So với 1.4.1 ở commit `700db89e440dde166a5974d62800e06991cfcbdb`.

**Mọi kết quả ở đây là GIẢ LẬP**, Ruby 2.7.2 ngoài SketchUp. Không mở SketchUp, không chạy lệnh 2, 3, không chụp BASE, không chạy BAK thật, không sửa plugin, không tạo RBZ.

## 1. Kết quả

| Bộ bài | Thường | META |
|---|---:|---:|
| `ghep` | 7/7 | không dùng model |
| `kiem` | 42/42 | 42/42 |
| `kiem3` | 27/27 | 27/27 |
| `kiem4` | 79/79 | 79/79 |
| `kiem5` | 520/520 | 520/520 |
| `kiem6`, N1 đến N14 | 381/381 | 374/374 |
| `kiem7`, S1 đến S6 và FIX | 107/107 | 107/107 |
| **`kiem8`, C1 đến C5, mới** | **65/65** | **65/65** |
| **Tổng** | **1228/1228** | **1214/1214** |

| Kiểm ngược | Thường | META |
|---|---:|---:|
| 40 phép mới "L2", chạy bằng `kiem8.rb` | 40/40 | 40/40 |
| Phép cũ nhắm vào file bị sửa (`dieu_phoi.rb`, `moi_truong.rb`) | 49/49 | không chạy lại |
| Phép cũ nhắm vào file không đổi | 39/39; **142 phép chưa chạy lại** | không chạy lại |

- Không đạt: 0. ID thất bại: không có.
- Chưa chạy, như trước: chín bài N3-D1 đến D9 ở META, hai bài N5-CK6, CK7 ở Thường. Bảng ghi "-", không tính là đạt.
- **Không chạy lại hết 230 phép kiểm ngược cũ.** 142 phép còn lại gỡ lớp bảo vệ trong file giống hệt 1.4.1 từng byte; kết quả của chúng ở `../LQD_BASE_1.4.1/ket_qua_kiem_thu/kiem_nguoc.txt` là của 1.4.1, không phải kết quả đo trên 1.4.2.
- Không bỏ bài cũ, không đổi ID, kỳ vọng hay số bài nào.
- Từng bài: `ket_qua_kiem_thu/KET_QUA_TUNG_BAI.md`. Kiểm ngược: `ket_qua_kiem_thu/kiem_nguoc.txt`.

## 2. Lệnh 2 nay chốt kết luận thế nào

Thiết kế: `../thiet_ke/BASE_1.4.2/THIET_KE_LQD_BASE_1.4.2.md`. Tóm tắt: `KET_QUA_LENH_2.json` là kết luận có thẩm quyền, ghi **sau cùng**; mã của nó đã nằm trong `SHA256SUMS_NN.txt` trước đó; ghi xong thì đọc lại từ đĩa và đối chiếu mọi file trong bảng.

| Bài | Tình huống | Đọc từ đĩa | Hộp thoại |
|---|---|---|---|
| C1-01, C2-01 | Mọi bước ghi được | ĐẠT | ĐẠT |
| C2-02 đến 04 | Bảng SHA256 không ghi được, ghi dở, hoặc sai trên đĩa | KHÔNG ĐẠT | KHÔNG ĐẠT |
| C2-05 | Không ghi được file kết luận | CHƯA CHỐT | KHÔNG ĐẠT, nói không dùng file đó |
| C2-06, 07, 15 | File kết luận ghi dở hoặc sai trên đĩa | KHÔNG ĐẠT | KHÔNG ĐẠT |
| C2-08 | Lệnh ghi báo lỗi nhưng file đã đủ từng byte | ĐẠT | ĐẠT |
| C2-09, 10 | Đã có sẵn file kết luận, kể cả file tự ghi là ĐẠT | KHÔNG ĐẠT, file để nguyên | KHÔNG ĐẠT |
| C2-12 đến 14 | Không ghi được số đo, báo cáo, hoặc đĩa đầy | KHÔNG ĐẠT hoặc CHƯA CHỐT | KHÔNG ĐẠT, nêu từng lỗi |
| C3-01 đến 09 | Bằng chứng bị đổi, bị mất, không đọc được trước hoặc trong lúc chốt | KHÔNG ĐẠT | KHÔNG ĐẠT |
| C3-10 đến 20 | Sau khi đã chốt ĐẠT: đổi SKP, sửa file kết luận, sửa hoặc mất bảng, file của lượt khác | Không còn đọc là đạt | |
| C4-01 | Người dùng dừng | KHÔNG ĐẠT, CHƯA HOÀN THÀNH | KHÔNG ĐẠT |
| C4-02 | Chạy nốt lượt đó bằng lệnh 4 | Giữ nguyên KHÔNG ĐẠT | |
| C4-03 đến 08 | Đứt, bị ngắt khi chụp, khi chốt, sau khi chốt | Theo thiết kế, mục 5 | Theo thiết kế, mục 5 |

Các bài chốt ở nhóm C1 đến C4 so ba nguồn: hộp thoại, cách đọc của công cụ, và **một người đọc viết riêng trong bài thử**, không gọi mã của công cụ.

## 3. Phạm vi sửa

C5-01 đến C5-03 so từng byte: chỉ thêm `chot_lenh_2.rb`; chỉ sửa `dieu_phoi.rb`, `bao_cao.rb`, `moi_truong.rb` (số phiên bản). **Toàn bộ mã lệnh 1 giống hệt bản đã chạy thật**; `goc/` không đổi.

## 4. Việc phát sinh khi thử

| Việc | Xử lý |
|---|---|
| Bài C3-08 lần đầu gài lỗi sai chỗ | Sửa bài thử, không sửa mã |
| 8 phép kiểm ngược mới lần đầu làm bài thử sập | Không tính là bắt được. Sửa bài thử để báo hỏng đúng chỗ, chạy lại đều bắt được |
| Một phép cũ ("Luôn báo Xong dù còn file tạm") không áp được, vì đoạn mã đó nay có ở hai chỗ | Trỏ lại vào đúng chỗ cũ, cùng lớp bảo vệ; thêm một phép cho chỗ mới. Cả hai bắt được |
| Nhóm N14 sập vì bản chụp để thử thiếu thư mục `thiet_ke` | Chép đủ, chạy lại toàn bộ `kiem6` ở cả hai cấu hình |

Mã trong `ma/` không đổi giữa các lần chạy trên.

## 5. Giới hạn

- Lệnh 2 **chưa từng chạy trên SketchUp thật**, ở bất kỳ phiên bản nào. SIG-01, SIG-02 và năm ca chỉ có kết quả giả lập.
- Các nhánh lỗi, dừng, bị ngắt của lệnh 1 và lệnh 2 đều chưa có bằng chứng thật.
- Trường hợp còn lại không loại trừ được: thiết kế, mục 7. Đáng chú ý nhất: phải hạ một file ĐẠT vừa ghi mà cả đổi tên lẫn ghi lại đều lỗi.
- Báo cáo viết trong lệnh 2 luôn ghi CHƯA CHỐT ở dòng lệnh 2. Muốn biết kết luận thì xem `KET_QUA_LENH_2.json`.
