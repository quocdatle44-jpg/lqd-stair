# Bảng chi tiết lệnh 1 (kiểm môi trường)

Đi kèm `THIET_KE_LQD_BASE_1.4.0.md`, mục 9. **Đây là kỳ vọng thiết kế, chưa phải kết quả đo.** Bốn cách thay model và số lần giữ đúng như `LQD_BASE_1.3.1/ma/thu_moi_truong.rb`.

## 1. Quy ước

| Ký hiệu | Nghĩa |
|---|---|
| P | `thu_p.skp`: bản sao của model trống đã lưu |
| Q | `thu_q.skp`: chép nguyên từ P, SHA256 bằng P |
| X | `thu_khac.skp`: như P, thêm một cạnh |
| TRỐNG | Model mới: `path` rỗng, `modified?` là false, trống đủ 12 mục, từ điển bằng model trống đầu phiên |
| MỞ(P) | Đang mở P: `path` đúng P, `modified?` là false, nội dung bằng lúc tạo P, đọc hai lần bằng nhau. Tương tự MỞ(Q), MỞ(X) |
| **[đo]** | Lệnh thay model được tính vào 80 lần. Các lệnh khác trong dòng cũng phải đạt đủ mục 3.2 |
| MÃ_MỞ | Integer, thuộc `LOAD_STATUS_SUCCESS` hoặc `LOAD_STATUS_SUCCESS_MORE_RECENT` |
| 3 đổi | Cả ba mốc layer, style, entities của model trước lệnh [đo] **đều không còn khớp**, và ba mốc của model sau đọc hai lần đều khớp. Với ML là so lần mở P thứ hai với lần mở P thứ nhất |
| ĐỦ | Mọi cột của dòng đúng; mọi lệnh API có đủ cặp dòng nhật ký; SHA256 của P, Q, X không đổi; không tệp lạ. **Sai một điều: dừng ngay, không làm lần sau** |

Trong một nhịp có 5 lần, mọi lệnh API gọi liền nhau, không trả quyền cho SketchUp.

**Bằng chứng của mỗi lần**, ở `kiem_moi_truong/<ID>.json`: số thứ tự nhật ký của từng lệnh; giá trị trả về và kiểu; từng mốc khớp hay không; danh sách sự kiện kèm loại, đường dẫn đã che và thời điểm; `path`, `modified?`; kết quả 12 mục; SHA256 của P, Q, X (riêng tư); kết luận từng cột. Báo cáo phải liệt kê đủ 80 dòng, không chỉ tổng số.

### Quản lý tệp

| Tệp | Tạo | Sau từng lần | Xóa |
|---|---|---|---|
| `nhap_*.skp` | `save` ở phần chuẩn bị | Không còn | Ngay sau khi phần chuẩn bị đã đóng model và model mới trống |
| `nhap_*.skb` | SketchUp tự tạo khi `save` | Không còn | Cùng lúc với `.skp` cùng tên, vì đã ghi sổ thành một cặp |
| P, Q, X | Phần chuẩn bị | **Giữ nguyên**, kiểm có thật và SHA256 không đổi | Sau dòng cuối cùng, khi model mới đã trống |
| `.skb` của P, Q, X | Không được xuất hiện, vì công cụ không `save` vào chúng | Kiểm không có | Có là tệp lạ: để nguyên, báo, dừng |
| Tệp lạ khác trong thư mục tạm | Không phải của công cụ | Có là dừng | **Không xóa** |

Mọi tên tệp được ghi vào sổ tệp tạm của phiên **trước** khi tạo. Không xóa bất cứ thứ gì ngoài sổ.

## 2. Phần chuẩn bị

