# Báo cáo LQD BASE 1.3.1

> **Báo cáo này viết cho commit `a6f5afb`, giữ làm lịch sử.** Rà soát sau đó tìm ra lỗi nghiêm trọng: model người dùng đang mở có thể bị xóa và đóng mà không hỏi. Đã sửa, xem `BAO_CAO_SUA_SAU_RA_SOAT.md`. Số bài thử và danh sách file mới nhất cũng nằm ở đó.

Ngày 29/12/2026. Triển khai theo phương án P2 đã duyệt.

## 1. Kết luận

- Mã 1.3.1 đã viết xong theo sáu phần A đến F.
- Bài thử: 155 bài cũ và 262 bài mới đều đạt trên 1.3.1. Gỡ thử 26 lớp bảo vệ, cả 26 lần đều có bài báo hỏng.
- **Tất cả là giả lập hoặc Ruby ngoài SketchUp. Chưa có kết quả nào từ SketchUp thật.** Phần giả lập do chính mình viết theo tài liệu, nên nó chỉ chứng minh mã làm đúng ý định, không chứng minh SketchUp hoạt động như dự kiến.
- Chưa chụp BASE, chưa nghiệm thu GĐ1, chưa bắt đầu GĐ2. Plugin, RBZ, thư mục 1.2.0 và 1.3.0 không bị sửa.

## 2. Kết quả từng bộ

| Bộ | Loại | Đạt | Hỏng | Từng bài, trong `ket_qua_kiem_thu/` |
|---|---|---|---|---|
| Bài cũ kiem.rb nguyên gốc, công cụ 1.3.0 | GIẢ LẬP | 42 | 0 | `cu_nguyen_goc_kiem_tren_1.3.0.txt` |
| Bài cũ kiem3.rb nguyên gốc, công cụ 1.3.0 | GIẢ LẬP | 27 | 0 | `cu_nguyen_goc_kiem3_tren_1.3.0.txt` |
| Bài cũ ghep.rb nguyên gốc, công cụ 1.3.0 | RUBY NGOÀI SKETCHUP | 7 | 0 | `cu_nguyen_goc_ghep_tren_1.3.0.txt` |
| Bài cũ kiem4.rb nguyên gốc, công cụ 1.3.0 | GIẢ LẬP | 79 | 0 | `cu_nguyen_goc_kiem4_tren_1.3.0.txt` |
| Bài cũ kiem.rb, công cụ 1.3.1 | GIẢ LẬP | 42 | 0 | `cu_kiem_tren_1.3.1.txt` |
| Bài cũ kiem3.rb, công cụ 1.3.1 | GIẢ LẬP | 27 | 0 | `cu_kiem3_tren_1.3.1.txt` |
| Bài cũ ghep.rb nguyên gốc, công cụ 1.3.1 | RUBY NGOÀI SKETCHUP | 7 | 0 | `cu_ghep_tren_1.3.1.txt` |
| Bài cũ kiem4.rb, công cụ 1.3.1 | GIẢ LẬP | 79 | 0 | `cu_kiem4_tren_1.3.1.txt` |
| Bài mới kiem5.rb, công cụ 1.3.1 | GIẢ LẬP | 262 | 0 | `moi_kiem5_tren_1.3.1.txt` |
| SketchUp 2022 thật | **CHƯA CHẠY** | | | CHỜ SKETCHUP 2022 THẬT |

155 bài cũ được chạy hai lần: bản nguyên gốc trên 1.3.0, và trên 1.3.1. Kết quả lịch sử trong `kiem_thu_gia_lap_1.3.0/` không bị đụng tới.

### Bài cũ phải chỉnh để chạy trên 1.3.1

`ghep.rb` giữ nguyên. Ba file còn lại có chỉnh; mọi dòng đổi nằm trong `kiem_thu_gia_lap/THAY_DOI_SO_VOI_1.3.0.diff`. Số bài không đổi. Lý do:

| Chỉnh gì | Vì sao |
|---|---|
| Gọi `chup_` thay cho `chup` | Kiểm môi trường nay chạy qua nhiều nhịp trước khi có lượt |
| Số nhịp chờ | Một trường hợp trước là nhiều nhịp, nay là một nhịp |
| Bài "người dùng mở model khác ở từng nhịp" | Trước có 9 khoảng, nay còn 5. Ở khoảng cuối chỉ còn ghi báo cáo, nên lượt kết thúc bình thường và model người dùng phải còn nguyên |
| Bài "người dùng sửa model đang dựng" | Model đó không còn tồn tại giữa hai nhịp. Thay đổi được chen vào ngay trong nhịp, trước lúc đóng |
| Bài "mở lại đúng file tạm" | Thông báo mới nêu rõ là model đã được mở lại |
| Bài "không mở lại được bản sao thử" | Lỗi này nay thuộc phần kiểm môi trường, tên file và câu báo khác |
| Bước vào nhịp bằng tay | Mở bản sao nay chỉ được phép bên trong một nhịp |

