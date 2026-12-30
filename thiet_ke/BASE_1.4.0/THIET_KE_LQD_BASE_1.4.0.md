# Thiết kế LQD BASE 1.4.0

| | |
|---|---|
| Ngày | 30/12/2026 |
| Bản | Sửa lần 1, theo FIX-01 đến FIX-09 ở `trao_doi/032_tu_chatgpt.md` |
| Trạng thái | **ĐẠT, cổng G1 (`trao_doi/034_tu_chatgpt.md`).** Mã ở `LQD_BASE_1.4.0/`, chờ rà soát lại cổng G2 sau `trao_doi/036_tu_chatgpt.md`. Chưa chạy SketchUp, chưa phải nghiệm thu GĐ1 |
| Căn cứ giao việc | `trao_doi/030_tu_chatgpt.md`, `trao_doi/032_tu_chatgpt.md` |
| Thay cho | `thiet_ke/THIET_KE_LQD_BASE_1.3.1.md` ở phần vòng đời model, SIG-01 và bằng chứng. Phần còn lại của 1.3.1 vẫn dùng |
| Đi kèm | `MA_TRAN_96_CA.md`, `BANG_80_LAN_LENH_1.md`, `DOI_CHIEU_YEU_CAU.md` |

"KT" là `REGRESSION_TEST_PLAN.md` 2.5. "Dò API" là `ket_qua_sketchup_that/do_api_lan_2/`.

## 0. Tóm tắt

1. **Hướng A:** lưu model trống thành file tạm, dựng thang, `save_copy` ra file kết quả, đóng, mở lại một bản chép để đối chiếu.
2. **SIG-01:** so trạng thái ngay trước và ngay sau `save_copy`, chỉ cho phép `GSU_ContributorsInfo` xuất hiện đúng khuôn. Chữ ký chuẩn đọc sau `save_copy`. File mở lại phải khớp chữ ký đó, và từ điển này được so riêng, chính xác, trong bộ nhớ.
3. **Nhận dạng model** bằng ba mốc cùng lúc, đường dẫn, nội dung và sự kiện. Không dùng đối tượng `Model`.
4. **Giữ nguyên:** 96 ID, danh sách ca, cách thực hiện ca, chuẩn chữ ký, ngưỡng 0,01 mm, khuôn model trống, plugin và RBZ.
5. **Rà 1.3.1 tìm thấy 12 chỗ phải sửa** (mục 2). Nặng nhất: 1.3.1 không thể chạy vì gọi `save_copy` trên model chưa lưu; và nó cắt bớt danh sách khác biệt khi ghi báo cáo.
6. Bốn câu hỏi của bản trước đã được chốt ở 032. Điểm phát sinh từ FIX-01 đã được chốt ở 034. Lệnh 2 chụp năm ca theo 036 (mục 14.2).

## 1. Căn cứ

### 1.1 Tài liệu đã đối chiếu

`REGRESSION_TEST_PLAN.md`, `DEVELOPMENT_ROADMAP.md`, `DECISIONS_QD_DK.md`, `BUG_REPORT.md` bản 2.5; thiết kế, mã nguồn, `HUONG_DAN.md` và `GIOI_HAN.md` của BASE 1.3.1; mã plugin 1.30.1; kết quả hai lần dò API; `trao_doi/001` đến `034`.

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
| P-11 | `moi_truong.rb`, `kiem` | Chỉ ghi lại danh sách extension đang bật, không từ chối | Có extension khác là không chạy, mục 9.1 |
| P-12 | `dieu_phoi.rb`; `thuc_hien.rb`, ca BUG-02 | Biến `@rail_stair` của plugin giữ thẳng một group trong model. Ca lỗi giữa chừng thì biến còn trỏ tới group đã mất | Chụp và trả lại từ bên ngoài, mục 4.5. `thuc_hien.rb` không sửa |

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
  DA_LUU --> NHAP: ca có bản _truoc, xác nhận lại rồi sửa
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
  MO --> MO: chỉ lệnh 1, mở đè file thử khác
  DUT --> [*]: xử lý theo mục 6.2, báo cáo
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
| DUT | Bất kỳ | Mặc định **không chắc: không đóng, không lưu, không sửa**. Chỉ được đóng khi lỗi là L2, L4 hoặc L5, nhận dạng vẫn đủ theo mục 3.4 và còn ghi được nhật ký |

### 3.2 Bảng chuyển trạng thái

Mọi điều kiện sau đều phải đạt. Sai một điều là DUT, theo mục 6.2.

| Từ, đến | Lệnh | Điều kiện trước | Điều kiện sau | Căn cứ |
|---|---|---|---|---|
| NGHI, KIEM, TRONG | (đọc) | Không có sự kiện lạ. Hàng đợi còn giữ khóa | Ba mốc khớp; trạng thái đầy đủ bằng lần chụp cuối; trống theo đủ 12 mục | Đ-8, Đ-11 |
| TRONG, NHAP | `save(tệp_tạm)` | Trống theo 12 mục, đọc ngay trước khi gọi. Tệp tạm chưa tồn tại, nằm trong thư mục tạm của công cụ | Trả về `true`; tệp có thật, khác rỗng, có SHA256; `path` đúng tệp tạm; `modified?` là false; ba mốc giữ nguyên; **chỉ** đường dẫn đổi | Đ-1 |
| NHAP, DA_LUU | `save_copy(tệp_kết_quả)` | Tệp kết quả chưa tồn tại. Ba mốc và đường dẫn khớp. Đã chụp trạng thái A | Trả về `true`; tệp có thật, khác rỗng, có SHA256; `path` không đổi; ba mốc giữ nguyên; delta A, B đạt mục 5.3 | Đ-2, Đ-3, Đ-4 |
| DA_LUU, NHAP (chỉ ca có `_truoc`) | (chỉ đọc, không gọi API nào) | Đủ mục 3.2.1 | Vẫn cùng model, cùng chủ, cùng tệp tạm | Đ-4 |
| NHAP hoặc DA_LUU hoặc MO, đến DONG, đến TRONG | `close(true)` | Ba mốc, đường dẫn khớp; nội dung và trạng thái bằng lần công cụ đọc cuối; không có sự kiện lạ | Trả về `nil`; `path` rỗng; `modified?` là false; **cả ba** mốc cũ không còn khớp; đúng một `onNewModel` với đường dẫn rỗng; trống theo 12 mục; từ điển bằng model trống đầu phiên | Đ-5, Đ-8, Đ-10 |
| TRONG, MO | `open_file(bản_chép, with_status: true)` | Trống theo 12 mục, đọc ngay trước khi gọi. Bản chép có SHA256 bằng tệp kết quả | Trả về Integer thuộc hai mã thành công; `path` đúng bản chép; `modified?` là false; cả ba mốc của model trống không còn khớp; đúng một `onOpenModel` đúng đường dẫn | Đ-6, Đ-8, Đ-10 |
| MO, MO (**chỉ lệnh 1**) | `open_file` mở đè lên file thử đang mở | File thử đang mở có `modified?` là false, nội dung bằng lúc mở | Như dòng trên, so với mốc của file thử trước | **Chưa đo**, C-12. BASE không dùng cách này khi chụp |
| TRONG, NGHI | (đọc) | Không còn model hay tệp tạm nào của ca | Chụp lại trạng thái đầy đủ làm chuẩn cho nhịp sau | Đ-11 |

