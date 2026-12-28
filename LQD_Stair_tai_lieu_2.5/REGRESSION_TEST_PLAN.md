# REGRESSION_TEST_PLAN: kế hoạch kiểm thử hồi quy

| | |
|---|---|
| Phiên bản tài liệu | 2.5, thay bản 2.4. Thay đổi ghi ở `CHANGELOG.md` |
| Ngày | 28/12/2026 |
| Trạng thái | **Duyệt có điều kiện ngày 28/12/2026, chưa phải bản khóa cuối.** GĐ1 chỉ được làm bộ công cụ chụp BASE độc lập. CHƯA được sửa mã plugin. Chưa chạy bài nào trong SketchUp thật |
| Đi kèm | `DEVELOPMENT_ROADMAP.md` phiên bản 2.5 |

Mục tiêu: chứng minh mỗi thay đổi không làm hỏng thang bê tông, lan can và thang sắt đang có, và luôn quay lại được bản trước.

QĐ-1 đến QĐ-4 và ĐK-01 đến ĐK-14 là các quyết định, điều kiện của bạn, có nguyên văn ở `DEVELOPMENT_ROADMAP.md` mục 1 và `DECISIONS_QD_DK.md`.

## 1. Quy ước kết quả

| Nhãn | Khi nào được ghi |
|---|---|
| ĐÃ CHẠY | Bài đã chạy trong SketchUp thật, có nhật ký |
| ĐÃ CHỤP | Có ảnh hoặc file model kèm theo |
| ĐẠT | Đã chạy trong SketchUp thật, có số đo và số đo nằm trong ngưỡng |
| KHÔNG ĐẠT | Số đo ngoài ngưỡng hoặc có lỗi |
| CHƯA XÁC MINH | Chưa chạy trong SketchUp thật, hoặc thiếu bằng chứng |

- Sinh ra được file không có nghĩa là ĐẠT.
- Kết quả chạy ngoài SketchUp ghi nhãn GIẢ LẬP. Dù qua hết, chức năng đó vẫn là **CHƯA XÁC MINH**.
- Nhãn ĐẠT chỉ có giá trị cho đúng phiên bản SketchUp đã chạy.
- Hiện tại **mọi bài trong SketchUp đều là CHƯA XÁC MINH**.

## 2. Các tầng kiểm thử

| Tầng | Nội dung | Môi trường |
|---|---|---|
| T0 | Cú pháp trên đúng phiên bản Ruby đích ở mục 2.1, quét quy tắc SketchUp, so SHA256 | Ngoài SketchUp |
| T1 | Hình học thuần và dữ liệu, dùng SketchUp giả lập | Ngoài SketchUp |
| T2 | Dựng, sửa, Undo, Redo, lưu, mở lại | SketchUp thật |
| T3 | Người dùng xem hình và thao tác giao diện | SketchUp thật |

T0 và T1 chạy sau mỗi thay đổi. T2 và T3 là điều kiện qua giai đoạn.

### 2.1 Phiên bản Ruby đích

| SketchUp | Ruby đích | Căn cứ | Độ chắc chắn |
|---|---|---|---|
| 2022 | 2.7.2 | Ghi chú phát hành API: 2021.1 nâng lên 2.7.2, mục 2022 không ghi nâng cấp. Người dùng diễn đàn báo bản 2022 là 2.7.2 | Suy từ nguồn chính thức |
| 2023 | 2.7.7 | Chỉ có diễn đàn: từ 2023.0.2 là 2.7.7. Ghi chú phát hành API không ghi việc này | Diễn đàn, chờ RUBY-03 |
| 2024 | 3.2.2 | Ghi chú phát hành API, mục 2024.0: "Upgrade Ruby to 3.2.2" | Nguồn chính thức |
| 2025 | 3.2.2 | Không ghi nâng cấp ở 2025; mục 2027.0 ghi nâng từ 3.2.2 lên 3.4.9 | Suy từ nguồn chính thức |
| 2026 | 3.2.2 | Như trên | Suy từ nguồn chính thức |

SketchUp 2027 dùng Ruby 3.4.9 và nằm ngoài phạm vi 2022 đến 2026 của dự án.

Quy tắc:

1. Kết quả trên một phiên bản Ruby chỉ có giá trị cho đúng phiên bản đó, tính tới số cuối. Ruby 3.3.6 không phải Ruby đích của bản SketchUp nào trong phạm vi.
2. Chạy trên phiên bản khác thì ghi nhãn THAM KHẢO kèm số phiên bản đầy đủ, và không tính là ĐẠT.
3. Không có đúng Ruby đích ở ngoài thì chạy bài đó bên trong bản SketchUp tương ứng. Chưa chạy được thì ghi CHƯA XÁC MINH.
4. Số thật do SketchUp báo khác bảng thì dừng, sửa bảng rồi chạy lại các bài T0, T1 liên quan.

| ID | Bài kiểm | Ngưỡng đạt |
|---|---|---|
| RUBY-01 | Kiểm cú pháp mọi file `.rb` bằng đúng Ruby đích | Không lỗi, nhật ký ghi `RUBY_VERSION` đầy đủ |
| RUBY-02 | Chạy bộ T1 bằng đúng Ruby đích | Kết quả trùng bộ kết quả chuẩn của T1 |
| RUBY-03 | Trong SketchUp thật, ghi `RUBY_VERSION`, `Sketchup.version` và hệ điều hành ở đầu mỗi nhật ký | Trùng bảng trên |

Nguồn: https://ruby.sketchup.com/file.ReleaseNotes.html và https://forums.sketchup.com/t/ruby-version/218319, đọc ngày 28/12/2026.

## 3. Chuẩn gốc (BASE) và sao lưu

BASE ghi lại hành vi của bản 1.30.1 nguyên gốc để so về sau.

- **Vị trí:** việc đầu tiên của GĐ1, sau khi bạn phê duyệt lần cuối và trước khi sửa dòng mã nào.
- **Môi trường chuẩn:** Windows 10, SketchUp 2022, plugin 1.30.1 nguyên gốc. File đã cài phải khớp `SHA256_MANIFEST.txt`; không khớp thì không chụp.
- **Công cụ:** bộ `LQD_BASE`, tách rời plugin, không sửa file nào của plugin, không ghi thuộc tính. Mỗi trường hợp có một ID cố định từ BASE-001 đến BASE-096, dùng làm tên thư mục, model, ảnh và log. Mỗi lượt chạy nằm trong thư mục riêng, không ghi đè.
- **An toàn:** chỉ chạy trên model mới; bài liên quan thư viện mẫu dùng thư mục riêng, không đụng thư viện thật của bạn.

