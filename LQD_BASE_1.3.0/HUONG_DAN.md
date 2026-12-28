# Hướng dẫn chụp BASE cho LQD_Stair 1.30.1

Phiên bản công cụ: 1.3.0. Trạng thái: đã chạy thử ngoài SketchUp bằng giả lập, Ruby 2.7.2. Trong SketchUp thật: **CHƯA XÁC MINH**.

## 1. Chuẩn bị

1. Dùng máy Windows 10 có SketchUp 2022. Lưu và đóng mọi model.
2. Gỡ LQD_Stair đang cài, khởi động lại SketchUp. Xem thư mục `Plugins`: nếu còn `LQD_Stair.rb` hoặc thư mục `LQD_Stair` thì chuyển ra ngoài. **Không động vào `Documents\LQD_Stair`**, đó là thư viện mẫu của bạn.
3. Cài `goc/LQD_Stair_v1_30_1.rbz`, khởi động lại SketchUp.
4. Giải nén bộ công cụ vào `C:/LQD_BASE`. Không chép vào thư mục `Plugins`.
5. Tạo thư mục kết quả, ví dụ `D:/LQD_KETQUA`, và thư mục sao lưu ở ổ khác. Nên dùng đường dẫn ngắn, không dấu. Chừa sẵn vài GB.

## 2. Chạy

Mở SketchUp với một model mới, chưa vẽ gì. Mở Ruby Console (Extensions > Developer > Ruby Console), gõ:

```ruby
load 'C:/LQD_BASE/chay.rb'
```

Bảng lệnh hiện ra. Chạy theo thứ tự, mỗi lần gõ lại dòng trên:

| Bước | Lệnh | Kết quả cần thấy |
|---|---|---|
| 1 | Kiểm môi trường | Mọi dòng ĐẠT. Có dòng KHÔNG ĐẠT thì dừng, xem mục 5 |
| 2 | Chụp thử 3 trường hợp | Báo 3/96. Mở `BAO_CAO_01.html`, xem ảnh có đúng thang không. Đây cũng là cách ước thời gian cho cả 96 |
| 3 | Chụp đủ 96 trường hợp | Báo 96/96. SIG-01, SIG-02 (9 bài) và kiểm lại plugin chạy luôn trong bước này |
| 5 | Sao lưu, BAK-01 và BAK-02 | Chọn thư mục `BASE_...` vừa chụp, rồi chọn nơi thứ hai |
| 6 | BAK-03 | Chọn thư mục gốc, rồi thư mục cùng tên ở nơi sao lưu |

- Lượt chụp thử nằm trong thư mục riêng, không tính vào lượt chính.
- Trong lúc chạy, đừng thao tác trong SketchUp. Chữ ở thanh trạng thái cho biết tiến độ.
- Muốn dừng: gõ `LqdBase.dung` trong Ruby Console. Ca đang làm được hoàn tất hoặc bị bỏ dở, chạy lại bằng lệnh 4.
- Nếu lỡ mở model khác trong lúc chạy: công cụ dừng, không đóng model đó. Lưu việc của bạn, tạo model mới, rồi dùng lệnh 4 để chạy tiếp.
- Lệnh 7 so hai lượt chụp với nhau và ghi báo cáo ra thư mục `DOI_CHIEU_...` mới.

Gửi lại cho mình: cả thư mục `BASE_...` dạng zip. Nếu quá nặng thì gửi file `BAO_CAO` mới nhất, thư mục `kiem_cong_cu` và `nhat_ky.log`.

## 3. Đầu ra

```
BASE_20261229_090000_a1b2c3/     một lượt chụp
  moi_truong.json                phiên bản SketchUp, Ruby, Windows, plugin, đặc tính nhận biết model
  nhat_ky.log                    nhật ký chung
  BAO_CAO_01.md, .html           báo cáo; bản .html xem được ảnh theo ID
  DANH_SACH_01.csv               bảng ID, model, ảnh, log, SHA256
  SHA256SUMS_01.txt              SHA256 của mọi file, trừ nhat_ky.log vì file này còn ghi tiếp
  goc/                           RBZ gốc và manifest
  kiem_cong_cu/                  SIG-02, BAK-01, BAK-02, BAK-03
  truong_hop/BASE-082/
    BASE-082.skp                 model sau cùng, chỉ đọc
    BASE-082_truoc.skp           model trước thao tác sửa (16 ca có sửa)
    BASE-082_truoc_chu_ky.json   chữ ký của model trước khi sửa
    BASE-082_iso.png, _tren.png  hai ảnh, góc nhìn cố định
    BASE-082_thong_so.json       mặt bằng, thông số, từng ô đã nhập
    BASE-082_du_lieu.json        nguyên văn data, rail, free
    BASE-082_chu_ky.json         chữ ký hình
    BASE-082_log.txt             mọi hộp thoại và lỗi
    BASE-082_ho_so.json          nối ID với từng file và SHA256
```

ID từ BASE-001 đến BASE-096 cố định giữa các lượt. ID nằm ở tên file và hồ sơ, không ghi vào model. Thư mục `vi_du_gia_lap` cho thấy đầu ra trông thế nào. Đó là ví dụ chạy giả lập, **không phải kết quả BASE**.

| ID | Nhóm |
|---|---|
| 001 đến 042 | 7 kiểu x 6 mặt bằng |
| 043 đến 063 | 3 kiểu sắt x 7 thay đổi thông số |
| 064 đến 075 | 8 mẫu lan can, 2 kiểu góc, 2 cách đặt trụ cuối |
| 076, 077 | Lan can tự do |
| 078 đến 084 | Dựng rồi đổi lan can |
| 085 đến 096 | BUG-01 đến BUG-12 trên bản gốc |

