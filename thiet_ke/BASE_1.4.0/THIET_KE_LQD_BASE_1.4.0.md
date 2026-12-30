# Thiết kế LQD BASE 1.4.0

| | |
|---|---|
| Ngày | 30/12/2026 |
| Trạng thái | **ĐỀ XUẤT THIẾT KẾ, CHỜ RÀ SOÁT.** Chưa viết mã, chưa chạy SketchUp, chưa phải nghiệm thu GĐ1 |
| Căn cứ giao việc | `trao_doi/030_tu_chatgpt.md` |
| Thay cho | `thiet_ke/THIET_KE_LQD_BASE_1.3.1.md` ở phần vòng đời model, SIG-01 và bằng chứng. Phần còn lại của 1.3.1 vẫn dùng |
| Đi kèm | `MA_TRAN_96_CA.md`, `DOI_CHIEU_YEU_CAU.md` |

"KT" là `REGRESSION_TEST_PLAN.md` 2.5. "Dò API" là `ket_qua_sketchup_that/do_api_lan_2/`.

## 0. Tóm tắt

1. **Hướng A:** lưu model trống thành file tạm, dựng thang, `save_copy` ra file kết quả, đóng, mở lại một bản chép để đối chiếu.
2. **SIG-01:** so trạng thái ngay trước và ngay sau `save_copy`, chỉ cho phép `GSU_ContributorsInfo` xuất hiện đúng khuôn. Chữ ký chuẩn đọc sau `save_copy`. File mở lại phải khớp chữ ký đó, và từ điển này được so riêng, chính xác, trong bộ nhớ.
3. **Nhận dạng model** bằng ba mốc cùng lúc, đường dẫn, nội dung và sự kiện. Không dùng đối tượng `Model`.
4. **Giữ nguyên:** 96 ID, danh sách ca, cách thực hiện ca, chuẩn chữ ký, ngưỡng 0,01 mm, khuôn model trống, plugin và RBZ.
5. **Rà 1.3.1 tìm thấy 10 chỗ phải sửa** (mục 2). Nặng nhất: 1.3.1 không thể chạy vì gọi `save_copy` trên model chưa lưu; và nó cắt bớt danh sách khác biệt khi ghi báo cáo.
6. **Có 4 điểm cần ChatGPT chốt** trước khi viết mã (mục 14).

## 1. Căn cứ

### 1.1 Tài liệu đã đối chiếu

`REGRESSION_TEST_PLAN.md`, `DEVELOPMENT_ROADMAP.md`, `DECISIONS_QD_DK.md`, `BUG_REPORT.md` bản 2.5; thiết kế, mã nguồn, `HUONG_DAN.md` và `GIOI_HAN.md` của BASE 1.3.1; mã plugin 1.30.1; kết quả hai lần dò API; `trao_doi/001` đến `030`.

### 1.2 Số đo dùng làm căn cứ

Tất cả từ **một lần chạy**, 17 bước, model hai group, template Plan View, chỉ nạp LQD_Stair.

| Ký hiệu | Điều đo được | Số lần |
|---|---|---|
| Đ-1 | `save` model trống: chỉ đường dẫn đổi, ba mốc giữ nguyên | 2/2 |
| Đ-2 | `save_copy` sau `save`: thành công, kể cả khi model đang sửa | 3/3 |
| Đ-3 | `save_copy` đầu tiên khi model đang sửa thêm `GSU_ContributorsInfo`, không đổi gì khác | 1/1 |
| Đ-4 | `save_copy` tiếp theo, hoặc khi model chưa sửa: không đổi gì | 2/2 |
| Đ-5 | `close(true)` trả về `nil`, model mới trống có ngay khi gọi xong | 4/4 |
| Đ-6 | `open_file` trả về `0`, `modified?` là false | 4/4 |
| Đ-7 | File mở lại: chữ ký, `persistent_id`, mọi từ điển bằng lúc `save_copy` | 4/4 |
| Đ-8 | Ba mốc layer, style, entities: đều đổi khi thay model, đều giữ khi không thay | 8/8 và 9/9 |
| Đ-9 | Đối tượng `Model`, `object_id`, `valid?` **không đổi** khi thay model | 8/8 |
| Đ-10 | Đúng một sự kiện cho mỗi lần đóng, mở, đến trong lúc gọi; không có sự kiện thừa | 8/8 |
| Đ-11 | Trạng thái ngay sau khi gọi API bằng trạng thái 1 giây sau | 17/17 |
| Đ-12 | File đang mở bị khóa ghi, nhả ngay khi đóng | mọi bước |
| Đ-13 | `save_copy` trên model chưa từng lưu báo lỗi (lệnh 1 lần ba, 29/12) | 1/1 |

**Đính chính nhỏ:** 030 ghi `save_copy` 4/4. Trong lần 2 có **3** lần gọi (bước 2, 4, 6); cộng cả lần 1 là 5. Kết luận không đổi.

## 2. Những chỗ của 1.3.1 phải đổi

| # | Chỗ | Vấn đề | Thiết kế mới |
|---|---|---|---|
| P-1 | `dieu_phoi.rb`, `luu_ban_sao`; `thu_moi_truong.rb`, `chuan_bi` | `save_copy` trên model chưa có file: luôn lỗi (Đ-13) | Lưu file tạm trước, mục 3 |
| P-2 | `dieu_phoi.rb`, `dung_ca` | Chữ ký đọc **trước** khi lưu, nên chắc chắn lệch từ điển GSU với file mở lại (Đ-3) | Đọc sau `save_copy`, mục 5 |
| P-3 | `so_huu.rb`, `nhan_dang` | Dùng `equal?` và `valid?` của model như một điều kiện. Luôn đúng nên không chứng minh gì (Đ-9) | Bỏ hẳn, mục 3.4 |
| P-4 | `thu_moi_truong.rb`, `ket_luan`; `so_huu.rb`, `loai_moc` | Chấp nhận chạy khi chỉ một hoặc hai loại mốc đạt | Bắt buộc cả ba |
| P-5 | `so_huu.rb`, `mo_tho` | Không kiểm giá trị trả về của `open_file` | Chỉ nhận đúng hai mã thành công, dạng Integer |
| P-6 | `dieu_phoi.rb`, `ghi_ho_so`, `bak03_mot_ca`, `doi_chieu`; `sig02.rb`, `ghi`; `so_huu.rb`, `sang` | Cắt danh sách khác biệt ở 50, 20, 30, 6 và nhật ký ở 500 | Không cắt chỗ nào, mục 7.2 |
| P-7 | `model_dau.rb`, `sai_khuon`; hồ sơ, `khac_biet`; `chu_ky.json` | Có thể ghi nguyên giá trị `LastModifiedByKey` ra hộp thoại và file | Che tập trung, mục 5.6 |
| P-8 | `chu_ky.rb`, `hinh` | Mã hình là SHA256 của nội dung chưa che, được ghi ra file | Bản ghi ra file tính lại mã từ nội dung đã che, mục 5.6 |
| P-9 | `ghi.rb`, `Ghi.moi` | Có thể lỗi khi `Encoding.default_internal` là UTF-8 | Mở file ở chế độ `wbx`, như `do_api.rb` |
| P-10 | `so_huu.rb`, `dong_model` | Chỉ xóa file `.skp` tạm; `save` tạo thêm `.skb` | Xóa cả cặp, chỉ sau khi đã đóng |