| Bước | Trạng thái trước | API hoặc việc | Trả về | Phải đạt |
|---|---|---|---|---|
| CB-1 | TRỐNG | `save(nhap)` | `true` | Chỉ đường dẫn đổi, ba mốc giữ nguyên |
| CB-2 | Model trống đã lưu | `save_copy(P)` | `true` | Delta đạt mục 5.3 |
| CB-3 | Như trên | Vẽ một cạnh | | Đúng một cạnh, hai đỉnh |
| CB-4 | Model đang sửa | `save_copy(X)` | `true` | Delta đạt mục 5.3. Có thể có GSU, đúng khuôn, cấp model |
| CB-5 | Như trên | `close(true)` | `nil` | TRỐNG, một `onNewModel` rỗng |
| CB-6 | TRỐNG | Chép P thành Q; xóa cặp `nhap` | | SHA256 của Q bằng P; `nhap` không còn |

## 3. 80 lần thay model

### TM: Tạo model mới

| ID | Nhịp | Cách thay | Trước lệnh [đo] | API, theo thứ tự | Trả về của lệnh [đo] | Ba mốc | Sự kiện của lệnh [đo] | Đường dẫn sau lệnh [đo] | Model sau | Đạt | Bằng chứng |
|---|---|---|---|---|---|---|---|---|---|---|---|
| MT-TM-01 | TM1 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-01.json` |
| MT-TM-02 | TM1 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-02.json` |
| MT-TM-03 | TM1 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-03.json` |
| MT-TM-04 | TM1 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-04.json` |
| MT-TM-05 | TM1 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-05.json` |
| MT-TM-06 | TM2 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-06.json` |
| MT-TM-07 | TM2 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-07.json` |
| MT-TM-08 | TM2 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-08.json` |
| MT-TM-09 | TM2 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-09.json` |
| MT-TM-10 | TM2 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-10.json` |
| MT-TM-11 | TM3 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-11.json` |
| MT-TM-12 | TM3 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-12.json` |
| MT-TM-13 | TM3 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-13.json` |
| MT-TM-14 | TM3 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-14.json` |
| MT-TM-15 | TM3 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-15.json` |
| MT-TM-16 | TM4 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-16.json` |
| MT-TM-17 | TM4 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-17.json` |
| MT-TM-18 | TM4 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-18.json` |
| MT-TM-19 | TM4 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-19.json` |
| MT-TM-20 | TM4 | Tạo model mới | MỞ(P) | `open_file(P)`; **[đo]** `close(true)` | `nil` | 3 đổi | Đúng một `onNewModel`, đường dẫn rỗng | Rỗng | TRỐNG | ĐỦ | `MT-TM-20.json` |

### MK: Mở file khác, đè lên P

| ID | Nhịp | Cách thay | Trước lệnh [đo] | API, theo thứ tự | Trả về của lệnh [đo] | Ba mốc | Sự kiện của lệnh [đo] | Đường dẫn sau lệnh [đo] | Model sau | Đạt | Bằng chứng |
|---|---|---|---|---|---|---|---|---|---|---|---|
| MT-MK-01 | MK1 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-01.json` |
| MT-MK-02 | MK1 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-02.json` |
| MT-MK-03 | MK1 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-03.json` |
| MT-MK-04 | MK1 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-04.json` |
| MT-MK-05 | MK1 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-05.json` |
| MT-MK-06 | MK2 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-06.json` |
| MT-MK-07 | MK2 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-07.json` |
| MT-MK-08 | MK2 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-08.json` |
| MT-MK-09 | MK2 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-09.json` |
| MT-MK-10 | MK2 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-10.json` |
| MT-MK-11 | MK3 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-11.json` |
| MT-MK-12 | MK3 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-12.json` |
| MT-MK-13 | MK3 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-13.json` |
| MT-MK-14 | MK3 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-14.json` |
| MT-MK-15 | MK3 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-15.json` |
| MT-MK-16 | MK4 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-16.json` |
| MT-MK-17 | MK4 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-17.json` |
| MT-MK-18 | MK4 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-18.json` |
| MT-MK-19 | MK4 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-19.json` |
| MT-MK-20 | MK4 | Mở file khác, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(X)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, X (C-12) | X | MỞ(X), rồi TRỐNG | ĐỦ | `MT-MK-20.json` |

### ML: Đóng, mở lại đúng P