## 4. Công cụ can thiệp tới đâu

- **Không sửa file nào của plugin hay RBZ.** Kiểm SHA256 của 23 file đã cài trước khi chụp; sai một file là từ chối.
- **Không ghi thuộc tính vào model BASE.** Khóa `data`, `rail`, `free` đều do plugin 1.30.1 ghi khi nó dựng thang. Chỗ duy nhất công cụ ghi thuộc tính là bài SIG-02h, trên một SKP tạm ngoài thư mục kết quả, xóa ngay sau khi thử.
- **Chỉ lưu bằng `save_copy`.** Không tạo được bản sao thì dừng cả lượt, không chuyển sang lưu model đang mở.
- **Mọi SKP đã lưu đều được mở lại để kiểm**, kể cả `_truoc.skp`: mở được, đúng chữ ký, SHA256 không đổi. Không mở được thì ca đó là LỖI.
- **Chỉ đóng model do công cụ mở.** Trước mỗi nhịp và trước khi đóng, công cụ kiểm nhiều dấu hiệu độc lập, gồm cả hình bên trong group. Lệch một dấu hiệu là dừng và để nguyên model đang mở.
- **Không mở file BASE.** Mọi lần đọc lại đều mở bản sao tạm. File SKP đã lưu được đặt chỉ đọc.
- **Không động vào thư viện mẫu và registry.** Trong lúc chụp, plugin được trỏ sang thư mục mẫu riêng của lượt chạy.
- **Có thay tạm trong bộ nhớ:** hộp thông báo và hộp nhập của SketchUp được trả lời tự động khi một ca đang chạy, rồi trả lại ngay. Chỉ lời gọi từ file của LQD_Stair được trả lời thay; plugin khác vẫn gặp hộp thoại thật. Nếu không làm vậy, bạn phải bấm hàng trăm hộp thoại. Kiểu thang được đặt trực tiếp thay cho hộp chọn kiểu.
- **Với nhóm BUG**, công cụ thêm group, đổi tên group trong model thử để tái hiện lỗi. Ca BUG-04 cần thang không có khóa `rail`; công cụ che khóa này khi plugin đọc, không xóa khỏi model, nên `BASE-088_truoc.skp` vẫn còn khóa `rail`.

## 5. Xử lý lỗi

| Thấy gì | Làm gì |
|---|---|
| "Chưa thấy plugin LQD_Stair" | Cài bản gốc, khởi động lại SketchUp |
| File plugin khác SHA256, hoặc có file lạ | Làm lại bước 2 và 3 ở mục 1 |
| File lạ ở thư mục Plugins, hoặc bản cài thứ hai | Chuyển file được nêu tên ra ngoài thư mục Plugins, khởi động lại SketchUp |
| Có hàm LQD_Stair không đến từ file đã kiểm | Một plugin khác đang sửa LQD_Stair. Tắt plugin đó rồi khởi động lại |
| `save_copy` không tạo được bản sao | Dừng, gửi mình nguyên văn thông báo. Không có cách lưu thay thế nào được dùng |
| Sai phiên bản SketchUp hoặc Ruby | Dừng và báo lại phiên bản thật. Không chụp BASE bằng bản khác |
| "Hãy lưu và đóng model đang mở" | Tạo model mới, không vẽ gì, chạy lại |
| "Không chắc model đang mở là của công cụ" | Thông báo nêu rõ dấu hiệu nào lệch. Nếu bạn có mở hoặc vẽ trong lúc chạy: lưu việc của bạn, tạo model mới, dùng lệnh 4. Nếu bạn **không** đụng gì: gửi mình nguyên văn thông báo, vì đó là SketchUp thật xử lý khác dự kiến |
| "Dấu nhận biết model không ổn định" khi kiểm môi trường | Dừng, gửi mình nguyên văn. Công cụ từ chối chụp vì không phân biệt chắc được model của nó |
| "Model tạm còn mở", "Còn file tạm" | Đóng cửa sổ model tạm được nêu tên, rồi xóa file. Công cụ không tự làm vì không chắc an toàn |
| SIG-02 ghi `chua_xoa_duoc` | Windows chưa cho xóa SKP tạm. Đóng SketchUp, xóa file được nêu tên, chạy lại |
| Một ca ghi LỖI | Các ca khác vẫn chạy. Xem `_log.txt` của ca đó, rồi dùng lệnh 4 để chạy lại. Bản lỗi được giữ với tên `BASE-0xx.loi_1` |
| SketchUp bị tắt giữa chừng | Mở lại, dùng lệnh 4 |
| SIG-01 không đạt | Dừng. Lý do nằm trong `_ho_so.json`, mục `sig01.ly_do` |
| SIG-02 ghi CHƯA ĐỦ BẰNG CHỨNG ở bài a hoặc i | SketchUp không giữ phép dời 0,02 mm. Dừng, gửi mình kết quả. Ngưỡng 0,01 mm không được nới |
| BUG "KHÔNG tái hiện như báo cáo GĐ0" | Không phải lỗi công cụ. Đây là sai lệch cần giải thích trước khi nghiệm thu |
| BAK-02 không đạt | Chép lại sang nơi khác; kiểm ổ đĩa |

## 6. Trước khi sửa mã plugin

Cần đủ: BASE 96/96; SIG-01, SIG-02, BAK-01, BAK-02, BAK-03 ĐẠT; dòng "Môi trường SketchUp 2022 thật" và "Plugin còn nguyên" ĐẠT; mục "Cần giải thích trước khi nghiệm thu" trống hoặc đã được giải thích. Sau đó vẫn cần bạn duyệt riêng.