`LQD_BASE_1.3.1/` giữ nguyên làm lịch sử. Bản mới là thư mục riêng `LQD_BASE_1.4.0/`.

## 3. Vòng đời model

### 3.1 Sơ đồ trạng thái

```mermaid
stateDiagram-v2
  [*] --> NGHI: người dùng gõ DONG
  NGHI --> KIEM: bắt đầu nhịp
  KIEM --> TRONG: model nghỉ còn y nguyên và trống
  TRONG --> NHAP: save file tạm
  NHAP --> DA_LUU: save_copy, delta đạt
  DA_LUU --> NHAP: ca có bản _truoc, sửa tiếp
  DA_LUU --> DONG: close(true)
  NHAP --> DONG: ca hỏng, model vẫn chắc chắn của công cụ
  DONG --> TRONG: model mới, trống
  TRONG --> MO: open_file bản chép
  MO --> DONG: đọc xong
  TRONG --> NGHI: hết nhịp, xác nhận lại
  NGHI --> [*]: hết hàng đợi
  KIEM --> DUT
  NHAP --> DUT
  DA_LUU --> DUT
  DONG --> DUT
  MO --> DUT
  DUT --> [*]: để nguyên model, báo cáo
```

| Trạng thái | Model đang mở | Của ai |
|---|---|---|
| NGHI | Mới, trống, chưa có đường dẫn, chưa sửa | Không ai được sửa |
| KIEM | Như trên, đang đối chiếu với lần chụp cuối | Như trên |
| TRONG | Như trên, trong nhịp | Công cụ |
| NHAP | File tạm của công cụ, đang được dựng | Công cụ |
| DA_LUU | File tạm, vừa `save_copy` xong | Công cụ |
| MO | Bản chép của file kết quả | Công cụ |
| DONG | Đang thay model | Công cụ |
| DUT | Bất kỳ | **Không chắc: không đóng, không lưu, không sửa** |

### 3.2 Bảng chuyển trạng thái

Mọi điều kiện sau đều phải đạt. Sai một điều là DUT, theo mục 6.2.

| Từ, đến | Lệnh | Điều kiện trước | Điều kiện sau | Căn cứ |
|---|---|---|---|---|
| NGHI, KIEM, TRONG | (đọc) | Không có sự kiện lạ. Hàng đợi còn giữ khóa | Ba mốc khớp; trạng thái đầy đủ bằng lần chụp cuối; trống theo đủ 12 mục | Đ-8, Đ-11 |
| TRONG, NHAP | `save(tệp_tạm)` | Trống theo 12 mục, đọc ngay trước khi gọi. Tệp tạm chưa tồn tại, nằm trong thư mục tạm của công cụ | Trả về `true`; tệp có thật, khác rỗng, có SHA256; `path` đúng tệp tạm; `modified?` là false; ba mốc giữ nguyên; **chỉ** đường dẫn đổi | Đ-1 |
| NHAP, DA_LUU | `save_copy(tệp_kết_quả)` | Tệp kết quả chưa tồn tại. Ba mốc và đường dẫn khớp. Đã chụp trạng thái A | Trả về `true`; tệp có thật, khác rỗng, có SHA256; `path` không đổi; ba mốc giữ nguyên; delta A, B đạt mục 5.3 | Đ-2, Đ-3, Đ-4 |
| NHAP hoặc DA_LUU hoặc MO, đến DONG, đến TRONG | `close(true)` | Ba mốc, đường dẫn khớp; nội dung và trạng thái bằng lần công cụ đọc cuối; không có sự kiện lạ | Trả về `nil`; `path` rỗng; `modified?` là false; **cả ba** mốc cũ không còn khớp; đúng một `onNewModel` với đường dẫn rỗng; trống theo 12 mục; từ điển bằng model trống đầu phiên | Đ-5, Đ-8, Đ-10 |
| TRONG, MO | `open_file(bản_chép, with_status: true)` | Trống theo 12 mục, đọc ngay trước khi gọi. Bản chép có SHA256 bằng tệp kết quả | Trả về Integer thuộc hai mã thành công; `path` đúng bản chép; `modified?` là false; cả ba mốc của model trống không còn khớp; đúng một `onOpenModel` đúng đường dẫn | Đ-6, Đ-8, Đ-10 |
| TRONG, NGHI | (đọc) | Không còn model hay tệp tạm nào của ca | Chụp lại trạng thái đầy đủ làm chuẩn cho nhịp sau | Đ-11 |

Trước khi bắt đầu, phải đọc được đủ `LOAD_STATUS_SUCCESS` và `LOAD_STATUS_SUCCESS_MORE_RECENT`, là hai Integer khác nhau. Thiếu thì không chạy.

### 3.3 Chờ model ổn định

- **Nhịp kín:** cả ca chạy liền trong một khối lệnh, như 1.3.1 đã được duyệt. Giữa hai nhịp chỉ có model nghỉ, nên người dùng không thể vẽ vào model tạm rồi bị mất.
- **"Ổn định" nghĩa là:** đủ điều kiện sau ở mục 3.2, **và** hai lần đọc đầy đủ liên tiếp cho kết quả bằng nhau.
- **Không chờ bằng `sleep`.** Trong một khối lệnh SketchUp không xử lý việc khác, nên `sleep` không làm model ổn định thêm. Chưa đạt ngay là DUT.
- **Ổn định muộn được bắt ở nhịp sau:** nhịp kế tiếp bắt đầu bằng việc so model nghỉ với lần chụp cuối.