| ID | Nhịp | Cách thay | Trước lệnh [đo] | API, theo thứ tự | Trả về của lệnh [đo] | Ba mốc | Sự kiện của lệnh [đo] | Đường dẫn sau lệnh [đo] | Model sau | Đạt | Bằng chứng |
|---|---|---|---|---|---|---|---|---|---|---|---|
| MT-ML-01 | ML1 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-01.json` |
| MT-ML-02 | ML1 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-02.json` |
| MT-ML-03 | ML1 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-03.json` |
| MT-ML-04 | ML1 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-04.json` |
| MT-ML-05 | ML1 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-05.json` |
| MT-ML-06 | ML2 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-06.json` |
| MT-ML-07 | ML2 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-07.json` |
| MT-ML-08 | ML2 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-08.json` |
| MT-ML-09 | ML2 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-09.json` |
| MT-ML-10 | ML2 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-10.json` |
| MT-ML-11 | ML3 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-11.json` |
| MT-ML-12 | ML3 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-12.json` |
| MT-ML-13 | ML3 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-13.json` |
| MT-ML-14 | ML3 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-14.json` |
| MT-ML-15 | ML3 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-15.json` |
| MT-ML-16 | ML4 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-16.json` |
| MT-ML-17 | ML4 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-17.json` |
| MT-ML-18 | ML4 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-18.json` |
| MT-ML-19 | ML4 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-19.json` |
| MT-ML-20 | ML4 | Đóng, mở lại đúng P | MỞ(P) lần một, đã đóng, TRỐNG | `open_file(P)`; `close(true)`; **[đo]** `open_file(P)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, P | P | MỞ(P), rồi TRỐNG | ĐỦ | `MT-ML-20.json` |

### BS: Mở bản sao cùng nội dung, đè lên P

| ID | Nhịp | Cách thay | Trước lệnh [đo] | API, theo thứ tự | Trả về của lệnh [đo] | Ba mốc | Sự kiện của lệnh [đo] | Đường dẫn sau lệnh [đo] | Model sau | Đạt | Bằng chứng |
|---|---|---|---|---|---|---|---|---|---|---|---|
| MT-BS-01 | BS1 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-01.json` |
| MT-BS-02 | BS1 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-02.json` |
| MT-BS-03 | BS1 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-03.json` |
| MT-BS-04 | BS1 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-04.json` |
| MT-BS-05 | BS1 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-05.json` |
| MT-BS-06 | BS2 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-06.json` |
| MT-BS-07 | BS2 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-07.json` |
| MT-BS-08 | BS2 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-08.json` |
| MT-BS-09 | BS2 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-09.json` |
| MT-BS-10 | BS2 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-10.json` |
| MT-BS-11 | BS3 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-11.json` |
| MT-BS-12 | BS3 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-12.json` |
| MT-BS-13 | BS3 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-13.json` |
| MT-BS-14 | BS3 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-14.json` |
| MT-BS-15 | BS3 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-15.json` |
| MT-BS-16 | BS4 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-16.json` |
| MT-BS-17 | BS4 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-17.json` |
| MT-BS-18 | BS4 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-18.json` |
| MT-BS-19 | BS4 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-19.json` |
| MT-BS-20 | BS4 | Mở bản sao cùng nội dung, đè lên P | MỞ(P) | `open_file(P)`; **[đo]** `open_file(Q)`; `close(true)` | MÃ_MỞ | 3 đổi | Đúng một `onOpenModel`, Q (C-12) | Q | MỞ(Q), rồi TRỐNG | ĐỦ | `MT-BS-20.json` |

Mỗi lần bắt đầu và kết thúc ở TRỐNG. Các lệnh không đánh dấu [đo] phải đạt đúng dòng tương ứng ở mục 3.2 của thiết kế: mở P trả về MÃ_MỞ với đúng một `onOpenModel` P; đóng trả về `nil` với đúng một `onNewModel` rỗng.

**Về MK và BS:** dò API chỉ đo mở file từ model trống, chưa đo mở đè. Kỳ vọng "đúng một sự kiện" ở hai cách này là giả định C-12. Nếu máy thật cho kết quả khác, lệnh 1 không đạt và số đo được báo nguyên; không tự nới.

## 4. Để yên

18 nhịp, mỗi nhịp kiểm ở đầu và cuối, tổng 36 lần. Không gọi API thay model nào. Giữa hai nhịp có trả quyền cho SketchUp, để lộ sự kiện đến trễ.

| ID | Lúc | Số lần kiểm | Phải đạt, từng lần | Bằng chứng |
|---|---|---:|---|---|
| MT-DY-01 | Sau phần chuẩn bị, trước TM | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-01.json` |
| MT-DY-02 | Sau phần chuẩn bị, trước TM | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-02.json` |
| MT-DY-03 | Sau phần chuẩn bị, trước TM | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-03.json` |
| MT-DY-04 | Sau phần chuẩn bị, trước TM | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-04.json` |
| MT-DY-05 | Sau phần chuẩn bị, trước TM | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-05.json` |
| MT-DY-06 | Sau phần chuẩn bị, trước TM | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-06.json` |
| MT-DY-07 | Sau phần chuẩn bị, trước TM | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-07.json` |
| MT-DY-08 | Sau phần chuẩn bị, trước TM | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-08.json` |
| MT-DY-09 | Sau phần chuẩn bị, trước TM | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-09.json` |
| MT-DY-10 | Sau phần chuẩn bị, trước TM | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-10.json` |
| MT-DY-11 | Sau TM | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-11.json` |
| MT-DY-12 | Sau TM | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-12.json` |
| MT-DY-13 | Sau MK | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-13.json` |
| MT-DY-14 | Sau MK | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-14.json` |
| MT-DY-15 | Sau ML | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-15.json` |
| MT-DY-16 | Sau ML | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-16.json` |
| MT-DY-17 | Sau BS | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-17.json` |
| MT-DY-18 | Sau BS | 2 | Ba mốc khớp; TRỐNG; không sự kiện nào; trạng thái đầy đủ bằng lần chụp trước | `MT-DY-18.json` |