Trước khi bắt đầu, phải đọc được đủ `LOAD_STATUS_SUCCESS` và `LOAD_STATUS_SUCCESS_MORE_RECENT`, là hai Integer khác nhau. Thiếu thì không chạy.

Mọi lệnh API trong bảng còn phải theo quy tắc nhật ký ở mục 7.5: chưa ghi được dòng "trước khi gọi" thì không gọi.

#### 3.2.1 Chuyển DA_LUU về NHAP ở ca có `_truoc`

Đây là chuyển trạng thái **nội bộ, trên cùng model đang mở**.

1. **Không gọi** `save`, `save_copy`, `close`, `open_file`. Không đổi quyền sở hữu, không đổi tệp tạm, không chụp mốc mới.
2. A, B, delta và chữ ký S của `_truoc` đã được **ghi ra file và giữ trong bộ nhớ** tới hết ca. Chuỗi của file cuối dùng bộ riêng (A2, B2, S2), không ghi đè.
3. **Trước khi cho sửa**, đọc lại và xác nhận: ba mốc khớp; đường dẫn đúng tệp tạm; không sự kiện lạ; trạng thái đầy đủ **bằng tuyệt đối B**, gồm cả GSU.
   - Mốc, đường dẫn hoặc sự kiện lệch: L3.
   - Danh tính đúng nhưng nội dung hoặc trạng thái khác B: L2.
4. Thao tác sửa chạy đúng theo danh sách ca đã khóa.
5. **Sau khi sửa**, xác nhận lại danh tính như bước 3, và GSU **bằng tuyệt đối** GSU của B. Khác là L2.
6. Phần thay đổi do thao tác sửa là hành vi của bản 1.30.1 cần ghi lại, nên được phép. Khác biệt S và S2 được ghi đủ vào `_delta.json` để đối chiếu. Thứ không thuộc phạm vi thao tác thì là L2:
   - Mọi ca: đường dẫn, trục, đơn vị, scene, mặt cắt, tên và mô tả model.
   - Bảy ca DOILC: thêm toàn bộ thân thang, tức mọi group con không phải lan can.
7. Chạy lại **đầy đủ** chuỗi A2, `save_copy`, B2, delta, S2 cho file cuối.

### 3.3 Chờ model ổn định

- **Nhịp kín:** cả ca chạy liền trong một khối lệnh, như 1.3.1 đã được duyệt. Giữa hai nhịp chỉ có model nghỉ, nên người dùng không thể vẽ vào model tạm rồi bị mất.
- **"Ổn định" nghĩa là:** đủ điều kiện sau ở mục 3.2, **và** hai lần đọc đầy đủ liên tiếp cho kết quả bằng nhau.
- **Không chờ bằng `sleep`.** Trong một khối lệnh SketchUp không xử lý việc khác, nên `sleep` không làm model ổn định thêm.
- **Đọc ổn định nhưng không đủ điều kiện ở mục 3.2:** DUT, xếp loại theo mục 6.2. Cũng không đọc lại để chờ đủ.
- **Hai lần đọc khác nhau:** chuyển DUT ngay, và:
  - không đọc lần thứ ba, không lặp để chờ;
  - không gọi thêm API nào để làm trạng thái ổn định;
  - xử lý như L3: trạng thái đang đổi thì không chắc quyền sở hữu, nên **không đóng model**;
  - ca **không** được ghi là hoàn thành; hồ sơ ghi `KHÔNG ỔN ĐỊNH`, ở lệnh API nào;
  - ghi đủ hai lần đọc và chỗ khác nhau, qua lớp che;
  - không ghi được bằng chứng này thì ghi nhận chính lỗi ghi đó theo mục 7.5, rồi dừng.
- **Ổn định muộn được bắt ở nhịp sau:** nhịp kế tiếp bắt đầu bằng việc so model nghỉ với lần chụp cuối.

**Điểm chưa đo, quan trọng nhất:** lần dò API trả quyền cho SketchUp khoảng 1 giây sau **mỗi** lệnh. Nhịp kín gọi `save`, `save_copy`, `close`, `open_file` liền nhau, không trả quyền. Đ-11 cho thấy trạng thái đúng ngay khi API trả về, nhưng **chưa chứng minh lệnh kế tiếp chạy đúng khi gọi liền**. Vì vậy:

1. Lệnh 1 phải đo đúng cách gọi này, 80 lần thay model, **trước** khi chụp ca nào. Không đạt thì từ chối chụp.
2. Nếu không đạt thì **dừng và báo cáo, không tự chuyển** sang cách khác. **Phương án dự phòng B**, để xem xét sau: tách nhịp sau mỗi lần `save`, `close`, `open_file`, có chụp trạng thái đầy đủ trước khi trả quyền và so lại khi nhận quyền; lệch thì dừng, không đóng. Đây đúng là cách dò API đã chạy 17/17. Phương án B phải được rà soát và phê duyệt riêng (032, câu 1).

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
  C->>F: Kiểm SHA256 file kết quả, chép ra bản tạm, kiểm SHA256 bản chép
  C->>S: open_file(bản tạm)
  C->>S: Đọc hai lần, được R
  C->>C: So R với S trong bộ nhớ, so GSU riêng
  C->>C: So R đã che với chữ ký đọc lại từ file
  C->>S: close(true), kiểm model mới trống
  C->>F: Xóa tệp tạm của ca, ghi hồ sơ sau cùng
  C->>S: Chụp model nghỉ cho ca sau
