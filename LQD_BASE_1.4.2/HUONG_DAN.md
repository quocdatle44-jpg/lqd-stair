# Hướng dẫn chụp BASE cho LQD_Stair 1.30.1

Phiên bản công cụ: 1.4.2. Trạng thái: đã chạy thử ngoài SketchUp bằng giả lập, Ruby 2.7.2. Trong SketchUp thật: **CHỜ SKETCHUP 2022 THẬT**.

**Chưa được phép chạy.** Chỉ làm theo hướng dẫn này sau khi mã 1.4.2 đã được rà soát độc lập và bạn duyệt trực tiếp cho đúng lần chạy đó.

## 1. Chuẩn bị

1. Dùng máy Windows 10 có SketchUp 2022. Lưu và đóng mọi model.
2. Gỡ LQD_Stair đang cài, khởi động lại SketchUp. Xem thư mục `Plugins`: nếu còn `LQD_Stair.rb` hoặc thư mục `LQD_Stair` thì chuyển ra ngoài. **Không động vào `Documents\LQD_Stair`**, đó là thư viện mẫu của bạn.
3. Cài `goc/LQD_Stair_v1_30_1.rbz`, khởi động lại SketchUp.
4. Giải nén để có thư mục `C:/LQD_BASE_1.4.2`. Không chép vào thư mục `Plugins`.
5. **Bắt buộc:** tắt mọi extension khác (Extension Manager), rồi khởi động lại SketchUp. Còn extension nào khác đang nạp là công cụ từ chối. File `.rb` rời ở thư mục Plugins vẫn được nạp dù đã tắt hết extension; công cụ chỉ đếm và ghi vào báo cáo. Hộp thoại lạ bật lên lúc mở SketchUp thì đóng trước khi chạy.
   Đừng dùng LQD_Stair trước khi chạy công cụ. Đã dùng rồi thì khởi động lại SketchUp.
6. Tạo thư mục kết quả, ví dụ `D:/LQD_KETQUA`, và thư mục sao lưu ở ổ khác. Nên dùng đường dẫn ngắn, không dấu. Chừa sẵn vài GB.

### Chuẩn bị model nháp

