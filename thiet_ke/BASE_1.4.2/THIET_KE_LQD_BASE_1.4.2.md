# Thiết kế LQD BASE 1.4.2: kết luận có thẩm quyền của lệnh 2

Ngày: 31/12/2026. Căn cứ: `trao_doi/044` câu 2, `trao_doi/046` câu 2 và 3. Kế thừa toàn bộ `../BASE_1.4.1/` và `../BASE_1.4.0/`; tài liệu này chỉ ghi phần đổi.

**Trạng thái: thiết kế, mã và bài thử giả lập, chờ rà soát. Chưa chạy trên SketchUp thật, chưa được phép chạy.**

## 1. Phạm vi

Chỉ sửa cơ chế **kết luận, bảng SHA256 và xác minh của lệnh 2**. Không đổi: năm ca, chín bài SIG-02, cách chụp, cách mở và đóng model, SIG-01, dung sai, 96 ID, lệnh 1, plugin, RBZ.

## 2. Vấn đề ở 1.4.1

| Chỗ | Hậu quả có thể có |
|---|---|
| `CHUP_THU_01.json` ghi `dat: true` **trước** bảng SHA256 | Bảng SHA256 lỗi mà trên đĩa vẫn còn file ghi là đạt |
| Báo cáo ghi "Lệnh 2: ĐẠT" trước khi có bảng SHA256 | Như trên |
| Không đọc lại bảng và các file sau khi ghi | File bị đổi ngay lúc đó không được phát hiện |
| Lỗi khi viết báo cáo | Lượt được báo là đứt, nhưng không có kết luận lệnh 2 |
| Lượt đứt | Có CHUP_THU, không có bảng SHA256 |

## 3. File có thẩm quyền

`KET_QUA_LENH_2.json`, nằm ở gốc thư mục lượt, ghi **sau cùng**. `CHUP_THU_NN.json` vẫn có như cũ, nhưng chỉ là số đo và tự ghi rõ như vậy.

**Quy tắc đọc.** Chỉ là ĐẠT khi đủ tất cả:

1. File có, đọc được, `lenh` là 2, `luot` đúng tên thư mục.
2. `dat` là `true` và `trang_thai` là "ĐẠT".
3. `manifest.ten` đúng dạng `SHA256SUMS_NN.txt` và file đó có trong cùng thư mục.
4. Bảng đó không có dòng trùng, có đúng một dòng của `KET_QUA_LENH_2.json`.
5. **Mọi** file trong bảng còn đủ và đúng SHA256.

Không có file là **CHƯA CHỐT**, không phải đạt. Trường hợp khác là KHÔNG ĐẠT. Trong mã chỉ có một chỗ đọc: `ChotLenh2.doc`; báo cáo và bước xác minh đều dùng nó.

Bảng không gồm `nhat_ky.log`, vì file này còn được ghi tiếp, và các bảng SHA256 khác. Điều này ghi ngay trong file kết luận.

## 4. Trình tự

| Bước | Việc | Lỗi ở bước này |
|---|---|---|
| 1 | Tính số liệu từ file đã ghi | KHÔNG ĐẠT, "Không lập được kết luận". Đi tiếp |
| 2 | Ghi `CHUP_THU_NN.json` | KHÔNG ĐẠT, nêu đúng bước. Đi tiếp |
| 3 | Viết báo cáo. Dòng lệnh 2 ghi **CHƯA CHỐT** | KHÔNG ĐẠT, nêu đúng bước. Đi tiếp |
| 4 | Đối chiếu mọi file của năm ca với SHA256 trong hồ sơ | KHÔNG ĐẠT, nêu từng file |
| 5 | Tạo nội dung kết luận trong bộ nhớ, tính SHA256 | |
| 6 | Ghi bảng SHA256, có sẵn mã của kết luận. Đọc lại từng byte, rồi đối chiếu từng file với đĩa | Lúc này **chưa có** file kết luận. Tạo lại nội dung KHÔNG ĐẠT, ghi rõ không dùng bảng |
| 7 | Ghi `KET_QUA_LENH_2.json`, đọc lại từng byte | Xem dưới |
| 8 | Đọc lại từ đĩa theo mục 3, và kiểm không có file nào ngoài bảng | Đổi tên file ĐẠT, ghi lại KHÔNG ĐẠT |
| 9 | Hộp thoại, lấy từ cùng dữ liệu | Hộp thoại hỏng thì câu kết luận ra Console. Kết luận không đổi |

**File kết luận ghi dở hoặc không xác minh được** được đổi tên thành `KET_QUA_LENH_2_DO_DANG.txt`, giữ nguyên nội dung, rồi thử ghi lại một lần với `dat` false. File có sẵn không do lần chốt này tạo thì để nguyên. Không ghi đè, không xóa file nào. `trang_thai` và `dat` là hai khóa cuối, nên file ghi dở không có `dat` true.

## 5. Dừng, đứt, bị ngắt

| Tình huống | `trang_thai` | Hộp thoại |
|---|---|---|
| Người dùng dừng | CHƯA HOÀN THÀNH, `dat` false, có trạng thái từng ca | Có |
| Lượt đứt vì lỗi | KHÔNG ĐẠT. Nay có cả bảng SHA256. Không viết báo cáo, như trước | Có |
| Interrupt lúc đang chụp | CHƯA HOÀN THÀNH, rồi ném lại | Không, theo 044 câu 1 |
| Interrupt lúc đang chốt | File ĐẠT, nếu đã có, bị đổi tên; ghi CHƯA HOÀN THÀNH, rồi ném lại | Không |
| Interrupt sau khi đã xác minh xong | Giữ kết luận đã chốt. `DUT` được ghi thêm, không nằm trong bảng | Không |

**Chạy nốt bằng lệnh 4** không đổi kết luận của lệnh 2. Muốn có kết luận đạt phải chạy một lượt lệnh 2 mới.

## 6. Kiểm môi trường

Không đổi mã: lệnh 2 gọi `dam_bao_moi_truong`, còn kết quả hợp lệ trong cùng tiến trình thì dùng lại, không thì tự đo đủ trước khi chụp (046 câu 3). Thêm một điều kiện vào kết luận: lượt phải mang kết quả kiểm môi trường **đạt**, thiếu là KHÔNG ĐẠT.

## 7. Trường hợp còn lại

| Trường hợp | Kết quả |
|---|---|
| Phải hạ file ĐẠT, nhưng cả đổi tên lẫn ghi lại đều lỗi | File cũ còn trên đĩa. Hộp thoại báo KHÔNG ĐẠT và nói không dùng file đó. Nếu lý do hạ là file bằng chứng sai SHA256 thì đọc theo mục 3 vẫn ra KHÔNG ĐẠT; nếu lý do là có file lạ ngoài bảng hoặc bị ngắt thì đọc theo mục 3 vẫn ra ĐẠT |
| Lượt đứt mà không ghi được cả `DUT` | Không có file kết luận, đọc là CHƯA CHỐT. Hộp thoại báo dừng vì lỗi |
| Mất điện giữa bước 6 và 7 | Không có file kết luận, đọc là CHƯA CHỐT |
| Có người cố ý sửa cả bằng chứng lẫn bảng SHA256 | Không phát hiện được. SHA256 không phải chữ ký số |
