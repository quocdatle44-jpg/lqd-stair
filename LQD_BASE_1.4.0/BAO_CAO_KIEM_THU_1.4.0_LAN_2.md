# Báo cáo kiểm thử giả lập LQD BASE 1.4.0, lần 2

Căn cứ: `trao_doi/036_tu_chatgpt.md`. So với commit `97828dbb0dc8067126a07fa9475fe0240e85e426`. **Mọi kết quả ở đây là GIẢ LẬP.** Chưa chạy SketchUp thật, chưa chạy lệnh BASE nào trên máy của chủ dự án. Báo cáo lần 1 giữ nguyên.

## 1. Kết quả

| Bộ bài | Thường | META |
|---|---:|---:|
| `ghep` | 7/7 | không dùng model, chạy một lần |
| `kiem` | 42/42 | 42/42 |
| `kiem3` | 27/27 | 27/27 |
| `kiem4` | 79/79 | 79/79 |
| `kiem5`, 502 bài cũ | 502/502 | **502/502** (lần 1: 491) |
| `kiem5`, bài mới M12F | 18/18 | 18/18 |
| `kiem6`, N1 đến N14 | 381/381 | 374/374 |
| Kiểm ngược, 166 phép cũ | 166/166 | |
| Kiểm ngược, 8 phép mới cho lệnh 2 | 8/8 | |
| Kiểm ngược 14 phép của M12 | có trong 166 phép trên | 14/14 |
| Kiểm ngược 12 phép của N4 (GSU) | có trong 166 phép trên | 12/12 |

- Không còn bài HỎNG nào. Không đánh dấu N/A cho bài cũ nào.
- `kiem6`: chín bài N3 chỉ chạy ở Thường, hai bài về tọa độ chỉ chạy ở META, như lần 1. Bảng kết quả ghi "-", không tính là đạt.
- Từng bài: `ket_qua_kiem_thu/KET_QUA_TUNG_BAI.md`. Nguyên văn hai cấu hình: `ket_qua_kiem_thu/nguyen_van/`. Kiểm ngược: `ket_qua_kiem_thu/kiem_nguoc.txt`.

## 2. FIX-01: 11 bài META

036 liệt kê chín ID. Bảng lần 1 có 11 bài hỏng; hai bài còn lại là K5-411 và K5-412 (GSU thiếu khóa), cùng nguyên nhân. Đã sửa cả 11.

**Nguyên nhân:** cách dựng cũ chỉ ghi thêm khóa vào model. Ở META từ điển đã có sẵn và đủ khóa, nên bài "thiếu khóa" không còn thiếu, và bài "chỉ có temp" vẫn còn hai từ điển khác.

| Bài | Cách dựng mới |
|---|---|
| K5-361, K5-363 (và M12.2, 4, 5) | Model giả lập riêng của bài có đúng tập từ điển bài cần; từ điển khác bị bỏ trên chính model đó |
| K5-375 đến K5-381 | Sửa ngay trên từ điển `GeoReference` đang có. Không tạo từ điển trùng tên |
| K5-411, K5-412 | Như trên, với `GSU_ContributorsInfo` |

**Kiểm fixture trước khi chạy.** Mọi bài M12A, M12B khai trạng thái ban đầu nó cần. Trước khi gọi công cụ, bài so: tên, khóa, kiểu và giá trị của mọi từ điển ở model; không trùng tên; không có từ điển con; model trống, chưa lưu, chưa bị sửa. Lệch hoặc quên khai là bài không đạt, ghi "LỖI FIXTURE". M12C kiểm ngay trong hàm dựng, sai là dừng nhóm.

**Kỳ vọng không bị làm yếu:**

1. Số bài, mô tả, biểu thức thông báo mong đợi và điều kiện đạt trong mã M12 giống hệt 97828db (so tự động, 35 mục). ID và tên của 502 bài không đổi.
2. M12F.2: cùng một cách dựng, đủ khóa thì được nhận; bỏ riêng một khóa thì bị từ chối với đúng một lý do nêu tên khóa đó. Thử với cả chín khóa.
3. M12F.4 đến M12F.8: cách dựng cũ, thừa từ điển, trùng tên, sai kiểu dữ liệu, fixture sai hoặc chưa khai đều bị bắt.
4. M12F.9: đưa từ điển đủ khóa vào bài mong bị từ chối thì bài hỏng, không tự đạt.
5. Gỡ từng lớp bảo vệ liên quan M12 rồi chạy ở META: 14/14 bị bắt. Trong đó có phép "Bỏ qua khóa thiếu".

Diff fixture: `kiem_thu_gia_lap/THAY_DOI_FIXTURE_M12_SO_VOI_97828db.diff`.

### Lỗ hổng cùng loại ở N4, tự tìm ra

Khi chạy kiểm ngược ở META, hai phép "Bỏ qua khóa thừa của GSU" và "Bỏ qua khóa thiếu của GSU" (KN-107, KN-108) **không bị bắt** lần đầu, dù ở Thường vẫn bị bắt. Mã công cụ không sai. Ở META, GSU đã có trước khi lưu, nên bài N4-K gài GSU sai khuôn sau `save_copy` bị phép so A với B chặn trước; bài đạt mà không chứng minh được phép kiểm khuôn.

