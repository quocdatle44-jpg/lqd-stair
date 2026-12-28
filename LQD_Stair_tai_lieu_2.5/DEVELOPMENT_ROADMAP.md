# DEVELOPMENT_ROADMAP: lộ trình phát triển GĐ0 đến GĐ8

| | |
|---|---|
| Phiên bản tài liệu | 2.5, thay bản 2.4. Thay đổi ghi ở `CHANGELOG.md` |
| Ngày | 28/12/2026 |
| Trạng thái | **Duyệt có điều kiện ngày 28/12/2026, chưa phải bản khóa cuối.** GĐ1 chỉ được làm bộ công cụ chụp BASE độc lập. CHƯA được sửa mã plugin |
| Đi kèm | `REGRESSION_TEST_PLAN.md` phiên bản 2.5, `DECISIONS_QD_DK.md` |

ID lỗi theo `BUG_REPORT.md`. ID bài kiểm theo `REGRESSION_TEST_PLAN.md`.

```mermaid
flowchart LR
  g0["GĐ0<br/>Kiểm toán<br/>đã duyệt"] --> c0{"Bạn duyệt<br/>có điều kiện"}
  c0 --> gb["GĐ1 phần đầu<br/>Công cụ BASE,<br/>chụp, sao lưu"]
  gb --> cb{"Cổng BASE đạt,<br/>bạn cho sửa mã"}
  cb --> g1["GĐ1<br/>lưu trữ,<br/>nhận diện"]
  g1 --> c1{"Bạn<br/>nghiệm thu"}
  c1 --> g2["GĐ2<br/>Sửa, cập nhật,<br/>bảo vệ"]
  g2 --> c2{"BUG-01 đến BUG-05<br/>đã đạt, bạn nghiệm thu"}
  c2 --> g3["GĐ3<br/>Xương và bậc"]
  g3 --> g4["GĐ4<br/>Chiếu nghỉ"]
  g4 --> g5["GĐ5<br/>Cong, xẻ quạt"]
  g5 --> g6["GĐ6<br/>Liên kết,<br/>rồi console"]
  g6 --> g7["GĐ7<br/>Xoắn"]
  g7 --> g8["GĐ8<br/>Kiểm thử, phát hành"]
```

Giữa mọi giai đoạn đều có bước bạn nghiệm thu, kể cả chỗ sơ đồ không vẽ.

---

## 1. Quyết định và điều kiện của bạn

### 1.1 Nguyên văn

Bốn quyết định:

> 1. Hệ thống file lan can: được phép sửa lỗi ở GĐ2, nhưng chỉ sửa cơ chế nhận diện đối tượng, quyền sở hữu, xóa, cập nhật và thông báo kết quả. Không thay đổi thuật toán dựng tay vịn, song, trụ và hình dạng lan can hiện tại.
>
> 2. Ba kiểu cầu thang sắt cũ: giữ nguyên hình học và cách dựng. Đặc biệt bảo toàn chiếu nghỉ hở, vị trí trụ lệch và các chi tiết hiện có. Không được tự ý cải tiến hoặc thay thế hình học của ba kiểu cũ.
>
> 3. Dầm thép hộp hai bên: ở GĐ3 phải có bản mã và tai đỡ tối thiểu. Đây là yêu cầu đối với kết cấu mới, không được làm thay đổi ba kiểu cầu thang sắt cũ.
>
> 4. Cầu thang console: chuyển sang GĐ6, chỉ triển khai khi hệ thống liên kết tường đã được xây dựng.

Điều kiện bổ sung:

> - GĐ1 phải bắt đầu bằng việc chụp chuẩn BASE trên SketchUp 2022 với plugin nguyên gốc 1.30.1.
> - Sao lưu đầy đủ file RBZ, file SKP, hình ảnh, thông số, nhật ký và SHA256 trước khi sửa mã.
> - Xử lý BUG-04 và các lỗi ghi sai dữ liệu trong GĐ1.
> - Không bắt đầu GĐ2 nếu GĐ1 chưa được kiểm thử và nghiệm thu.
> - Không bắt đầu GĐ3 nếu các lỗi nghiêm trọng về dữ liệu và quyền sở hữu chưa được xử lý.
> - Không thay đổi khóa dữ liệu cũ nếu chưa có phương án tương thích và kiểm thử.
> - Mỗi giai đoạn phải có mã nguồn, báo cáo kiểm thử và bản thử nghiệm riêng.
> - Phải có khả năng quay lại phiên bản trước nếu phát hiện lỗi.
> - Mọi chức năng chưa được chạy trong SketchUp thật phải ghi CHƯA XÁC MINH.
> - Không tuyên bố tương thích SketchUp 2022–2026 khi chưa kiểm thử trên các phiên bản tương ứng.
> - Hiện tại tôi chỉ duyệt GĐ0 và kiến trúc, lộ trình phát triển.
> - Tôi CHƯA cho phép triển khai GĐ1 ngay lập tức. Trước tiên hãy hoàn thiện và gửi lại DEVELOPMENT_ROADMAP.md và REGRESSION_TEST_PLAN.md phiên bản cuối cùng, bảo đảm tất cả bốn quyết định trên đã được phản ánh chính xác.
> - Sau khi tôi kiểm tra và xác nhận lần cuối, mới được bắt đầu GĐ1.
> - Không tự ý chuyển sang giai đoạn tiếp theo khi chưa có phê duyệt.

### 1.2 Bảng đối chiếu

Cột "Nội dung rút gọn" chỉ để tra nhanh. Khi có chỗ khác nhau, nguyên văn ở mục 1.1 và `DECISIONS_QD_DK.md` là căn cứ.

"KT" là `REGRESSION_TEST_PLAN.md`.