```

- **Ảnh chụp trước A**, vì chụp ảnh có đổi camera. Từ A trở đi công cụ không sửa gì.
- **Mở bản chép, không mở thẳng file kết quả** (đã chốt ở 032, câu 2). Trình tự ở mục 4.6.

### 4.2 Ca có thao tác sửa (16 ca)

1. `save` file tạm, dựng, rồi chạy **trọn chuỗi A, `save_copy`, B, delta, S** cho `_truoc.skp`.
2. Chuyển về NHAP đúng theo mục 3.2.1, rồi thực hiện thao tác sửa của ca.
3. Chụp ảnh, chạy lại trọn chuỗi A2, `save_copy`, B2, delta, S2 cho file cuối. Lúc này `GSU_ContributorsInfo` đã có từ bước 1 nên **phải không đổi** (Đ-4).
4. Đóng. Mở và đối chiếu bản chép của `_truoc.skp` với S của nó, đóng, rồi tới file cuối.

Sau khi `save_copy` bản `_truoc`, từ điển này nằm trong model lúc plugin sửa tiếp. Plugin 1.30.1 không đọc từ điển này, không đọc đường dẫn hay `modified?` của model (đã rà mã), nên không ảnh hưởng hành vi được ghi lại.

### 4.3 Cô lập giữa hai ca

Trước khi qua ca sau, phải đủ:

- Model nghỉ mới, trống theo 12 mục, từ điển bằng model trống đầu phiên. Vì `close(true)` tạo model mới, definition, vật liệu, tag của ca trước không còn. Công cụ **không** dọn bằng cách xóa hay purge.
- Không còn tệp tạm của ca, không còn model tạm trong sổ.
- Hộp thoại và đường dẫn thư viện của plugin đã được trả lại như cũ.
- Biến nội bộ của plugin đạt mục 4.5.
- Vùng chọn trống, không còn công cụ của plugin đang bật.
- Ca BUG-03 và BUG-09 dùng thư viện mẫu riêng của lượt. Mỗi ca có thư mục mẫu riêng theo ID, để ca sau không nhận mẫu cũ.

Thiếu một điều thì dừng cả lượt.

### 4.4 Tệp tạm

| Tệp | Tạo | Xóa |
|---|---|---|
| `nhap_*.skp`, `.skb` | `save` ở đầu ca | Sau khi đã đóng và mốc cũ hết khớp |
| `mo_*.skp` | Chép từ file kết quả | Sau khi đã đóng |
| Tệp của SIG-02 h, i | `save_copy` | Trong khối dọn dẹp của từng bài |

Công cụ chỉ xóa tệp nằm trong thư mục tạm **do chính phiên này tạo** và có tên trong sổ tệp tạm. Tệp lạ trong thư mục đó thì để nguyên và báo.

### 4.5 Biến nội bộ của plugin

Đã rà mã plugin 1.30.1. Những biến còn sống giữa hai lần dựng:

| Biến | Chứa gì | Có giữ đối tượng trong model không |
|---|---|---|
| `PickTool.@@last` | Hash thông số lần dựng gần nhất: tên kiểu, tên mẫu (String), chiều dài (Length), số bậc (Integer). Plugin luôn thay bằng Hash mới, không sửa tại chỗ | **Không** |
| `LQD_Stair.@rail_stair` | Thang mà bảng lan can đang gắn | **Có**, một Group. Ca BUG-02 có gán biến này |
| `@rail_dialog`, `@song_dialog`, `TypeDialog.@dialog` | Cửa sổ của plugin | Không, nhưng là cửa sổ đang mở |

**Trước phiên:**

1. `@rail_stair` và ba biến cửa sổ phải là `nil` hoặc chưa có. Khác đi nghĩa là plugin đã được dùng trong lần mở SketchUp này: **từ chối chạy**, yêu cầu khởi động lại SketchUp. Công cụ không tự gán lại.
2. Chụp `@@last`: ghi nhớ "chưa có biến", `nil`, hoặc một bản sao sâu, đóng băng.
3. Duyệt mọi phần tử của `@@last`. Chỉ chấp nhận `nil`, true, false, Integer, Float, Length, String, Symbol, và Array, Hash chứa chúng. Gặp bất kỳ loại nào khác, nhất là Entity hay Model: **từ chối chạy**.

**Sau mỗi ca, trong khối dọn dẹp, trước khi đóng model:**

4. Trả `@@last` về đúng tình trạng đã chụp. Lúc đầu chưa có biến thì xóa biến, không để lại `nil`.
5. Trả `@rail_stair` về đúng tình trạng đã chụp, là `nil` hoặc chưa có. Vì bước 1 đã bảo đảm giá trị cũ không phải đối tượng, công cụ **không bao giờ gán lại một tham chiếu**, dù còn sống hay đã chết.
6. **Xác nhận bằng cách đọc lại**, không tin rằng đã gán là xong: có hay chưa có biến, kiểu của từng phần tử và từng giá trị đều phải bằng bản đã chụp; ba biến cửa sổ vẫn là `nil`.
7. Không đạt bước 6: dừng cả lượt, nêu tên biến và kiểu, không gán giá trị mặc định nào.

Công cụ không đụng biến nào khác của plugin. Đọc và trả lại đều qua `class_variable_*`, `instance_variable_*`, không gọi hàm của plugin.

### 4.6 Từ file kết quả tới bản chép

1. File kết quả có thật, SHA256 bằng lúc vừa lưu.
2. Tạo tên bản chép ngẫu nhiên trong thư mục tạm của phiên, ghi vào **sổ tệp tạm trước**, rồi mới chép.
3. SHA256 của bản chép bằng SHA256 của file kết quả. Khác thì không mở, L2.
4. Mở bản chép.
5. Hồ sơ ca ghi quan hệ: file kết quả nào, bản chép nào, hai SHA256, lúc chép, lúc mở, lúc xóa.
6. Chỉ xóa bản chép sau khi model đã đóng **và** model mới đã được xác nhận trống.
7. File kết quả đặt chỉ đọc, không bao giờ được truyền cho `open_file`. Hàm mở từ chối mọi đường dẫn ngoài thư mục tạm của phiên.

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

### 5.3 Quy tắc GSU và delta

**Quy tắc GSU duy nhất, dùng ở mọi thời điểm của file có hình:**

| | |
|---|---|
| Chỗ được phép | **Đúng cấp model.** Không nơi nào khác |
| Khóa | Đúng hai khóa: `LastModifiedByKey` là String, kể cả rỗng; `VersionKey` là Integer, đúng 1000 |
| Không được có | Khóa thừa, khóa thiếu, từ điển con |
| Nằm ở definition, component, group, mặt, cạnh, vật liệu, tag, style, scene hay bất kỳ đâu khác | **Không đạt, kể cả khi đã có sẵn trong A** |
| Sai khuôn ở bất kỳ thời điểm nào | **Không đạt** |

Phép kiểm "có ở nơi khác không" chạy trên **toàn bộ** trạng thái đầy đủ, ở A, B và R, không chỉ ở phần khác nhau giữa chúng.

**Delta:** so toàn bộ A với B, liệt kê **mọi** chỗ khác, rồi mới xét. Không có danh sách bỏ qua.

| # | GSU cấp model ở A | GSU cấp model ở B | GSU ở nơi khác, trong A hoặc B | Kết quả |
|---|---|---|---|---|
| 1 | Không có | Không có | Không | Đạt (gặp khi model chưa sửa, Đ-4) |
| 2 | Không có | Đúng khuôn | Không | **Đạt.** Đây là khác biệt duy nhất được chấp nhận |
| 3 | Có, đúng khuôn | Giống hệt A | Không | Đạt |
| 4 | Không có | Sai khuôn | Bất kỳ | Không đạt |
| 5 | Có, đúng khuôn | Khác A, hoặc mất | Bất kỳ | Không đạt |
| 6 | Có, sai khuôn | Bất kỳ | Bất kỳ | Không đạt |
| 7 | Bất kỳ | Bất kỳ | **Có** | Không đạt |

Mọi khác biệt ngoài dòng 2, gồm cả `modified?`, đường dẫn, camera, hình, definition, vật liệu, tag, thuộc tính, `persistent_id`, đều là **không đạt**. Mục không đọc được cũng là không đạt.

Khuôn này tách khỏi khuôn model trống; khuôn model trống của BASE **không đổi**.

### 5.4 Xử lý GSU ở từng thời điểm

| Thời điểm | Được phép | Không được phép |
|---|---|---|
| Model trống đầu phiên, model nghỉ, model mới sau `close` | Theo khuôn model trống đã duyệt, không nới | Mọi thứ khác |
| `save` file tạm lúc trống | Không đổi gì | Xuất hiện hoặc đổi: dừng |
| Trong lúc plugin dựng, sửa | Trước `save_copy` đầu tiên: chưa có. Sau đó: bằng tuyệt đối GSU của B | Xuất hiện, đổi, mất, hoặc nằm ngoài cấp model: không đạt |
| `save_copy` | Dòng 1, 2, 3 của bảng delta | Dòng 4 đến 7 |
| Sau `open_file` | Chỉ ở cấp model, đúng khuôn, và giống hệt S: cùng khóa, cùng kiểu, cùng giá trị, so trong bộ nhớ | Khác bất cứ gì, hoặc có ở nơi khác: không đạt |
| Bài gài lỗi SIG-02 | Như trên, ở cả bản gốc và bản gài | |
| BAK-03 | Cả hai bản đúng quy tắc 5.3 và giống hệt nhau, so trong bộ nhớ, mục 6.5 | Như dòng trên |

"Trước `save_copy` đầu tiên: chưa có" áp dụng khi model trống đầu ca không có từ điển này. Nếu template mang sẵn từ điển đúng khuôn, nó phải giữ nguyên suốt ca.

Không giả định `LastModifiedByKey` rỗng. Giá trị thật được giữ trong bộ nhớ của phiên để so, và bỏ khi hết ca.

### 5.5 SIG-02

Giữ nguyên chín bài và điều kiện ở KT mục 3.3. Thay đổi duy nhất là cách lưu:

- Bài a đến g gài trên bản chép đang mở rồi hủy thao tác. Sau khi hủy, chữ ký phải trở lại bằng bản gốc.
- Bài h, i dùng chuỗi A, `save_copy`, B như mọi lần lưu khác, nên cũng bị kiểm delta. Model đã có đường dẫn (mở từ bản chép) nên không cần `save`.
- Bài h phải ra **đúng một** khác biệt. File nguồn đã có GSU, nên từ điển này không được tạo thêm khác biệt.
- Ngưỡng 0,01 mm không nới. SketchUp không giữ được phép dời 0,02 mm thì ghi CHƯA ĐỦ BẰNG CHỨNG, và SIG-02 không đạt.

### 5.6 Che dữ liệu khi ghi ra ngoài

Áp dụng bài học API-08 đến API-14:

- **Một cửa ra duy nhất.** Mọi thứ ghi ra file, Console, hộp thoại, thanh trạng thái đều đi qua một lớp che, **trước khi** ghi. Không có nhật ký thô nào chờ bước công khai mới che. Không nơi nào khác được gọi hàm ghi trực tiếp; bài thử quét mã nguồn để bắt đường ghi tắt.
- **`LastModifiedByKey`, ở bất kỳ từ điển nào, và khóa thừa của GSU:** chỉ ghi kiểu dữ liệu và kết luận giống hay khác. Không ghi giá trị, độ dài, mã băm ra **bất kỳ** đầu ra nào, kể cả nhật ký trên máy. Tên khóa thừa thay bằng nhãn trung tính.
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
| L1. Ca hỏng, vòng đời còn sạch | Plugin không dựng được, thiếu ô nhập, ghi ảnh lỗi | LỖI, giữ thư mục và nhật ký | Qua ca sau **chỉ khi đạt đủ mục 6.2.1**, thiếu một điều là dừng | Đóng, vì vẫn chắc chắn là của công cụ |
| L2. Bằng chứng không tin được | Delta sai, GSU sai, SIG-01 không khớp, SHA256 đổi, thiếu dòng nhật ký | KHÔNG ĐẠT, xử lý theo mục 6.2.2 | **Dừng** | Đóng nếu nhận dạng vẫn chắc chắn và còn ghi được nhật ký |
| L3. Không chắc model là của ai | Mốc lẫn lộn, sự kiện lạ, trạng thái không ổn định hoặc đổi ngoài dự kiến | LỖI | **Dừng** | **Để nguyên: không đóng, không lưu, không sửa** |
| L4. API sai | `save` khác `true`, `open_file` sai mã, model mới không trống | LỖI | **Dừng** | Như L2 hoặc L3 tùy nhận dạng |
| L5. Bị ngắt | Interrupt, lỗi hệ thống | LỖI | **Dừng**, ném tiếp lỗi gốc | Như L2 hoặc L3 |

Gặp nhiều loại cùng lúc thì lấy loại nặng hơn, theo thứ tự L3, L5, L4, L2, L1. Không xác định được loại thì coi là L3.

#### 6.2.1 Điều kiện để qua ca sau khi gặp L1

Kiểm theo thứ tự, **đủ cả chín** mới được qua ca sau:

1. Bằng chứng của ca lỗi đã ghi đủ: lỗi, vết lỗi, bước đang làm, nhật ký API, hộp thoại của plugin.
2. Trước khi đóng, quyền sở hữu vẫn chắc chắn theo mục 3.4; đã đóng xong model tạm.
3. Model mới sau `close(true)` trống theo đủ 12 mục.
4. Ba mốc cũ đều hết khớp, và ba mốc của model mới đọc hai lần đều khớp.
5. Thư mục tạm không có tệp nào ngoài sổ.
6. Mọi tệp tạm trong sổ của ca đã được xóa và xác nhận đã xóa.
7. Hộp thoại, đường dẫn thư viện của plugin đã trả lại; không còn công cụ nào của plugin đang bật.
8. Biến nội bộ của plugin đạt mục 4.5, bước 6.
9. Đã chụp lại model nghỉ làm chuẩn cho ca sau, đọc hai lần bằng nhau.

Thiếu bất kỳ điều nào: **dừng cả lượt**, và ca được xếp lại thành L2 hoặc L3 tùy điều bị thiếu. Không dùng nhãn L1 khi đã có rủi ro về quyền sở hữu hoặc bằng chứng.

#### 6.2.2 Khi gặp L2

Đã chốt ở 032, câu 4: ghi đủ bằng chứng của ca; ghi rõ bước và nguyên nhân; đánh dấu lượt **CHƯA HOÀN THÀNH**; không chạy ca sau; không chạy lại ca lỗi; không bỏ qua khác biệt; không nới quy tắc GSU hay chữ ký; không hạ thành cảnh báo.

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
| BAK-03 | Mở lại từ bản sao lưu, so chữ ký, đi theo danh sách 96 ca | Mở **cả** bản gốc lẫn bản sao lưu để so GSU trong bộ nhớ, vì file chữ ký không chứa giá trị này. Trình tự ở mục 6.5 |

BAK-03 vì vậy mở 224 lần thay vì 112. Không ghi mã băm của `LastModifiedByKey` để thay thế, vì 030 cấm.

### 6.5 Trình tự BAK-03

**Vòng kiểm file, chưa mở gì:** đi hết 96 ca, 112 cặp SKP. Mỗi cặp phải có đủ hồ sơ, đủ hai file, đủ file chữ ký, đúng SHA256. Liệt kê **mọi** chỗ thiếu trong một lần. Có một chỗ thiếu là BAK-03 không đạt và **không mở file nào**.

**Vòng mở file:** mỗi cặp là một nhịp kín, theo đúng thứ tự:

| Bước | Việc | Phải đạt |
|---|---|---|
| 1 | SHA256 file gốc | Bằng hồ sơ |
| 2 | SHA256 file sao lưu | Bằng hồ sơ |
| 3 | So hai file | SHA256 bằng nhau |
| 4 | Chép file gốc ra bản tạm G | Theo mục 4.6 |
| 5 | SHA256 bản tạm G | Bằng file gốc |
| 6 | Mở G | Mục 3.2 |
| 7 | Đọc chữ ký và GSU của G hai lần; so G đã che với file chữ ký | Hai lần bằng nhau; không khác biệt; GSU đúng quy tắc 5.3 |
| 8 | Đóng G | Mục 3.2 |
| 9 | Xác nhận model mới trống; xóa G | Đủ 12 mục |
| 10 | Chép file sao lưu ra bản tạm L | Theo mục 4.6 |
| 11 | SHA256 bản tạm L | Bằng file sao lưu |
| 12 | Mở L | Mục 3.2 |
| 13 | Đọc chữ ký và GSU của L hai lần; so L với G **trong bộ nhớ**, dữ liệu gốc; so L đã che với file chữ ký | Không khác biệt nào; GSU giống hệt G |
| 14 | Đóng L | Mục 3.2 |
| 15 | Xác nhận model mới trống; xóa L | Đủ 12 mục |
| 16 | Ghi kết luận của cặp này, bỏ GSU khỏi bộ nhớ | Ghi thành công |

- Mỗi lúc chỉ có **một** model mở. Dữ liệu của G giữ trong bộ nhớ tới bước 13, model G thì đã đóng từ bước 8.
- Bất kỳ bước nào không đạt: **dừng BAK-03**, không mở file còn lại. Các cặp chưa tới ghi `CHƯA KIỂM`, không ghi đạt.
- BAK-03 đạt khi đủ 112 cặp đạt.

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

Cách ghi `_su_kien.jsonl` ở mục 7.5.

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
4. **Cam kết không lộ dữ liệu:** bản công khai chỉ nêu một mã duy nhất, là SHA256 của chính file `SHA256SUMS` riêng tư. Sau này có thể chứng minh bộ đầy đủ không bị thay, mà không công khai SHA256 của SKP nào. Đã chốt ở 032, câu 3.
   - **Giới hạn phải ghi kèm:** mã này chỉ cam kết tính toàn vẹn của chính file `SHA256SUMS`. Nó **không** chứng minh nội dung các file đúng, đủ hay đã được kiểm thử. Người kiểm tra cần có bản `SHA256SUMS` đáng tin cậy để đối chiếu.
   - Không công khai SHA256 hay cỡ của từng SKP, đường dẫn, tọa độ, tên template, danh sách extension, thông tin cá nhân, giá trị GSU.
   - Quét lại **toàn bộ** bản công khai trước khi phát hành. Còn dữ liệu bị cấm thì không tạo bản nào.

### 7.5 Ghi nhật ký trước và sau API

Áp dụng cho `save`, `save_copy`, `close`, `open_file`, ở mọi lệnh.

| Bước | Việc | Nếu lỗi |
|---|---|---|
| 1 | Ghi dòng "trước": số thứ tự, bước, lệnh, tham số đã che, trạng thái vòng đời. Ghi xuống đĩa thật (`flush`, `fsync`), rồi kiểm cỡ file đã tăng đúng | **Không gọi API.** Dừng lượt |
| 2 | Gọi API | Lỗi API vẫn ghi ở bước 3 |
| 3 | Ghi ngay dòng "sau", cùng số thứ tự: giá trị trả về hoặc ngoại lệ đã che, thời gian, sự kiện, đường dẫn, ba mốc | Đánh dấu bước **THIẾU BẰNG CHỨNG**, L2, dừng lượt |

- Bước thiếu một trong hai dòng thì **không** được tính là hoàn thành, dù API đã thành công.
- **Không ghi được nhật ký thì cũng không đóng được model**, vì `close` là một lệnh API và cần dòng "trước". Khi đó công cụ để nguyên model tạm, không xóa tệp tạm của nó, và báo bằng hộp thoại đã che: tên tệp tạm, bước đang dở, lỗi ghi. Người dùng tự đóng.
- Lúc mở lại lượt dở, dòng "trước" không có dòng "sau" cho biết SketchUp dừng ở đâu.
- Số thứ tự liên tục trong cả lượt. Báo cáo kiểm: không nhảy số, mỗi số đúng một cặp dòng.

## 8. Cấu trúc file

`LQD_BASE_1.4.0/ma/`:

| File | Tình trạng | Việc |
|---|---|---|
| `danh_sach.rb`, `mat_bang.rb`, `thuc_hien.rb` | **Giữ nguyên từng byte** | 96 ca và cách thực hiện |
| `goc/` | Giữ nguyên từng byte | RBZ, manifest |
| `giao_dien.rb` | Giữ, chỉ đổi cửa ra | |
| `moi_truong.rb` | Giữ mọi phép kiểm cũ, thêm kiểm extension; đổi số phiên bản và cửa ra | Mục 9.1 |
| `trang_thai.rb` | Giữ các mục, thêm mọi vật liệu | Đọc trạng thái |
| `model_dau.rb` | Khuôn model trống giữ nguyên. Đổi lời cảnh báo và cửa ra | |
| `chu_ky.rb` | Phần đọc và phần so **giữ nguyên quy tắc và ngưỡng** | |
| `gsu.rb` (mới) | Khuôn GSU, so GSU trong bộ nhớ | Mục 5.3, 5.4 |
| `chup_trang_thai.rb` (mới) | A, B, delta tuyệt đối | Mục 5.1, 5.3 |
| `cua_ra.rb` (mới) | Che và ghi. Nơi duy nhất ghi file, Console, hộp thoại | Mục 5.6, 7.5 |
| `bien_plugin.rb` (mới) | Chụp, trả lại, xác nhận biến nội bộ của plugin | Mục 4.5 |
| `vong_doi.rb` (mới, tách từ `so_huu.rb`) | Trạng thái, mốc, sự kiện, nhận dạng | Mục 3 |
| `api_model.rb` (mới, tách từ `so_huu.rb`) | Nơi **duy nhất** gọi `save`, `save_copy`, `close`, `open_file` | Mục 3.2 |
| `tep_tam.rb` (mới, tách từ `so_huu.rb`) | Sổ tệp tạm | Mục 4.4 |
| `thu_moi_truong.rb`, `sig02.rb`, `dieu_phoi.rb`, `bao_cao.rb`, `ghi.rb` | Sửa theo thiết kế này | |
| `cong_khai.rb` (mới) | Tạo bản công khai | Mục 7.3 |

`thuc_hien.rb` gọi lại một hàm lưu bản "trước"; hàm này do `dieu_phoi.rb` truyền vào, nên không cần sửa `thuc_hien.rb`.

## 9. Kiểm môi trường (lệnh 1)

### 9.1 Phạm vi môi trường

- Chỉ chạy với SketchUp 2022, Ruby 2.7.2, Windows, plugin 1.30.1 đúng SHA256, và **LQD_Stair là extension duy nhất được nạp**.
- Danh sách extension đang nạp được kiểm ở đầu mỗi lệnh và ở tiền điều kiện của mỗi ca. Có extension khác thì **dừng trước khi chụp**. Báo cáo công khai chỉ nêu số lượng, không nêu tên.
- Kết quả **không** được suy rộng sang máy có extension khác, và không được dùng để tuyên bố tương thích. Kiểm tương thích là phạm vi riêng, ngoài 1.4.0.
- **Giới hạn đã thấy trên máy thật:** file `.rb` rời ở thư mục Plugins vẫn được nạp khi mọi extension đã tắt; lần dò API đã gặp một hộp thoại của Curviloft vì vậy. Công cụ kiểm không file nào nhắc tới LQD_Stair, ghi số lượng file rời, và nói rõ điều này trong báo cáo. Hộp thoại lạ phải được đóng trước khi chạy lệnh.

### 9.2 Nội dung

| Phần | Số lần | Chi tiết |
|---|---:|---|
| Chuẩn bị ba file thử | 1 | `BANG_80_LAN_LENH_1.md`, mục 2 |
| Thay model, bốn cách | 80 | `BANG_80_LAN_LENH_1.md`, mục 3: mỗi lần một dòng |
| Để yên | 36 | `BANG_80_LAN_LENH_1.md`, mục 4: 18 nhịp, mỗi nhịp kiểm hai lần, đúng như 1.3.1 |
| Chu trình đầy đủ | 1 | Mục 4.1 và 4.2 trên hình thử nhỏ, gồm `_truoc`, delta và GSU |

- Mọi lệnh API trong một nhịp gọi **liền nhau trong cùng một khối lệnh**, không trả quyền cho SketchUp.
- Kết quả ghi theo **từng lần**, không chỉ tổng số.

### 9.3 Điều kiện đạt

Phải đạt đủ: 80/80 lần, mỗi lần đúng cả ba mốc, giá trị trả về, sự kiện, đường dẫn và trạng thái; 36/36 lần để yên không báo sai; chu trình đầy đủ đạt; không còn tệp tạm; không tệp lạ. Sai một điều: **dừng, báo cáo, không chụp ca nào**, không tự chuyển phương án B.

Kết quả chỉ có giá trị cho lần mở SketchUp đó.

## 10. Kiểm thử trước khi chạy thật, và ma trận hồi quy

### 10.1 Giả lập

Bộ giả lập phải được sửa cho **khớp số đo**: đối tượng `Model` không đổi khi thay model; `save_copy` đòi model đã lưu; `save_copy` khi đang sửa thêm GSU; `save` tạo `.skb`; file đang mở bị khóa ghi. Bài cũ của 1.3.1 giữ đủ; bài nào dựa trên giả định đã bị số đo bác bỏ thì giữ tên, ghi rõ lý do đổi kỳ vọng.

Nhóm bài mới tối thiểu:

| Nhóm | Thử gì |
|---|---|
| N1. Vòng đời | Mỗi dòng của bảng 3.2: mỗi điều kiện sai một lần, phải DUT và không gọi thêm API. Đủ 7 bước của mục 3.2.1. Hai lần đọc khác nhau: không đọc lần ba, không đóng |
| N2. Nhận dạng | Đủ 7 dòng bảng 3.4, gồm từng mốc một bị SketchUp dùng lại |
| N3. Delta | Đủ 7 dòng bảng 5.3; mỗi mục trạng thái đổi một lần trong lúc `save_copy` và giữa B với thao tác sửa |
| N4. GSU | Sai từng điều của khuôn; GSU đúng khuôn nhưng nằm ở definition, component, group, mặt, cạnh, vật liệu, tag, **có sẵn trong A**, chỉ trong B, chỉ trong R; giá trị không rỗng; đổi giữa S và R; dữ liệu đối kháng như dò API |
| N5. Cửa ra | Quét mọi file, Console, hộp thoại: không có giá trị, độ dài, mã băm nào bị cấm, ở mọi nhóm bài |
| N6. Mã hình | Hai file chữ ký có hình khác nhau phải bị bộ so phát hiện sau khi che |
| N7. Lỗi | Lỗi thường và ngắt đột ngột ở từng bước của mục 4.1 và 4.2. Thiếu từng điều một trong chín điều của mục 6.2.1: phải dừng lượt |
| N8. Không cắt | 5000 khác biệt vẫn ghi đủ |
| N9. Cô lập | Ca trước để lại từng thứ ở mục 4.3: phải bị phát hiện |
| N10. Kiểm ngược | Gỡ từng lớp bảo vệ, bài thử phải báo hỏng |
| N11. Nhật ký API | Không ghi được dòng "trước": không gọi API. Không ghi được dòng "sau": dừng, bước không tính là xong, không gọi `close`. Đĩa đầy, file bị khóa, ghi thiếu một nửa |
| N12. Biến plugin | `@@last` chưa có, `nil`, có giá trị; `@@last` hoặc `@rail_stair` giữ **đối tượng của model cũ đã đóng**; ca BUG-02 lỗi giữa chừng; gán lại không thành; giá trị trông giống nhưng khác kiểu |
| N13. BAK-03 | Mỗi bước trong 16 bước sai một lần: dừng, không mở thêm file; không lúc nào có hai model |
| N14. Lệnh 1 | Sai một lần bất kỳ trong 80, ở từng cột của bảng: từ chối chụp. Extension thừa: dừng |

### 10.2 Ma trận hồi quy

| Yêu cầu | Thiết kế đáp ứng ở | Giả lập | SketchUp thật |
|---|---|---|---|
| BASE 96 ca | `MA_TRAN_96_CA.md`, mục 4, 3.2.1 | N1, N7, N9 | Lệnh 2 (5 ca), lệnh 3 (96 ca) |
| SIG-01 | 5.2, 5.3, 5.4 | N3, N4, N6 | Lệnh 2, 3 |
| SIG-02 | 5.5 | N3, N8, và chín bài | Cuối lệnh 2, 3 |
| BAK-01 | 6.4, 7.1 | N8 | Lệnh 5 |
| BAK-02 | 6.4, 7.4 | Bài cũ | Lệnh 5 |
| BAK-03 | 6.5 | N4, N13 | Lệnh 6 |
| Quyền sở hữu model và file | 3.4, 6.1, 4.4, 4.6 | N1, N2, N7 | Lệnh 1 |
| Kiểm môi trường 80 lần | 9, `BANG_80_LAN_LENH_1.md` | N14 | Lệnh 1 |
| Nhật ký API đủ cặp | 7.5 | N11 | Mọi lệnh |
| Biến nội bộ của plugin | 4.5 | N12 | Lệnh 2, 3 |
| Không đóng model người dùng | 6.1, 6.2 (L3) | N2, N7 | Không cố ý gây ra trên máy thật |
| Lỗi và phục hồi | 6.2, 6.3 | N7, N10, N11 | Quan sát khi có |
| File khóa: 23 file plugin, RBZ | 7.4, 8 | Bài cũ | Trước và sau khi chụp |
| Ca, mặt bằng, thực hiện ca không đổi | 8 | So SHA256 ba file với 1.3.1 | |
| Ngưỡng và chuẩn chữ ký không đổi | 5.1 | So nguyên văn phần so của `chu_ky.rb` với 1.3.1 | |
| Che dữ liệu | 5.6, 7.3 | N5 | Quét kết quả thật trước khi công khai |

### 10.3 Bảng cổng nghiệm thu

| Cổng | Việc | Điều kiện vào | Điều kiện qua | Ai duyệt |
|---|---|---|---|---|
| G1 | Chốt thiết kế | FIX-01 đến FIX-09 đã sửa | ChatGPT kết luận ĐẠT | ChatGPT |
| G2 | Viết mã, giả lập, kiểm ngược, trong `LQD_BASE_1.4.0/` | G1 | Bài cũ và N1 đến N14 đạt; mọi lớp bảo vệ khi gỡ đều bị bắt; file khóa không đổi | ChatGPT rà soát mã |
| G3 | Lệnh 1 trên SketchUp thật, một lần | G2 | Mục 9.3 | ChatGPT, và **chủ dự án duyệt trực tiếp** |
| G4 | Lệnh 2, năm ca BASE-001, BASE-064, BASE-085, BASE-087, BASE-082 | G3 đạt trong cùng lần mở SketchUp | SIG-01 cả năm ca, SIG-02 đủ chín bài trên BASE-082, plugin còn nguyên; công cụ báo "LỆNH 2: ĐẠT" | Như trên |
| G5 | Lệnh 3, đủ 96 ca | G4 | 96/96, SIG-01, SIG-02, plugin còn nguyên | Như trên |
| G6 | Lệnh 5 và 6 | G5 | BAK-01, BAK-02, BAK-03 | Như trên |
| G7 | Xét cho sửa mã plugin | G3 đến G6, không còn sai lệch chưa giải thích | | **Chỉ chủ dự án** |

Qua một cổng không tự động mở cổng sau. Kết quả giả lập không thay cho G3 trở đi.

G4 chạy ở lần mở SketchUp khác thì phải chạy lại lệnh 1 trước, vì kết quả lệnh 1 chỉ có giá trị trong một lần mở.

## 11. Chưa có bằng chứng thực nghiệm

| # | Chưa biết | Kiểm chứng ở | Nếu sai |
|---|---|---|---|
| C-1 | Gọi API liền nhau trong một khối lệnh, không trả quyền cho SketchUp | Lệnh 1 | Dừng, báo cáo. Phương án B cần duyệt riêng |
| C-2 | Chu trình lặp nhiều lần. Mới đo 4 lần thay model mỗi loại, trong một phiên | Lệnh 1, 80 lần | Từ chối chụp |
| C-3 | Model lớn, có component, vật liệu, tag, thuộc tính của plugin | Lệnh 2 | SIG-01 báo, lượt dừng |
| C-4 | `LastModifiedByKey` có giá trị (khi đăng nhập tài khoản), và giá trị này có đổi giữa hai lần `save_copy` không | Lệnh 1 (chu trình đầy đủ) và lệnh 2, chỉ ghi "đổi" hay "không" | Dừng. Không tự nới quy tắc |
| C-5 | Thứ tự cạnh, đỉnh sau khi lưu và mở lại model lớn | Lệnh 2 | Không ảnh hưởng: bộ so không phụ thuộc thứ tự |
| C-6 | Camera, bóng, style, trục của model có thang có giữ y nguyên khi mở lại không (S7) | Lệnh 2 | SIG-01 không đạt. Báo cáo rõ mục nào, chờ quyết định |
| C-7 | `save_as` mẫu và `definitions.load` ở BUG-03, BUG-09 có đưa GSU vào definition không | Chỉ thấy khi chạy ca BASE-087, BASE-093 | **Không đạt, dừng cả lượt**, kể cả khi có sẵn trong A (mục 5.3, dòng 7). Xem mục 14 |
| C-8 | `save_copy` giữa hai thao tác của plugin có ảnh hưởng Undo hay `abort_operation` ở BUG-06 không | BASE-090 | Kết quả `rail` không đổi sẽ sai và bị báo |
| C-9 | SketchUp giữ được phép dời 0,02 mm sau khi lưu | SIG-02 a, i | CHƯA ĐỦ BẰNG CHỨNG, SIG-02 không đạt |
| C-10 | Thời gian một ca, và Windows có báo "Not Responding" không | Lệnh 2 | Báo cáo trước khi chạy đủ 96 |
| C-11 | Mọi điều trên khi có extension khác, hoặc khi file `.rb` rời ở Plugins khác với máy đã đo | **Không thử, ngoài phạm vi 1.4.0** | Có extension khác thì dừng trước khi chụp. Không suy rộng, không tuyên bố tương thích (mục 9.1) |
| C-12 | `open_file` mở đè lên file đang mở: mốc, và đúng một sự kiện hay có thêm `onNewModel` rỗng. Dò API chỉ mở từ model trống | Lệnh 1, 40 trong 80 lần | Dừng, báo cáo đúng số đo. Không tự nới kỳ vọng |

Các dòng C-1 đến C-9 và C-12 là **giả định phải kiểm chứng trong GĐ1**.

## 12. Rủi ro và biện pháp

### 12.1 Có thể ảnh hưởng dữ liệu người dùng

| Rủi ro | Biện pháp | Còn lại |
|---|---|---|
| Đóng nhầm model của người dùng | Trống đủ 12 mục và gõ `DONG`; nhịp kín; nhận dạng năm dấu hiệu trước mỗi lần đóng; không rõ thì không đóng | Hệ phân loại đã nạp và hình watermark trong style không đọc được bằng API 2022. Hộp cảnh báo nói rõ |
| Để lại tham chiếu chết hoặc giá trị lạ trong plugin | Mục 4.5: chỉ chạy khi plugin chưa giữ đối tượng nào; trả lại rồi đọc lại để xác nhận | |
| Không ghi được nhật ký giữa chừng (đĩa đầy) | Không gọi thêm API; model tạm để nguyên, báo tên | Người dùng tự đóng model tạm |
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
| GSU nằm ở definition, group, component mà bị bỏ qua vì có sẵn trong A | Đạt giả | Quét toàn bộ A, B, R, không chỉ phần khác nhau |
| Đọc lại nhiều lần tới khi khớp | Đạt giả | Chỉ hai lần đọc, khác là dừng |
| Bước thiếu nhật ký mà vẫn tính là xong | Đạt giả | Mục 7.5 |
| Che dữ liệu làm mất khác biệt | Đạt giả | So dữ liệu gốc trong bộ nhớ (S4, S5) trước, rồi mới so bản đã che (S6) |
| Nhãn hình trùng tên giữa hai file | Đạt giả | Dùng mã băm nội dung đã che, bài N6 |
| Cắt danh sách khác biệt | Đạt giả hoặc thiếu báo cáo | Mục 7.2, bài N8 |
| Thứ tự cạnh, đỉnh đổi | Hỏng giả | Bộ so không phụ thuộc thứ tự; không so mã băm |
| Ảnh làm đổi camera | Hỏng giả | Chụp ảnh trước A |
| Người dùng đăng nhập, đăng xuất tài khoản giữa lượt | Hỏng giả | Hướng dẫn không đổi tài khoản trong lúc chạy. Có đổi thì dừng |
| Đối chiếu hai lượt chụp ở hai tài khoản khác nhau | Không so được `LastModifiedByKey` | Báo cáo ghi rõ mục này không so được giữa hai lượt. Không phải dữ liệu của plugin |

## 13. Ngoài phạm vi

Không sửa plugin, RBZ, `do_api.rb`, ngưỡng, ID, danh sách ca, tài liệu 2.5. Không bắt đầu GĐ1 phần sửa mã, không sang GĐ2.

## 14. Quyết định

### 14.1 Đã chốt ở 032

| Câu | Quyết định | Thể hiện ở |
|---|---|---|
| 1 | Giữ nhịp kín. Lệnh 1 không đạt thì dừng, không tự chuyển phương án B | 3.3, 9 |
| 2 | Mở bản chép, đủ trình tự kiểm SHA256 | 4.6 |
| 3 | Được công khai một mã SHA256 của `SHA256SUMS`, kèm giới hạn | 7.4 |
| 4 | L2 dừng cả lượt | 6.2.2 |

### 14.2 Đã chốt ở 034 và 036: lệnh 2 chụp năm ca

Theo thứ tự: BASE-001, BASE-064, BASE-085, BASE-087, **BASE-082**.

- **BASE-082 đặt cuối** (036, FIX-02): SIG-02 cần model của ca này và chạy ngay sau nó, trên chính SKP của lượt đó.
- Lệnh 2 có kết luận riêng, ĐẠT hoặc KHÔNG ĐẠT, tính lại từ các file đã ghi. Thiếu ca, ca lỗi, SIG-02 không chạy, không đủ chín bài a đến i, bị dừng hoặc bị đứt đều là KHÔNG ĐẠT.
- BASE-087 đi qua `Definition#save_as` và `definitions.load`, nên thử sớm giả định C-7: SketchUp có đưa GSU vào definition không.

- Không đổi ID, cách thực hiện ca, danh sách 96 ca. Không nới FIX-01.
- BASE-087 có GSU sai cấp: không đạt, dừng lượt.
- BASE-087 đạt chỉ kết luận cho ca này. BASE-093 vẫn phải kiểm đủ ở lệnh 3.
