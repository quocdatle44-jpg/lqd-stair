# Hướng dẫn chụp BASE cho LQD_Stair 1.30.1

Phiên bản công cụ: 1.3.1. Trạng thái: đã chạy thử ngoài SketchUp bằng giả lập, Ruby 2.7.2. Trong SketchUp thật: **CHỜ SKETCHUP 2022 THẬT**.

**Chưa được phép chạy.** Chỉ làm theo hướng dẫn này sau khi bản 1.3.1 đã được rà soát độc lập và bạn cho phép.

## 1. Chuẩn bị

1. Dùng máy Windows 10 có SketchUp 2022. Lưu và đóng mọi model.
2. Gỡ LQD_Stair đang cài, khởi động lại SketchUp. Xem thư mục `Plugins`: nếu còn `LQD_Stair.rb` hoặc thư mục `LQD_Stair` thì chuyển ra ngoài. **Không động vào `Documents\LQD_Stair`**, đó là thư viện mẫu của bạn.
3. Cài `goc/LQD_Stair_v1_30_1.rbz`, khởi động lại SketchUp.
4. Giải nén để có thư mục `C:/LQD_BASE_1.3.1`. Không chép vào thư mục `Plugins`.
5. Tắt các plugin khác nếu được (Extension Manager), rồi khởi động lại SketchUp. Hộp thoại của plugin khác bật lên giữa chừng là rủi ro công cụ không chặn hết được.
6. Tạo thư mục kết quả, ví dụ `D:/LQD_KETQUA`, và thư mục sao lưu ở ổ khác. Nên dùng đường dẫn ngắn, không dấu. Chừa sẵn vài GB.

### Chuẩn bị model nháp

**Công cụ sẽ đóng model đang mở mà không lưu.** SketchUp trên Windows chỉ mở một model mỗi cửa sổ, nên không có cách chạy nào giữ được model đang mở. Vì vậy công cụ chỉ chạy khi model đó trống thật và bạn đã gõ xác nhận.

Dùng thẳng một template gốc của SketchUp không có hình người, không cần tự tạo template:

1. Lưu và đóng mọi bản vẽ.
2. Window > Preferences > Template. **Chụp màn hình** template đang chọn để sau này chọn lại.
3. Chọn **Plan View (Millimeters)**, bấm OK. File của nó là `Temp03b - AEC.skp`; "Construction Documentation" chỉ là tên style bên trong, không phải tên template. Template này trong file gốc không có hình người, vật liệu hay hệ phân loại.
4. Tắt SketchUp, mở lại, tạo model mới từ template đó. Không vẽ gì vào.

**Đừng dùng template tự lưu.** Template lưu lại khi V-Ray đang bật có thể mang theo dữ liệu V-Ray và sẽ bị từ chối. Đã gặp đúng trường hợp này trên máy thật ngày 29/12/2026.

Chụp xong, vào lại Window > Preferences > Template để chọn template cũ.

## 2. Chạy

Mở SketchUp với model nháp đã chuẩn bị ở mục 1. Mở Ruby Console (Extensions > Developer > Ruby Console), gõ:

```ruby
load 'C:/LQD_BASE_1.3.1/chay.rb'
```

Bảng lệnh hiện ra. Chạy theo thứ tự, mỗi lần gõ lại dòng trên:

| Bước | Lệnh | Kết quả cần thấy |
|---|---|---|
| 1 | Kiểm môi trường | Công cụ mở file thử 140 lần, rồi báo kết quả. Mọi dòng phải ĐẠT. KHÔNG ĐẠT thì dừng, xem mục 5 |
| 2 | Chụp thử 3 trường hợp | Báo 3/96. Mở `BAO_CAO_01.html`, xem ảnh có đúng thang không. Đây cũng là cách ước thời gian cho cả 96 |
| 3 | Chụp đủ 96 trường hợp | Báo 96/96. SIG-01, SIG-02 (9 bài) và kiểm lại plugin chạy luôn trong bước này |
| 5 | Sao lưu, BAK-01 và BAK-02 | Chọn thư mục `BASE_...` vừa chụp, rồi chọn nơi thứ hai |
| 6 | BAK-03 | Chọn thư mục gốc, rồi thư mục cùng tên ở nơi sao lưu |

- Kết quả kiểm môi trường chỉ dùng cho lần mở SketchUp này. Tắt SketchUp rồi mở lại thì công cụ tự đo lại trước khi chụp.
- **Trước mỗi lệnh 1, 2, 3, 4, 6, công cụ hỏi xin dùng model đang mở.** Đọc cảnh báo, bấm OK, rồi gõ `DONG`. Bấm Cancel, để trống hoặc gõ sai đều là hủy: model giữ nguyên, không có gì được tạo.
- Lượt chụp thử nằm trong thư mục riêng, không tính vào lượt chính.
- Trong lúc chạy, đừng thao tác trong SketchUp, **kể cả xoay hình**. Xoay camera, đổi style, thêm scene giữa hai trường hợp đều làm lượt dừng. Chữ ở thanh trạng thái cho biết tiến độ.
- Muốn dừng: gõ `LqdBase.dung` trong Ruby Console, hoặc dùng lệnh 8. Lệnh này **không dừng ngay**: trường hợp đang chạy chạy hết rồi lượt mới dừng. Chạy nốt bằng lệnh 4.
- Nếu lỡ mở model khác trong lúc chạy: công cụ dừng, không đóng model đó. Lưu việc của bạn, tạo model mới, rồi dùng lệnh 4 để chạy tiếp.
- Lệnh 7 so hai lượt chụp với nhau và ghi báo cáo ra thư mục `DOI_CHIEU_...` mới.