| ID | Nội dung rút gọn | Thể hiện ở lộ trình | Bài kiểm chứng minh |
|---|---|---|---|
| QĐ-1 | Lan can: chỉ sửa năm cơ chế, ở GĐ2; không đổi cách dựng và hình | Mục 3, GĐ2; mục 4 với các việc bị tách ra | LOCK-01 đến LOCK-03, REG-02, REG-03, REG-06 |
| QĐ-2 | Ba kiểu sắt cũ giữ nguyên hình và cách dựng | Mục 3, GĐ1 đến GĐ7 | OLD-01 đến OLD-05, LOCK-01 đến LOCK-03 |
| QĐ-3 | Dầm thép hộp hai bên có bản mã và tai đỡ tối thiểu | GĐ3 | GEO-07 (đủ a đến g), GEO-11, OLD-01 |
| QĐ-4 | Console ở GĐ6, sau liên kết tường | GĐ6, bước 6A rồi 6B | GEO-13 đạt trước, rồi GEO-14 |
| ĐK-01 | GĐ1 mở đầu bằng BASE, SketchUp 2022, bản 1.30.1 gốc | GĐ1, bước 1 | KT mục 3 |
| ĐK-02 | Sao lưu đủ sáu loại trước khi sửa mã | GĐ1, bước 2 | BAK-01 đến BAK-03 |
| ĐK-03 | BUG-04 và các lỗi ghi sai dữ liệu ở GĐ1 | GĐ1, bước 3 và bảng 3.0.2 | FIX-04, FIX-08, FIX-10, FIX-17, FIX-18, SAFE-05, REG-04 |
| ĐK-04 | Không vào GĐ2 khi GĐ1 chưa nghiệm thu | Mục 2, cửa GĐ2 | Báo cáo kiểm thử GĐ1 |
| ĐK-05 | Không vào GĐ3 khi còn lỗi nghiêm trọng về dữ liệu, quyền sở hữu | Mục 2, cửa GĐ3 | SAFE-01 đến SAFE-06 |
| ĐK-06 | Không đổi khóa dữ liệu cũ | Mục 5 | REG-04, REG-05, DATA-01, DATA-02 |
| ĐK-07 | Mỗi giai đoạn có mã nguồn, báo cáo, bản thử riêng | Mục 6 | LOCK-03, KT mục 12 |
| ĐK-08 | Quay lại được phiên bản trước | Mục 7 | RB-01 đến RB-07, DATA-01 |
| ĐK-09 | Chưa chạy trong SketchUp thật thì ghi CHƯA XÁC MINH | Mục 6 | KT mục 1, mục 2.1 |
| ĐK-10 | Không tuyên bố tương thích khi chưa kiểm thử từng phiên bản | GĐ8 | RUBY-01 đến RUBY-03, KT mục 9 |
| ĐK-11 | Chỉ mới duyệt GĐ0, kiến trúc và lộ trình | Dòng trạng thái đầu file | |
| ĐK-12 | Gửi lại hai tài liệu bản cuối trước | Hai file phiên bản 2.1, sửa thành 2.2 theo điều kiện của bạn | |
| ĐK-13 | GĐ1 chỉ bắt đầu sau xác nhận lần cuối | Mục 2, cửa GĐ1 | |
| ĐK-14 | Không tự chuyển giai đoạn | Mục 2 | |

---

## 2. Cửa vào từng giai đoạn

Một giai đoạn chỉ bắt đầu khi đủ mọi điều kiện trong hàng của nó **và** bạn trả lời đồng ý bằng tin nhắn của chính bạn. Đạt bài kiểm không thay cho lời duyệt.

| Vào | Điều kiện |
|---|---|
| GĐ1, phần bộ công cụ chụp BASE | Đã được phép ngày 28/12/2026. Công cụ độc lập với plugin; không sửa RBZ gốc, không ghi thuộc tính vào model BASE. Riêng bài SIG-02h ghi thuộc tính trên SKP tạm rồi xóa |
| Sửa mã trong GĐ1 | Đã chạy trên SketchUp 2022 với bản 1.30.1 nguyên gốc và: BASE đủ 96 trường hợp, dữ liệu và ảnh liên kết rõ theo ID; BAK-01 đến BAK-03, SIG-01, SIG-02 đạt; không còn sai lệch chưa giải thích được. Sau đó **bạn phải duyệt riêng** việc sửa mã |
| GĐ2 | GĐ1 đã kiểm thử trong SketchUp thật, có đủ năm bảng đối chiếu FIX, và được bạn nghiệm thu |
| GĐ3 | GĐ2 được nghiệm thu; **BUG-01 đến BUG-05 đạt trong SketchUp thật**; không có lỗi nghiêm trọng mới về dữ liệu hoặc quyền sở hữu |
| GĐ4, GĐ5 | Giai đoạn liền trước được nghiệm thu |
| GĐ6, bước 6A | GĐ5 được nghiệm thu |
| GĐ6, bước 6B (console) | Liên kết tường của 6A đã dựng xong và GEO-13 đạt trong SketchUp thật; kết quả đã gửi bạn |
| GĐ7, GĐ8 | Giai đoạn liền trước được nghiệm thu |

Nếu phát hiện lỗi nghiêm trọng về dữ liệu hoặc quyền sở hữu ở bất kỳ giai đoạn nào, dừng việc thêm chức năng và sửa lỗi đó trước.

---

## 3. Các giai đoạn

"Bộ chung" là nhóm bài bắt buộc sau mỗi giai đoạn từ GĐ1, định nghĩa ở KT mục 4: RUBY-01 đến RUBY-03, SIG-01, SIG-02, REG-01 đến REG-08, DATA-01, OLD-01 đến OLD-03, OLD-05, LOCK-01 đến LOCK-03, RB-01 đến RB-05, RB-07. Từ GĐ2 thêm OLD-04, DATA-02. Từ GĐ3 thêm RB-06.

#### 3.0.1 Bảy kiểu thang đang có

"Bảy kiểu" trong tài liệu này luôn là bảy tên ở hằng `TYPES`, `main.rb:367-368`:

| Kiểu | Nhóm | Hàm dựng thân | GĐ1 so với BASE | GĐ1 chạm vào |
|---|---|---|---|---|
| Bản đan | Bê tông | `Mesh.concrete` | 6 mặt bằng | Không chạm phần dựng |
| Khối đặc | Bê tông | `Mesh.solid_stair` | 6 mặt bằng | Không chạm phần dựng |
| Bản gấp khúc | Bê tông | `Mesh.zigzag` | 6 mặt bằng | Không chạm phần dựng |
| Bậc rời | Tấm bậc, không khung | `floating_tread` | 6 mặt bằng | Không chạm phần dựng |
| Sắt hộp bậc gỗ | Sắt | `floating_tread`, `Frame.build` | 6 mặt bằng | Ghi thêm `steel` và dấu sở hữu sau khi dựng xong |
| Sắt hộp bậc thép lá | Sắt | `floating_tread`, `Frame.build` | 6 mặt bằng | Như trên |
| Thép hình | Sắt | `floating_tread`, `Frame.build` | 6 mặt bằng | Như trên |