**Công cụ sẽ lưu model đang mở thành một tệp tạm, dùng làm bản nháp, rồi đóng và bỏ hết.** Danh sách file gần đây của SketchUp sẽ đầy tên tệp tạm và không khôi phục được. SketchUp trên Windows chỉ mở một model mỗi cửa sổ, nên không có cách chạy nào giữ được model đang mở. Vì vậy công cụ chỉ chạy khi model đó trống thật và bạn đã gõ xác nhận.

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
load 'C:/LQD_BASE_1.4.2/chay.rb'
```

Bảng lệnh hiện ra. Chạy theo thứ tự, mỗi lần gõ lại dòng trên:

| Bước | Lệnh | Kết quả cần thấy |
|---|---|---|
| 1 | Kiểm môi trường | Chọn nơi lưu bằng chứng. Công cụ gọi 252 lệnh, thay model 80 lần, rồi báo kết quả. KHÔNG ĐẠT thì dừng, xem mục 5 |
| 2 | Chụp thử 5 trường hợp (BASE-001, 064, 085, 087, 082), rồi SIG-02 trên BASE-082 | Báo "LỆNH 2: ĐẠT. 5/5 ca, SIG-02 9/9 bài" và "Đã đọc lại và xác minh KET_QUA_LENH_2.json". Báo KHÔNG ĐẠT thì dừng, gửi kết quả. Mở `BAO_CAO_01.html`, xem ảnh có đúng thang không. Đây cũng là cách ước thời gian cho cả 96 |
| 3 | Chụp đủ 96 trường hợp | Báo 96/96. SIG-01, SIG-02 (9 bài) và kiểm lại plugin chạy luôn trong bước này |
| 5 | Sao lưu, BAK-01 và BAK-02 | Chọn thư mục `BASE_...` vừa chụp, rồi chọn nơi thứ hai |
| 6 | BAK-03 | Chọn thư mục gốc, rồi thư mục cùng tên ở nơi sao lưu |

- Mỗi lần kiểm môi trường tạo một thư mục `KIEM_MOI_TRUONG_...` ở nơi lưu kết quả, kể cả khi không đạt. Trong đó mỗi lần đo có một file riêng, và `DON_DEP.json` ghi kết quả dọn dẹp.
- `KET_QUA.json` là kết luận cuối cùng, ghi sau cùng. Chỉ là ĐẠT khi có `"dat": true` **và** SHA256 của nó khớp `SHA256SUMS.txt`. Không có file này là chưa đạt. Dừng giữa chừng thì kết luận là CHƯA HOÀN THÀNH.
- `KET_QUA_LENH_2.json` là kết luận của lệnh 2, ghi sau cùng. Không có file này là chưa chốt. `"dat": true` chỉ là điều kiện cần: chỉ là ĐẠT khi bảng SHA256 mà nó nêu tên khớp **mọi file đang có** trong thư mục, không thiếu, không thừa, trừ `nhat_ky.log` ở gốc và chính bảng đó.
- **Lượt lệnh 2 đã ĐẠT là thư mục đóng.** Đừng thêm, sửa, đổi tên hay xóa gì trong đó, kể cả ghi chú. Thêm một file là kết luận mất hiệu lực. Muốn mở SKP để xem thì chép ra chỗ khác rồi mở bản chép. Muốn sao lưu thì chép cả thư mục; lệnh 4, 5, 6 từ chối ghi vào đó.
- Hộp thoại lệnh 2 có thể nói: ĐẠT; KHÔNG ĐẠT; KHÔNG ĐẠT, KẾT LUẬN KHÔNG HỢP LỆ; KHÔNG XÁC MINH ĐƯỢC; CHƯA CHỐT. Chỉ "ĐẠT" là đạt. Có file `KET_QUA_LENH_2_THU_HOI.json` là kết luận đã bị thu hồi.
- **Ruby Console hỏng là lệnh 2 dừng và KHÔNG ĐẠT.** Khi chạy bình thường, Console có các dòng "LQD BASE, lệnh 2: ..." ở từng mốc.
- Hộp thoại có dòng "LƯU Ý, sau khi đã lập kết luận" nghĩa là nhật ký hoặc Console hỏng sau khi đã chốt; kết luận trên đĩa không đổi.
- Chạy nốt bằng lệnh 4 một lượt lệnh 2 không đạt thì kết luận của lệnh 2 không đổi. Muốn đạt phải chạy lượt mới.
- Hộp thoại kết quả lệnh 1 luôn có dòng **Dọn dẹp**: sạch hoàn toàn, còn file nào (nêu tên), hoặc không xác định được. Khác "sạch hoàn toàn" là KHÔNG ĐẠT. Đừng tự xóa file được nêu tên trước khi gửi kết quả.
- Kết quả kiểm môi trường chỉ dùng cho lần mở SketchUp này. Tắt SketchUp rồi mở lại thì công cụ tự đo lại trước khi chụp.
- **Trước mỗi lệnh 1, 2, 3, 4, 6, công cụ hỏi xin dùng model đang mở.** Đọc cảnh báo, bấm OK, rồi gõ `DONG`. Bấm Cancel, để trống hoặc gõ sai đều là hủy: model giữ nguyên, không có gì được tạo.
- Lượt chụp thử nằm trong thư mục riêng, không tính vào lượt chính.
- Trong lúc chạy, đừng thao tác trong SketchUp, **kể cả xoay hình**. Xoay camera, đổi style, thêm scene giữa hai trường hợp đều làm lượt dừng. Chữ ở thanh trạng thái cho biết tiến độ.
- Muốn dừng: gõ `LqdBase.dung` trong Ruby Console, hoặc dùng lệnh 8. Lệnh này **không dừng ngay**: trường hợp đang chạy chạy hết rồi lượt mới dừng. Chạy nốt bằng lệnh 4.
- Nếu lỡ mở model khác trong lúc chạy: công cụ dừng, không đóng model đó. Lưu việc của bạn, tạo model mới, rồi dùng lệnh 4 để chạy tiếp.
- Lệnh 9 tạo bản công khai của một lượt: bỏ SKP, SHA256, đường dẫn, tọa độ, tên extension, rồi tự quét lại. Còn sót thì không tạo.
- Lệnh 7 so hai lượt chụp với nhau và ghi báo cáo ra thư mục `DOI_CHIEU_...` mới.

**Bản đầy đủ có SKP và thông tin máy, giữ riêng.** Chỉ đưa lên GitHub bản do lệnh 9 tạo.

## 3. Đầu ra

```
BASE_20261229_090000_a1b2c3/     một lượt chụp
  moi_truong.json                phiên bản SketchUp, Ruby, Windows, plugin, kết quả kiểm môi trường
  nhat_ky.log                    nhật ký chung
  BAO_CAO_01.md, .html           báo cáo; bản .html xem được ảnh theo ID
  DANH_SACH_01.csv               bảng ID, model, ảnh, log, SHA256
  SHA256SUMS_01.txt              SHA256 của mọi file, trừ nhat_ky.log vì file này còn ghi tiếp
  KET_QUA_LENH_2.json            kết luận của lệnh 2, chỉ có ở lượt chụp thử
  goc/                           RBZ gốc và manifest
  kiem_cong_cu/                  SIG-02, BAK-01, BAK-02, BAK-03; CHUP_THU (số đo của lệnh 2); DUT nếu lượt bị đứt
  truong_hop/BASE-082/
    BASE-082.skp                 model sau cùng, chỉ đọc
    BASE-082_truoc.skp           model trước thao tác sửa (16 ca có sửa)
    BASE-082_truoc_chu_ky.json   chữ ký của model trước khi sửa
    BASE-082_iso.png, _tren.png  hai ảnh, góc nhìn cố định
    BASE-082_thong_so.json       mặt bằng, thông số, từng ô đã nhập
    BASE-082_du_lieu.json        nguyên văn data, rail, free
    BASE-082_chu_ky.json         chữ ký hình
    BASE-082_delta.json          mọi khác biệt quanh save_copy, đã che
    BASE-082_mo_lai.json         mọi khác biệt khi mở lại, đã che
    BASE-082_su_kien.jsonl       từng lệnh API: dòng trước, dòng sau
    BASE-082_log.txt             mọi hộp thoại và lỗi
    BASE-082_ho_so.json          nối ID với từng file và SHA256, ghi sau cùng
    BASE-082_dut.json            chỉ có khi lượt đứt ở ca này