## 3. Yêu cầu và bằng chứng

| Yêu cầu | Đã làm | Bài thử trong `kiem5.rb` |
|---|---|---|
| **A** Không model tạm qua hai nhịp | Mỗi trường hợp là một nhịp. Máy trạng thái từ chối sai thứ tự; nhịp kết thúc mà còn giữ model thì dừng | S9 kiểm sau mỗi nhịp của lượt đủ 96, F, E3 |
| **A** Không đóng được thì dừng, giữ file | Dừng cả lượt, nêu đường dẫn, không xóa | E "Không đóng được..." |
| **B** Không nhận lại vì cùng đường dẫn, nội dung, ID | Chỉ nhận model trong chính lệnh vừa mở nó | T10, 8 tổ hợp |
| **B** Không dựa riêng một dấu hiệu | Cần cùng lúc: đối tượng model, mốc `equal?` và `valid?`, đường dẫn, không có sự kiện lạ, nội dung, trạng thái | T3, T5, T9, S10 |
| **B** Sau khi đóng, mốc cũ phải hết hiệu lực | Còn hiệu lực thì dừng | T9 |
| **C** Trạng thái model nghỉ | 16 mục, gồm mọi mục bạn liệt kê. Xoay camera cũng dừng. Không khôi phục, không đóng | S1 đến S6: 26 thay đổi x 4 khoảng x 2 kiểu `modified?` |
| **C** Không đọc được khác với không đổi | Hai kết quả riêng, cả hai đều dừng | S7, 33 bài |
| **D** Không đạt thì từ chối chụp | Không tạo thư mục kết quả | T4 đến T8, D |
| **E** Lỗi ở từng bước | Nhả khóa, dọn phần của mình, lỗi gốc và lỗi dọn ghi riêng | S11: 18 bước x trước và sau x lỗi thường và `Interrupt` |
| **E** Lệnh dừng | Chỉ có tác dụng giữa hai trường hợp; hướng dẫn và tên lệnh đã sửa | E "Lệnh dừng giữa ca" |
| Chữ ký BASE, 0,01 mm, 96 ID | Không đổi. `chu_ky.rb`, `danh_sach.rb`, `thuc_hien.rb` giống hệt 1.3.0 | E4 |

### Mâu thuẫn T4 và T5 trong thiết kế

Đã giải quyết theo hướng chặt: khi `Model` và mọi mốc cùng được SketchUp dùng lại, sự kiện đúng 20/20 **vẫn bị từ chối**, vì không có dấu hiệu độc lập nào. Chỉ khi ít nhất một loại mốc đạt 80/80 **và** sự kiện đạt 20/20 ở cả bốn tình huống thì mới cho chụp.

## 4. Lỗi tìm thấy khi làm

| Lỗi | Xử lý |
|---|---|
| **Có từ 1.3.0:** sau khi đóng model, cửa sổ nhận sự kiện để ngỏ tới nhịp sau. Người dùng tạo model mới trong khoảng đó không bị ghi là sự kiện lạ | Đóng cửa sổ ngay sau mỗi lệnh mở, đóng. Có bài thử và kiểm ngược |
| Bản nháp 1.3.1: lỗi khi viết báo cáo cuối không tới được người dùng | Nay báo là lượt bị đứt |
| Bản nháp 1.3.1: lỗi trước khi hàng đợi chạy để sót phiên đang nghe sự kiện | Nay phiên luôn được bỏ |
| Bản nháp 1.3.1: hàm SketchUp chưa có (`NotImplementedError`) thoát ra ngoài như `Interrupt` | Nay xử lý như lỗi thường: dừng và báo |
| Phần giả lập: "mốc được dùng lại" lúc đầu giả lập sai, làm bài T5 báo hỏng và T4 đạt nhờ lý do khác | Sửa phần giả lập, chạy lại |
| Kiểm ngược lần đầu có 3 lớp bảo vệ gỡ ra mà không bài nào báo | Thêm bài thử. Chính bài thêm này tìm ra lỗi ở dòng đầu bảng |

## 5. Kiểm ngược