- **GĐ1 so sánh cả bảy kiểu, nhưng chỉ thêm chức năng cho ba kiểu sắt.** Bốn kiểu còn lại được dựng lại chỉ để chứng minh không bị ảnh hưởng.
- **GĐ1 không được thay đổi quy trình dựng thang bê tông.** Các hàm dựng ở cột ba không bị sửa.
- **Có hai điểm dùng chung trong `main.rb` mà cả bảy kiểu đi qua:** bước kiểm tên kiểu trước khi dựng (BUG-10, chỉ dừng khi tên không thuộc bảy kiểu) và bước bỏ qua thang cũ và lan can tự do khi quét hoặc click mặt bằng (BUG-17). Với bảy kiểu hợp lệ và mặt bằng không lẫn các đối tượng này, hai bước này không đổi gì. REG-01, REG-04 và FIX-17 kiểm điều đó.

### GĐ0: Kiểm toán mã nguồn (ĐÃ DUYỆT 28/12/2026)

1. **Mục tiêu:** hiểu đúng mã gốc, biết rủi ro, có thiết kế và kế hoạch.
2. **File cần tạo hoặc sửa:** 8 file báo cáo. Không sửa file nào của plugin.
3. **Chức năng cần hoàn thành:** không có chức năng plugin.
4. **Rủi ro kỹ thuật:** chưa chạy được SketchUp thật, nên một số kết luận còn CHƯA XÁC MINH.
5. **Điều kiện nghiệm thu:** đủ tiêu chí ở `AUDIT_REPORT.md` mục 10 và bạn duyệt.
6. **Bài kiểm thử bắt buộc:** T0 và T1, kết quả ở KT mục 11.
7. **Sản phẩm bàn giao:** 8 file báo cáo.

### GĐ1: Lưu trữ thông số và nhận diện cầu thang

Ba bước, làm đúng thứ tự:

- **Bước 1, chuẩn gốc (BASE):** chạy plugin nguyên gốc 1.30.1 trong SketchUp 2022.
- **Bước 2, sao lưu:** file RBZ, file SKP, hình ảnh, thông số, nhật ký và SHA256. Chưa đủ sáu loại thì chưa sửa dòng mã nào.
- **Bước 3, viết mã:** theo bảy mục dưới đây.

1. **Mục tiêu:** mỗi thang sắt có ID, hồ sơ đủ để dựng lại, và cấu kiện có dấu sở hữu.
2. **File cần tạo hoặc sửa:**
   - Tạo: `steel/store.rb`, `steel/ownership.rb`, `steel/factory.rb` (chỉ có ba kiểu sắt cũ, gọi thẳng `Frame.build` và `floating_tread`).
   - Sửa: `main.rb`, `LQD_Stair.rb`.
   - Sửa đúng một hàm trong file lan can: `current_rails` ở `rail_dialog.rb:271-279`, vì BUG-04 nằm tại đó. Xem mục 8, điểm 1.
3. **Chức năng cần hoàn thành:**
   - Ghi hồ sơ `steel` khi dựng ba kiểu sắt, dùng số đã dựng thật.
   - Đọc thang cũ vào bộ nhớ. Mở, chọn, xem hoặc đọc không ghi bất kỳ thuộc tính nào.
   - Đánh dấu cấu kiện thép khi dựng mới, phát hiện bản sao khi đọc.
   - Xử lý BUG-04, BUG-08, BUG-10, BUG-17, BUG-18 đúng phạm vi ở bảng 3.0.2.
4. **Rủi ro kỹ thuật:** `persistent_id` đổi khi sao chép hoặc cắt dán; thang cũ có dữ liệu sai; thêm thuộc tính làm khác chuẩn gốc.
5. **Điều kiện nghiệm thu:**
   - Hình của cả bảy kiểu ở mục 3.0.1 trùng BASE; khác biệt về thuộc tính chỉ đúng bảng được phép ở KT mục 3.3.
   - Khóa cũ của thang dựng mới giống từng ký tự.
   - Năm lỗi đều có bảng đối chiếu FIX đạt, gồm cả kết quả sau khi lưu, đóng và mở lại file.
   - Mở thang cũ không bị ghi; hồ sơ khớp số đo từ hình.
   - Các bài RB áp dụng cho GĐ1 đạt trong SketchUp thật.
6. **Bài kiểm thử bắt buộc:** BASE, BAK-01 đến BAK-03, Bộ chung, FIX-04, FIX-08, FIX-10, FIX-17, FIX-18, SAFE-05, SAFE-07 phần nhận bản sao, EDIT-08 phần đọc lại.
7. **Sản phẩm bàn giao:** bộ chuẩn BASE và bản sao lưu; mã nguồn; bản thử GĐ1 kèm manifest riêng; báo cáo kiểm thử có năm bảng đối chiếu; `BUG_REPORT.md` cập nhật.

#### 3.0.2 Cửa kiểm tra riêng cho từng lỗi của GĐ1

| Lỗi | GĐ1 làm gì | Khóa được đổi | Khóa phải giữ nguyên | Bài |
|---|---|---|---|---|
| BUG-04 | Số của thân thang lấy từ chính hình, không lấy từ lần dựng khác | `rail`, chỉ khi người dùng bấm Áp dụng và thang chưa có khóa này | `data`, mọi thang khác | FIX-04 |
| BUG-08 | Ghi số đúng vào hồ sơ mới. Khóa cũ **vẫn lệch**, nên ghi là xử lý một phần | Thêm `steel` | `data`, `rail` giống từng ký tự bản 1.30.1 | FIX-08 |
| BUG-10 | Tên kiểu lạ thì dừng và báo, không dựng | Không có | Tất cả | FIX-10 |
| BUG-17 | Bỏ qua thang cũ và lan can tự do theo thuộc tính, ở cả lệnh quét (`collect`) và lệnh click (`click_select`) | Khóa của thang mới | Mọi khóa của thang cũ và lan can tự do | FIX-17A đến FIX-17D |
| BUG-18 | Cấp ID khi dựng mới, nhận ra bản sao và Component khi đọc. Ghi ID mới cho bản sao: GĐ2 | `steel` khi dựng mới | `data`, `rail`; `steel` khi chỉ đọc | FIX-18 |

Báo cáo của mỗi lỗi ghi nguyên văn dữ liệu trước, dữ liệu sau, và kết quả đọc lại sau khi lưu, đóng, mở lại file SKP. Thiếu một bảng thì GĐ1 chưa đủ điều kiện nghiệm thu.

### GĐ2: Chỉnh sửa, cập nhật và bảo vệ đối tượng