**Điểm chưa đo, quan trọng nhất:** lần dò API trả quyền cho SketchUp khoảng 1 giây sau **mỗi** lệnh. Nhịp kín gọi `save`, `save_copy`, `close`, `open_file` liền nhau, không trả quyền. Đ-11 cho thấy trạng thái đúng ngay khi API trả về, nhưng **chưa chứng minh lệnh kế tiếp chạy đúng khi gọi liền**. Vì vậy:

1. Lệnh 1 phải đo đúng cách gọi này, 80 lần thay model, **trước** khi chụp ca nào. Không đạt thì từ chối chụp.
2. Nếu không đạt, dùng **phương án dự phòng B:** tách nhịp sau mỗi lần `save`, `close`, `open_file`, có chụp trạng thái đầy đủ trước khi trả quyền và so lại khi nhận quyền; lệch thì dừng, không đóng. Đây đúng là cách dò API đã chạy 17/17. Phương án B cần rà soát riêng, không tự chuyển sang.

### 3.4 Nhận dạng model

Năm loại dấu hiệu, dùng cùng nhau:

| Dấu hiệu | Vai trò |
|---|---|
| Ba mốc layer, style, entities, so bằng `equal?` của **chính các đối tượng này** | Bắt buộc, cả ba |
| Đường dẫn | Bắt buộc |
| Nội dung và trạng thái đầy đủ | Bắt buộc trước khi đóng |
| `onNewModel`, `onOpenModel` | Bổ trợ. Một mình không đủ kết luận, nhưng trái với các dấu hiệu khác thì dừng |
| Tên tệp tạm có phần ngẫu nhiên | Bổ trợ |

| Ba mốc | Đường dẫn | Sự kiện lạ | Kết luận |
|---|---|---|---|
| Khớp cả ba | Đúng | Không | Đúng model đó |
| Không khớp cả ba | Đúng | | Đã được mở lại, không còn là model của công cụ |
| Không khớp cả ba | Rỗng | | Đã thành model mới |
| Không khớp cả ba | Khác | | Model khác |
| Lẫn lộn, hoặc không đọc được | | | **Không rõ: dừng, để nguyên** |
| Khớp cả ba | Sai | | **Không rõ: dừng, để nguyên** |
| Khớp cả ba | Đúng | Có | **Không rõ: dừng, để nguyên** |

Không dùng `equal?`, `object_id`, `valid?` của `Sketchup.active_model` ở bất kỳ điều kiện nào. `object_id` chỉ được ghi vào nhật ký để chẩn đoán.

### 3.5 Sự kiện

- Bộ quan sát gắn khi bắt đầu phiên, gỡ khi kết thúc bằng mọi đường.
- Trước mỗi `close`, `open_file`, công cụ mở một "cửa sổ sự kiện" ghi rõ loại và đường dẫn đang chờ, đóng cửa sổ ngay khi lệnh trả về.
- Trong cửa sổ phải có đúng một sự kiện, đúng loại, đúng đường dẫn. Thiếu, thừa hoặc sai là DUT.
- Ngoài cửa sổ, mọi sự kiện, kể cả `onActivateModel`, đều là từ bên ngoài: DUT ở lần kiểm kế tiếp, trước mọi lệnh API.

## 4. Một ca kiểm thử

### 4.1 Trình tự ca thường

```mermaid
sequenceDiagram
  participant C as Công cụ
  participant S as SketchUp
  participant P as Plugin 1.30.1
  participant F as Ổ đĩa
  C->>S: Kiểm model nghỉ, trống đủ 12 mục
  C->>S: save(tạm/nhap_XXXX.skp)
  C->>C: Kiểm chỉ đường dẫn đổi
  C->>P: Dựng ca theo danh sách đã khóa
  P->>S: Hình, thuộc tính do plugin ghi
  C->>F: Hai ảnh góc cố định
  C->>S: Chụp trạng thái đầy đủ A
  C->>S: save_copy(BASE-0xx.skp)
  C->>S: Chụp trạng thái đầy đủ B
  C->>C: So A và B, chỉ cho phép GSU
  C->>S: Đọc chữ ký chuẩn S
  C->>C: S phải bằng phần chữ ký của B
  C->>F: Ghi chữ ký đã che, dữ liệu, thông số
  C->>S: close(true), kiểm model mới trống
  C->>F: Chép BASE-0xx.skp ra bản tạm, so SHA256
  C->>S: open_file(bản tạm)
  C->>S: Đọc hai lần, được R
  C->>C: So R với S trong bộ nhớ, so GSU riêng
  C->>C: So R đã che với chữ ký đọc lại từ file
  C->>S: close(true), kiểm model mới trống
  C->>F: Xóa tệp tạm của ca, ghi hồ sơ sau cùng
  C->>S: Chụp model nghỉ cho ca sau
```

- **Ảnh chụp trước A**, vì chụp ảnh có đổi camera. Từ A trở đi công cụ không sửa gì.
- **Mở bản chép, không mở thẳng file kết quả.** 030 ghi "mở file kết quả". Thiết kế giữ cách của 1.3.1 vì file kết quả phải được chỉ đọc và không bao giờ bị SketchUp mở. Bản chép có SHA256 bằng file kết quả, và bước 13 của dò API đã mở đúng kiểu bản chép này. Xem câu hỏi 2, mục 14.

### 4.2 Ca có thao tác sửa (16 ca)

1. `save` file tạm, dựng, rồi chạy **trọn chuỗi A, `save_copy`, B, so, S** cho `_truoc.skp`.
2. Quay về trạng thái NHAP, thực hiện thao tác sửa của ca.
3. Chụp ảnh, chạy lại trọn chuỗi cho file cuối. Lúc này `GSU_ContributorsInfo` đã có từ bước 1 nên **phải không đổi** (Đ-4).
4. Đóng. Mở và đối chiếu bản chép của `_truoc.skp` với S của nó, đóng, rồi tới file cuối.