Đã thêm chín bài N4-S1 đến S9: GSU sai khuôn có sẵn trong A và giữ nguyên ở B, nên chỉ phép kiểm khuôn bắt được. Mỗi bài đòi đúng dòng 6 của bảng delta và đúng lý do. Sau đó chạy lại toàn bộ `kiem6` ở hai cấu hình và 12 phép N4 ở cả hai: đều bị bắt. Các phép kiểm ngược khác của `kiem6` chỉ chạy ở Thường, như lần 1.

## 3. FIX-02: BASE-082 vào lệnh 2

Lệnh 2 nay chụp BASE-001, BASE-064, BASE-085, BASE-087, BASE-082, đúng thứ tự này, rồi chạy SIG-02 trên SKP của BASE-082 vừa chụp.

036 đòi lệnh 2 báo không đạt khi SIG-02 thiếu hoặc lỗi. Mã lần 1 không có kết luận riêng cho lệnh 2 và chỉ ghi "CHƯA CHẠY" vào nhật ký. Vì vậy phải sửa thêm ba chỗ ngoài danh sách ca, đều trong `ma/dieu_phoi.rb`:

| Thay đổi | Lý do |
|---|---|
| `xet_chup_thu`: kết luận LỆNH 2 ĐẠT hoặc KHÔNG ĐẠT, tính lại từ file đã ghi, lưu ở `kiem_cong_cu/CHUP_THU_*.json`, hiện ở hộp thoại và báo cáo | Thiếu ca, SIG-02 không đủ chín bài a đến i, bị dừng, bị đứt, plugin đổi: đều KHÔNG ĐẠT |
| `chay_sig02` ở lệnh 2: không có model BASE-082 đạt thì ghi SIG-02 KHÔNG ĐẠT | Trước đây bị bỏ qua |
| Lệnh 2 chạy theo đúng thứ tự danh sách | Trước đây theo thứ tự 96 ca, BASE-082 sẽ đứng trước BASE-085 |

Lệnh 3 giữ nguyên hành vi, thứ tự và 96 ID.

**Kết quả của luồng lệnh 2 giả lập** (đi từ bảng lệnh, chọn "2. Chụp thử 5 trường hợp"; `ket_qua_kiem_thu/nguyen_van/lenh_2_gia_lap.json`):

| Bài | Kiểm gì | Kết quả, hai cấu hình |
|---|---|---|
| N14-L2 | Đúng năm ID, đúng thứ tự, không trùng, đều thuộc 96 ca | ĐẠT |
| N14-L2a | Năm ca được chạy thật trong luồng; SIG-02 gọi đúng một lần, sau BASE-082 | ĐẠT |
| N14-L2b | Chín bài a đến i được ghi, đều đạt, trên SKP BASE-082 của lượt đó (khớp SHA256) | ĐẠT |
| N14-L2c | "LỆNH 2: ĐẠT. 5/5 ca, SIG-02 9/9 bài"; không có "CHƯA CHẠY" | ĐẠT |
| N14-L2d đến L2l | BASE-082 lỗi, thiếu trong danh sách, mất SKP; một bài SIG-02 lỗi, chỉ có tám bài, SIG-02 sập, SIG-02 không được gọi; lượt đứt; người dùng dừng: lệnh 2 đều KHÔNG ĐẠT | ĐẠT |

Phân biệt ba loại kết quả SIG-02:

1. Chín bài SIG-02 chạy trong bộ giả lập `kiem`, `kiem3`, `kiem4`: đạt. Không dùng thay cho mục 2.
2. SIG-02 do luồng lệnh 2 giả lập gọi trên BASE-082: 9/9 (N14-L2b).
3. SIG-02 trên SketchUp thật: **chưa có kết quả nào**.

## 4. Điều cần biết khi rà soát

- Lượt chạy toàn bộ đầu tiên có một bài hỏng ở mỗi cấu hình của `kiem`: "Bộ công cụ và RBZ gốc không đổi". Do tôi sửa README và HUONG_DAN đúng lúc bài này so thư mục trước và sau. Đã chạy lại nguyên bộ `kiem` khi thư mục không bị đụng: 42/42 ở cả hai. Nguyên văn nộp là của lần chạy lại.
- Nếu lệnh 2 KHÔNG ĐẠT rồi có người dùng lệnh 4 để chạy tiếp lượt đó, kết luận KHÔNG ĐẠT của lệnh 2 vẫn nằm trong báo cáo. Muốn có kết luận mới phải chạy lệnh 2 lượt mới.
- Các giới hạn khác ở báo cáo lần 1, mục 7 (điểm 2 đến 5) vẫn còn nguyên.

## 5. Phạm vi thay đổi

- **Mã:** `ma/dieu_phoi.rb`, và một dòng ở `ma/bao_cao.rb`. Không file nào khác trong `ma/` đổi.
- **Bài thử:** `kiem5.rb` (chỉ nhóm M12, thêm M12F), `kiem6.rb` (N14-L2, thêm N4-S1 đến S9), `kiem_nguoc.py` (thêm 8 phép). `gia_lap.rb` không đổi.
- **Giữ nguyên từng byte:** `danh_sach.rb`, `mat_bang.rb`, `thuc_hien.rb`, `chu_ky.rb`, `sig02.rb`, `goc/`; plugin 1.30.1, RBZ, `do_api.rb`, `LQD_BASE_1.3.1/`, tài liệu 2.5.
- Không đổi 96 ID, ngưỡng 0,01 mm, chuẩn chữ ký, điều kiện sở hữu model, GSU, nhật ký API, BAK.