1. **Mục tiêu:** sửa được ba kiểu sắt đang có mà không dựng lại từ đầu, và không xóa nhầm vật nào.
2. **File cần tạo hoặc sửa:**
   - Tạo: `steel/updater.rb`, `steel/editor.rb`, `steel/geometry.rb`, biểu tượng nút Sửa thang.
   - Sửa: `main.rb` và bốn file lan can `edit.rb`, `rail_dialog.rb`, `posts.rb`, `free_rail.rb`.
   - **Không sửa:** `rail.rb`, `preview.rb`, `kit.rb`, `mesh.rb`, `frame.rb`. SHA256 của năm file này phải trùng bản gốc.
3. **Chức năng cần hoàn thành:**
   - Việc đầu tiên: sửa BUG-01, BUG-02, BUG-03, BUG-05.
   - Các lỗi lan can khác, chỉ trong năm cơ chế QĐ-1 cho phép: bảng 3.1.
   - Nút Sửa thang đọc lại đủ thông số.
   - Sửa chiều cao, số bậc, chiều rộng, mặt bậc, chiều dày bậc, vật liệu; chọn lại mặt bằng.
   - Tạo `backup` ở lần sửa đầu tiên và lệnh khôi phục, theo mục 5.2; ghi ID mới khi sửa một bản sao (BUG-18).
   - Phục hồi khi lỗi; giữ trụ lan can chỉnh tay khi có thể, tính trong `steel/updater.rb`.
   - BUG-15: **giữ nguyên** quy tắc giới hạn chiều dày của bản gốc. Hình thật phải trùng bản 1.30.1 khi nhập cùng thông số (OLD-05); chỉ thêm thông báo số thực dùng.
   - BUG-16: chỉ đếm và báo cạnh hở của khối thép, gỗ; không tự sửa hình.
4. **Rủi ro kỹ thuật:** hủy thao tác không trả đủ hình cũ; thao tác lồng nhau tự kết thúc; sửa file lan can làm đổi hành vi quen thuộc.
5. **Điều kiện nghiệm thu:**
   - Gây lỗi ở mọi bước mà thang vẫn nguyên; vật người dùng thêm còn nguyên; Undo, Redo đúng một bước.
   - BUG-01 đến BUG-05 đạt trong SketchUp thật.
   - Thang sắt cũ sau khi sửa giống hệt thang do bản 1.30.1 dựng mới với cùng thông số, kể cả chiếu nghỉ hở và trụ lệch (OLD-04).
6. **Bài kiểm thử bắt buộc:** Bộ chung, OLD-04, DATA-02, SAFE-01 đến SAFE-10, EDIT-01 đến EDIT-11, VER-02. Chạy thêm trên SketchUp 2024 nếu có máy; không có thì 2024 vẫn ghi CHƯA XÁC MINH.
7. **Sản phẩm bàn giao:** mã nguồn, bản thử GĐ2, ảnh hoặc video thao tác sửa, báo cáo kiểm thử.

#### 3.1 Rà từng lỗi lan can theo QĐ-1

| Lỗi | Sửa ở đâu | Thuộc cơ chế | Kết luận |
|---|---|---|---|
| BUG-01 | `edit.rb` | Quyền sở hữu, xóa | Làm ở GĐ2 |
| BUG-02 | `rail_dialog.rb` | Nhận diện, cập nhật | Làm ở GĐ2 |
| BUG-03 | `rail_dialog.rb`, `posts.rb` | Cập nhật, thông báo | Làm ở GĐ2 |
| BUG-04 | `rail_dialog.rb` | Cập nhật | Làm ở **GĐ1** theo ĐK-03 |
| BUG-05 | `edit.rb`, `free_rail.rb` | Quyền sở hữu, xóa | Làm ở GĐ2 |
| BUG-06 | `edit.rb`, `rail_dialog.rb` | Thông báo | Làm ở GĐ2 |
| BUG-11 | `edit.rb`, `rail_dialog.rb` | Cập nhật | Làm ở GĐ2, chỉ giữ đúng số đã lưu |
| BUG-12 | `posts.rb` | Cập nhật | Làm ở GĐ2 |
| BUG-22, phần báo lỗi | `edit.rb` | Thông báo | Làm ở GĐ2 |
| BUG-23 | `edit.rb` | Xóa | Làm ở GĐ2, chỉ dọn definition do chính lần sửa đó bỏ lại và không còn nơi dùng |
| BUG-24 | `posts.rb` | Nhận diện | Làm ở GĐ2 |
| BUG-25 | `edit.rb` | Nhận diện, thông báo | Làm ở GĐ2 |
| BUG-09 | `rail.rb` | Nạp mẫu khi dựng song, trụ | **Ngoài phạm vi**, mục 4 |
| BUG-14 | `main.rb`, `rail.rb` | Màu vật liệu khi dựng | **Ngoài phạm vi**, mục 4 |
| BUG-22, phần lưu mẫu | `edit.rb`, `kit.rb` | Cách lưu file mẫu | **Ngoài phạm vi**, mục 4 |
| BUG-26 | `posts.rb`, `kit.rb`, `free_rail.rb`, `main.rb` | Hiển thị công cụ | **Ngoài phạm vi**, mục 4 |

### GĐ3: Kết cấu xương và bậc cơ bản

1. **Mục tiêu:** năm kiểu khung mới cho thang thẳng, với tiết diện và bậc chọn được.
2. **File cần tạo hoặc sửa:**
   - Tạo: `steel/stringer.rb`, `steel/tread.rb`, `steel/connection.rb` (bản mã và tai đỡ tối thiểu).
   - Sửa: `steel/factory.rb`, `steel/geometry.rb`, `steel/editor.rb`, `main.rb`, `type_dialog.rb`.
3. **Chức năng cần hoàn thành:**
   - Xương: một xương giữa; một hoặc hai xương lệch; xương cá hai bên; dầm thép hộp hai bên; bản thép ziczac.
   - **Dầm thép hộp hai bên phải có cả bản mã và tai đỡ tối thiểu:** ở mỗi đầu bậc có bản mã gắn vào dầm và tai đỡ dưới bậc, kích thước nhập được. Bản mã chạm đúng mặt trong của dầm, tai đỡ chạm đúng mặt dưới bậc, cả hai nằm phía trong dầm. Thiếu một cấu kiện hoặc đặt sai thì hủy và không báo dựng thành công. Ngưỡng đo ở KT mục 8.1, GEO-07a đến GEO-07g.
   - Tiết diện: hộp, I, H, U, tấm; nhập kích thước và chiều dày.
   - Bậc: gỗ, thép tấm, thép gân, kết hợp gỗ và thép, khay đổ bê tông, đá hoặc lớp hoàn thiện.
   - Chiều cao kiểu mới: sàn trên cao hơn bậc cuối một bậc (BUG-19).
   - Sửa BUG-20. Không lặp lại BUG-13 ở kiểu mới.
   - Mọi mục trên chỉ áp dụng cho kiểu mới. Ba kiểu sắt cũ vẫn đi qua `frame.rb` nguyên gốc và không nhận bản mã, tai đỡ hay tiết diện mới.