## 5. Chu trình đầy đủ

Một lần, sau dòng cuối của mục 4, trên một hình thử nhỏ gồm hai group lồng nhau. Theo đúng mục 4.1, 4.2 và 3.2.1:

| Bước | API hoặc việc | Phải đạt |
|---|---|---|
| CT-1 | `save(nhap)` | Mục 3.2 |
| CT-2 | Dựng hình thử; chụp A | Chưa có GSU, trừ khi model trống đầu phiên đã có |
| CT-3 | `save_copy(truoc)`; chụp B | Bảng delta mục 5.3, dòng 1, 2 hoặc 3; chữ ký S bằng phần chữ ký của B |
| CT-4 | Về NHAP, sửa hình thử | Đủ mục 3.2.1; GSU bằng tuyệt đối GSU của B |
| CT-5 | Chụp A2; `save_copy(cuoi)`; chụp B2 | Delta đạt; chữ ký S2 |
| CT-6 | `close(true)` | TRỐNG |
| CT-7 | Mở bản chép của `truoc`, đọc hai lần, `close(true)` | So với S: không khác biệt; GSU giống hệt; TRỐNG |
| CT-8 | Mở bản chép của `cuoi`, đọc hai lần, `close(true)` | So với S2: như trên |
| CT-9 | Xóa mọi tệp tạm trong sổ | Thư mục tạm trống |

## 6. Tổng số lệnh API

| Phần | `save` | `save_copy` | `open_file` | `close` | Cộng |
|---|---:|---:|---:|---:|---:|
| Chuẩn bị | 1 | 2 | 0 | 1 | 4 |
| TM | 0 | 0 | 20 | 20 | 40 |
| MK | 0 | 0 | 40 | 20 | 60 |
| ML | 0 | 0 | 40 | 40 | 80 |
| BS | 0 | 0 | 40 | 20 | 60 |
| Chu trình đầy đủ | 1 | 2 | 2 | 3 | 8 |
| **Cộng** | **2** | **4** | **142** | **104** | **252** |

Nhật ký lệnh 1 đạt phải có đúng 252 cặp dòng trước, sau.