**Chữ ký hình** định nghĩa ở mục 3.3.

### 3.1 Trường hợp của BASE

| Nhóm | Số lượng | Nội dung | Dùng cho |
|---|---:|---|---|
| Thang | 42 | 7 kiểu x 6 mặt bằng: thẳng, chữ L, chữ U, xẻ quạt, cong, thẳng xoay 30° | REG-01, OLD-01 đến OLD-03 |
| Thang sắt đổi thông số | 21 | 3 kiểu sắt cũ x 7 thay đổi trên thang thẳng: chiều cao, số bậc, chiều rộng, mặt bậc, chiều dày hợp lệ, chiều dày đúng mức giới hạn, chiều dày vượt mức | OLD-04, OLD-05 |
| Lan can | 12 | 8 mẫu có sẵn, 2 kiểu góc, 2 cách đặt trụ cuối | REG-02 |
| Lan can tự do | 2 | Đường phẳng và đường dốc | REG-03 |
| Đổi lan can | 7 | 7 kiểu thang, dựng rồi đổi mẫu và chiều cao lan can bằng chính bản 1.30.1 | REG-06 |
| Tái hiện lỗi | 12 | BUG-01 đến BUG-12 trên bản gốc | SAFE |
| **Tổng** | **96** | | |

### 3.2 Sao lưu trước khi sửa mã

| Loại | Nội dung |
|---|---|
| RBZ | `LQD_Stair_v1_30_1.rbz` nguyên gốc |
| SKP | File model của mọi trường hợp BASE |
| Hình ảnh | Ảnh từng trường hợp, cùng góc nhìn cố định |
| Thông số | Thông số đã nhập, và nguyên văn khóa `data`, `rail`, `free` |
| Nhật ký | Nhật ký chạy, phiên bản SketchUp, Ruby, Windows, lỗi nếu có |
| SHA256 | Của mọi file ở trên |

| ID | Bài kiểm | Ngưỡng đạt |
|---|---|---|
| BAK-01 | Kiểm đủ sáu loại cho mọi trường hợp BASE | Không thiếu file nào; trường hợp chụp lỗi được ghi rõ |
| BAK-02 | Chép ra nơi thứ hai rồi tính lại SHA256 | Trùng từng file |
| BAK-03 | Mở lại file SKP từ bản sao lưu, tính lại chữ ký hình | Trùng chữ ký đã lưu |

Ba bài này và SIG-01, SIG-02 chưa đạt thì chưa được sửa mã. Đạt đủ rồi vẫn cần bạn duyệt riêng, theo cổng ở `DEVELOPMENT_ROADMAP.md` mục 2.

### 3.3 Chữ ký hình

**Hệ quy chiếu.** Ghi hai phần riêng:

- *Hình bên trong:* mọi tọa độ quy về hệ trục của group thang (hoặc group lan can tự do), nhân dồn phép biến đổi của từng cấp lồng nhau. Nhờ vậy dời hay xoay cả thang không làm khác phần này.
- *Vị trí đặt thang:* phép biến đổi của chính group đó so với gốc model, tách thành vị trí, góc xoay và tỉ lệ.

**Nội dung ghi ở từng cấp**, đi hết cây Group và Component lồng nhau:

| Nhóm | Ghi gì | Cách so |
|---|---|---|
| Cây đối tượng | Loại (Group hay Component), tên, cấp cha, số con; với Component thêm tên definition và số lần dùng | Giống hệt. Số thứ tự SketchUp tự thêm sau dấu # trong tên definition không tính |
| Vị trí, góc xoay, kích thước | Phép biến đổi so với cấp cha; hộp bao theo ba trục | Vị trí và hộp bao 0,01 mm; góc 0,001 độ; tỉ lệ 0,000001 |
| Số lượng | Số group, component, mặt, cạnh; số cạnh mềm và cạnh ẩn | Giống hệt |
| Đỉnh | Danh sách đỉnh trong hệ quy chiếu của thang | Ghép từng đỉnh với đỉnh gần nhất, mỗi cặp lệch không quá 0,01 mm, không thừa không thiếu |
| Tag, vật liệu | Tag của từng đối tượng; tên, màu, độ trong của vật liệu trên group và hai phía mặt | Giống hệt |
| Thuộc tính | Mọi từ điển và mọi khóa, nguyên văn | Giống từng ký tự |

- So đỉnh theo cặp gần nhất, không so chuỗi số đã làm tròn, vì hai số sát ranh giới làm tròn có thể khác nhau dù lệch rất nhỏ.
- Các group cùng tên hoặc không tên được xếp theo nội dung hình, không theo thứ tự tạo.
- `persistent_id`, `entityID`, GUID được ghi lại nhưng không dùng để so, trừ EDIT-02 và phần nhận bản sao.

**Phân loại khác biệt.** Mỗi khác biệt chỉ nhận một trong hai nhãn:

| Nhãn | Khi nào |
|---|---|
| CHỦ ĐÍCH | Có trong bảng khác biệt được phép của giai đoạn, bảng này gửi bạn cùng bản thử, **và** đúng vị trí, đúng khóa, đúng giá trị mong đợi |
| NGOÀI Ý MUỐN | Mọi khác biệt còn lại |

- Có một khác biệt NGOÀI Ý MUỐN thì bài KHÔNG ĐẠT.
- Khác biệt có trong bảng nhưng không xuất hiện, hoặc sai giá trị, cũng KHÔNG ĐẠT.
- Không được thêm dòng vào bảng sau khi đã thấy kết quả, trừ khi bạn đồng ý.
- Với bài sửa thông số, bảng ghi rõ phần nào phải đổi; phần không nằm trong bảng phải giống hệt.

Bảng khác biệt được phép so với BASE khi **dựng mới** các kiểu cũ:

| Giai đoạn | Ba kiểu sắt cũ | Ba kiểu bê tông và Bậc rời | Lan can tự do |
|---|---|---|---|
| GĐ1 | Thêm khóa `steel` trên group thang; thêm từ điển `LQD_Part` trên group bậc và group khung thép | Không có | Không có |
| GĐ2 đến GĐ8 | Như GĐ1, và `LQD_Part` trên group lan can | Chỉ `LQD_Part` trên group lan can | Chỉ `LQD_Part` trên các phần lan can |

Hình, tên, tag, vật liệu và các khóa `data`, `rail`, `free` không có khác biệt được phép nào khi dựng mới kiểu cũ.

| ID | Bài kiểm | Ngưỡng đạt |
|---|---|---|
| SIG-01 | Lấy chữ ký hai lần trên cùng một model, một lần sau khi lưu, đóng, mở lại | Không báo khác biệt nào |
| SIG-02 | Gài từng lỗi vào bản sao: dời một đỉnh 0,02 mm; xoay group con; co giãn một Component; xóa một group lồng bên trong; đổi tag; đổi vật liệu; thêm một thuộc tính lạ | Phát hiện đủ 7 lỗi, chỉ đúng vị trí, đều gắn nhãn NGOÀI Ý MUỐN |

SIG-02 ở bước BASE gồm chín bài, cả chín phải đạt:

- **Bài a đến g:** bảy lỗi trên, gài vào bản sao tạm đang mở rồi hủy thao tác. Bài g thêm thuộc tính lạ vào bản chữ ký, nên chỉ thử bộ so sánh.
- **Bài h:** ghi thuộc tính lạ vào Attribute Dictionary của một SKP tạm, lưu, đóng, mở lại, đọc chữ ký. Phải có đúng một khác biệt, đúng khóa, đúng giá trị. SKP tạm phải được xóa và SHA256 của file BASE không đổi.
- **Bài i:** dời một đỉnh 0,02 mm trong SKP tạm, lưu, mở lại, đo lại độ dời.

0,02 mm nhỏ hơn dung sai 0,001 inch (0,0254 mm) của SketchUp, nên bài a hoặc i có thể không thực hiện được. Khi đó ghi CHƯA ĐỦ BẰNG CHỨNG và SIG-02 không đạt. **Không nới ngưỡng 0,01 mm.** Ca 0,05 mm chỉ để tham khảo.

Bài h và i phải tự dọn dẹp dù lỗi ở bước nào; còn sót SKP tạm thì bài không đạt. Chỉ bài h được ghi thuộc tính, và chỉ trên SKP trong thư mục tạm của công cụ.

SIG-01, BAK-01 và BAK-03 áp dụng cho mọi SKP của trường hợp, kể cả `_truoc.skp` ở 16 trường hợp có thao tác sửa. BAK-01 phải có bằng chứng đọc lại của từng SKP bắt buộc; BAK-03 đi theo danh sách 96 trường hợp, thiếu file hoặc thiếu khóa trong hồ sơ là không đạt. `modified?` bật sau khi đọc, hoặc đã bật ngay khi mở, là SIG-01 không đạt. Không chắc model đang mở là của công cụ thì dừng, không đóng.

Ghép đỉnh phải không phụ thuộc thứ tự dữ liệu. Khi có quá nhiều đỉnh sát nhau để kết luận, công cụ báo "Chưa kết luận" và tính là không đạt.

## 4. Bộ hồi quy bắt buộc sau mỗi giai đoạn

"Bộ chung" chạy đủ ở mọi giai đoạn từ GĐ1:

- RUBY-01 đến RUBY-03, cho phiên bản SketchUp đang thử: mục 2.1.
- SIG-01, SIG-02: mục 3.3.
- REG-01 đến REG-08: bảng dưới đây. DATA-01: mục 4.1.
- OLD-01 đến OLD-03, OLD-05, LOCK-01 đến LOCK-03: mục 5.
- RB-01 đến RB-05, RB-07: mục 10.

Thêm OLD-04 và DATA-02 từ GĐ2, RB-06 từ GĐ3. RUBY-02 thiếu môi trường thì ghi CHƯA XÁC MINH và không chặn giai đoạn, vì T2 trong SketchUp thật mới là điều kiện qua cửa.

| ID | Bài kiểm | Ngưỡng đạt |
|---|---|---|
| REG-01 | Dựng lại 42 trường hợp thang | Chữ ký hình trùng theo mục 3.3; thuộc tính chỉ khác đúng bảng khác biệt được phép |
| REG-02 | Dựng lại 12 trường hợp lan can | Như REG-01 |
| REG-03 | Dựng lại 2 trường hợp lan can tự do | Như REG-01 |
| REG-04 | Dựng mới, so khóa `data`, `rail`, `free` với BASE | Giống từng ký tự |
| REG-05 | Mở file model của BASE bằng bản mới, không sửa gì, lưu lại | Thuộc tính `LQD_Stair` không đổi |
| REG-06 | Đổi lan can của 7 thang ở nhóm "Đổi lan can" bằng bản mới, thông số là số nguyên mm, chưa chỉnh trụ bằng tay | Hình giống khi đổi bằng bản 1.30.1, lệch không quá 0,01 mm |
| REG-07 | Thư viện mẫu: lưu, ghi đè, đổi tên, xóa, đổi thư mục | Đúng file, không ảnh hưởng mẫu khác |
| REG-08 | Công cụ trụ: thêm, xóa, đổi mẫu, hoàn tác, áp dụng | Đúng vị trí, lệch không quá 0,1 mm |
| DATA-01 | Dữ liệu cũ và mới | Đạt mọi phần a đến h áp dụng cho giai đoạn, mục 4.1 |

### 4.1 DATA-01 và DATA-02: dữ liệu cũ và mới

Quy tắc chung, chi tiết ở `DEVELOPMENT_ROADMAP.md` mục 5:

- Giữ nguyên cấu trúc và ý nghĩa các khóa `data`, `rail`, `free`.
- Được bổ sung khóa `steel`, chỉ cho thang sắt.
- Không ghi đè dữ liệu cũ. Khi người dùng sửa chính thang đó thì áp dụng C1 đã chốt: sao lưu nguyên trạng trước, rồi chỉ cập nhật trường liên quan tới thao tác đã xác nhận.
- Không làm thay đổi dữ liệu của cầu thang khác.
- Plugin 1.30.1 không được làm hỏng hoặc tự ý xóa `steel`.