4. **Rủi ro kỹ thuật:** quá nhiều kiểu và thông số trong một hộp thoại; ngưỡng cạnh ngắn của SketchUp với chi tiết mỏng; liên kết tối thiểu bị hiểu là đủ chịu lực.
5. **Điều kiện nghiệm thu:** mỗi kiểu mới dựng và sửa được trên thang thẳng; mọi bậc có điểm đỡ; GEO-07 đạt đủ a đến g; ba kiểu sắt cũ trùng BASE.
6. **Bài kiểm thử bắt buộc:** Bộ chung, OLD-04, DATA-02, RB-06, SAFE-01, SAFE-09, EDIT-01 đến EDIT-06, GEO-01 đến GEO-08, GEO-11 phần tối thiểu.
7. **Sản phẩm bàn giao:** mã nguồn, bản thử GĐ3, model mẫu mỗi kiểu, ảnh, báo cáo kiểm thử.

GĐ3 chỉ nghiệm thu thang thẳng. Chữ L và chữ U chờ khung chiếu nghỉ ở GĐ4.

### GĐ4: Chiếu nghỉ

1. **Mục tiêu:** chiếu nghỉ thép có khung đỡ thật cho **kiểu mới**, trên thang chữ L và chữ U.
2. **File cần tạo hoặc sửa:**
   - Tạo: `steel/landing.rb`.
   - Sửa: `steel/factory.rb`, `steel/stringer.rb`, `steel/geometry.rb`, `steel/connection.rb`, `steel/editor.rb`.
3. **Chức năng cần hoàn thành:** khung bao, dầm phụ, sườn, liên kết với xương; xương chuyển hướng ở chiếu nghỉ; kiểm khe giữa hai vế chữ U. Giải quyết BUG-07 chỉ cho kiểu mới. Chiếu nghỉ hở của ba kiểu sắt cũ giữ nguyên.
4. **Rủi ro kỹ thuật:** góc trong chữ L không có chỗ cho xương răng cưa; hai dầm phía trong chữ U vướng nhau.
5. **Điều kiện nghiệm thu:** chiếu nghỉ kiểu mới được đỡ đủ chu vi, khe hở không quá 1 mm; năm kiểu của GĐ3 dựng và sửa được trên chữ L và chữ U; OLD-02 đạt.
6. **Bài kiểm thử bắt buộc:** Bộ chung, OLD-04, DATA-02, RB-06, EDIT-01 đến EDIT-10, GEO-01 đến GEO-07, GEO-09.
7. **Sản phẩm bàn giao:** mã nguồn, bản thử GĐ4, model mẫu L và U, báo cáo kiểm thử.

### GĐ5: Cầu thang cong và xẻ quạt

1. **Mục tiêu:** kiểu mới chạy đúng trên mặt bằng cong và góc xẻ quạt.
2. **File cần tạo hoặc sửa:** sửa `steel/geometry.rb`, `steel/stringer.rb`, `steel/connection.rb`, `steel/editor.rb`; `main.rb` nếu cần nhập thang cong bằng thông số.
3. **Chức năng cần hoàn thành:** tim xương liên tục qua góc xẻ; xương cong chia đoạn theo sai số nhập; điểm đỡ đúng tâm ở đầu nhọn bậc xẻ; nhập thang cong bằng bán kính và góc. Trụ lệch ở góc xẻ của ba kiểu sắt cũ giữ nguyên.
4. **Rủi ro kỹ thuật:** cạnh trong rất ngắn hoặc bằng 0; xương răng cưa mất chỗ đặt; đường dốc gãy ở góc trong.
5. **Điều kiện nghiệm thu:** ở kiểu mới, tim liên kết lệch không quá 1 mm ở mọi bậc và không có đoạn xương đi ngược cao độ; OLD-03 đạt.
6. **Bài kiểm thử bắt buộc:** Bộ chung, OLD-04, DATA-02, RB-06, EDIT-01, EDIT-03, EDIT-05, EDIT-11, GEO-01 đến GEO-05, GEO-10.
7. **Sản phẩm bàn giao:** mã nguồn, bản thử GĐ5, model mẫu cong và xẻ quạt, báo cáo kiểm thử.

### GĐ6: Hệ thống liên kết thép, rồi console

1. **Mục tiêu:** thư viện liên kết cấu hình riêng, sau đó mới tới kiểu phụ thuộc vào nó.
2. **File cần tạo hoặc sửa:** sửa `steel/connection.rb`, `steel/factory.rb`, `steel/tread.rb`, `steel/editor.rb`, `type_dialog.rb`. Không sửa `rail.rb`.
3. **Chức năng cần hoàn thành, theo đúng thứ tự:**
   - **6A:** bản mã đầy đủ, bu lông, ký hiệu mối hàn, tai liên kết, gối đỡ, chân đế, liên kết vào sàn trên, **liên kết tường**, chế độ hiển thị giản lược.
   - **6B, chỉ khi 6A qua cửa ở mục 2:** kiểu Console, rồi kiểu Công nghiệp với các mẫu lan can đang có.
4. **Rủi ro kỹ thuật:** nhiều chi tiết nhỏ làm model nặng; lỗ bu lông làm khối không kín; người dùng hiểu nhầm là đã tính kết cấu.
5. **Điều kiện nghiệm thu:** đổi liên kết không dựng lại bậc và xương; bu lông dùng chung definition; mỗi bậc console có liên kết tường; ba kiểu sắt cũ không nhận liên kết mới.
6. **Bài kiểm thử bắt buộc:** Bộ chung, OLD-04, DATA-02, RB-06, EDIT-01 đến EDIT-05, GEO-01, GEO-03, GEO-04, GEO-11, GEO-13 trước GEO-14, đo thời gian dựng.
7. **Sản phẩm bàn giao:** mã nguồn, bản thử GĐ6, thư viện liên kết mẫu, model mẫu, báo cáo kiểm thử có phần riêng cho 6A và 6B.

### GĐ7: Cầu thang xoắn