Sau khi `save_copy` bản `_truoc`, từ điển này nằm trong model lúc plugin sửa tiếp. Plugin 1.30.1 không đọc từ điển này, không đọc đường dẫn hay `modified?` của model (đã rà mã), nên không ảnh hưởng hành vi được ghi lại.

### 4.3 Cô lập giữa hai ca

Trước khi qua ca sau, phải đủ:

- Model nghỉ mới, trống theo 12 mục, từ điển bằng model trống đầu phiên. Vì `close(true)` tạo model mới, definition, vật liệu, tag của ca trước không còn. Công cụ **không** dọn bằng cách xóa hay purge.
- Không còn tệp tạm của ca, không còn model tạm trong sổ.
- Hộp thoại và đường dẫn thư viện của plugin đã được trả lại như cũ.
- Biến lớp mà plugin nhớ giữa hai lần dựng (`PickTool.@@last`) được trả về giá trị trước ca.
- Vùng chọn trống, không còn công cụ của plugin đang bật.
- Ca BUG-03 và BUG-09 dùng thư viện mẫu riêng của lượt. Ca nào tạo mẫu thì mẫu mang đường dẫn theo ID ca, để ca sau không nhận mẫu cũ.

Thiếu một điều thì dừng cả lượt.

### 4.4 Tệp tạm

| Tệp | Tạo | Xóa |
|---|---|---|
| `nhap_*.skp`, `.skb` | `save` ở đầu ca | Sau khi đã đóng và mốc cũ hết khớp |
| `mo_*.skp` | Chép từ file kết quả | Sau khi đã đóng |
| Tệp của SIG-02 h, i | `save_copy` | Trong khối dọn dẹp của từng bài |

Công cụ chỉ xóa tệp nằm trong thư mục tạm **do chính phiên này tạo** và có tên trong sổ tệp tạm. Tệp lạ trong thư mục đó thì để nguyên và báo.

## 5. SIG-01, SIG-02 và `GSU_ContributorsInfo`

### 5.1 Ba bộ dữ liệu

| Bộ | Gồm | So thế nào |
|---|---|---|
| **Trạng thái đầy đủ** (A, B, model nghỉ) | Chữ ký; 16 mục trạng thái của `TrangThai`; **mọi** definition kể cả chưa đặt; mọi vật liệu (tên, màu, độ trong, ảnh); mọi tag; mọi từ điển ở mọi cấp; `persistent_id`; đường dẫn; ba mốc | **Bằng nhau tuyệt đối**, không ngưỡng. Hợp lệ vì cùng một model đang mở (Đ-3, Đ-4) |
| **Chữ ký chuẩn** (S, R) | Đúng nội dung KT mục 3.3, không bớt | Bộ so `ChuKy.so` hiện có: đỉnh, vị trí 0,01 mm; góc 0,001 độ; tỉ lệ 0,000001; còn lại giống hệt |
| **Dữ liệu bổ sung khi mở lại** | Definition chưa đặt, vật liệu chưa dùng, 16 mục trạng thái trừ đường dẫn và `modified?` | Definition so bằng bộ so chữ ký, không so mã băm. Các mục khác giống hệt |

- Ngưỡng không đổi. Không dùng số hay chuỗi đã làm tròn để quyết định. Số làm tròn chỉ để hiển thị.
- **Không so mã băm hình giữa hai lần mở.** Thứ tự cạnh, đỉnh có thể đổi sau khi lưu và mở lại; mã băm khi đó khác dù hình giống. Mã băm bằng nhau chỉ được dùng làm đường tắt trong bộ nhớ, trên dữ liệu chưa che.

### 5.2 Trình tự SIG-01

| Bước | Phép kiểm | Đạt khi |
|---|---|---|
| S1 | Delta A và B | Mục 5.3 |
| S2 | S so với phần chữ ký của B | Bằng tuyệt đối. Đây là phép "đọc hai lần trên cùng một model" của KT |
| S3 | R đọc hai lần, `modified?` trước và sau khi đọc | Hai lần bằng nhau; cả hai lúc `modified?` là false |
| S4 | R so với S, trong bộ nhớ, dữ liệu gốc | `ChuKy.so` không có khác biệt nào |
| S5 | GSU của R so với S, trong bộ nhớ | Mục 5.4 |
| S6 | R đã che so với chữ ký **đọc lại từ file** | Không có khác biệt nào. Chứng minh file bằng chứng dùng được cho BAK-03 |
| S7 | Dữ liệu bổ sung khi mở lại | Mục 5.1, dòng cuối |
| S8 | SHA256 file kết quả sau khi đối chiếu | Bằng lúc vừa lưu |

SIG-01 của một ca đạt khi đủ S1 đến S8 cho **mọi** SKP của ca, kể cả `_truoc.skp`.

### 5.3 Delta trước và sau `save_copy`

So toàn bộ A với B, liệt kê **mọi** chỗ khác, rồi mới xét. Không có danh sách bỏ qua.

| GSU ở A | GSU ở B | Kết quả |
|---|---|---|
| Không có | Không có | Đạt (gặp khi model chưa sửa, Đ-4) |
| Không có | Đúng khuôn | **Đạt.** Đây là khác biệt duy nhất được chấp nhận |
| Không có | Sai khuôn | Không đạt |
| Có, đúng khuôn | Giống hệt | Đạt |
| Có | Khác, hoặc mất | Không đạt |
| Có, sai khuôn | Bất kỳ | Không đạt |
| Bất kỳ | Xuất hiện hoặc đổi ở chỗ khác ngoài cấp model | Không đạt |

Mọi khác biệt không phải dòng trên, gồm cả `modified?`, đường dẫn, camera, hình, definition, vật liệu, tag, thuộc tính, `persistent_id`, đều là **không đạt**. Mục không đọc được cũng là không đạt.

**Khuôn:** từ điển tên `GSU_ContributorsInfo` ở cấp model; đúng hai khóa `LastModifiedByKey` (String, kể cả rỗng) và `VersionKey` (Integer, đúng 1000); không khóa thừa, không khóa thiếu, không từ điển con. Khuôn này tách khỏi khuôn model trống; khuôn model trống của BASE **không đổi**.

### 5.4 Xử lý GSU ở từng thời điểm