DATA-01 đạt khi mọi phần áp dụng cho giai đoạn đều đạt:

| Phần | Bài kiểm | Ngưỡng đạt | Từ |
|---|---|---|---|
| DATA-01a | So cấu trúc `data`, `rail`, `free` do bản mới ghi với bản 1.30.1 | Cùng tên khóa con, kiểu giá trị, đơn vị inch và ý nghĩa. Danh sách khóa con giống bản 1.30.1 ở cùng ca. Ngoại lệ duy nhất: số không đo được ghi null ở FIX-04 | GĐ1 |
| DATA-01b | Tìm khóa `steel` trên mọi đối tượng | Chỉ có trên thang sắt dựng hoặc sửa bằng bản mới; không có trên thang bê tông, Bậc rời, lan can tự do | GĐ1 |
| DATA-01c | Mở file, chọn, xem, mở rồi hủy bảng lan can và Sửa thang, quét chọn mặt bằng | Mọi thuộc tính giống từng ký tự; model không bị đánh dấu là đã sửa | GĐ1 |
| DATA-01d | Sửa một thang cũ | GĐ1, đổi lan can: `data` không đổi, `rail` giống kết quả bản 1.30.1 khi đổi cùng thông số, trừ ca FIX-04. Từ GĐ2: chỉ giá trị liên quan tới thông số vừa sửa là đổi, và giá trị cũ có trong `backup` | GĐ1 cho lan can, GĐ2 cho thân thang |
| DATA-01e | Đối chiếu mọi thang khác trong model sau DATA-01d, gồm một bản sao của chính thang đó và một thang đặt sát | Thuộc tính và chữ ký hình không đổi | GĐ1 |
| DATA-01f | Bằng bản 1.30.1: đổi lan can, dời trụ, sao chép, lưu, mở lại một thang có `steel` và `backup` | `steel` và `backup` còn nguyên từng ký tự, trên cả bản gốc và bản sao | GĐ1; `backup` từ GĐ2 |
| DATA-01g | Sau DATA-01f, mở lại bằng bản mới | Nhận ra `rail` đã đổi ngoài bản mới, đọc lan can theo `rail` hiện tại, không báo `steel` hỏng; nếu `data` hoặc hình lệch hồ sơ thì chỉ cho xem và báo rõ | GĐ1 phần nhận ra, GĐ2 phần giao diện |
| DATA-01h | Mở và sửa đối tượng cũ bằng bản mới, theo bảng dưới | Như bảng dưới | GĐ1, GĐ2 |

Ma trận DATA-01h, đối tượng tạo bằng bản 1.30.1:

| Đối tượng cũ | GĐ1 | Từ GĐ2 |
|---|---|---|
| Ba kiểu sắt | Mở, đọc, đổi lan can | Thêm sửa thân thang |
| Ba kiểu bê tông, Bậc rời | Mở, đổi lan can | Như GĐ1; thân thang vẫn không sửa được |
| Thang không có khóa `rail` | Mở, đổi lan can (SAFE-05) | Như trên |
| Thang đã đổi tên, đã dời và xoay | Mở, đổi lan can | Thêm sửa thân thang nếu là kiểu sắt |
| Bản sao của thang | Mở, nhận ra là bản sao | Sửa bản sao, bản gốc không đổi |
| Lan can tự do | Mở, đổi lan can | Như GĐ1 |

Mỗi ô phải có: thao tác không lỗi, chữ ký trước và sau, thuộc tính trước và sau, kết quả đọc lại sau khi lưu, đóng, mở lại.

| ID | Bài kiểm khóa `backup`, từ GĐ2 | Ngưỡng đạt |
|---|---|---|
| DATA-02 | Bốn bước: (1) mở, chọn, xem; (2) sửa lần một; (3) sửa lần hai; (4) khôi phục | (1) không có `backup`; (2) `backup` chứa nguyên văn `data`, `rail`, `free` trước khi sửa, khóa nào không có thì ghi null; (3) `backup` giống từng ký tự sau bước 2, và ở cả (2) lẫn (3) trường không liên quan tới thao tác giữ nguyên từng ký tự; (4) ba khóa cũ trở lại nguyên văn, hình trùng trước lần sửa một trong 0,01 mm, đúng một bước Undo |

## 5. Phần không được thay đổi (QĐ-1, QĐ-2)

### 5.1 Ba kiểu sắt cũ

| ID | Bài kiểm | Ngưỡng đạt |
|---|---|---|
| OLD-01 | 18 trường hợp (3 kiểu x 6 mặt bằng), so toàn bộ chữ ký hình với BASE | Đỉnh lệch không quá 0,01 mm; cùng số group, tên, tag, vật liệu |
| OLD-02 | Chiếu nghỉ hở trên chữ L và chữ U: đo khe từ mặt dưới chiếu nghỉ tới mặt trên xương | Bằng BASE, lệch không quá 0,01 mm; không có thanh đỡ mới |
| OLD-03 | Trụ lệch trên thang xẻ quạt và thang xoay 30°: đo tâm, hướng, số lượng trụ 40x40 | Bằng BASE, lệch không quá 0,01 mm |
| OLD-04 | Dùng nút Sửa thang đổi thông số, so với thang do bản 1.30.1 dựng mới cùng thông số | 18 trường hợp ở mục 3.1, trừ 3 trường hợp chiều dày vượt mức đã thuộc OLD-05: hình trùng trong 0,01 mm |
| OLD-05 | Giới hạn chiều dày: 9 trường hợp, 3 kiểu x (hợp lệ, đúng mức giới hạn, vượt mức) | Theo mục 5.1.1 |

#### 5.1.1 OLD-05: giới hạn chiều dày

Bản mới **phải giữ nguyên** quy tắc ở `frame.rb:31-34`: số nhập lớn hơn 0 và không vượt mức thì dùng số nhập; ngược lại dùng số mặc định. Không cắt về mức giới hạn.

| Kiểu | Mức giới hạn | Mặc định | Nhập, rồi chiều dày thật phải là |
|---|---:|---:|---|
| Sắt hộp bậc gỗ | 80 mm | 40 mm | 60 thành 60; 80 thành 80; 81 thành 40 |
| Sắt hộp bậc thép lá | 12 mm | 5 mm | 8 thành 8; 12 thành 12; 13 thành 5 |
| Thép hình | 80 mm | 40 mm | 60 thành 60; 80 thành 80; 81 thành 40 |