```

ID từ BASE-001 đến BASE-096 cố định giữa các lượt. ID nằm ở tên file và hồ sơ, không ghi vào model.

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
- **Kết quả chỉ lưu bằng `save_copy`.** `save` chỉ dùng một lần đầu mỗi ca, để lưu model trống thành tệp nháp trong thư mục tạm, vì SketchUp không cho `save_copy` model chưa từng lưu.
- **Mọi SKP đã lưu đều được mở lại để kiểm**, kể cả `_truoc.skp`: mở được, đúng chữ ký, SHA256 không đổi. Không đạt thì dừng cả lượt.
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
| "CHƯA dọn sạch", "còn tệp tạm" | Lượt dừng. Các ca đã chụp vẫn dùng được. Đóng SketchUp rồi xóa file tạm được nêu tên |
| "Model tạm còn mở", "Còn file tạm" | Đóng cửa sổ model tạm được nêu tên, rồi xóa file. Công cụ không tự làm vì không chắc an toàn |
| SIG-02 ghi `chua_xoa_duoc` | Windows chưa cho xóa SKP tạm. Đóng SketchUp, xóa file được nêu tên, chạy lại |
| Một ca ghi LỖI (L1: plugin không dựng được) | Các ca khác vẫn chạy nếu đủ điều kiện an toàn. Xem `_log.txt` của ca đó, rồi dùng lệnh 4 để chạy lại. Bản lỗi được giữ với tên `BASE-0xx.loi_1` |
| SketchUp bị tắt giữa chừng | Mở lại, dùng lệnh 4 |
| Một ca ghi KHÔNG ĐẠT, hoặc "CHƯA hoàn thành" | Lượt đã dừng. Không chạy lại ngay, gửi mình `_ho_so.json` hoặc `_dut.json` của ca đó |
| "Không ghi được dòng trước/sau" của nhật ký | Kiểm ổ đĩa. Tự đóng model tạm được nêu tên, không lưu |
| "KHÔNG ỔN ĐỊNH" | Model được để nguyên. Gửi mình nguyên văn |
| "Plugin đã được dùng trong lần mở SketchUp này" | Khởi động lại SketchUp rồi chạy lại |
| "extension khác đang nạp" | Tắt chúng, khởi động lại SketchUp |
| SIG-01 không đạt | Dừng. Lý do nằm trong `_ho_so.json`, mục `sig01.ly_do` |
| SIG-02 ghi CHƯA ĐỦ BẰNG CHỨNG ở bài a hoặc i | SketchUp không giữ phép dời 0,02 mm. Dừng, gửi mình kết quả. Ngưỡng 0,01 mm không được nới |
| BUG "KHÔNG tái hiện như báo cáo GĐ0" | Không phải lỗi công cụ. Đây là sai lệch cần giải thích trước khi nghiệm thu |
| BAK-02 không đạt | Chép lại sang nơi khác; kiểm ổ đĩa |

## 6. Trước khi sửa mã plugin

Cần đủ: BASE 96/96; SIG-01, SIG-02, BAK-01, BAK-02, BAK-03 ĐẠT; dòng "Môi trường SketchUp 2022 thật" và "Plugin còn nguyên" ĐẠT; mục "Cần giải thích trước khi nghiệm thu" trống hoặc đã được giải thích. Sau đó vẫn cần bạn duyệt riêng.