| Thời điểm | Được phép | Không được phép |
|---|---|---|
| Model trống đầu phiên, model nghỉ, model mới sau `close` | Theo khuôn model trống đã duyệt, không nới | Mọi thứ khác |
| `save` file tạm lúc trống | Không đổi gì | Xuất hiện hoặc đổi: dừng |
| Trong lúc plugin dựng, sửa | Không đổi gì. Kiểm giữa hai lần `save_copy` | Đổi: dừng |
| `save_copy` | Mục 5.3 | Mục 5.3 |
| Sau `open_file` | Giống hệt S: cùng khóa, cùng kiểu, cùng giá trị, so trong bộ nhớ | Khác bất cứ gì: không đạt |
| Bài gài lỗi SIG-02 | Như trên, ở cả bản gốc và bản gài | |
| BAK-03 | Bản sao lưu giống hệt bản gốc, so trong bộ nhớ, mục 6.4 | |

Không giả định `LastModifiedByKey` rỗng. Giá trị thật được giữ trong bộ nhớ của phiên để so, và bỏ khi hết ca.

### 5.5 SIG-02

Giữ nguyên chín bài và điều kiện ở KT mục 3.3. Thay đổi duy nhất là cách lưu:

- Bài a đến g gài trên bản chép đang mở rồi hủy thao tác. Sau khi hủy, chữ ký phải trở lại bằng bản gốc.
- Bài h, i dùng chuỗi A, `save_copy`, B như mọi lần lưu khác, nên cũng bị kiểm delta. Model đã có đường dẫn (mở từ bản chép) nên không cần `save`.
- Bài h phải ra **đúng một** khác biệt. File nguồn đã có GSU, nên từ điển này không được tạo thêm khác biệt.
- Ngưỡng 0,01 mm không nới. SketchUp không giữ được phép dời 0,02 mm thì ghi CHƯA ĐỦ BẰNG CHỨNG, và SIG-02 không đạt.

### 5.6 Che dữ liệu khi ghi ra ngoài

Áp dụng bài học API-08 đến API-14:

- **Một cửa ra duy nhất.** Mọi thứ ghi ra file, Console, hộp thoại, thanh trạng thái đều đi qua một lớp che. Không nơi nào khác được gọi hàm ghi trực tiếp.
- **`LastModifiedByKey`, ở bất kỳ từ điển nào, và khóa thừa của GSU:** chỉ ghi kiểu dữ liệu và kết luận giống hay khác. Không ghi giá trị, độ dài, mã băm. Tên khóa thừa thay bằng nhãn trung tính.
- **Thông báo lỗi** có nhắc từ điển hoặc khóa này thì ẩn toàn bộ, giữ loại ngoại lệ.
- **Chữ ký ghi ra file** được che trước, rồi mã hình tính lại bằng SHA256 của **nội dung đã che**.

**Không dùng nhãn số thứ tự cho mã hình trong file chữ ký**, khác với `do_api.rb`. Bộ so dùng "mã hình bằng nhau" làm đường tắt. Hai file của hai lượt đều có `hình_1` nhưng nội dung khác nhau sẽ bị coi nhầm là giống.

Phần này **không** làm yếu SIG-01: S4 và S5 so dữ liệu gốc trong bộ nhớ.

## 6. Bảo vệ và phục hồi

### 6.1 Quyền sở hữu

| Đối tượng | Của công cụ khi | Công cụ được làm |
|---|---|---|
| Model đầu tiên | Người dùng xem hộp cảnh báo, bấm OK, gõ `DONG`; model trống theo 12 mục; không đổi trong lúc hỏi | `save` thành tệp tạm, dựng, đóng |
| Model mới sau `close` | Do chính lệnh `close` của công cụ tạo ra, đủ điều kiện mục 3.2 | Như trên |
| Bản chép đang mở | Do chính lệnh `open_file` của công cụ mở, đủ điều kiện mục 3.2 | Đọc, gài lỗi (chỉ SIG-02), đóng |
| Tệp kết quả | Công cụ vừa tạo, có SHA256 | Đọc, chép. Đặt chỉ đọc. Không mở, không sửa, không xóa |
| Tệp tạm | Có trong sổ tệp tạm của phiên | Xóa sau khi đóng |
| Mọi thứ khác | Không bao giờ | Để nguyên |

- Công cụ không purge, không xóa definition, vật liệu, tag, style nào trong bất kỳ model nào.
- Không ghi thuộc tính vào model BASE. Ngoại lệ duy nhất vẫn là SIG-02h, trên tệp tạm.
- Thư viện mẫu và registry của người dùng không bị đụng tới.
- Hộp cảnh báo phải nói rõ thêm: model trống này sẽ được **lưu thành tệp tạm** rồi đóng, và danh sách Recent files sẽ có tên nhiều tệp tạm.

### 6.2 Khi có lỗi

| Loại | Ví dụ | Ca | Lượt | Model đang mở |
|---|---|---|---|---|
| L1. Ca hỏng, vòng đời còn sạch | Plugin không dựng được, thiếu ô nhập, ghi ảnh lỗi | LỖI, giữ thư mục và nhật ký | Chỉ qua ca sau khi đã đóng model tạm và đạt đủ mục 4.3 | Đóng, vì vẫn chắc chắn là của công cụ |
| L2. Bằng chứng không tin được | Delta sai, GSU sai, SIG-01 không khớp, SHA256 đổi | KHÔNG ĐẠT | **Dừng** | Đóng nếu nhận dạng vẫn chắc chắn |
| L3. Không chắc model là của ai | Mốc lẫn lộn, sự kiện lạ, trạng thái đổi ngoài dự kiến | LỖI | **Dừng** | **Để nguyên: không đóng, không lưu, không sửa** |
| L4. API sai | `save` khác `true`, `open_file` sai mã, model mới không trống | LỖI | **Dừng** | Như L2 hoặc L3 tùy nhận dạng |
| L5. Bị ngắt | Interrupt, lỗi hệ thống | LỖI | **Dừng**, ném tiếp lỗi gốc | Như L2 hoặc L3 |

Quy tắc chung:

- **Không tự chạy lại** bất kỳ ca, bước hay lượt nào. Chạy tiếp một lượt dở (lệnh 4) chỉ khi người dùng tự ra lệnh và xác nhận lại.
- Lỗi gốc và lỗi dọn dẹp ghi riêng.
- **Không để kết quả nửa chừng trông như đã xong:** hồ sơ của ca ghi sau cùng. Thư mục không có hồ sơ là ca chưa xong; chạy lại thì thư mục cũ đổi tên `.loi_n`, không xóa.
- Mọi đường thoát đều trả lại hộp thoại của plugin, gỡ bộ quan sát, nhả khóa.

### 6.3 Khi không thể phục hồi

Công cụ không cần hoàn tác trên model người dùng vì không bao giờ sửa model đó. Những gì không tự phục hồi được thì báo rõ, gồm:

- Model để nguyên ở L3: nêu tên tệp nếu là tệp tạm, và dấu hiệu nào lệch.
- Tệp tạm chưa xóa được: nêu đường dẫn, ghi "CHƯA dọn sạch".
- Không trả lại được hộp thoại của plugin: yêu cầu khởi động lại SketchUp.
- Danh sách Recent files: không có API để khôi phục.

### 6.4 BAK-01 đến BAK-03

| Bài | Giữ nguyên | Thêm |
|---|---|---|
| BAK-01 | Đủ sáu loại cho 96 ca, đúng SHA256, RBZ gốc, nhật ký, bảng SHA256 | Mỗi SKP phải có bằng chứng S1 đến S8, tính lại từ số liệu, không tin cờ "đạt" |
| BAK-02 | Chép ra nơi thứ hai, ngoài thư mục gốc, không ghi đè, so SHA256 từng file | Không đổi |
| BAK-03 | Mở lại từ bản sao lưu, so chữ ký, đi theo danh sách 96 ca | Trong cùng một nhịp, mở **cả** bản gốc lẫn bản sao lưu (đều qua bản chép tạm) để so GSU trong bộ nhớ, vì file chữ ký không chứa giá trị này. Mỗi lần chỉ một model mở |

BAK-03 vì vậy mở 224 lần thay vì 112. Không ghi mã băm của `LastModifiedByKey` để thay thế, vì 030 cấm.

## 7. Bằng chứng và nhật ký

### 7.1 Một ca có gì

| File | Nội dung | Công khai |
|---|---|---|
| `BASE-xxx.skp`, `_truoc.skp` | Model | **Không** |
| `_iso.png`, `_tren.png` | Ảnh góc cố định | Được |
| `_thong_so.json`, `_du_lieu.json` | Mặt bằng, ô đã nhập; nguyên văn `data`, `rail`, `free` | Được, sau khi quét |
| `_chu_ky.json`, `_truoc_chu_ky.json` | Chữ ký, đã che | Được, sau khi bỏ GeoReference |
| `_delta.json` (mới) | Mọi khác biệt A và B, đã che, và kết luận | Được |
| `_mo_lai.json` (mới) | Mọi khác biệt S và R, đã che, kết luận từng bước S1 đến S8 | Được |
| `_su_kien.jsonl` (mới) | Mọi lệnh API theo thứ tự: trước khi gọi, giá trị trả về, thời gian, sự kiện, trạng thái vòng đời | Sau khi khử dữ liệu |
| `_log.txt` | Hộp thoại của plugin, lỗi | Sau khi khử dữ liệu |
| `_ho_so.json` | Nối ID với từng file và SHA256. Ghi sau cùng | **Không**; bản công khai bỏ SHA256 và cỡ SKP |

Mỗi dòng `_su_kien.jsonl` ghi xuống đĩa **trước** khi gọi API và ngay sau khi trả về, để biết dừng ở đâu nếu SketchUp treo.

### 7.2 Không cắt sai khác

File JSON luôn chứa đủ danh sách. Báo cáo đọc bằng mắt (`.md`, `.html`) được phép nêu tổng số và vài dòng đầu, nhưng phải ghi rõ "còn N dòng" kèm tên file đủ. Kết luận đạt hay không luôn tính từ danh sách đủ.

### 7.3 Công khai và riêng tư

- Bản đầy đủ chỉ nằm trên máy chủ dự án và nơi sao lưu.
- Bản công khai do một bước riêng tạo ra, theo cách của `khu_du_lieu.py`: bỏ cỡ và SHA256 của SKP, tọa độ, đường dẫn, tên template, danh sách extension, tên file trong thư mục Plugins; tự quét lại; còn sót thì không tạo bản nào.
- Bản công khai kèm danh sách những gì đã bỏ.

### 7.4 Xác minh toàn vẹn

1. SHA256 tính ngay khi file vừa ghi, lưu trong hồ sơ và bảng `SHA256SUMS`.
2. Tính lại ở BAK-01, sau BAK-02, và sau mỗi lần mở đối chiếu.
3. RBZ và 23 file plugin: kiểm trước khi chụp và sau khi chụp.
4. **Cam kết không lộ dữ liệu:** bản công khai chỉ nêu một mã duy nhất, là SHA256 của chính file `SHA256SUMS` riêng tư. Sau này có thể chứng minh bộ đầy đủ không bị thay, mà không công khai SHA256 của SKP nào. Xem câu hỏi 3, mục 14.

## 8. Cấu trúc file

`LQD_BASE_1.4.0/ma/`:

| File | Tình trạng | Việc |
|---|---|---|
| `danh_sach.rb`, `mat_bang.rb`, `thuc_hien.rb` | **Giữ nguyên từng byte** | 96 ca và cách thực hiện |
| `goc/` | Giữ nguyên từng byte | RBZ, manifest |
| `giao_dien.rb`, `moi_truong.rb` | Giữ, chỉ đổi số phiên bản và cửa ra | |
| `trang_thai.rb` | Giữ các mục, thêm mọi vật liệu | Đọc trạng thái |
| `model_dau.rb` | Khuôn model trống giữ nguyên. Đổi lời cảnh báo và cửa ra | |
| `chu_ky.rb` | Phần đọc và phần so **giữ nguyên quy tắc và ngưỡng** | |
| `gsu.rb` (mới) | Khuôn GSU, so GSU trong bộ nhớ | Mục 5.3, 5.4 |
| `chup_trang_thai.rb` (mới) | A, B, delta tuyệt đối | Mục 5.1, 5.3 |
| `cua_ra.rb` (mới) | Che và ghi. Nơi duy nhất ghi file, Console, hộp thoại | Mục 5.6 |
| `vong_doi.rb` (mới, tách từ `so_huu.rb`) | Trạng thái, mốc, sự kiện, nhận dạng | Mục 3 |
| `api_model.rb` (mới, tách từ `so_huu.rb`) | Nơi **duy nhất** gọi `save`, `save_copy`, `close`, `open_file` | Mục 3.2 |
| `tep_tam.rb` (mới, tách từ `so_huu.rb`) | Sổ tệp tạm | Mục 4.4 |
| `thu_moi_truong.rb`, `sig02.rb`, `dieu_phoi.rb`, `bao_cao.rb`, `ghi.rb` | Sửa theo thiết kế này | |
| `cong_khai.rb` (mới) | Tạo bản công khai | Mục 7.3 |