Gửi lại cho mình: cả thư mục `BASE_...` dạng zip. Nếu quá nặng thì gửi file `BAO_CAO` mới nhất, thư mục `kiem_cong_cu` và `nhat_ky.log`.

## 3. Đầu ra

```
BASE_20261229_090000_a1b2c3/     một lượt chụp
  moi_truong.json                phiên bản SketchUp, Ruby, Windows, plugin, kết quả kiểm môi trường
  nhat_ky.log                    nhật ký chung
  BAO_CAO_01.md, .html           báo cáo; bản .html xem được ảnh theo ID
  DANH_SACH_01.csv               bảng ID, model, ảnh, log, SHA256
  SHA256SUMS_01.txt              SHA256 của mọi file, trừ nhat_ky.log vì file này còn ghi tiếp
  goc/                           RBZ gốc và manifest
  kiem_cong_cu/                  SIG-02, BAK-01, BAK-02, BAK-03; DUT nếu lượt bị đứt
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
- **Model nào bị đóng mà không lưu:** (1) model đang mở lúc bạn chạy lệnh, **là model của bạn**, chỉ khi nó trống thật và bạn đã gõ `DONG`; (2) model mới SketchUp tự tạo mỗi lần công cụ đóng một model; (3) bản sao SKP tạm do công cụ mở.
- **Model nào được để nguyên:** model có dữ liệu, model đã lưu thành file, model đã sửa, model bạn chưa cho phép, và mọi model bạn mở hay sửa trong lúc công cụ chạy.
- **Khi nào công cụ từ chối model đang mở:** có bất kỳ đối tượng nào (cạnh, mặt, group, component, đường gióng, chữ, kích thước, ảnh, mặt cắt); có component dù chưa đặt vào model; có vật liệu, scene, tag tự thêm; có từ hai style trở lên hoặc style sửa chưa cập nhật; có thuộc tính ghi vào model hay đối tượng, trừ ba từ điển SketchUp đặt sẵn nêu ở dòng dưới; trục đã dời; có vị trí địa lý; đang mở group để sửa; hoặc có mục không đọc được. Thông báo nêu rõ mục nào.
- **Ba từ điển SketchUp đặt sẵn ở cấp model được bỏ qua khi đúng khuôn từng khóa:** `temp`, `GeoReference`, `GSU_ContributorsInfo`. Sai khuôn, thừa thiếu khóa, hoặc nằm ở group, component, definition, tag thì vẫn từ chối. Dữ liệu V-Ray vẫn bị từ chối.
- **Có `GeoReference` thì hộp xác nhận hiện tọa độ thật.** Công cụ không biết tọa độ do template hay do bạn đặt. Template gốc của SketchUp mang Latitude khoảng 40,0183 và Longitude khoảng -105,2421. Thấy số khác thì hãy kiểm tra trước khi gõ `DONG`.
- **Công cụ không phân biệt được:** tên và mô tả model, style đang dùng, camera, đơn vị, kiểu hiển thị, bóng đổ. Model nào cũng có các mục này. Hộp xác nhận hiện tên, mô tả và style để bạn tự xem trước khi gõ `DONG`.
- **Công cụ không xóa gì để làm trống model.** Model không trống là dừng.
- **Trong lúc chạy,** mỗi trường hợp mở và đóng hết model của nó trong một nhịp. Giữa hai trường hợp chỉ có một model mới, trống. Model này bị đổi bất cứ thứ gì thì công cụ dừng và để nguyên, không khôi phục, không đóng.
- **Trước khi đóng**, công cụ kiểm danh tính, nội dung và trạng thái model. Lệch hoặc không đọc được là không đóng.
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
| "Không chạy. Model đang mở có dữ liệu" | Model còn nguyên. Lưu nếu cần, rồi chuẩn bị model nháp theo mục 1 |
| "Model mới không trống" | Template mặc định có sẵn dữ liệu. Chọn lại template theo mục 1 |
| "Không xác định được model đang mở có dữ liệu hay không" | Dừng, gửi mình nguyên văn. Model còn nguyên |
| "Model đang mở đã đổi trong lúc hỏi xác nhận" | Chạy lại lệnh, không đụng vào model khi hộp thoại đang mở |
| "Không chắc model đang mở là của công cụ" | Thông báo nêu rõ dấu hiệu nào lệch. Nếu bạn có mở hoặc vẽ trong lúc chạy: lưu việc của bạn, tạo model mới, dùng lệnh 4. Nếu bạn **không** đụng gì: gửi mình nguyên văn thông báo, vì đó là SketchUp thật xử lý khác dự kiến |
| "Kiểm môi trường KHÔNG ĐẠT" | Dừng, gửi mình nguyên văn. Công cụ từ chối chụp vì không phân biệt chắc được model của nó. Không có cách bỏ qua |
| "Model nghỉ đã bị thay đổi từ bên ngoài" | Thông báo nêu mục đã đổi. Nếu bạn có xoay hình, đổi style hay vẽ: tạo model mới, dùng lệnh 4. Nếu bạn **không** đụng gì: gửi mình nguyên văn |
| "không đọc được: ..." | Dừng, gửi mình nguyên văn. Một hàm SketchUp không hoạt động như tài liệu |
| "CHƯA dọn sạch" | Các ca đã chụp vẫn dùng được. Đóng SketchUp rồi xóa file tạm được nêu tên |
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
