# Báo cáo mã và thử giả lập LQD BASE 1.4.0

Căn cứ: `trao_doi/034_tu_chatgpt.md`. **Mọi kết quả ở đây là GIẢ LẬP.** Chưa chạy SketchUp thật, chưa chạy lệnh BASE nào trên máy của chủ dự án.

## 1. Kết quả

| Bộ bài | Thường | META |
|---|---:|---:|
| Bài cũ `ghep`, `kiem`, `kiem3`, `kiem4` | 155/155 | 148/148 |
| Bài cũ `kiem5` (T, S, D, E, F, M1 đến M13) | 502/502 | **491/502** |
| Bài mới `kiem6`, N1 đến N14 | 360/360 | 353/353 |
| Kiểm ngược | 166/166 lớp bảo vệ bị gỡ đều bị bắt | |

- META là mọi model mới mang sẵn ba từ điển như template thật. `ghep` không dùng model nên chỉ chạy một lần. Chín bài N3 chỉ chạy ở Thường, hai bài về tọa độ chỉ chạy ở META; bảng kết quả ghi "-" ở cấu hình còn lại.
- **11 bài hỏng ở META đều thuộc M12, và 1.3.1 nguyên gốc cũng hỏng đúng 11 bài đó.** Các bài này tự gắn từ điển "thiếu khóa" vào model; ở META model đã có sẵn đủ khóa nên không còn thiếu. 1.3.1 vốn không chạy M12 ở META. Ở cấu hình thường cả 81 bài M12 đạt.
- Kết quả từng bài kèm ID: `ket_qua_kiem_thu/KET_QUA_TUNG_BAI.md`. Nguyên văn đầu ra: `ket_qua_kiem_thu/nguyen_van/`. Kiểm ngược: `ket_qua_kiem_thu/kiem_nguoc.txt`.
- Một nhóm bài bị sập vì lỗi mã **không** được tính là "bắt được".

Đã chạy đủ 96 ca trong giả lập: 96/96 SIG-01, SIG-02 chín bài, BAK-01, BAK-02, BAK-03 đủ 112 cặp với 224 lần mở.

## 2. Lỗi tự tìm ra khi viết mã

| # | Lỗi | Bài phát hiện | Đã sửa |
|---|---|---|---|
| 1 | Bước sau `save` lỗi thì tệp nháp **của model đang mở** bị thử xóa | S11 | Ghi sổ "đang mở" ngay khi lệnh trả về |
| 2 | Như trên với file thử của lệnh 1 sau `open_file` | S10, F | Như trên |
| 3 | Người khác mở lại đúng tệp tạm thì tệp vẫn có thể bị xóa | N1-VE-4 | Không bao giờ xóa tệp của model đang mở; không đọc được thì không xóa gì |
| 4 | Lệnh 1 đứt giữa chừng thì ba file thử không được dọn | kiem3 nhóm B | Bỏ dấu giữ trước khi dọn |
| 5 | Che bằng cách thay chữ trên chuỗi JSON làm **hỏng cú pháp** khi giá trị GSU trùng cú pháp | N4-K5 | Che trên dữ liệu rồi mới viết JSON (N4-J) |
| 6 | Chỉ quét definition mà model liệt kê, có thể bỏ sót GSU trong group lồng nhau | N4-A3 đến A5 | Đi thêm theo group, component lồng nhau |

Ngoài ra, kiểm ngược lần đầu có 27 trên 104 lớp mới không bắt được hoặc sập; vài lớp cũ cũng vậy. Đã thêm bài thử hoặc viết lại phép gỡ cho đúng chỗ, rồi chạy lại toàn bộ.

## 3. Bài cũ đổi kỳ vọng

Không bài cũ nào bị bỏ: 155 và 502, bằng số bài ở 1.3.1. Mỗi chỗ đổi có dấu `[1.4.0]` trong mã bài thử. Diff: `kiem_thu_gia_lap/THAY_DOI_BAI_CU_SO_VOI_1.3.1.diff`.