1. **Mục tiêu:** thang xoắn có cột giữa, nhập bằng thông số.
2. **File cần tạo hoặc sửa:** sửa `steel/geometry.rb`, `steel/factory.rb`, `steel/stringer.rb`, `steel/tread.rb`, `steel/landing.rb`, `steel/editor.rb`, `main.rb`, `type_dialog.rb`.
3. **Chức năng cần hoàn thành:** nhập tâm, bán kính, góc quay, chiều quay, số bậc; cột giữa, bậc quạt, ống ôm cột, chiếu tới; lan can ngoài. Giải quyết BUG-21 bằng cách không cần xếp thứ tự mặt.
4. **Rủi ro kỹ thuật:** quá một vòng thì mặt bằng các bậc chồng nhau, `Rail.tread_at` (`rail.rb:1057`) tìm bậc theo mặt bằng có thể chọn nhầm tầng; lan can trong sát cột. Nếu chỉ sửa `rail.rb` mới khắc phục được thì dừng và xin bạn duyệt, vì trái QĐ-1.
5. **Điều kiện nghiệm thu:** đúng góc và cao độ từng bậc; lan can ngoài liền; sửa được mọi thông số.
6. **Bài kiểm thử bắt buộc:** Bộ chung, OLD-04, DATA-02, RB-06, EDIT-01 đến EDIT-08, GEO-01 đến GEO-05, GEO-12.
7. **Sản phẩm bàn giao:** mã nguồn, bản thử GĐ7, model mẫu ba mức vòng quay, báo cáo kiểm thử.

### GĐ8: Kiểm thử tổng thể và phát hành

1. **Mục tiêu:** bản phát hành có bằng chứng trên từng phiên bản SketchUp được công bố.
2. **File cần tạo hoặc sửa:** sửa `LQD_Stair.rb` và các file còn lỗi, trong giới hạn QĐ-1 và QĐ-2. Tạo tài liệu người dùng và ghi chú phát hành.
3. **Chức năng cần hoàn thành:** không thêm chức năng, chỉ sửa lỗi.
4. **Rủi ro kỹ thuật:** khác biệt màn hình ở 2025, phím Enter ở 2026.0, chính sách nạp extension, thiếu máy có đủ phiên bản.
5. **Điều kiện nghiệm thu:**
   - Chỉ công bố tương thích với phiên bản đã chạy đủ bài và đạt. Phiên bản chưa thử vẫn ghi CHƯA XÁC MINH.
   - Không còn lỗi nghiêm trọng đang mở.
   - Lỗi mức cao còn lại chỉ được là lỗi bạn đã quyết định giữ, như BUG-07 ở ba kiểu sắt cũ, và phải nêu trong ghi chú phát hành.
   - Bạn duyệt phát hành.
6. **Bài kiểm thử bắt buộc:** toàn bộ RUBY, SIG, REG, DATA, OLD, LOCK, SAFE, FIX, EDIT, GEO, RB, và VER-01 đến VER-05, trên từng phiên bản sẽ công bố.
7. **Sản phẩm bàn giao:** mã nguồn; bản thử GĐ8 rồi gói `.rbz` phát hành; SHA256; hướng dẫn sử dụng; ghi chú phát hành; báo cáo kiểm thử theo phiên bản.

---

## 4. Việc tách ra, chỉ làm khi bạn duyệt riêng

Năm việc sau từng nằm trong GĐ2 hoặc GĐ6 nhưng vượt giới hạn QĐ-1, nên đã rút khỏi lộ trình. Chưa duyệt thì plugin giữ đúng hành vi của bản 1.30.1. Không việc nào chặn các giai đoạn khác.

| ID | Việc | Vì sao vượt giới hạn | Nếu giữ như hiện nay |
|---|---|---|---|
| PD-1 | BUG-09: nạp lại mẫu song, trụ vừa ghi đè | Nằm trong hàm đặt song, trụ của `rail.rb`; còn có thể đổi hình lan can khác trong cùng model đang dùng mẫu đó | Trên SketchUp trước 2023, model có thể vẫn dùng mẫu cũ |
| PD-2 | BUG-14: không đặt lại màu vật liệu khi dựng | Đổi cách dựng chung cho lan can, thang bê tông và ba kiểu sắt cũ | Màu người dùng chỉnh bị đặt lại mỗi lần dựng |
| PD-3 | BUG-22, phần lưu mẫu cho SketchUp cũ mở được | Đổi cách lưu thư viện, không thuộc năm cơ chế | Mẫu lưu ở bản mới có thể không mở được ở bản cũ; GĐ2 chỉ thêm thông báo rõ |
| PD-4 | BUG-26: thêm `suspend`, `getExtents` cho bốn công cụ | Đổi phần hiển thị của ba công cụ lan can, và của công cụ dựng thang dùng chung với thang bê tông | Hình xem trước có thể vẽ chưa đúng khi xoay, thu phóng: CHƯA XÁC MINH |
| PD-5 | Mẫu lan can công nghiệp ở GĐ6 | Phải thêm mẫu vào `rail.rb` | Kiểu Công nghiệp dùng các mẫu lan can đang có |

---

## 5. Dữ liệu cũ và mới

### 5.1 Quy tắc

| Dữ liệu | Quy tắc cho mọi giai đoạn |
|---|---|
| `data`, `rail`, `free` trong từ điển `LQD_Stair` | Giữ nguyên tên, cấu trúc, đơn vị và ý nghĩa |
| `steel` trong từ điển `LQD_Stair` | Khóa mới, chỉ dành cho thang sắt |
| `backup` trong từ điển `LQD_Stair` | Khóa mới, mô tả ở mục 5.2 |
| Từ điển `LQD_Part` | Mới, nằm trên cấu kiện bên trong thang, ghi quyền sở hữu |
| `library_dir` và cấu trúc thư viện mẫu | Giữ nguyên |

1. **Mở, chọn, xem hoặc đọc không ghi gì**, kể cả ID, dấu sở hữu và `backup`.
2. Chỉ ghi khi người dùng bấm Áp dụng trên chính thang đó, trong cùng một bước Undo với hình.
3. Không ghi vào thang khác, kể cả bản sao của thang đang sửa.
4. Từ GĐ2, giá trị cũ được chép vào `backup` trước khi ghi giá trị mới. Chỉ trường liên quan tới thao tác đã xác nhận được đổi. Theo C1, mục 8.
5. Muốn đổi tên, cấu trúc hoặc ý nghĩa một khóa cũ thì phải dừng, gửi bạn phương án tương thích hai chiều kèm bài kiểm thử, và chờ duyệt riêng. Hiện không giai đoạn nào cần đổi.

### 5.2 Khóa `backup`