- **Cách đo:** đo khoảng cách hai mặt lớn của từng tấm bậc trong model, không đọc từ thuộc tính.
- **Ngưỡng:** chiều dày và toàn bộ chữ ký hình trùng kết quả bản 1.30.1 khi nhập cùng thông số, lệch không quá 0,01 mm.
- **Hồ sơ:** `steel` ghi chiều dày thật; `rail.thick` vẫn ghi số nhập như bản gốc (BUG-08).
- **Thông báo:** GĐ1 không thêm thông báo. Từ GĐ2 được báo giá trị thực dùng; thông báo không được đổi thuật toán dựng.

Số đo giả lập để tham khảo: khe chiếu nghỉ 173,6 mm với bậc 165x270; trụ lệch tới 33,4 mm ở góc xẻ ba bậc. Số chuẩn sẽ lấy từ BASE.

### 5.2 Phần dựng lan can, phần dựng chung và SHA256

| ID | Bài kiểm | Ngưỡng đạt |
|---|---|---|
| LOCK-01 | So SHA256 của nhóm **file khóa** trong mỗi bản thử | Trùng `SHA256_MANIFEST.txt` |
| LOCK-02 | So nguyên văn các hàm dựng nằm trong file được phép sửa | Không khác ký tự nào |
| LOCK-03 | So mọi file trong `.rbz` với manifest riêng của bản đó | Mỗi file thuộc đúng một nhóm; SHA256 trùng manifest; không file nào nằm ngoài danh sách |

Không yêu cầu SHA256 của toàn plugin trùng bản gốc. Bốn nhóm:

| Nhóm | File | Yêu cầu SHA256 |
|---|---|---|
| File khóa, 16 file | `rail.rb`, `preview.rb`, `kit.rb`, `mesh.rb`, `frame.rb` và 11 ảnh trong `icons/` | **Bắt buộc trùng bản gốc 1.30.1** |
| File được phép sửa, 7 file | `LQD_Stair.rb`, `main.rb`, `rail_dialog.rb`, `edit.rb`, `posts.rb`, `free_rail.rb`, `type_dialog.rb` | Ghi SHA256 mới, SHA256 cũ và danh sách hàm đã đổi. Chỉ được đổi ở giai đoạn cho phép; giai đoạn khác phải trùng bản giai đoạn trước |
| File mới | `steel/*.rb`, biểu tượng mới | Ghi SHA256 và mô tả chức năng |
| Mỗi file `.rbz` | Bản gốc và từng bản thử | Có manifest riêng, tên theo số phiên bản, gồm SHA256 của chính file `.rbz` và ba nhóm trên |

File được phép sửa theo giai đoạn nằm ở `DEVELOPMENT_ROADMAP.md` mục 6.1.

Các hàm thuộc LOCK-02:

- `main.rb`: `add_face_safe`, `add_quad`, `solid`, `fix_normals`, `clean`, `material`, `layer_group`, `prism`, `finishes`, `floating_tread`, `handrail`.
- `free_rail.rb`: `FreeRail.path`, `spots`, `layout`, `ground`, `build`, `wire`.

Dấu sở hữu được gắn sau khi các hàm này chạy xong, không chen vào bên trong. Chỉ khi bạn duyệt riêng một việc PD thì danh sách khóa mới đổi tương ứng.

## 6. An toàn dữ liệu

| ID | Bài kiểm | Ngưỡng đạt | Lỗi liên quan |
|---|---|---|---|
| SAFE-01 | Thêm group riêng tên "Lan can phụ" vào thang rồi sửa | Group còn nguyên | BUG-01 |
| SAFE-02 | Đổi tên group lan can rồi sửa | Không nhân đôi | BUG-01 |
| SAFE-03 | Mở bảng với thang A, chọn thang B, Áp dụng | B không nhận số của A nếu chưa xác nhận | BUG-02 |
| SAFE-04 | Mở thang dùng mẫu không có trong thư viện | Báo thiếu mẫu, không tự đổi | BUG-03 |
| SAFE-05 | Sửa thang không có khóa `rail` | Kiểu và chiều cao đúng với hình | BUG-04 |
| SAFE-06 | Thêm vật vào group lan can tự do rồi sửa | Vật còn nguyên | BUG-05 |
| SAFE-07 | Sao chép thang, sửa bản sao | GĐ1: nhận ra bản sao và chưa ghi gì. Từ GĐ2: sửa bản sao thì bản sao nhận ID mới, bản gốc không đổi; thao tác bị hủy hoặc lỗi thì bản sao không có ID mới | BUG-18 |
| SAFE-08 | Hai thang đặt sát nhau, sửa một | Thang kia giữ nguyên chữ ký hình và thuộc tính | BUG-02 |
| SAFE-09 | Cố tình gây lỗi ở từng bước cập nhật | Hình, số group và hồ sơ như trước; có báo lỗi | BUG-06 |
| SAFE-10 | Sửa thang bị khóa, bị co giãn, hoặc đã thành Component | Báo rõ, không sửa dở dang | BUG-18, BUG-25 |

### 6.1 Bài kiểm riêng cho từng lỗi của GĐ1

Mỗi lỗi có một bảng đối chiếu trong báo cáo, ghi đủ sáu cột: dữ liệu trước (bản 1.30.1), dữ liệu sau (bản GĐ1), khóa được phép đổi, khóa phải giữ nguyên, kết quả đọc lại sau khi lưu, đóng và mở lại file SKP, nhãn kết quả. Dữ liệu ghi nguyên văn, không tóm tắt.