| Gỡ lớp bảo vệ | File | Số bài hỏng |
|---|---|---|
| Không kiểm model nghỉ ở đầu nhịp | `so_huu.rb` | 20 |
| Bỏ so trạng thái, chỉ so danh tính model nghỉ | `so_huu.rb` | 32 |
| Coi không đọc được là không đổi | `trang_thai.rb` | 22 |
| Không chặn khi chưa đọc được từ đầu | `so_huu.rb` | 1 |
| Không kiểm quyền sở hữu trước khi đóng | `so_huu.rb` | 12 |
| Không kiểm mốc cũ sau khi đóng | `so_huu.rb` | 3 |
| Dùng == thay equal? cho dấu mốc | `so_huu.rb` | 6 |
| Bỏ lớp sự kiện khi nhận dạng | `so_huu.rb` | 3 |
| Môi trường: 20/20 sự kiện là đủ, không cần mốc | `thu_moi_truong.rb` | 1 |
| Môi trường: không đòi sự kiện đủ 20/20 | `thu_moi_truong.rb` | 5 |
| Môi trường: mốc 19/20 vẫn dùng | `thu_moi_truong.rb` | 8 |
| Môi trường không đạt vẫn chụp | `thu_moi_truong.rb` | 1 |
| Không loại mốc không ổn định | `so_huu.rb` | 1 |
| Bỏ xác nhận cuối nhịp | `so_huu.rb` | 11 |
| Cho chạy nhịp lồng nhau | `so_huu.rb` | 1 |
| Bỏ chặn timer gọi lại | `dieu_phoi.rb` | 2 |
| Không kiểm danh tính khi đang dựng | `so_huu.rb` | 2 |
| Bỏ lần kiểm cuối ngay trước khi mở file | `so_huu.rb` | 1 |
| Không đóng bản sao khi đọc lại bị lỗi | `dieu_phoi.rb` | 1 |
| Lỗi dọn dẹp không được ghi | `dieu_phoi.rb` | 1 |
| Chỉ bắt StandardError trong nhịp | `dieu_phoi.rb` | 1 |
| Lỗi viết báo cáo cuối bị bỏ qua | `dieu_phoi.rb` | 2 |
| Xóa cả file của model còn mở | `so_huu.rb` | 2 |
| Luôn báo Xong dù còn file tạm | `dieu_phoi.rb` | 1 |
| Để ngỏ cửa sổ nhận sự kiện sau khi đóng model | `so_huu.rb` | 2 |
| Dùng lại kết quả đo của lần chạy khác | `thu_moi_truong.rb` | 1 |

## 6. Chưa chắc chắn

Danh sách đầy đủ ở `GIOI_HAN.md`. Ba điều đáng rà soát nhất:

1. **Hộp thoại của plugin khác bật lên khi LQD_Stair đang dựng.** Công cụ kiểm trước và sau khi dựng, không kiểm được từng lệnh bên trong plugin. Model người dùng khi đó không bị đóng hay lưu, nhưng có thể bị vẽ thêm vào.
2. **Dừng nhầm.** Nếu SketchUp tự đổi camera hay style của model mới sau khi nhịp kết thúc, lượt sẽ dừng dù không ai đụng.
3. **Mốc `style` là style đang chọn.** Khi người dùng chọn style khác, công cụ dừng với câu "dấu hiệu mâu thuẫn" thay vì "đã đổi style". An toàn, nhưng câu báo kém rõ.

## 7. File thay đổi so với 1.3.0

- Mới: `ma/trang_thai.rb`, `ma/thu_moi_truong.rb`, `README.md`, `GIOI_HAN.md`, `API_DA_XAC_MINH.md`, `kiem_thu_gia_lap/`, `ket_qua_kiem_thu/`.
- Viết lại hoặc sửa: `ma/so_huu.rb`, `ma/dieu_phoi.rb`, `ma/sig02.rb` (dọn dẹp khi không giữ model nào), `ma/moi_truong.rb` (số phiên bản), `chay.rb` (nạp file mới), `HUONG_DAN.md`, `CHANGELOG.md`.
- Giống hệt 1.3.0: `bao_cao.rb`, `chu_ky.rb`, `danh_sach.rb`, `ghi.rb`, `giao_dien.rb`, `mat_bang.rb`, `thuc_hien.rb`, `goc/`.

SHA256 của mọi file: `SHA256SUMS.txt`. RBZ gốc: `f135a7dbfa6a869865c3cf65c51b0857a01fd7d3056a3760fd8448ff8fd821b1`.