`thuc_hien.rb` gọi lại một hàm lưu bản "trước"; hàm này do `dieu_phoi.rb` truyền vào, nên không cần sửa `thuc_hien.rb`.

## 9. Kiểm môi trường (lệnh 1)

- Chuẩn bị theo hướng A: `save` model trống, `save_copy` ra file thử, vẽ một cạnh, `save_copy` ra file thứ hai, đóng.
- 80 lần thay model theo 4 cách, 20 lần để yên, như 1.3.1, trong nhịp kín.
- Đạt khi: **cả ba** mốc đúng 80/80; sự kiện đúng 80/80; giá trị trả về đúng 80/80; model mới trống mọi lần; để yên không báo sai lần nào.
- Thêm một chu trình đầy đủ của mục 4.1 trên hình thử nhỏ, gồm delta và GSU. Không đạt thì không chụp ca nào.
- Kết quả chỉ có giá trị cho lần mở SketchUp đó.

## 10. Kiểm thử trước khi chạy thật, và ma trận hồi quy

### 10.1 Giả lập

Bộ giả lập phải được sửa cho **khớp số đo**: đối tượng `Model` không đổi khi thay model; `save_copy` đòi model đã lưu; `save_copy` khi đang sửa thêm GSU; `save` tạo `.skb`; file đang mở bị khóa ghi. Bài cũ của 1.3.1 giữ đủ; bài nào dựa trên giả định đã bị số đo bác bỏ thì giữ tên, ghi rõ lý do đổi kỳ vọng.

Nhóm bài mới tối thiểu:

| Nhóm | Thử gì |
|---|---|
| N1. Vòng đời | Mỗi dòng của bảng 3.2: mỗi điều kiện sai một lần, phải DUT và không gọi thêm API |
| N2. Nhận dạng | Đủ 7 dòng bảng 3.4, gồm từng mốc một bị SketchUp dùng lại |
| N3. Delta | Đủ 7 dòng bảng 5.3; mỗi mục trạng thái đổi một lần trong lúc `save_copy` |
| N4. GSU | Sai từng điều của khuôn; giá trị không rỗng; đổi giữa S và R; dữ liệu đối kháng như dò API |
| N5. Cửa ra | Quét mọi file, Console, hộp thoại: không có giá trị, độ dài, mã băm nào bị cấm, ở mọi nhóm bài |
| N6. Mã hình | Hai file chữ ký có hình khác nhau phải bị bộ so phát hiện sau khi che |
| N7. Lỗi | Lỗi thường và ngắt đột ngột ở từng bước của mục 4.1 và 4.2 |
| N8. Không cắt | 5000 khác biệt vẫn ghi đủ |
| N9. Cô lập | Ca trước để lại từng thứ ở mục 4.3: phải bị phát hiện |
| N10. Kiểm ngược | Gỡ từng lớp bảo vệ, bài thử phải báo hỏng |

### 10.2 Ma trận hồi quy

| Yêu cầu | Thiết kế đáp ứng ở | Giả lập | SketchUp thật |
|---|---|---|---|
| BASE 96 ca | `MA_TRAN_96_CA.md`, mục 4 | N1, N7, N9 | Lệnh 2 (3 ca), lệnh 3 (96 ca) |
| SIG-01 | 5.2, 5.3, 5.4 | N3, N4, N6 | Lệnh 2, 3 |
| SIG-02 | 5.5 | N3, N8, và chín bài | Cuối lệnh 2, 3 |
| BAK-01 | 6.4, 7.1 | N8 | Lệnh 5 |
| BAK-02 | 6.4, 7.4 | Bài cũ | Lệnh 5 |
| BAK-03 | 6.4 | N4 | Lệnh 6 |
| Quyền sở hữu model và file | 3.4, 6.1, 4.4 | N1, N2, N7 | Lệnh 1 |
| Không đóng model người dùng | 6.1, 6.2 (L3) | N2, N7 | Không cố ý gây ra trên máy thật |
| Lỗi và phục hồi | 6.2, 6.3 | N7, N10 | Quan sát khi có |
| File khóa: 23 file plugin, RBZ | 7.4, 8 | Bài cũ | Trước và sau khi chụp |
| Ca, mặt bằng, thực hiện ca không đổi | 8 | So SHA256 ba file với 1.3.1 | |
| Ngưỡng và chuẩn chữ ký không đổi | 5.1 | So nguyên văn phần so của `chu_ky.rb` với 1.3.1 | |
| Che dữ liệu | 5.6, 7.3 | N5 | Quét kết quả thật trước khi công khai |

### 10.3 Thứ tự cổng

Mỗi cổng cần rà soát độc lập, và cổng chạy thật cần **chủ dự án duyệt trực tiếp**:

1. Chốt thiết kế này.
2. Viết mã, bài thử giả lập, kiểm ngược.
3. Rà soát mã.
4. Lệnh 1 trên SketchUp thật, một lần. Dừng, báo cáo.
5. Lệnh 2, ba ca BASE-001, BASE-064, BASE-085. Dừng, báo cáo.
6. Lệnh 3, đủ 96 ca. Rồi lệnh 5, 6.
7. Đủ BASE 96/96, SIG-01/02, BAK-01 đến 03 thì chủ dự án mới xét cho sửa mã plugin.

## 11. Chưa có bằng chứng thực nghiệm