| ID | Tình huống | Bản 1.30.1 | Bản GĐ1 phải cho | Khóa được đổi | Khóa phải giữ |
|---|---|---|---|---|---|
| FIX-04 | Thang có `data`, không có `rail`. Dựng một thang khác kiểu, rồi mở bảng lan can của thang cũ và Áp dụng | `rail` nhận kiểu và chiều cao của thang vừa dựng | Mở bảng không ghi gì. Sau Áp dụng, `type`, `height`, `steps` đúng với hình; số không đo được (như `thick`, `mortar` của thang bê tông) ghi null và nêu trong báo cáo; `stone`, `nose` giữ 20 mm như bản gốc để lan can không đổi chỗ | `rail`, tạo lần đầu | `data`; thân thang; mọi thang khác |
| FIX-08 | Dựng thang sắt bậc gỗ 17 bậc trên mặt bằng chia sẵn, để nguyên số mặc định 21 bậc và dày 120 mm | `rail.steps` 21, `rail.thick` 120 mm, trong khi hình 17 bậc, dày 40 mm | `steel` ghi 17 bậc, 40 mm. `rail` **giống từng ký tự** bản 1.30.1, tức là vẫn lệch | Thêm `steel` | `data`, `rail` |
| FIX-10 | Gọi dựng với tên kiểu không có trong bảy kiểu; mở thang có `rail.type` lạ | Dựng thành "Bậc rời" mà vẫn lưu tên lạ | Dừng trước khi tạo thao tác, báo lỗi, model không đổi. Thang có kiểu lạ: đọc ra là "kiểu lạ", không tự đổi, lan can vẫn đổi được | Không có | Tất cả |
| FIX-17A | Đổi tên thang A, quét chọn vùng chứa A và mặt bằng mới | Mặt bậc của A bị lấy làm mặt bằng | Bỏ qua A theo thuộc tính | Không có | Mọi khóa của A |
| FIX-17B | Như FIX-17A, rồi dựng | Thang mới lẫn mặt của A | Thang mới giống hệt khi không có A bên cạnh | `data`, `rail`, `steel` của thang mới | Mọi khóa của A |
| FIX-17C | Click trực tiếp vào mặt bậc thang cũ **chưa đổi tên** | `click_select` không kiểm tra, mặt bậc bị lấy làm mặt bằng | Không lấy mặt đó; tập mặt bằng không đổi | Không có | Mọi khóa của thang cũ |
| FIX-17D | Quét chọn trúng lan can tự do **đúng tên mặc định** `LQD_LanCan` | `collect` chỉ bỏ qua tên `LQD_Stair`, mặt nằm ngang của lan can lọt vào | Không mặt nào của lan can vào tập mặt bằng | Không có | Mọi khóa của lan can |
| FIX-18 | Dựng thang sắt, sao chép, chuyển một bản thành Component | Không có ID, không phân biệt được, không nhận Component | Thang mới có `steel.id`. Bản sao và bản Component được nhận ra khi đọc, chưa ghi gì. Ghi ID mới cho bản sao khi sửa: GĐ2, SAFE-07 | `steel` lúc dựng mới | `data`, `rail`; `steel` khi chỉ đọc hoặc sao chép |

**Yêu cầu chung cho FIX-17A đến FIX-17D:**

- Mỗi ca chạy hai lần: ngay sau khi dựng, và sau khi lưu, đóng, mở lại file.
- FIX-17C và FIX-17D chạy trên đối tượng giữ đúng tên mặc định. Chạy thêm một lượt đã đổi tên và một lượt cho bản sao.
- Không đạt nếu cách sửa chỉ kiểm tên hiển thị. Đối chứng: một group của người dùng tự đặt tên `LQD_LanCan`, không có thuộc tính của plugin, vẫn phải chọn được mặt bên trong.
- Bằng chứng: danh sách mặt trong tập mặt bằng trước và sau thao tác, kèm ảnh.
- Hành vi của bản 1.30.1 ở hai ca C và D mới chỉ đọc từ mã, chưa chạy: CHƯA XÁC MINH.

**Cách ghi kết quả BUG-08.** Báo cáo không được ghi "đã sửa". Ghi hai dòng:

1. Thang sắt: "Số đúng có trong `steel`; khóa cũ `rail` vẫn lệch, giữ theo ĐK-06", kèm hai cột số đặt cạnh nhau.
2. Thang bê tông: "Chưa sửa, giữ theo ĐK-06", kèm số lệch.

`BUG_REPORT.md` giữ BUG-08 ở trạng thái xử lý một phần.

SAFE-01 đến SAFE-06 phải đạt trong SketchUp thật trước khi vào GĐ3 (ĐK-05). Sáu bài này phủ BUG-01 đến BUG-05.

## 7. Chỉnh sửa, Undo và Redo

| ID | Bài kiểm | Ngưỡng đạt |
|---|---|---|
| EDIT-01 | Đổi từng thông số một | Đúng số nhập trong 0,1 mm; chỉ phần liên quan đổi theo bảng ở `ARCHITECTURE.md` mục 5 |
| EDIT-02 | Phần không liên quan | Giữ nguyên `persistent_id` |
| EDIT-03 | Đổi rồi trả về số cũ | Hình trùng ban đầu trong 0,01 mm |
| EDIT-04 | Đổi thông số 50 lần liên tiếp | Số group không tăng, không còn group tạm; definition do các lần sửa đó bỏ lại và không còn nơi dùng được dọn, definition khác còn nguyên |
| EDIT-05 | Undo một lần sau mỗi lần sửa | Về đúng hình và thuộc tính trước đó, đúng một bước |
| EDIT-06 | Undo 10 bước rồi Redo 10 bước | Hình và thuộc tính đúng ở từng bước |
| EDIT-07 | Undo khi hộp thoại hoặc công cụ còn mở | Không lỗi, giao diện nạp lại đúng |
| EDIT-08 | Lưu, đóng SketchUp, mở lại, sửa tiếp | Đọc lại đủ thông số, sửa đúng |
| EDIT-09 | Thang đã di chuyển và xoay | Vị trí và góc xoay giữ nguyên sau khi sửa |
| EDIT-10 | Đổi chiều rộng, mặt bậc bằng số | Phần được chọn đứng yên dời không quá 0,01 mm |
| EDIT-11 | Thang xẻ quạt | Hai ô chiều rộng và mặt bậc bị khóa; chọn lại mặt bằng giữ ID, kiểu, tiết diện, liên kết, mẫu lan can |

## 8. Hình học thang sắt mới