| Câu hỏi | Quy định |
|---|---|
| Nằm ở đâu | Từ điển `LQD_Stair`, khóa `backup`, trên chính group thang hoặc group lan can tự do |
| Khi nào tạo | Từ GĐ2, ở lần Áp dụng thật đầu tiên trên đối tượng đó: sửa thân thang, đổi lan can hoặc áp dụng vị trí trụ. Hủy hoặc lỗi thì không có `backup` |
| Có `free` không | Có. Khóa nào đối tượng không có thì ghi null |
| Sửa lần hai | Không ghi lại. `backup` luôn là trạng thái trước lần sửa đầu tiên. Các bước ở giữa dùng Undo |
| Khôi phục | Lệnh khôi phục, có hỏi lại: dựng lại theo số trong `backup`, ghi trả ba khóa cũ nguyên văn, trong một bước Undo. Khóa `backup` vẫn được giữ |
| Giới hạn | Không chứa hình. Hình người dùng tự vẽ hoặc tự sửa tay chỉ lấy lại được từ file SKP đã sao lưu |

```json
{
  "schema": 1,
  "app": "phiên bản plugin tạo backup",
  "time": "thời điểm tạo",
  "data": "chuỗi nguyên văn của khóa data",
  "rail": "chuỗi nguyên văn của khóa rail, hoặc null",
  "free": "chuỗi nguyên văn của khóa free, hoặc null",
  "steel": "hồ sơ thân thang sắt trước khi sửa, hoặc null"
}
```

`steel` trong `backup` cần có vì ba khóa cũ không đủ để dựng lại thân thang: `rail.steps` và `rail.thick` có thể lệch với hình (BUG-08).

### 5.3 Bản 1.30.1 gặp dữ liệu mới

Đọc mã 1.30.1 cho thấy:

- Bản này chỉ đọc và ghi đúng ba khóa `data`, `rail`, `free` (`edit.rb:8`, `:17`, `:21`, `:28`; `free_rail.rb:7`, `:11`, `:243`; `main.rb:461`; `posts.rb:29`). Không có lệnh nào xóa thuộc tính hoặc duyệt toàn bộ từ điển. Vì vậy theo mã, `steel` và `backup` được bỏ qua.
- `data` chỉ được ghi lúc dựng mới, nên đổi lan can bằng bản này không làm `data` hay thân thang khác đi.
- Đổi lan can bằng bản này ghi lại `rail`, và lan can mới **không có dấu sở hữu**.
- Sao chép thang mang theo cả `steel`, nên hai thang trùng ID.

Đã thử bằng SketchUp giả lập: sau khi bản 1.30.1 đổi lan can, `steel` và `backup` còn nguyên, lan can mới mất dấu. Trong SketchUp thật: **CHƯA XÁC MINH**, chờ DATA-01f.

**Bản mới nhận ra bằng cách nào.** Hồ sơ `steel` lưu thêm mã kiểm `sync` của chuỗi `data` và `rail` lúc ghi:

| Phát hiện khi đọc | Cách xử lý |
|---|---|
| Chỉ `rail` khác mã kiểm | Bình thường. Lan can luôn lấy theo `rail` hiện tại; hồ sơ `steel` không chứa cấu hình lan can nên không cũ đi |
| Lan can đúng tên, đúng tag nhưng không có dấu | Hỏi người dùng trước khi thay; không tự xóa, không dựng chồng |
| `data` khác mã kiểm, hoặc số bậc, cao độ, chiều dày đo từ hình lệch hồ sơ | Coi hồ sơ là không còn tin được: chỉ cho xem, báo rõ chỗ lệch, chờ người dùng chọn |
| `pid` khác, và có thang khác cùng ID | Là bản sao. Cấp ID mới khi người dùng sửa |

---

## 6. Sản phẩm riêng của mỗi giai đoạn, từ GĐ1

| Sản phẩm | Yêu cầu |
|---|---|
| Mã nguồn | Một gói riêng, kèm danh sách khác biệt so với giai đoạn trước |
| Bản thử nghiệm | Một file `.rbz` riêng, tên có số giai đoạn, ghi rõ là bản thử |
| Manifest | Một file riêng cho mỗi `.rbz`, theo mục 6.1 |
| Báo cáo kiểm thử | Theo mẫu ở KT mục 12, có cột phiên bản SketchUp và Ruby |
| Hướng dẫn quay lại | Theo mục 7 |

Số phiên bản đề xuất: GĐ1 là 1.31.0, GĐ2 là 1.32.0, cứ thế tới GĐ8 là 1.38.0. Bản 1.30.1 luôn là bản gốc để quay lại.

Chức năng nào chưa chạy trong SketchUp thật thì ghi **CHƯA XÁC MINH**, kể cả khi chạy giả lập đã qua.

### 6.1 Quản lý SHA256

Không yêu cầu toàn bộ plugin giữ SHA256 như bản 1.30.1. Chỉ file khóa phải trùng.

| Nhóm | Yêu cầu |
|---|---|
| **File khóa** | SHA256 bắt buộc trùng bản gốc: `rail.rb`, `preview.rb`, `kit.rb`, `mesh.rb`, `frame.rb` và 11 ảnh trong `icons/` |
| **File được phép sửa** | SHA256 mới, ghi cạnh SHA256 cũ, kèm danh sách hàm đã đổi và lỗi hoặc chức năng liên quan |
| **File mới** | SHA256 và mô tả chức năng |
| **Mỗi file `.rbz`** | Manifest riêng, gồm SHA256 của chính file đó và ba nhóm trên. Bản gốc dùng `SHA256_MANIFEST.txt` |

File được phép sửa ở từng giai đoạn. File không có trong hàng của giai đoạn phải trùng bản giai đoạn liền trước:

| Giai đoạn | File cũ được phép sửa |
|---|---|
| GĐ1 | `LQD_Stair.rb`, `main.rb`, `rail_dialog.rb` (một hàm) |
| GĐ2 | `LQD_Stair.rb`, `main.rb`, `edit.rb`, `rail_dialog.rb`, `posts.rb`, `free_rail.rb` |
| GĐ3 | `LQD_Stair.rb`, `main.rb`, `type_dialog.rb` |
| GĐ4 | `LQD_Stair.rb` |
| GĐ5 | `LQD_Stair.rb`; `main.rb` nếu cần nhập thang cong bằng thông số |
| GĐ6 | `LQD_Stair.rb`, `type_dialog.rb` |
| GĐ7 | `LQD_Stair.rb`, `main.rb`, `type_dialog.rb` |
| GĐ8 | `LQD_Stair.rb`; file còn lỗi, trong giới hạn QĐ-1 và QĐ-2 |