| Trước | Nay | Vì |
|---|---|---|
| Thiếu một mốc thì bỏ mốc đó, dùng hai mốc còn lại | Từ chối | P-4 |
| Hai sự kiện vẫn chấp nhận | Từ chối | Mục 3.5 |
| Lệnh 1 đo đủ 20 lần rồi mới kết luận | Sai một lần là dừng | 034, bảng 80 |
| SIG-01 hỏng thì chạy tiếp ca sau, ghi LỖI | Dừng lượt, ghi KHÔNG ĐẠT | L2, L4 |
| BAK-03 mở từng file rồi báo thiếu | Kiểm đủ file trước, thiếu thì không mở file nào | Mục 6.5 |
| Tệp tạm chưa xóa thì báo ở cuối lượt | Dừng ngay sau ca đó | Mục 4.3 |
| Từ chối thì không tạo thư mục nào | Không tạo lượt, nhưng vẫn có thư mục bằng chứng lệnh 1 | Mục 9 |
| Style và scene được thêm sau khi lưu mà không dừng | Chỉ được thêm trước khi lưu | Từ A trở đi không sửa gì |
| `Model#save` bị cấm | Đúng một chỗ, trong `api_model.rb` | Hướng A |
| Thông báo nêu tên khóa thừa của GSU | Chỉ nêu số lượng | Mục 5.6 |

## 4. Bộ giả lập khớp số đo

Đối tượng Model không đổi khi thay model; `save` tạo `.skb` 0 byte; `save_copy` đòi model đã lưu và thêm GSU khi đang sửa; `close` trả về `nil`; `open_file` trả về 0; file đang mở không xóa, không ghi được. **MK và BS (mở đè) chưa có số đo**: giả lập theo kỳ vọng C-12, nên đạt ở đây không chứng minh gì cho máy thật.

## 5. Đường ghi dữ liệu và che thông tin

- Quét mã nguồn: ngoài `cua_ra.rb` không nơi nào ghi Console, hộp thoại, thanh trạng thái hay mở file để ghi, trừ file khóa rỗng (N5-6 đến N5-8).
- Bốn giá trị bí mật thử qua lượt đạt và ba kiểu lượt hỏng, rồi quét mọi file, Console, hộp thoại dưới dạng nguyên văn, dạng thoát JSON, base64 và SHA256: không thấy (N5-1, N5-2).
- Bản công khai của lượt 96 ca: không còn SKP, SHA256, cỡ, đường dẫn, tọa độ. Còn sót là không tạo bản nào (N5-CK).

## 6. File khóa

- `ma/danh_sach.rb`, `ma/mat_bang.rb`, `ma/thuc_hien.rb` và `goc/` giống hệt 1.3.1 từng byte.
- Phần so và ngưỡng trong `chu_ky.rb` không đổi. Phần đọc trả về cùng nội dung; thêm việc ghi nhớ giá trị GSU để che, và một hàm đọc mọi definition.
- Khuôn 12 mục model trống không đổi điều kiện nào.

## 7. Còn tồn tại, chưa chắc

1. **SIG-02 không chạy được ở lệnh 2.** SIG-02 cần model của BASE-082 (thang sắt có lan can), mà BASE-082 không nằm trong bốn ca đã chốt. Lệnh 2 sẽ ghi "SIG-02 CHƯA CHẠY", nên cổng G4 đang ghi "SIG-02" sẽ không thể đạt. Đây là thiếu sót có từ 1.3.1, bản thiết kế của tôi không nhận ra. Chưa tự sửa, chờ quyết định.
2. C-1 đến C-12 chưa có số đo. Xem `GIOI_HAN.md`.
3. S7 đòi camera, bóng, style, đơn vị của file mở lại giống hệt lúc lưu. SketchUp thật mà đổi mục nào thì ca đầu tiên sẽ dừng ở đó (C-6).
4. Lỗi không xếp được loại được coi là L3 và để nguyên model tạm. Người dùng phải tự đóng model đó.
5. Mỗi lần lưu đọc toàn bộ model nhiều lần nên sẽ chậm hơn 1.3.1. Chưa biết trên máy thật là bao lâu.