| ID | Bài kiểm | Ngưỡng đạt |
|---|---|---|
| GEO-01 | Lưới từng khối | Mỗi cạnh thuộc đúng 2 mặt; SketchUp nhận là Solid |
| GEO-02 | Cao bậc | Chênh nhau không quá 0,1 mm; mặt bậc cuối cộng một cổ bậc bằng cao độ sàn trên |
| GEO-03 | Điểm đỡ bậc | Khe hở không quá 1 mm |
| GEO-04 | Tim liên kết so với tim xương | Lệch không quá 1 mm, kể cả góc xẻ |
| GEO-05 | Cao độ thấp nhất của thép | Không thấp hơn sàn quá 0,5 mm |
| GEO-06 | Xương cá hai bên | Mặt răng nằm ngang; bề cao còn lại không nhỏ hơn số nhập |
| GEO-07 | Dầm thép hộp hai bên: bản mã và tai đỡ | Đạt đủ GEO-07a đến GEO-07g ở mục 8.1 |
| GEO-08 | Bản thép ziczac | Kín với bản từ 5 đến 12 mm, chiều dày đúng số nhập |
| GEO-09 | Chiếu nghỉ | Khung đỡ đủ chu vi, khe hở không quá 1 mm |
| GEO-10 | Thang cong và xẻ quạt | Bậc không đè nhau, đường xương không đi ngược cao độ |
| GEO-11 | Liên kết | Đúng loại, số lượng, kích thước đã nhập |
| GEO-12 | Thang xoắn dưới một vòng, đủ một vòng, trên một vòng | Bậc đúng góc, lan can ngoài liền |
| GEO-13 | Liên kết tường, chưa có console | Bản mã áp sát mặt tường, khe hở không quá 1 mm; đúng loại, số lượng, kích thước đã nhập; sửa và Undo được |
| GEO-14 | Console, **chỉ chạy sau khi GEO-13 đạt** | Mỗi bậc có ít nhất một liên kết tường chạm cả bậc và tường; không có liên kết thì không dựng |

Mỗi kiểu mới thử trên thang thẳng, thẳng xoay 30° và đảo chiều. Từ GĐ4 thêm chữ L và chữ U. Từ GĐ5 thêm cong và xẻ quạt.

Các bài này kiểm hình học, không kiểm khả năng chịu lực.

### 8.1 GEO-07 chi tiết

Đo trên hình trong model, trong hệ trục của group thang. "Phía trong" của dầm là phía hướng về bậc.

| Phần | Bài kiểm và cách đo | Ngưỡng đạt |
|---|---|---|
| GEO-07a | Đếm cấu kiện ở **từng đầu bậc**, theo dấu `LQD_Part` rồi đối chiếu bằng vị trí hình | Mỗi đầu có đủ số bản mã và số tai đỡ đã nhập, ít nhất một mỗi loại. Thang N bậc có ít nhất 2N bản mã và 2N tai đỡ |
| GEO-07b | Bản mã với dầm: khoảng cách từ mặt lưng bản mã tới mặt trong của dầm; phần mặt lưng nằm ngoài mặt dầm | Khe không quá 1 mm; không lún vào dầm quá 0,1 mm; không nhô ra ngoài mặt dầm quá 1 mm |
| GEO-07c | Tai đỡ với bậc: khoảng cách từ mặt trên tai đỡ tới mặt dưới bậc; chiều dài phần tai nằm dưới bậc | Khe không quá 1 mm; không lún vào bậc quá 0,1 mm; chiều dài tựa đúng số nhập, lệch không quá 1 mm |
| GEO-07d | Đúng phía: vị trí bản mã và tai đỡ so với dầm của chính đầu bậc đó | Toàn bộ nằm phía trong dầm; đầu trái gắn dầm trái, đầu phải gắn dầm phải; bản mã và tai đỡ cùng đầu cách nhau không quá 1 mm; bậc không xuyên dầm quá 0,1 mm |
| GEO-07e | Đổi chiều rộng 1000 thành 800, thành 1200, rồi về 1000 mm | Sau mỗi lần, a đến d đều đạt, không còn cấu kiện cũ sót lại; khi về 1000 mm hình trùng ban đầu trong 0,01 mm |
| GEO-07f | Dựng ở góc 0°, 30°, 90°, 215° và đảo chiều; xoay thang đã dựng rồi sửa | a đến d đều đạt; hình trong hệ trục thang trùng ca 0° trong 0,01 mm, trừ ca đảo chiều chỉ xét a đến d |
| GEO-07g | Cố tình làm thiếu lần lượt một bản mã, một tai đỡ, cả một đầu bậc, lúc dựng mới và lúc sửa | **Không báo dựng thành công.** Hủy thao tác, model trở lại như trước, thông báo nêu bậc số mấy, đầu nào, thiếu gì |

Trước khi kết thúc thao tác dựng, plugin phải tự kiểm a đến d. Một mục không đạt thì xử lý như GEO-07g.

## 9. Ma trận phiên bản

| Phiên bản | BASE | Bộ chung | An toàn và sửa | Hình học mới | Trạng thái |
|---|---|---|---|---|---|
| 2022, Windows 10 | Có | Mỗi giai đoạn | Mỗi giai đoạn | Từ GĐ3 | CHƯA XÁC MINH |
| 2023 | Không | GĐ8 | GĐ8 | GĐ8 | CHƯA XÁC MINH |
| 2024 | Không | GĐ2 nếu có máy, GĐ8 | GĐ2 nếu có máy, GĐ8 | GĐ8 | CHƯA XÁC MINH |
| 2025 | Không | GĐ8 | GĐ8 | GĐ8 | CHƯA XÁC MINH |
| 2026 | Không | GĐ8 | GĐ8 | GĐ8 | CHƯA XÁC MINH |

- Mỗi hàng chỉ đổi trạng thái bằng kết quả chạy trên chính phiên bản đó. Kết quả ở 2022 không suy ra cho bản khác.
- Phiên bản không có máy để thử thì giữ CHƯA XÁC MINH và không được nêu là tương thích, ở bất kỳ tài liệu nào.
- Bản 2024 được thử sớm vì chuyển từ Ruby 2.7 sang 3.2.2.

Bài riêng theo phiên bản:

| ID | Bài kiểm | Phiên bản | Khi nào |
|---|---|---|---|
| VER-01 | Ghi đè mẫu rồi dựng lại lan can, ghi lại có ra mẫu mới không | 2022 | BASE ghi hành vi gốc. Chỉ thành bài đạt hoặc không đạt nếu bạn duyệt PD-1 |
| VER-02 | Mở ở 2022 thư viện mẫu lưu bằng bản mới hơn | 2022 | GĐ2: có thông báo rõ, thang còn nguyên |
| VER-03 | Quét mặt, chọn trụ trên màn hình phóng to 150% | 2025, 2026 | GĐ8 |
| VER-04 | Phím Enter và Tab trong bốn công cụ | Tất cả, chú ý 2026.0 trên Windows | GĐ8 |
| VER-05 | Nạp extension với các mức chính sách khác nhau | Tất cả | GĐ8 |

## 10. Quay lại phiên bản trước

### 10.1 Các bước cài lại

1. Lưu và đóng mọi model. Sao chép file SKP đang dùng.
2. Gỡ LQD_Stair trong Extension Manager rồi khởi động lại SketchUp.
3. Kiểm thư mục `Plugins`: không còn `LQD_Stair.rb` và thư mục `LQD_Stair`. Còn thì chuyển ra ngoài, vì file của bản mới có thể sót lại.
4. **Không động vào `Documents\LQD_Stair`.** Đó là thư viện mẫu của bạn, chỉ trùng tên với thư mục plugin.
5. Cài file `.rbz` của bản cần quay về, khởi động lại, rồi so SHA256 các file đã cài.
6. Mở bản sao của model để kiểm trước khi làm tiếp.

### 10.2 Bài kiểm

"Bản trước" là bản thử của giai đoạn liền trước; với GĐ1 là bản 1.30.1. Từ GĐ2, chạy thêm RB-02 và RB-03 với bản 1.30.1.

| ID | Bài kiểm | Ngưỡng đạt |
|---|---|---|
| RB-01 | Cài lại bản trước theo mục 10.1 | File đã cài trùng manifest riêng của bản trước, không sót file của bản mới |
| RB-02 | Dùng bản trước mở model do bản mới lưu | Không lỗi; chữ ký hình không đổi; đọc được `data`, `rail`, `free` |
| RB-03 | Dùng bản trước đổi lan can của thang do bản mới dựng | Hình lan can đúng như bản trước vẫn dựng; thân thang không đổi; khóa mới còn nguyên từng ký tự |
| RB-04 | Trở lại bản mới sau RB-03, đổi lan can lần nữa | Nhận ra lan can chưa có dấu sở hữu và hỏi; không dựng chồng, không xóa vật của người dùng |
| RB-05 | Khôi phục model từ file SKP đã sao lưu | SHA256 trùng bản sao lưu, chữ ký hình trùng lúc sao lưu |
| RB-06 | Dùng bản trước mở thang kiểu mới mà nó chưa biết | Hình còn nguyên; không bị nhận thành kiểu khác; không sửa được thân thang |
| RB-07 | So thư viện mẫu và thư mục đã chọn trước và sau khi gỡ, cài lại | Danh sách file và SHA256 không đổi |

**Mở được model chưa phải là quay lại thành công.** RB-02 chỉ chứng minh việc mở. Khả năng quay lại vẫn ghi CHƯA XÁC MINH cho tới khi mọi bài RB áp dụng cho giai đoạn đó đạt trong SketchUp thật.

Ở GĐ1, RB-04 chỉ kiểm không dựng chồng và không xóa nhầm, vì lan can được gắn dấu từ GĐ2.

## 11. Kết quả đã có ở GĐ0

Chạy ngoài SketchUp, tầng T0 và T1. Không thay thế cho T2.

| Kiểm tra | Kết quả |
|---|---|
| Cú pháp 12 file `.rb` | Không lỗi. Phiên bản đã dùng ở bảng dưới |
| 7 kiểu x 5 mặt bằng (thẳng, L, U, xẻ quạt, xoắn) | 35 trường hợp dựng xong, từng khối kín cạnh |
| 7 kiểu trên thang cong 12 bậc | Dựng xong, từng khối kín cạnh |
| 30 lần đổi lan can liên tiếp | Số group, hình và thuộc tính không đổi |
| 10 lần đổi thông số rồi trả lại | Hình trùng ban đầu |
| BUG-01 đến BUG-06, BUG-08, BUG-10 đến BUG-12 | Tái hiện được |

Phiên bản Ruby đã thật sự dùng, kiểm lại ngày 28/12/2026:

| Việc | Đã chạy bằng | Nhãn |
|---|---|---|
| Cú pháp theo ngữ pháp Ruby 2.7 và 3.2 | Thư viện `parser` 3.3.14.0, chạy trên Ruby 3.3.6. Đây là bộ phân tích mô phỏng, không phải Ruby 2.7 hay 3.2 thật | THAM KHẢO |
| Cú pháp bằng Ruby thật | 3.1.6, 3.2.6, 3.3.6 | THAM KHẢO |
| Chạy giả lập | 3.1.6, 3.2.6, 3.3.6, cho kết quả giống nhau | THAM KHẢO |

**Chưa bài nào của plugin chạy trên đúng Ruby đích 2.7.2, 2.7.7 hoặc 3.2.2.** Riêng bộ công cụ BASE đã chạy giả lập đủ 96 trường hợp trên Ruby 2.7.2, kết quả ở `KET_QUA_THU_GIA_LAP.md` của bộ công cụ. RUBY-01, RUBY-02, RUBY-03 của cả năm bản SketchUp: CHƯA XÁC MINH.

Mọi kết quả trên là GIẢ LẬP. Trạng thái trong SketchUp thật: CHƯA XÁC MINH.

## 12. Báo cáo kiểm thử của mỗi giai đoạn

Mỗi giai đoạn từ GĐ1 có một báo cáo riêng, đi cùng mã nguồn và bản thử của giai đoạn đó. Mỗi bài ghi:

| Trường | Nội dung |
|---|---|
| ID bài | |
| Phiên bản SketchUp, Windows, `RUBY_VERSION` | |
| Bản thử và SHA256 của file `.rbz` | |
| File model và ảnh | |
| Số đo và ngưỡng | |
| Nhãn kết quả | |
| Người chạy, ngày | |

Kèm báo cáo: manifest riêng của bản thử, bảng khác biệt được phép của giai đoạn, và với GĐ1 là năm bảng đối chiếu FIX.

Cuối báo cáo có danh sách mọi chức năng còn CHƯA XÁC MINH.