`LQD_Stair.rb` có mặt ở mọi hàng chỉ để đổi số phiên bản của bản thử.

---

## 7. Quay lại phiên bản trước

Trạng thái của toàn bộ mục này: **CHƯA XÁC MINH.** Đây là yêu cầu thiết kế suy từ mã nguồn, chưa phải kết quả. Đọc được khóa cũ, hoặc mở được model, **không** chứng minh rằng bản cũ sửa lan can mà không ảnh hưởng dữ liệu mới. Chỉ các bài RB-01 đến RB-07 và DATA-01f chạy đạt trong SketchUp thật mới là bằng chứng.

Trước khi thử một bản mới: lưu bản `.rbz` đang dùng, sao chép file SKP, và chỉ thử trên bản sao.

| Đang ở bản thử | Quay về | Yêu cầu với thang do bản mới lưu | Trạng thái |
|---|---|---|---|
| GĐ1 | 1.30.1 gốc | Đọc `data`, `rail`; đổi được lan can; `steel` còn nguyên | CHƯA XÁC MINH |
| GĐ2 | GĐ1 hoặc 1.30.1 | Như trên, thêm `backup` còn nguyên; hình và `data` khớp nhau | CHƯA XÁC MINH |
| GĐ3 đến GĐ7 | Bản của giai đoạn trước | Kiểu mới còn nguyên hình; bản cũ không nhận nhầm thành kiểu khác, không sửa thân thang | CHƯA XÁC MINH |
| GĐ8 | Bản GĐ7 | Như hàng trên | CHƯA XÁC MINH |

Mỗi giai đoạn chỉ được nghiệm thu khi RB-01 đến RB-05 và RB-07 đạt; từ GĐ3 thêm RB-06.

Ba quy tắc để bản cũ xử lý an toàn:

1. Mọi thang mới vẫn là group tên `LQD_Stair` và vẫn ghi đủ `data`, `rail`.
2. Không cấu kiện mới nào được đặt tên bắt đầu bằng "Lan can", vì bản 1.30.1 xóa theo tên đó (BUG-01).
3. Lan can do bản cũ dựng lại sẽ không có dấu sở hữu. Khi trở lại bản mới, gặp trường hợp này thì hỏi người dùng, không tự xóa và không dựng chồng.

Các bước cài lại nằm ở KT mục 10. Lỗi nặng tới mức model hỏng thì mở lại file SKP đã sao lưu, vì cài lại plugin không trả lại hình.

---

## 8. Điểm đã chốt và điểm mình đang hiểu

### Đã chốt ngày 28/12/2026

Nguyên văn ở `DECISIONS_QD_DK.md` mục 4.

**C1. Sao lưu dữ liệu cũ.** Đồng ý.

- Mở, chọn, xem, đọc: không ghi gì.
- Trước lần chỉnh sửa đầu tiên: chép nguyên trạng `data`, `rail`, `free` vào `backup`.
- Chỉ cập nhật trường liên quan tới thao tác đã xác nhận. Trường khác trong cùng khóa phải giữ nguyên từng ký tự, kể cả số lẻ. Việc bảng lan can làm tròn mọi số (BUG-11) vi phạm điều này và phải hết ở GĐ2.
- `backup` bắt đầu từ GĐ2, vì lệnh đổi lan can nằm trong `edit.rb`, file mà QĐ-1 chỉ cho sửa ở GĐ2. Bản thử GĐ1 vẫn ghi `rail` như bản 1.30.1 và chưa có `backup`, nên chỉ dùng trên bản sao của model.

**C2. ID bản sao (BUG-18).** Đồng ý. GĐ1 chỉ nhận diện, không ghi. Từ GĐ2 cấp ID riêng khi người dùng chỉnh sửa bản sao, và ID chỉ có hiệu lực khi thao tác commit thành công.

Cách làm dự kiến ở GĐ2: ghi ID trong cùng thao tác với hình. Commit thành công thì ID được giữ; hủy hoặc lỗi thì ID mất cùng với thao tác. Không ghi bằng một thao tác thứ hai sau commit, vì khi đó một lần sửa cần hai lần Undo, trái EDIT-05. Bạn xác nhận cách hiểu này trước khi vào GĐ2.

**BUG-17.** Đồng ý bổ sung hai trường hợp: click trực tiếp vào thang cũ, và quét trúng lan can tự do `LQD_LanCan`. Nhận diện bằng thuộc tính `data` hoặc `free` trên chính đối tượng hoặc đối tượng chứa nó, không chỉ bằng tên. Bài kiểm: FIX-17A đến FIX-17D. Thang dựng bằng bản trước 1.8.0 không có thuộc tính nào, nên phép kiểm tên cũ vẫn được giữ thêm cho nhóm này.

**PD-1 đến PD-5.** Không chặn, nằm ngoài phạm vi GĐ1.

### Đang hiểu như sau

1. **BUG-04 nằm trong file lan can.** QĐ-1 cho sửa file lan can ở GĐ2, còn ĐK-03 yêu cầu BUG-04 ở GĐ1. Lộ trình cho GĐ1 sửa đúng một hàm `current_rails`, không chạm phần dựng.
2. **BUG-08 không sửa trong khóa cũ.** ĐK-06 giữ nguyên khóa cũ, nên `rail` vẫn ghi số bậc và chiều dày như bản 1.30.1, kể cả khi lệch với hình. Số đúng nằm ở hồ sơ `steel`. Thang bê tông không có hồ sơ này nên vẫn mang số lệch; hiện không lệnh nào dùng số đó để dựng thân thang.
3. **BUG-02, BUG-11, BUG-12 ở GĐ2.** Chúng cũng làm sai dữ liệu lan can, nhưng nằm trong file lan can nên theo QĐ-1. Các lỗi ghi sai của GĐ1 là BUG-04, BUG-08, BUG-10, BUG-17, BUG-18.
4. **Năm việc ở mục 4 không làm** cho tới khi bạn duyệt từng việc.

## 9. Việc tiếp theo

1. Bạn chạy bộ công cụ chụp BASE trên Windows 10, SketchUp 2022, plugin 1.30.1 nguyên gốc, theo `HUONG_DAN.md` trong bộ công cụ.
2. Bạn kiểm kết quả theo cổng ở mục 2.
3. Chỉ khi mọi mục của cổng đạt mới xem xét việc cho phép sửa mã. Có mục không đạt hoặc chưa đủ bằng chứng thì dừng và xử lý trước.

Chưa có dòng mã plugin nào bị sửa. Chưa có `Store` hay bản RBZ mới nào được tạo.