| # | Chưa biết | Kiểm chứng ở | Nếu sai |
|---|---|---|---|
| C-1 | Gọi API liền nhau trong một khối lệnh, không trả quyền cho SketchUp | Lệnh 1 | Từ chối chụp; xét phương án B |
| C-2 | Chu trình lặp nhiều lần. Mới đo 4 lần thay model mỗi loại, trong một phiên | Lệnh 1, 80 lần | Từ chối chụp |
| C-3 | Model lớn, có component, vật liệu, tag, thuộc tính của plugin | Lệnh 2 | SIG-01 báo, lượt dừng |
| C-4 | `LastModifiedByKey` có giá trị (khi đăng nhập tài khoản), và giá trị này có đổi giữa hai lần `save_copy` không | Lệnh 2, chỉ ghi "đổi" hay "không" | Lượt dừng ở L2. Không tự nới quy tắc |
| C-5 | Thứ tự cạnh, đỉnh sau khi lưu và mở lại model lớn | Lệnh 2 | Không ảnh hưởng: bộ so không phụ thuộc thứ tự |
| C-6 | Camera, bóng, style, trục của model có thang có giữ y nguyên khi mở lại không (S7) | Lệnh 2 | SIG-01 không đạt. Báo cáo rõ mục nào, chờ quyết định |
| C-7 | `save_as` mẫu và `definitions.load` ở BUG-03, BUG-09 có đưa GSU vào definition không | Chỉ thấy khi chạy ca BASE-087, BASE-093 | Có sẵn ở A thì so bình thường; xuất hiện do `save_copy` thì dừng |
| C-8 | `save_copy` giữa hai thao tác của plugin có ảnh hưởng Undo hay `abort_operation` ở BUG-06 không | BASE-090 | Kết quả `rail` không đổi sẽ sai và bị báo |
| C-9 | SketchUp giữ được phép dời 0,02 mm sau khi lưu | SIG-02 a, i | CHƯA ĐỦ BẰNG CHỨNG, SIG-02 không đạt |
| C-10 | Thời gian một ca, và Windows có báo "Not Responding" không | Lệnh 2 | Báo cáo trước khi chạy đủ 96 |
| C-11 | Sự kiện và mốc khi các extension khác đang bật | Không thử. Chỉ chạy với LQD_Stair | |

Các dòng C-1 đến C-9 là **giả định phải kiểm chứng trong GĐ1**.

## 12. Rủi ro và biện pháp

### 12.1 Có thể ảnh hưởng dữ liệu người dùng

| Rủi ro | Biện pháp | Còn lại |
|---|---|---|
| Đóng nhầm model của người dùng | Trống đủ 12 mục và gõ `DONG`; nhịp kín; nhận dạng năm dấu hiệu trước mỗi lần đóng; không rõ thì không đóng | Hệ phân loại đã nạp và hình watermark trong style không đọc được bằng API 2022. Hộp cảnh báo nói rõ |
| `save` ghi vào chỗ sai | Chỉ một nơi gọi `save`; đường dẫn phải nằm trong thư mục tạm của phiên và chưa tồn tại | |
| Người dùng mở, vẽ giữa hai ca | So model nghỉ trước mọi lệnh API; lệch thì dừng, để nguyên | |
| Hộp thoại của plugin khác bật giữa nhịp | Chỉ nạp LQD_Stair khi chụp | Không kiểm được từng lệnh bên trong plugin |
| Danh sách Recent files bị đầy tên tệp tạm | Báo trước trong hộp cảnh báo và hướng dẫn | **Không khôi phục được.** Người dùng nên ghi lại danh sách nếu cần |
| Template và extension bị đổi để chạy | Script chuẩn bị ghi cấu hình cũ, script khôi phục kiểm lại đủ | Cần khởi động lại SketchUp hai lần, như đã làm |

### 12.2 Có thể làm sai lệch SIG-01, SIG-02

| Rủi ro | Hướng sai | Biện pháp |
|---|---|---|
| Đọc chữ ký sau `save_copy` che mất thay đổi do `save_copy` gây ra | Đạt giả | Delta A và B so tuyệt đối trên toàn bộ trạng thái |
| Coi GSU là ngoại lệ chung | Đạt giả | Không có ngoại lệ trong bộ so; chỉ bảng 5.3 |
| Che dữ liệu làm mất khác biệt | Đạt giả | So dữ liệu gốc trong bộ nhớ (S4, S5) trước, rồi mới so bản đã che (S6) |
| Nhãn hình trùng tên giữa hai file | Đạt giả | Dùng mã băm nội dung đã che, bài N6 |
| Cắt danh sách khác biệt | Đạt giả hoặc thiếu báo cáo | Mục 7.2, bài N8 |
| Thứ tự cạnh, đỉnh đổi | Hỏng giả | Bộ so không phụ thuộc thứ tự; không so mã băm |
| Ảnh làm đổi camera | Hỏng giả | Chụp ảnh trước A |
| Người dùng đăng nhập, đăng xuất tài khoản giữa lượt | Hỏng giả | Hướng dẫn không đổi tài khoản trong lúc chạy. Có đổi thì dừng |
| Đối chiếu hai lượt chụp ở hai tài khoản khác nhau | Không so được `LastModifiedByKey` | Báo cáo ghi rõ mục này không so được giữa hai lượt. Không phải dữ liệu của plugin |

## 13. Ngoài phạm vi

Không sửa plugin, RBZ, `do_api.rb`, ngưỡng, ID, danh sách ca, tài liệu 2.5. Không bắt đầu GĐ1 phần sửa mã, không sang GĐ2.

## 14. Cần ChatGPT chốt

1. **Nhịp kín hay tách nhịp?** Đề xuất giữ nhịp kín, để lệnh 1 đo trước, phương án B chỉ dùng khi lệnh 1 không đạt (mục 3.3).
2. **Mở bản chép của file kết quả**, không mở thẳng file kết quả (mục 4.1). Chấp nhận không?
3. **Công khai một mã SHA256 của bảng `SHA256SUMS` riêng tư** để chứng minh toàn vẹn (mục 7.4). Có phù hợp quy tắc ở 027 không?
4. **Lỗi L2** (delta, GSU hoặc SIG-01 không đạt ở một ca): đề xuất dừng cả lượt, thay vì ghi không đạt rồi qua ca sau như 1.3.1. Lý do: lỗi loại này thường lặp lại ở mọi ca. Đồng ý không?
