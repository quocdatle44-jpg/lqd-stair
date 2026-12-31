# Kết quả từng bài, bản LQD BASE 1.4.2

**GIẢ LẬP, Ruby 2.7.2 ngoài SketchUp. KHÔNG PHẢI KIỂM THỬ SKETCHUP THẬT.**

Cột "Thường": model mới không có từ điển nào. Cột "META": mọi model mới mang sẵn ba từ điển như template thật (`LQD_META=1`). Dấu "-": bài không chạy ở cấu hình đó, không tính là đạt.


## ghep.rb, bài cũ, giữ nguyên ID và kỳ vọng

Thường 7/7. Không phụ thuộc model, chạy một cấu hình.

| ID | Bài | Thường | META |
|---|---|---|---|
| GH-001 | Hai đỉnh cách nhau 0,009 mm, mọi thứ tự: ghép đủ | ĐẠT | - |
| GH-002 | Cụm 4 đến 7 đỉnh trong 0,004 mm, đảo thứ tự 300 lần: không báo nhầm (sai 0) | ĐẠT | - |
| GH-003 | Đổi nối cạnh trong cụm đỉnh sát nhau: luôn phát hiện (sót 0) | ĐẠT | - |
| GH-004 | Dời một đỉnh 0,0101 mm: luôn phát hiện, ngưỡng 0,01 giữ nguyên (sót 0) | ĐẠT | - |
| GH-005 | Cụm quá lớn: không báo khớp bừa (Chưa kết luận, ) | ĐẠT | - |
| GH-006 | Hai group trùng tên, trùng hộp bao, đảo thứ tự: ghép đúng | ĐẠT | - |
| GH-007 | Như trên nhưng một group bị thay: phát hiện | ĐẠT | - |

## kiem.rb, bài cũ, giữ nguyên ID và kỳ vọng

Thường 42/42. META 42/42.

| ID | Bài | Thường | META |
|---|---|---|---|
| K1-001 | Plugin bị sửa một file: từ chối, không tạo gì | ĐẠT | ĐẠT |
| K1-002 | Có file lạ trong plugin: từ chối | ĐẠT | ĐẠT |
| K1-003 | Model đang mở đã sửa: từ chối | ĐẠT | ĐẠT |
| K1-004 | Sai phiên bản SketchUp: từ chối | ĐẠT | ĐẠT |
| K1-005 | File lạ ở thư mục Plugins (LQD_Stair (1).rb): từ chối | ĐẠT | ĐẠT |
| K1-006 | File lạ ở thư mục Plugins (lqd-stair-fix.rbe): từ chối | ĐẠT | ĐẠT |
| K1-007 | File lạ ở thư mục Plugins (va_loi.rb): từ chối | ĐẠT | ĐẠT |
| K1-008 | Bản cài thứ hai ở thư mục Plugins khác: từ chối | ĐẠT | ĐẠT |
| K1-009 | Plugin khác chèn hàm vào LQD_Stair trong bộ nhớ: từ chối | ĐẠT | ĐẠT |
| K1-010 | Plugin không nằm trong thư mục Plugins: từ chối | ĐẠT | ĐẠT |
| K1-011 | save_copy hỏng ngay từ đầu: từ chối, không chuyển sang save | ĐẠT | ĐẠT |
| K1-012 | save_copy hỏng ở ca 3: dừng cả lượt, model đang mở không gắn file BASE | ĐẠT | ĐẠT |
| K1-013 | Plugin khác gọi hộp thoại khi đang chụp: tới hàm gốc | ĐẠT | ĐẠT |
| K1-014 | Plugin khác đọc cấu hình: nhận giá trị thật | ĐẠT | ĐẠT |
| K1-015 | Chạy chồng: bị chặn, hàm gốc đã trả lại | ĐẠT | ĐẠT |
| K1-016 | Lỗi khi đang thay hàm thứ hai: trả lại đủ, nhả khóa | ĐẠT | ĐẠT |
| K1-017 | Ngắt đột ngột giữa ca: trả lại đủ, nhả khóa | ĐẠT | ĐẠT |
| K1-018 | Hai cửa sổ xử lý cùng một lượt: bị chặn | ĐẠT | ĐẠT |
| K1-019 | Dừng giữa chừng: còn 6 ca đã xong | ĐẠT | ĐẠT |
| K1-020 | Ca lỗi được ghi, các ca khác vẫn chạy (BASE-076, BASE-077) | ĐẠT | ĐẠT |
| K1-021 | Chạy tiếp đủ 96, ca lỗi cũ được giữ lại | ĐẠT | ĐẠT |
| K1-022 | Chạy tiếp không đụng ca đã xong | ĐẠT | ĐẠT |
| K1-023 | sha256sum -c của lượt chụp | ĐẠT | ĐẠT |
| K1-024 | BAK-01, BAK-02 đạt | ĐẠT | ĐẠT |
| K1-025 | Sao lưu lần hai cùng chỗ: không ghi đè | ĐẠT | ĐẠT |
| K1-026 | BAK-03 đạt | ĐẠT | ĐẠT |
| K1-027 | File BASE không đổi sau BAK-03 | ĐẠT | ĐẠT |
| K1-028 | Mọi mục cổng đạt trong giả lập, riêng Môi trường thật thì không | ĐẠT | ĐẠT |
| K1-029 | Báo cáo giả lập không in ĐẠT ở cổng | ĐẠT | ĐẠT |
| K1-030 | BAK-03 bắt được model sao lưu bị sửa | ĐẠT | ĐẠT |
| K1-031 | BAK-01 bắt được ảnh bị thiếu | ĐẠT | ĐẠT |
| K1-032 | Chụp đủ 96 xong: không sót thư mục hay file tạm | ĐẠT | ĐẠT |
| K1-033 | Chạy lại lượt hai: 96/96 trùng, thư mục riêng | ĐẠT | ĐẠT |
| K1-034 | Khác biệt không khai báo: NGOÀI Ý MUỐN | ĐẠT | ĐẠT |
| K1-035 | Khác biệt đã khai báo: CHỦ ĐÍCH | ĐẠT | ĐẠT |
| K1-036 | Ghi đè bị chặn | ĐẠT | ĐẠT |
| K1-037 | SIG-02a: SketchUp bỏ qua 0,02 mm thì ghi chưa đủ bằng chứng, không ghi đạt | ĐẠT | ĐẠT |
| K1-038 | SIG-02i: SketchUp không giữ 0,02 mm khi lưu thì chưa đủ bằng chứng | ĐẠT | ĐẠT |
| K1-039 | SIG-02 đủ 9 bài, file BASE không đổi | ĐẠT | ĐẠT |
| K1-040 | Bộ công cụ và RBZ gốc không đổi | ĐẠT | ĐẠT |
| K1-041 | File plugin không đổi | ĐẠT | ĐẠT |
| K1-042 | Hộp thoại thật của plugin được trả lại sau khi chạy | ĐẠT | ĐẠT |

## kiem3.rb, bài cũ, giữ nguyên ID và kỳ vọng

Thường 27/27. META 27/27.

| ID | Bài | Thường | META |
|---|---|---|---|
| K3-001 | A1 _truoc.skp hỏng: đúng ca đó KHÔNG ĐẠT, ca trước vẫn đạt, dừng cả lượt | ĐẠT | ĐẠT |
| K3-002 | A2 Ca có _truoc: mở lại và so cả hai SKP | ĐẠT | ĐẠT |
| K3-003 | A3 File .skp chính hỏng: KHÔNG ĐẠT | ĐẠT | ĐẠT |
| K3-004 | A4 _truoc.skp mở được nhưng khác nội dung: SIG-01 không đạt | ĐẠT | ĐẠT |
| K3-005 | A5 Bản sao thử không mở lại được: từ chối chụp | ĐẠT | ĐẠT |
| K3-006 | A6 Danh sách ca có _truoc: 16 | ĐẠT | ĐẠT |
| K3-007 | B StandardError ở bước mở bản sao: dọn ngay, ghi không đạt, bài i vẫn chạy | ĐẠT | ĐẠT |
| K3-008 | B Interrupt ở bước mở bản sao: dọn ngay, ghi không đạt | ĐẠT | ĐẠT |
| K3-009 | B StandardError ở bước lưu SKP tạm: dọn ngay, ghi không đạt, bài i vẫn chạy | ĐẠT | ĐẠT |
| K3-010 | B Interrupt ở bước lưu SKP tạm: dọn ngay, ghi không đạt | ĐẠT | ĐẠT |
| K3-011 | B StandardError ở bước mở lại SKP tạm: dọn ngay, ghi không đạt, bài i vẫn chạy | ĐẠT | ĐẠT |
| K3-012 | B Interrupt ở bước mở lại SKP tạm: dọn ngay, ghi không đạt | ĐẠT | ĐẠT |
| K3-013 | B StandardError ở bước đọc lần đầu: dọn ngay, ghi không đạt, bài i vẫn chạy | ĐẠT | ĐẠT |
| K3-014 | B Interrupt ở bước đọc lần đầu: dọn ngay, ghi không đạt | ĐẠT | ĐẠT |
| K3-015 | B StandardError ở bước đọc chữ ký: dọn ngay, ghi không đạt, bài i vẫn chạy | ĐẠT | ĐẠT |
| K3-016 | B Interrupt ở bước đọc chữ ký: dọn ngay, ghi không đạt | ĐẠT | ĐẠT |
| K3-017 | B StandardError ở bước ghi thuộc tính: dọn ngay, ghi không đạt, bài i vẫn chạy | ĐẠT | ĐẠT |
| K3-018 | B Interrupt ở bước ghi thuộc tính: dọn ngay, ghi không đạt | ĐẠT | ĐẠT |
| K3-019 | B Windows không cho xóa SKP tạm: bài KHÔNG ĐẠT, nêu tên file | ĐẠT | ĐẠT |
| K3-020 | C1 Người dùng mở model khác giữa hai nhịp: dừng, không đóng, không sửa | ĐẠT | ĐẠT |
| K3-021 | C2 Chạy tiếp được sau khi dừng vì đổi model | ĐẠT | ĐẠT |
| K3-022 | C3 Đổi sang model chưa lưu ở mọi nhịp (4 nhịp): không lần nào bị đóng hay sửa | ĐẠT | ĐẠT |
| K3-023 | C4 Người dùng vẽ thêm vào model đang chụp: dừng, không đóng | ĐẠT | ĐẠT |
| K3-024 | C5 SIG-02 từ chối sửa model người dùng | ĐẠT | ĐẠT |
| K3-025 | C6 Ngoài thư mục tạm thì từ chối, kể cả khi dấu sở hữu khớp | ĐẠT | ĐẠT |
| K3-026 | C7 Model bị đổi giữa bài SIG-02h: dừng, để nguyên model người dùng, vẫn xóa SKP tạm | ĐẠT | ĐẠT |
| K3-027 | Không còn file tạm nào | ĐẠT | ĐẠT |

## kiem4.rb, bài cũ, giữ nguyên ID và kỳ vọng

Thường 79/79. META 79/79.

| ID | Bài | Thường | META |
|---|---|---|---|
| K4-001 | 0 Lượt đủ 96: 96/96 SIG-01, SIG-02 đạt, không sót gì | ĐẠT | ĐẠT |
| K4-002 | 0 BAK-01, BAK-02 đạt khi đủ | ĐẠT | ĐẠT |
| K4-003 | 0 BAK-03 đạt khi đủ, đọc 112 SKP | ĐẠT | ĐẠT |
| K4-004 | A Thiếu _truoc.skp: KHÔNG ĐẠT, SIG-01 không đạt | ĐẠT | ĐẠT |
| K4-005 | A Thiếu _truoc_chu_ky.json: KHÔNG ĐẠT | ĐẠT | ĐẠT |
| K4-006 | A _truoc.skp không mở được: KHÔNG ĐẠT, không sót file tạm | ĐẠT | ĐẠT |
| K4-007 | A _truoc.skp mở được nhưng sai chữ ký: SIG-01 không đạt, nêu lý do | ĐẠT | ĐẠT |
| K4-008 | A modified? bật sau khi đọc: SIG-01 không đạt | ĐẠT | ĐẠT |
| K4-009 | A modified? đã bật ngay khi mở: SIG-01 không đạt | ĐẠT | ĐẠT |
| K4-010 | A SKP bị đổi sau khi đọc: BAK-01 báo sai | ĐẠT | ĐẠT |
| K4-011 | A BAK-01 thiếu file trước: không đạt | ĐẠT | ĐẠT |
| K4-012 | A BAK-01 thiếu bằng chứng đọc lại _truoc, dù cờ SIG-01 ghi đạt: không đạt | ĐẠT | ĐẠT |
| K4-013 | A BAK-03 hồ sơ mất khóa skp_truoc: không bỏ qua, không đạt | ĐẠT | ĐẠT |
| K4-014 | A BAK-03 bản sao lưu thiếu _truoc.skp: không đạt, đúng ca | ĐẠT | ĐẠT |
| K4-015 | A BAK-03 mất cả hồ sơ một ca: không đạt | ĐẠT | ĐẠT |
| K4-016 | A BAK-01 đạt lại khi đủ file, file BASE không đổi | ĐẠT | ĐẠT |
| K4-017 | Bh ArgumentError khi mở bản sao: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-018 | Bh Interrupt khi mở bản sao: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-019 | Bh ArgumentError khi mở xong nhưng lỗi trước khi trả về: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-020 | Bh Interrupt khi mở xong nhưng lỗi trước khi trả về: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-021 | Bh ArgumentError khi đọc lần đầu: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-022 | Bh Interrupt khi đọc lần đầu: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-023 | Bh ArgumentError khi gài lỗi: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-024 | Bh Interrupt khi gài lỗi: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-025 | Bh ArgumentError khi lưu SKP tạm: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-026 | Bh Interrupt khi lưu SKP tạm: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-027 | Bh ArgumentError khi mở lại, lỗi trước khi trả về: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-028 | Bh Interrupt khi mở lại, lỗi trước khi trả về: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-029 | Bh ArgumentError khi đọc chữ ký: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-030 | Bh Interrupt khi đọc chữ ký: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-031 | Bi ArgumentError khi mở bản sao: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-032 | Bi Interrupt khi mở bản sao: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-033 | Bi ArgumentError khi mở xong nhưng lỗi trước khi trả về: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-034 | Bi Interrupt khi mở xong nhưng lỗi trước khi trả về: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-035 | Bi ArgumentError khi đọc lần đầu: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-036 | Bi Interrupt khi đọc lần đầu: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-037 | Bi ArgumentError khi gài lỗi: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-038 | Bi Interrupt khi gài lỗi: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-039 | Bi ArgumentError khi lưu SKP tạm: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-040 | Bi Interrupt khi lưu SKP tạm: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-041 | Bi ArgumentError khi mở lại, lỗi trước khi trả về: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-042 | Bi Interrupt khi mở lại, lỗi trước khi trả về: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-043 | Bi ArgumentError khi đọc chữ ký: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-044 | Bi Interrupt khi đọc chữ ký: không đạt, giữ lỗi gốc, dọn sạch thật | ĐẠT | ĐẠT |
| K4-045 | B Chuyển model giữa bài h (dùng lại đối tượng model): model tạm đã bị thay, dọn sạch | ĐẠT | ĐẠT |
| K4-046 | B Chuyển model giữa bài h (đối tượng model mới): model tạm đã bị thay, dọn sạch | ĐẠT | ĐẠT |
| K4-047 | B Chuyển model giữa bài h (nhiều cửa sổ): model tạm còn mở thì nêu tên, không xóa, không báo sạch | ĐẠT | ĐẠT |
| K4-048 | B Windows từ chối xóa file: không đạt, không báo sạch, nêu tên | ĐẠT | ĐẠT |
| K4-049 | B Không đóng được model tạm: file đang mở không bị xóa, không báo sạch, lỗi gốc còn | ĐẠT | ĐẠT |
| K4-050 | B xoa_tam từ chối file ngoài thư mục tạm | ĐẠT | ĐẠT |
| K4-051 | C Người dùng mở model khác ở từng nhịp, đối tượng model mới: 5/5 dừng đúng, model còn nguyên | ĐẠT | ĐẠT |
| K4-052 | C Người dùng mở model chưa lưu ở từng nhịp, đối tượng model mới: 5/5 dừng đúng, model còn nguyên | ĐẠT | ĐẠT |
| K4-053 | C Người dùng mở model khác ở từng nhịp, dùng lại đối tượng model: 5/5 dừng đúng, model còn nguyên | ĐẠT | ĐẠT |
| K4-054 | C Người dùng mở model chưa lưu ở từng nhịp, dùng lại đối tượng model: 5/5 dừng đúng, model còn nguyên | ĐẠT | ĐẠT |
| K4-055 | C Người dùng mở model khác ở từng nhịp, nhiều cửa sổ: 5/5 dừng đúng, model còn nguyên | ĐẠT | ĐẠT |
| K4-056 | C Người dùng mở model chưa lưu ở từng nhịp, nhiều cửa sổ: 5/5 dừng đúng, model còn nguyên | ĐẠT | ĐẠT |
| K4-057 | C Mở lại đúng file tạm, cùng nội dung (đối tượng model mới, có sự kiện): không nhận lại, không đóng | ĐẠT | ĐẠT |
| K4-058 | C Mở lại đúng file tạm, cùng nội dung (đối tượng model mới, không có sự kiện): không nhận lại, không đóng | ĐẠT | ĐẠT |
| K4-059 | C Mở lại đúng file tạm, cùng nội dung (dùng lại đối tượng model, có sự kiện): không nhận lại, không đóng | ĐẠT | ĐẠT |
| K4-060 | C Mở lại đúng file tạm, cùng nội dung (dùng lại đối tượng model, không có sự kiện): không nhận lại, không đóng | ĐẠT | ĐẠT |
| K4-061 | C Người dùng dời đỉnh trong group: dừng, không đóng, giữ nguyên phần đã sửa | ĐẠT | ĐẠT |
| K4-062 | C Người dùng xóa đối tượng trong group: dừng, không đóng, giữ nguyên phần đã sửa | ĐẠT | ĐẠT |
| K4-063 | C Người dùng đổi tag trong group: dừng, không đóng, giữ nguyên phần đã sửa | ĐẠT | ĐẠT |
| K4-064 | C Người dùng ghi thuộc tính trong group: dừng, không đóng, giữ nguyên phần đã sửa | ĐẠT | ĐẠT |
| K4-065 | C Người dùng thêm đối tượng ngoài cùng: dừng, không đóng, giữ nguyên phần đã sửa | ĐẠT | ĐẠT |
| K4-066 | C Người dùng xóa đối tượng ngoài cùng: dừng, không đóng, giữ nguyên phần đã sửa | ĐẠT | ĐẠT |
| K4-067 | C Người dùng đang mở group để sửa: dừng, không đóng, giữ nguyên phần đã sửa | ĐẠT | ĐẠT |
| K4-068 | C Interrupt ở việc nhan_tu_trong!: ném tiếp, nhả khóa, bỏ @dang_chay, không báo xong | ĐẠT | ĐẠT |
| K4-069 | C Interrupt ở việc dung_ca: ném tiếp, nhả khóa, bỏ @dang_chay, không báo xong | ĐẠT | ĐẠT |
| K4-070 | C Interrupt ở việc doc_lai: ném tiếp, nhả khóa, bỏ @dang_chay, không báo xong | ĐẠT | ĐẠT |
| K4-071 | C Interrupt ở việc ghi_ho_so: ném tiếp, nhả khóa, bỏ @dang_chay, không báo xong | ĐẠT | ĐẠT |
| K4-072 | C Interrupt từ SIG-02h qua chay_sig02 lên chay_hang: ghi không đạt, dọn sạch, nhả hết | ĐẠT | ĐẠT |
| K4-073 | C Chạy tiếp được sau Interrupt | ĐẠT | ĐẠT |
| K4-074 | C Người dùng chuyển model lúc SIG-02h chạy trong hàng đợi: dừng, model còn nguyên, SIG-02 không đạt | ĐẠT | ĐẠT |
| K4-075 | C Interrupt giữa BAK-03: ghi KHÔNG ĐẠT, không giữ kết quả đạt cũ | ĐẠT | ĐẠT |
| K4-076 | C Không tạo được timer: nhả khóa, bỏ @dang_chay | ĐẠT | ĐẠT |
| K4-077 | C Hàng đợi đứt mà không xóa được file tạm: nói rõ, không báo sạch | ĐẠT | ĐẠT |
| K4-078 | Cuối: 112 SKP BASE của lượt 96 không đổi | ĐẠT | ĐẠT |
| K4-079 | Cuối: hàm giao diện gốc đã trả lại | ĐẠT | ĐẠT |

## kiem5.rb, bài cũ, giữ nguyên ID và kỳ vọng

Thường 520/520. META 520/520.

| ID | Bài | Thường | META |
|---|---|---|---|
| K5-001 | T1 Model mới, layer cũ hết hiệu lực: cho phép | ĐẠT | ĐẠT |
| K5-002 | T2 Đối tượng Model dùng lại, layer cũ hết hiệu lực: cho phép | ĐẠT | ĐẠT |
| K5-003 | T3 Layer cũ còn valid?, == trả true, equal? trả false: vẫn phát hiện model đã thay | ĐẠT | ĐẠT |
| K5-004 | T3 Kiểm môi trường trong tình huống đó: đạt nhờ equal? | ĐẠT | ĐẠT |
| K5-005 | T4 Model (đối tượng mới) và mọi mốc cùng dùng lại, không có sự kiện: từ chối, không tạo thư mục | ĐẠT | ĐẠT |
| K5-006 | T4 Model và mọi mốc cùng dùng lại, không có sự kiện: từ chối, không tạo thư mục | ĐẠT | ĐẠT |
| K5-007 | T5 Như T4 nhưng sự kiện vẫn đến đúng: vẫn từ chối | ĐẠT | ĐẠT |
| K5-008 | T5 Chỉ layer dùng lại, style và entities độc lập: từ chối, không bỏ bớt mốc | ĐẠT | ĐẠT |
| K5-009 | T5 Không chụp được trong tình huống đó | ĐẠT | ĐẠT |
| K5-010 | T5 Giữa lượt, khoảng 0: mọi mốc báo vẫn là model cũ, chỉ sự kiện cho biết có model mới: dấu hiệu mâu thuẫn, dừng, không đóng | ĐẠT | ĐẠT |
| K5-011 | T5 Giữa lượt, khoảng 1: mọi mốc báo vẫn là model cũ, chỉ sự kiện cho biết có model mới: dấu hiệu mâu thuẫn, dừng, không đóng | ĐẠT | ĐẠT |
| K5-012 | T5 Giữa lượt, khoảng 2: mọi mốc báo vẫn là model cũ, chỉ sự kiện cho biết có model mới: dấu hiệu mâu thuẫn, dừng, không đóng | ĐẠT | ĐẠT |
| K5-013 | T6 Sự kiện không đến: từ chối | ĐẠT | ĐẠT |
| K5-014 | T6 Sự kiện đến trễ một nhịp: từ chối | ĐẠT | ĐẠT |
| K5-015 | T6 Sự kiện đến hai lần: từ chối, nêu số sự kiện | ĐẠT | ĐẠT |
| K5-016 | T7 Để yên mà mốc báo sai một lần, ở nhịp 1/10: từ chối | ĐẠT | ĐẠT |
| K5-017 | T7 Để yên mà mốc báo sai một lần, ở nhịp 5/10: từ chối | ĐẠT | ĐẠT |
| K5-018 | T7 Để yên mà mốc báo sai một lần, ở nhịp 10/10: từ chối | ĐẠT | ĐẠT |
| K5-019 | T7 Một loại mốc mỗi lần đọc ra đối tượng khác: từ chối ngay từ đầu | ĐẠT | ĐẠT |
| K5-020 | T8 Tạo model mới: mọi mốc sai ở lần 7: từ chối, không làm lần 8 | ĐẠT | ĐẠT |
| K5-021 | T8 Tạo model mới: riêng layer sai ở lần 7: từ chối, không làm lần 8 | ĐẠT | ĐẠT |
| K5-022 | T8 Mở file khác: mọi mốc sai ở lần 7: từ chối, không làm lần 8 | ĐẠT | ĐẠT |
| K5-023 | T8 Mở file khác: riêng layer sai ở lần 7: từ chối, không làm lần 8 | ĐẠT | ĐẠT |
| K5-024 | T8 Mở lại đúng file cũ: mọi mốc sai ở lần 7: từ chối, không làm lần 8 | ĐẠT | ĐẠT |
| K5-025 | T8 Mở lại đúng file cũ: riêng layer sai ở lần 7: từ chối, không làm lần 8 | ĐẠT | ĐẠT |
| K5-026 | T8 Mở bản sao cùng nội dung: mọi mốc sai ở lần 7: từ chối, không làm lần 8 | ĐẠT | ĐẠT |
| K5-027 | T8 Mở bản sao cùng nội dung: riêng layer sai ở lần 7: từ chối, không làm lần 8 | ĐẠT | ĐẠT |
| K5-028 | T8 Tạo model mới: sự kiện thiếu ở lần 3: từ chối, không làm lần 4 | ĐẠT | ĐẠT |
| K5-029 | T8 Mở file khác: sự kiện thiếu ở lần 3: từ chối, không làm lần 4 | ĐẠT | ĐẠT |
| K5-030 | T8 Mở lại đúng file cũ: sự kiện thiếu ở lần 3: từ chối, không làm lần 4 | ĐẠT | ĐẠT |
| K5-031 | T8 Mở bản sao cùng nội dung: sự kiện thiếu ở lần 3: từ chối, không làm lần 4 | ĐẠT | ĐẠT |
| K5-032 | T9 Mốc cũ vẫn hiệu lực sau lần đóng thứ 1 giữa lượt: dừng, không chuyển ca, không báo xong | ĐẠT | ĐẠT |
| K5-033 | T9 Mốc cũ vẫn hiệu lực sau lần đóng thứ 2 giữa lượt: dừng, không chuyển ca, không báo xong | ĐẠT | ĐẠT |
| K5-034 | T9 Mốc cũ vẫn hiệu lực sau lần đóng thứ 3 giữa lượt: dừng, không chuyển ca, không báo xong | ĐẠT | ĐẠT |
| K5-035 | T10 Mở lại cùng đường dẫn, nội dung và ID (đối tượng model mới, có sự kiện, layer cũ còn valid?): không nhận lại, không đóng | ĐẠT | ĐẠT |
| K5-036 | T10 Mở lại cùng đường dẫn, nội dung và ID (đối tượng model mới, có sự kiện): không nhận lại, không đóng | ĐẠT | ĐẠT |
| K5-037 | T10 Mở lại cùng đường dẫn, nội dung và ID (đối tượng model mới, không sự kiện, layer cũ còn valid?): không nhận lại, không đóng | ĐẠT | ĐẠT |
| K5-038 | T10 Mở lại cùng đường dẫn, nội dung và ID (đối tượng model mới, không sự kiện): không nhận lại, không đóng | ĐẠT | ĐẠT |
| K5-039 | T10 Mở lại cùng đường dẫn, nội dung và ID (dùng lại đối tượng model, có sự kiện, layer cũ còn valid?): không nhận lại, không đóng | ĐẠT | ĐẠT |
| K5-040 | T10 Mở lại cùng đường dẫn, nội dung và ID (dùng lại đối tượng model, có sự kiện): không nhận lại, không đóng | ĐẠT | ĐẠT |
| K5-041 | T10 Mở lại cùng đường dẫn, nội dung và ID (dùng lại đối tượng model, không sự kiện, layer cũ còn valid?): không nhận lại, không đóng | ĐẠT | ĐẠT |
| K5-042 | T10 Mở lại cùng đường dẫn, nội dung và ID (dùng lại đối tượng model, không sự kiện): không nhận lại, không đóng | ĐẠT | ĐẠT |
| K5-043 | D Bốn tình huống, mỗi tình huống 20 lần, đối chứng âm riêng, đủ 252 lệnh API | ĐẠT | ĐẠT |
| K5-044 | D Ghi rõ là giả lập, và không nhận là chứng minh API | ĐẠT | ĐẠT |
| K5-045 | D Người dùng mở model khác khi đang kiểm môi trường, nhịp 0: từ chối, model còn nguyên, không tạo thư mục | ĐẠT | ĐẠT |
| K5-046 | D Người dùng mở model khác khi đang kiểm môi trường, nhịp 5: từ chối, model còn nguyên, không tạo thư mục | ĐẠT | ĐẠT |
| K5-047 | D Người dùng mở model khác khi đang kiểm môi trường, nhịp 12: từ chối, model còn nguyên, không tạo thư mục | ĐẠT | ĐẠT |
| K5-048 | D Người dùng mở model khác khi đang kiểm môi trường, nhịp 15: từ chối, model còn nguyên, không tạo thư mục | ĐẠT | ĐẠT |
| K5-049 | D Người dùng mở model khác khi đang kiểm môi trường, nhịp 25: từ chối, model còn nguyên, không tạo thư mục | ĐẠT | ĐẠT |
| K5-050 | D Dừng giữa lúc kiểm môi trường: không chụp, lần sau đo lại | ĐẠT | ĐẠT |
| K5-051 | D Đo đạt nhưng không xóa được file thử: từ chối, nêu tên file | ĐẠT | ĐẠT |
| K5-052 | D Kết quả của lần chạy SketchUp khác không được dùng lại | ĐẠT | ĐẠT |
| K5-053 | D IOError giữa lúc đo: từ chối, nhả hết, dọn sạch | ĐẠT | ĐẠT |
| K5-054 | D Interrupt giữa lúc đo: từ chối, nhả hết, dọn sạch | ĐẠT | ĐẠT |
| K5-055 | S1 xoay camera, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-056 | S1 xoay camera (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-057 | S1 dời camera, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-058 | S1 dời camera (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-059 | S1 thu phóng (góc nhìn), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-060 | S1 thu phóng (góc nhìn) (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-061 | S1 phối cảnh sang song song, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-062 | S1 phối cảnh sang song song (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-063 | S2 thêm scene, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-064 | S2 thêm scene (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-065 | S3 chọn style khác, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-066 | S3 chọn style khác (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-067 | S3 thêm style, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-068 | S3 thêm style (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-069 | S3 sửa style chưa lưu, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-070 | S3 sửa style chưa lưu (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-071 | S4 kiểu mặt, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-072 | S4 kiểu mặt (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-073 | S4 sương mù, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-074 | S4 sương mù (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-075 | S4 bật bóng, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-076 | S4 bật bóng (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-077 | S4 giờ đổ bóng, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-078 | S4 giờ đổ bóng (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-079 | S4 ẩn tag, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-080 | S4 ẩn tag (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-081 | S4 thêm tag, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-082 | S4 thêm tag (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-083 | S4 màu tag, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-084 | S4 màu tag (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-085 | S4 dời trục, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-086 | S4 dời trục (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-087 | S4 thêm mặt cắt, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-088 | S4 thêm mặt cắt (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-089 | S4 đơn vị, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-090 | S4 đơn vị (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-091 | S4 tên model, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-092 | S4 tên model (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-093 | S4 mô tả model, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-094 | S4 mô tả model (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-095 | S5 đường gióng, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-096 | S5 đường gióng (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-097 | S5 điểm gióng, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-098 | S5 điểm gióng (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-099 | S5 chữ, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-100 | S5 chữ (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-101 | S5 kích thước, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-102 | S5 kích thước (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-103 | S5 vẽ một cạnh, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-104 | S5 vẽ một cạnh (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-105 | S5 component chưa đặt, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-106 | S5 component chưa đặt (S6: modified? vẫn false), ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên | ĐẠT | ĐẠT |
| K5-107 | S2 xóa scene: phép đọc trạng thái thấy, modified? vẫn false | ĐẠT | ĐẠT |
| K5-108 | S2 đổi tên scene: phép đọc trạng thái thấy, modified? vẫn false | ĐẠT | ĐẠT |
| K5-109 | S2 chọn scene khác: phép đọc trạng thái thấy, modified? vẫn false | ĐẠT | ĐẠT |
| K5-110 | S2 cập nhật camera của scene: phép đọc trạng thái thấy, modified? vẫn false | ĐẠT | ĐẠT |
| K5-111 | S2 ẩn thêm đối tượng trong scene: phép đọc trạng thái thấy, modified? vẫn false | ĐẠT | ĐẠT |
| K5-112 | S4 bật tắt mặt cắt: phép đọc trạng thái thấy, modified? vẫn false | ĐẠT | ĐẠT |
| K5-113 | S5 dời đường gióng: phép đọc trạng thái thấy, modified? vẫn false | ĐẠT | ĐẠT |
| K5-114 | S5 sửa chữ: phép đọc trạng thái thấy, modified? vẫn false | ĐẠT | ĐẠT |
| K5-115 | S5 sửa kích thước: phép đọc trạng thái thấy, modified? vẫn false | ĐẠT | ĐẠT |
| K5-116 | S5 chữ nằm trong component: phép đọc trạng thái thấy, modified? vẫn false | ĐẠT | ĐẠT |
| K5-117 | S2 Đối chứng: đọc hai lần khi không ai đụng thì giống nhau, không bật modified? | ĐẠT | ĐẠT |
| K5-118 | S7 Đọc đường dẫn báo lỗi: dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-119 | S7 Đọc đường dẫn không có hàm (NotImplementedError): dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-120 | S7 Đọc cờ sửa báo lỗi: dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-121 | S7 Đọc cờ sửa không có hàm (NotImplementedError): dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-122 | S7 Đọc tên báo lỗi: dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-123 | S7 Đọc tên không có hàm (NotImplementedError): dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-124 | S7 Đọc camera báo lỗi: dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-125 | S7 Đọc camera không có hàm (NotImplementedError): dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-126 | S7 Đọc scene báo lỗi: dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-127 | S7 Đọc scene không có hàm (NotImplementedError): dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-128 | S7 Đọc style báo lỗi: dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-129 | S7 Đọc style không có hàm (NotImplementedError): dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-130 | S7 Đọc kiểu hiển thị báo lỗi: dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-131 | S7 Đọc kiểu hiển thị không có hàm (NotImplementedError): dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-132 | S7 Đọc bóng báo lỗi: dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-133 | S7 Đọc bóng không có hàm (NotImplementedError): dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-134 | S7 Đọc đơn vị báo lỗi: dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-135 | S7 Đọc đơn vị không có hàm (NotImplementedError): dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-136 | S7 Đọc trục báo lỗi: dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-137 | S7 Đọc trục không có hàm (NotImplementedError): dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-138 | S7 Đọc tag báo lỗi: dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-139 | S7 Đọc tag không có hàm (NotImplementedError): dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-140 | S7 Đọc mặt cắt báo lỗi: dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-141 | S7 Đọc mặt cắt không có hàm (NotImplementedError): dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-142 | S7 Đọc group đang sửa báo lỗi: dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-143 | S7 Đọc group đang sửa không có hàm (NotImplementedError): dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-144 | S7 Đọc component báo lỗi: dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-145 | S7 Đọc component không có hàm (NotImplementedError): dừng, không đóng, không báo xong | ĐẠT | ĐẠT |
| K5-146 | S7 Dữ liệu trả về là nil: không coi là không đổi, dừng | ĐẠT | ĐẠT |
| K5-147 | S7 Dữ liệu trả về là NaN: không coi là không đổi, dừng | ĐẠT | ĐẠT |
| K5-148 | S7 Dữ liệu trả về là kiểu lạ: không coi là không đổi, dừng | ĐẠT | ĐẠT |
| K5-149 | S7 Phân biệt "không đọc được" với "đã đổi" và "không đổi", kể cả khi hai lần cùng không đọc được | ĐẠT | ĐẠT |
| K5-150 | S7 Không đọc được ngay từ đầu: không chụp, không tạo thư mục, không sót phiên | ĐẠT | ĐẠT |
| K5-151 | S8 Chụp ảnh, đổi camera, thêm style và scene trong nhịp kín: không dừng, đủ 96 ca | ĐẠT | ĐẠT |
| K5-152 | S9 Sau mỗi nhịp (136 nhịp, gồm kiểm môi trường): model mới, trống, chưa sửa, không model tạm nào mở | ĐẠT | ĐẠT |
| K5-153 | F Mỗi ca nằm trọn trong một nhịp, mở và đóng cân nhau, kết thúc ở model trống | ĐẠT | ĐẠT |
| K5-154 | F Chưa lần nào thử xóa file của model đang mở | ĐẠT | ĐẠT |
| K5-155 | F Tổng số thư viện file SKP còn lại ngoài thư mục kết quả: 0 | ĐẠT | ĐẠT |
| K5-156 | S10 Model bị thay ngay trong nhịp, trước và sau bước dọn template, cả ba chế độ: không đóng, dừng | ĐẠT | ĐẠT |
| K5-157 | S10 Model bị thay ngay trong nhịp, trước và sau bước dựng, cả ba chế độ: không đóng, dừng | ĐẠT | ĐẠT |
| K5-158 | S10 Model bị thay ngay trong nhịp, trước và sau bước chụp ảnh, cả ba chế độ: không đóng, dừng | ĐẠT | ĐẠT |
| K5-159 | S10 Model bị thay ngay trong nhịp, trước và sau bước lưu SKP, cả ba chế độ: không đóng, dừng | ĐẠT | ĐẠT |
| K5-160 | S10 Model bị thay ngay trong nhịp, trước và sau bước đóng model dựng, cả ba chế độ: không đóng, dừng | ĐẠT | ĐẠT |
| K5-161 | S10 Model bị thay ngay trong nhịp, trước và sau bước mở bản sao, cả ba chế độ: không đóng, dừng | ĐẠT | ĐẠT |
| K5-162 | S10 Model bị thay ngay trong nhịp, trước và sau bước chép xong, sắp mở, cả ba chế độ: không đóng, dừng | ĐẠT | ĐẠT |
| K5-163 | S10 Model bị thay ngay trong nhịp, trước và sau bước đọc lại, cả ba chế độ: không đóng, dừng | ĐẠT | ĐẠT |
| K5-164 | S10 Model bị thay ngay trong nhịp, trước và sau bước ghi hồ sơ, cả ba chế độ: không đóng, dừng | ĐẠT | ĐẠT |
| K5-165 | S10 Model bị thay ngay trong nhịp, trước và sau bước xác nhận model nghỉ, cả ba chế độ: không đóng, dừng | ĐẠT | ĐẠT |
| K5-166 | S10 Không lần nào xóa file đang mở | ĐẠT | ĐẠT |
| K5-167 | S11 IOError trước khi kiểm model nghỉ: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-168 | S11 IOError sau khi kiểm model nghỉ: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-169 | S11 Interrupt trước khi kiểm model nghỉ: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-170 | S11 Interrupt sau khi kiểm model nghỉ: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-171 | S11 IOError trước khi nhận model trống: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-172 | S11 IOError sau khi nhận model trống: nhả hết, giữ lỗi gốc, không báo xong giả, nêu model tạm còn mở | ĐẠT | ĐẠT |
| K5-173 | S11 Interrupt trước khi nhận model trống: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-174 | S11 Interrupt sau khi nhận model trống: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-175 | S11 IOError trước khi dọn template: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-176 | S11 IOError sau khi dọn template: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-177 | S11 Interrupt trước khi dọn template: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-178 | S11 Interrupt sau khi dọn template: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-179 | S11 IOError trước khi dựng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-180 | S11 IOError sau khi dựng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-181 | S11 Interrupt trước khi dựng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-182 | S11 Interrupt sau khi dựng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-183 | S11 IOError trước khi chụp ảnh: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-184 | S11 IOError sau khi chụp ảnh: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-185 | S11 Interrupt trước khi chụp ảnh: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-186 | S11 Interrupt sau khi chụp ảnh: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-187 | S11 IOError trước khi lưu SKP: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-188 | S11 IOError sau khi lưu SKP: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-189 | S11 Interrupt trước khi lưu SKP: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-190 | S11 Interrupt sau khi lưu SKP: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-191 | S11 IOError trước khi gọi đóng: nhả hết, giữ lỗi gốc, không báo xong giả, nêu model tạm còn mở | ĐẠT | ĐẠT |
| K5-192 | S11 IOError sau khi gọi đóng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-193 | S11 Interrupt trước khi gọi đóng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-194 | S11 Interrupt sau khi gọi đóng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-195 | S11 IOError trước khi đóng model: nhả hết, giữ lỗi gốc, không báo xong giả, nêu model tạm còn mở | ĐẠT | ĐẠT |
| K5-196 | S11 IOError sau khi đóng model: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-197 | S11 Interrupt trước khi đóng model: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-198 | S11 Interrupt sau khi đóng model: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-199 | S11 IOError trước khi ghi nhận đã đóng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-200 | S11 IOError sau khi ghi nhận đã đóng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-201 | S11 Interrupt trước khi ghi nhận đã đóng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-202 | S11 Interrupt sau khi ghi nhận đã đóng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-203 | S11 IOError trước khi nhận model trống sau khi đóng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-204 | S11 IOError sau khi nhận model trống sau khi đóng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-205 | S11 Interrupt trước khi nhận model trống sau khi đóng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-206 | S11 Interrupt sau khi nhận model trống sau khi đóng: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-207 | S11 IOError trước khi mở bản sao: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-208 | S11 IOError sau khi mở bản sao: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-209 | S11 Interrupt trước khi mở bản sao: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-210 | S11 Interrupt sau khi mở bản sao: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-211 | S11 IOError trước khi mở file: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-212 | S11 IOError sau khi mở file: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-213 | S11 Interrupt trước khi mở file: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-214 | S11 Interrupt sau khi mở file: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-215 | S11 IOError trước khi ghi sổ model tạm: nhả hết, giữ lỗi gốc, không báo xong giả, nêu model tạm còn mở | ĐẠT | ĐẠT |
| K5-216 | S11 IOError sau khi ghi sổ model tạm: nhả hết, giữ lỗi gốc, không báo xong giả, nêu model tạm còn mở | ĐẠT | ĐẠT |
| K5-217 | S11 Interrupt trước khi ghi sổ model tạm: nhả hết, giữ lỗi gốc, không báo xong giả, nêu model tạm còn mở | ĐẠT | ĐẠT |
| K5-218 | S11 Interrupt sau khi ghi sổ model tạm: nhả hết, giữ lỗi gốc, không báo xong giả, nêu model tạm còn mở | ĐẠT | ĐẠT |
| K5-219 | S11 IOError trước khi đọc lại: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-220 | S11 IOError sau khi đọc lại: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-221 | S11 Interrupt trước khi đọc lại: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-222 | S11 Interrupt sau khi đọc lại: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-223 | S11 IOError trước khi ghi hồ sơ: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-224 | S11 IOError sau khi ghi hồ sơ: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-225 | S11 Interrupt trước khi ghi hồ sơ: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-226 | S11 Interrupt sau khi ghi hồ sơ: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-227 | S11 IOError trước khi xác nhận model nghỉ kế tiếp: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-228 | S11 IOError sau khi xác nhận model nghỉ kế tiếp: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-229 | S11 Interrupt trước khi xác nhận model nghỉ kế tiếp: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-230 | S11 Interrupt sau khi xác nhận model nghỉ kế tiếp: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-231 | S11 IOError trước khi chụp dấu model nghỉ: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-232 | S11 IOError sau khi chụp dấu model nghỉ: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-233 | S11 Interrupt trước khi chụp dấu model nghỉ: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-234 | S11 Interrupt sau khi chụp dấu model nghỉ: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-235 | S11 IOError trước khi xóa file tạm: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-236 | S11 IOError sau khi xóa file tạm: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-237 | S11 Interrupt trước khi xóa file tạm: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-238 | S11 Interrupt sau khi xóa file tạm: nhả hết, giữ lỗi gốc, không báo xong giả | ĐẠT | ĐẠT |
| K5-239 | E IOError trong lúc dọn dẹp (lech_so_huu) sau một Interrupt: vẫn nhả khóa và trạng thái chạy, lỗi không bị nuốt | ĐẠT | ĐẠT |
| K5-240 | E Interrupt trong lúc dọn dẹp (lech_so_huu) sau một Interrupt: vẫn nhả khóa và trạng thái chạy, lỗi không bị nuốt | ĐẠT | ĐẠT |
| K5-241 | E IOError trong lúc dọn dẹp (don_tam) sau một Interrupt: vẫn nhả khóa và trạng thái chạy, lỗi không bị nuốt | ĐẠT | ĐẠT |
| K5-242 | E Interrupt trong lúc dọn dẹp (don_tam) sau một Interrupt: vẫn nhả khóa và trạng thái chạy, lỗi không bị nuốt | ĐẠT | ĐẠT |
| K5-243 | E IOError trong lúc dọn dẹp (lay_su_co) sau một Interrupt: vẫn nhả khóa và trạng thái chạy, lỗi không bị nuốt | ĐẠT | ĐẠT |
| K5-244 | E Interrupt trong lúc dọn dẹp (lay_su_co) sau một Interrupt: vẫn nhả khóa và trạng thái chạy, lỗi không bị nuốt | ĐẠT | ĐẠT |
| K5-245 | E IOError trong lúc dọn dẹp (model_con_mo) sau một Interrupt: vẫn nhả khóa và trạng thái chạy, lỗi không bị nuốt | ĐẠT | ĐẠT |
| K5-246 | E Interrupt trong lúc dọn dẹp (model_con_mo) sau một Interrupt: vẫn nhả khóa và trạng thái chạy, lỗi không bị nuốt | ĐẠT | ĐẠT |
| K5-247 | E Không đóng được model tạm: dừng cả lượt, không sang ca sau, lỗi gốc và lỗi dọn ghi riêng | ĐẠT | ĐẠT |
| K5-248 | E Không đóng được bản sao SKP: file của nó còn nguyên để kiểm tra, nêu đường dẫn, không thử xóa | ĐẠT | ĐẠT |
| K5-249 | E File tạm bị Windows giữ: hồ sơ ghi tên file, dừng lượt, báo còn tệp tạm | ĐẠT | ĐẠT |
| K5-250 | E Lỗi khi viết báo cáo cuối: báo lỗi, không báo xong | ĐẠT | ĐẠT |
| K5-251 | E Không tạo được thư mục lượt: không sót phiên | ĐẠT | ĐẠT |
| K5-252 | E Như trên nhưng xảy ra sau khi kiểm môi trường: người dùng được báo | ĐẠT | ĐẠT |
| K5-253 | E Cửa sổ SketchUp khác đang giữ lượt: từ chối, không sót phiên | ĐẠT | ĐẠT |
| K5-254 | E Timer gọi lại chính nhịp đang chạy (hộp thoại mở): không chạy lồng | ĐẠT | ĐẠT |
| K5-255 | E Lượt vẫn hoàn tất bình thường sau đó | ĐẠT | ĐẠT |
| K5-256 | E Gọi chụp, chạy tiếp, nhịp lồng nhau từ trong một nhịp: đều bị từ chối, nhịp ngoài không hỏng | ĐẠT | ĐẠT |
| K5-257 | E Lệnh dừng giữa ca: ca đang chạy chạy hết rồi mới dừng, không sang ca sau | ĐẠT | ĐẠT |
| K5-258 | E Nhịp kết thúc mà còn giữ model: bị chặn | ĐẠT | ĐẠT |
| K5-259 | E Nhịp kết thúc mà sổ còn model tạm mở: bị chặn | ĐẠT | ĐẠT |
| K5-260 | E Mã chỉ có một chỗ gọi Model#close, một chỗ open_file (hai nhánh tham số), một chỗ set_attribute | ĐẠT | ĐẠT |
| K5-261 | E Mã không dùng onCloseModel, active_section_planes, file_new; Model#save và save_copy đúng một chỗ | ĐẠT | ĐẠT |
| K5-262 | E Ngưỡng khớp đỉnh vẫn 0,01 mm; 96 ID không đổi | ĐẠT | ĐẠT |
| K5-263 | M1 Model trống, xác nhận, vào bằng Kiểm môi trường (lệnh 1): hỏi đúng một lần, trước lúc hỏi chưa đụng gì, sau đó mới dùng và đóng | ĐẠT | ĐẠT |
| K5-264 | M1 Model trống, xác nhận, vào bằng ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): hỏi đúng một lần, trước lúc hỏi chưa đụng gì, sau đó mới dùng và đóng | ĐẠT | ĐẠT |
| K5-265 | M1 Model trống, xác nhận, vào bằng chụp khi chưa kiểm môi trường (lệnh 2): hỏi đúng một lần, trước lúc hỏi chưa đụng gì, sau đó mới dùng và đóng | ĐẠT | ĐẠT |
| K5-266 | M1 Model trống, xác nhận, vào bằng chạy tiếp lượt cũ (lệnh 4): hỏi đúng một lần, trước lúc hỏi chưa đụng gì, sau đó mới dùng và đóng | ĐẠT | ĐẠT |
| K5-267 | M1 Model trống, xác nhận, vào bằng BAK-03 (lệnh 6): hỏi đúng một lần, trước lúc hỏi chưa đụng gì, sau đó mới dùng và đóng | ĐẠT | ĐẠT |
| K5-268 | M2 group của template, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-269 | M2 group lồng nhau, hình chỉ nằm ở group trong cùng, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-270 | M3 một cạnh, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-271 | M3 một mặt, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-272 | M4 component có definition và instance, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-273 | M4 definition chưa đặt vào model, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-274 | M4 definition rỗng, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-275 | M5 chữ, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-276 | M5 kích thước, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-277 | M5 đường gióng, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-278 | M5 điểm gióng, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-279 | M5 mặt cắt, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-280 | M5 ảnh, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-281 | M6 thuộc tính ở model, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-282 | M6 thuộc tính ở tag mặc định, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-283 | M6 thuộc tính ở style, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-284 | M6 thuộc tính ở đối tượng, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-285 | M7 scene, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-286 | M7 vật liệu, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-287 | M7 tag, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-288 | M7 thêm style, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-289 | M7 style sửa chưa cập nhật, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-290 | M7 trục đã dời, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-291 | M7 vị trí địa lý, modified? vẫn false, 5 lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào | ĐẠT | ĐẠT |
| K5-292 | M7 Đang mở group để sửa: từ chối | ĐẠT | ĐẠT |
| K5-293 | M7 Không đọc được thực thể (RuntimeError), cả Kiểm môi trường và ca BASE đầu tiên: từ chối | ĐẠT | ĐẠT |
| K5-294 | M7 Không đọc được thực thể (NotImplementedError), cả Kiểm môi trường và ca BASE đầu tiên: từ chối | ĐẠT | ĐẠT |
| K5-295 | M7 Không đọc được definition (RuntimeError), cả Kiểm môi trường và ca BASE đầu tiên: từ chối | ĐẠT | ĐẠT |
| K5-296 | M7 Không đọc được definition (NotImplementedError), cả Kiểm môi trường và ca BASE đầu tiên: từ chối | ĐẠT | ĐẠT |
| K5-297 | M7 Không đọc được vật liệu (RuntimeError), cả Kiểm môi trường và ca BASE đầu tiên: từ chối | ĐẠT | ĐẠT |
| K5-298 | M7 Không đọc được vật liệu (NotImplementedError), cả Kiểm môi trường và ca BASE đầu tiên: từ chối | ĐẠT | ĐẠT |
| K5-299 | M7 Không đọc được tag (RuntimeError), cả Kiểm môi trường và ca BASE đầu tiên: từ chối | ĐẠT | ĐẠT |
| K5-300 | M7 Không đọc được tag (NotImplementedError), cả Kiểm môi trường và ca BASE đầu tiên: từ chối | ĐẠT | ĐẠT |
| K5-301 | M7 Không đọc được scene (RuntimeError), cả Kiểm môi trường và ca BASE đầu tiên: từ chối | ĐẠT | ĐẠT |
| K5-302 | M7 Không đọc được scene (NotImplementedError), cả Kiểm môi trường và ca BASE đầu tiên: từ chối | ĐẠT | ĐẠT |
| K5-303 | M7 Không đọc được thuộc tính (RuntimeError), cả Kiểm môi trường và ca BASE đầu tiên: từ chối | ĐẠT | ĐẠT |
| K5-304 | M7 Không đọc được thuộc tính (NotImplementedError), cả Kiểm môi trường và ca BASE đầu tiên: từ chối | ĐẠT | ĐẠT |
| K5-305 | M7 Không đọc được vị trí địa lý (RuntimeError), cả Kiểm môi trường và ca BASE đầu tiên: từ chối | ĐẠT | ĐẠT |
| K5-306 | M7 Không đọc được vị trí địa lý (NotImplementedError), cả Kiểm môi trường và ca BASE đầu tiên: từ chối | ĐẠT | ĐẠT |
| K5-307 | M7 Ghi dấu model nghỉ mà có mục không đọc được: từ chối ngay tại bước đó | ĐẠT | ĐẠT |
| K5-308 | M8 Người dùng bấm Cancel ở cảnh báo, Kiểm môi trường (lệnh 1): không thay đổi gì | ĐẠT | ĐẠT |
| K5-309 | M8 Người dùng bấm Cancel ở cảnh báo, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): không thay đổi gì | ĐẠT | ĐẠT |
| K5-310 | M8 Người dùng bấm Cancel ở cảnh báo, chụp khi chưa kiểm môi trường (lệnh 2): không thay đổi gì | ĐẠT | ĐẠT |
| K5-311 | M8 Người dùng bấm Cancel ở cảnh báo, chạy tiếp lượt cũ (lệnh 4): không thay đổi gì | ĐẠT | ĐẠT |
| K5-312 | M8 Người dùng bấm Cancel ở cảnh báo, BAK-03 (lệnh 6): không thay đổi gì | ĐẠT | ĐẠT |
| K5-313 | M8 Người dùng đóng hộp cảnh báo, trả về giá trị lạ, Kiểm môi trường (lệnh 1): không thay đổi gì | ĐẠT | ĐẠT |
| K5-314 | M8 Người dùng đóng hộp cảnh báo, trả về giá trị lạ, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): không thay đổi gì | ĐẠT | ĐẠT |
| K5-315 | M8 Người dùng đóng hộp cảnh báo, trả về giá trị lạ, chụp khi chưa kiểm môi trường (lệnh 2): không thay đổi gì | ĐẠT | ĐẠT |
| K5-316 | M8 Người dùng đóng hộp cảnh báo, trả về giá trị lạ, chạy tiếp lượt cũ (lệnh 4): không thay đổi gì | ĐẠT | ĐẠT |
| K5-317 | M8 Người dùng đóng hộp cảnh báo, trả về giá trị lạ, BAK-03 (lệnh 6): không thay đổi gì | ĐẠT | ĐẠT |
| K5-318 | M8 Người dùng bấm Cancel ở ô gõ, Kiểm môi trường (lệnh 1): không thay đổi gì | ĐẠT | ĐẠT |
| K5-319 | M8 Người dùng bấm Cancel ở ô gõ, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): không thay đổi gì | ĐẠT | ĐẠT |
| K5-320 | M8 Người dùng bấm Cancel ở ô gõ, chụp khi chưa kiểm môi trường (lệnh 2): không thay đổi gì | ĐẠT | ĐẠT |
| K5-321 | M8 Người dùng bấm Cancel ở ô gõ, chạy tiếp lượt cũ (lệnh 4): không thay đổi gì | ĐẠT | ĐẠT |
| K5-322 | M8 Người dùng bấm Cancel ở ô gõ, BAK-03 (lệnh 6): không thay đổi gì | ĐẠT | ĐẠT |
| K5-323 | M8 Người dùng nhấn Enter hai lần, không gõ gì, Kiểm môi trường (lệnh 1): không thay đổi gì | ĐẠT | ĐẠT |
| K5-324 | M8 Người dùng nhấn Enter hai lần, không gõ gì, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): không thay đổi gì | ĐẠT | ĐẠT |
| K5-325 | M8 Người dùng nhấn Enter hai lần, không gõ gì, chụp khi chưa kiểm môi trường (lệnh 2): không thay đổi gì | ĐẠT | ĐẠT |
| K5-326 | M8 Người dùng nhấn Enter hai lần, không gõ gì, chạy tiếp lượt cũ (lệnh 4): không thay đổi gì | ĐẠT | ĐẠT |
| K5-327 | M8 Người dùng nhấn Enter hai lần, không gõ gì, BAK-03 (lệnh 6): không thay đổi gì | ĐẠT | ĐẠT |
| K5-328 | M8 Người dùng gõ sai chữ, Kiểm môi trường (lệnh 1): không thay đổi gì | ĐẠT | ĐẠT |
| K5-329 | M8 Người dùng gõ sai chữ, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): không thay đổi gì | ĐẠT | ĐẠT |
| K5-330 | M8 Người dùng gõ sai chữ, chụp khi chưa kiểm môi trường (lệnh 2): không thay đổi gì | ĐẠT | ĐẠT |
| K5-331 | M8 Người dùng gõ sai chữ, chạy tiếp lượt cũ (lệnh 4): không thay đổi gì | ĐẠT | ĐẠT |
| K5-332 | M8 Người dùng gõ sai chữ, BAK-03 (lệnh 6): không thay đổi gì | ĐẠT | ĐẠT |
| K5-333 | M8 Người dùng gõ thiếu, Kiểm môi trường (lệnh 1): không thay đổi gì | ĐẠT | ĐẠT |
| K5-334 | M8 Người dùng gõ thiếu, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): không thay đổi gì | ĐẠT | ĐẠT |
| K5-335 | M8 Người dùng gõ thiếu, chụp khi chưa kiểm môi trường (lệnh 2): không thay đổi gì | ĐẠT | ĐẠT |
| K5-336 | M8 Người dùng gõ thiếu, chạy tiếp lượt cũ (lệnh 4): không thay đổi gì | ĐẠT | ĐẠT |
| K5-337 | M8 Người dùng gõ thiếu, BAK-03 (lệnh 6): không thay đổi gì | ĐẠT | ĐẠT |
| K5-338 | M9 Model bị vẽ thêm trong lúc hộp hỏi đang mở, vẫn gõ DONG, Kiểm môi trường (lệnh 1): từ chối, nét vẽ còn | ĐẠT | ĐẠT |
| K5-339 | M9 Model bị thay bằng model trống khác trong lúc hỏi, Kiểm môi trường (lệnh 1): xác nhận cũ không có giá trị cho model mới | ĐẠT | ĐẠT |
| K5-340 | M9 Model bị vẽ thêm trong lúc hộp hỏi đang mở, vẫn gõ DONG, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): từ chối, nét vẽ còn | ĐẠT | ĐẠT |
| K5-341 | M9 Model bị thay bằng model trống khác trong lúc hỏi, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): xác nhận cũ không có giá trị cho model mới | ĐẠT | ĐẠT |
| K5-342 | M9 Bắt đầu phiên mà không qua bước xác nhận: bị chặn trong mã | ĐẠT | ĐẠT |
| K5-343 | M9 Một lần xác nhận chỉ dùng được một lần | ĐẠT | ĐẠT |
| K5-344 | M9 Lệnh sau hỏi lại từ đầu, không dùng lại xác nhận của lệnh trước | ĐẠT | ĐẠT |
| K5-345 | M9 Model bị thay ngay giữa kiểm môi trường và ca BASE đầu tiên: không chụp, không đóng | ĐẠT | ĐẠT |
| K5-346 | M10 Model đang mở trống nhưng template mặc định có group, Kiểm môi trường (lệnh 1): dừng ở model mới đầu tiên, không xóa dữ liệu của template | ĐẠT | ĐẠT |
| K5-347 | M10 Model đang mở trống nhưng template mặc định có group, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): dừng ở model mới đầu tiên, không xóa dữ liệu của template | ĐẠT | ĐẠT |
| K5-348 | M10 Model đang mở trống nhưng template mặc định có vật liệu, Kiểm môi trường (lệnh 1): dừng ở model mới đầu tiên, không xóa dữ liệu của template | ĐẠT | ĐẠT |
| K5-349 | M10 Model đang mở trống nhưng template mặc định có vật liệu, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): dừng ở model mới đầu tiên, không xóa dữ liệu của template | ĐẠT | ĐẠT |
| K5-350 | M10 Model đang mở trống nhưng template mặc định có scene, Kiểm môi trường (lệnh 1): dừng ở model mới đầu tiên, không xóa dữ liệu của template | ĐẠT | ĐẠT |
| K5-351 | M10 Model đang mở trống nhưng template mặc định có scene, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): dừng ở model mới đầu tiên, không xóa dữ liệu của template | ĐẠT | ĐẠT |
| K5-352 | M10 Model đang mở trống nhưng template mặc định có thuộc tính, Kiểm môi trường (lệnh 1): dừng ở model mới đầu tiên, không xóa dữ liệu của template | ĐẠT | ĐẠT |
| K5-353 | M10 Model đang mở trống nhưng template mặc định có thuộc tính, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): dừng ở model mới đầu tiên, không xóa dữ liệu của template | ĐẠT | ĐẠT |
| K5-354 | M10 Mã không còn gọi clear!, purge_unused; chỉ một nơi lấy quyền trên model đang mở | ĐẠT | ĐẠT |
| K5-355 | M11 Cảnh báo hệ phân loại và watermark, Kiểm môi trường (lệnh 1): hiện đủ trong hộp đầu tiên, trước ô gõ DONG, model chưa bị đụng tới; không gõ thì hủy | ĐẠT | ĐẠT |
| K5-356 | M11 Cảnh báo hệ phân loại và watermark, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): hiện đủ trong hộp đầu tiên, trước ô gõ DONG, model chưa bị đụng tới; không gõ thì hủy | ĐẠT | ĐẠT |
| K5-357 | M11 Cảnh báo hệ phân loại và watermark, chụp khi chưa kiểm môi trường (lệnh 2): hiện đủ trong hộp đầu tiên, trước ô gõ DONG, model chưa bị đụng tới; không gõ thì hủy | ĐẠT | ĐẠT |
| K5-358 | M11 Cảnh báo hệ phân loại và watermark, chạy tiếp lượt cũ (lệnh 4): hiện đủ trong hộp đầu tiên, trước ô gõ DONG, model chưa bị đụng tới; không gõ thì hủy | ĐẠT | ĐẠT |
| K5-359 | M11 Cảnh báo hệ phân loại và watermark, BAK-03 (lệnh 6): hiện đủ trong hộp đầu tiên, trước ô gõ DONG, model chưa bị đụng tới; không gõ thì hủy | ĐẠT | ĐẠT |
| K5-360 | M11 Đọc cảnh báo rồi bấm Cancel: ô gõ DONG không hiện, model nguyên vẹn | ĐẠT | ĐẠT |
| K5-361 | M12.1 Model chỉ có temp = 0: bỏ qua từ điển này, hỏi xác nhận, rồi chạy hết | ĐẠT | ĐẠT |
| K5-362 | M12.2 Model chỉ có GeoReference đúng khuôn: bỏ qua từ điển này, hỏi xác nhận, rồi chạy hết | ĐẠT | ĐẠT |
| K5-363 | M12.3 Model chỉ có GSU_ContributorsInfo đúng khuôn: bỏ qua từ điển này, hỏi xác nhận, rồi chạy hết | ĐẠT | ĐẠT |
| K5-364 | M12.4 Model có cả ba từ điển, giá trị như template AEC thật: bỏ qua từ điển này, hỏi xác nhận, rồi chạy hết | ĐẠT | ĐẠT |
| K5-365 | M12.5 GeoReference có tọa độ khác giá trị mẫu (TP.HCM), một giá trị là số nguyên: bỏ qua từ điển này, hỏi xác nhận, rồi chạy hết | ĐẠT | ĐẠT |
| K5-366 | M12.6 temp có thêm khóa: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-367 | M12.7 (1) temp = 1: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-368 | M12.7 (-1) temp = -1: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-369 | M12.8 (chuỗi "0") temp sai kiểu: chuỗi "0": từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-370 | M12.8 (nil) temp sai kiểu: nil: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-371 | M12.8 (false) temp sai kiểu: false: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-372 | M12.8 (số thực 0.0) temp sai kiểu: số thực 0.0: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-373 | M12.8 (mảng) temp sai kiểu: mảng: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-374 | M12.9 GeoReference có thêm khóa: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-375 | M12.10 (GeoReferenceNorthAngle) GeoReference thiếu khóa GeoReferenceNorthAngle: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-376 | M12.10 (Latitude) GeoReference thiếu khóa Latitude: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-377 | M12.10 (LocationSource) GeoReference thiếu khóa LocationSource: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-378 | M12.10 (Longitude) GeoReference thiếu khóa Longitude: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-379 | M12.10 (ModelTranslationX) GeoReference thiếu khóa ModelTranslationX: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-380 | M12.10 (ModelTranslationY) GeoReference thiếu khóa ModelTranslationY: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-381 | M12.10 (UsesGeoReferencing) GeoReference thiếu khóa UsesGeoReferencing: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-382 | M12.11 (true) UsesGeoReferencing = true: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-383 | M12.11 ("false") UsesGeoReferencing = "false": từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-384 | M12.11 (nil) UsesGeoReferencing = nil: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-385 | M12.11 (0) UsesGeoReferencing = 0: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-386 | M12.12 georeferenced? = true, từ điển vẫn ghi false: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-387 | M12.12 (nil) georeferenced? trả về nil: từ chối | ĐẠT | ĐẠT |
| K5-388 | M12.12 (lỗi) georeferenced? báo lỗi: từ chối | ĐẠT | ĐẠT |
| K5-389 | M12.13 Giá trị Latitude không đọc được: từ chối | ĐẠT | ĐẠT |
| K5-390 | M12.13 (ModelTranslationY) Giá trị ModelTranslationY không đọc được: từ chối | ĐẠT | ĐẠT |
| K5-391 | M12.13 (temp) Giá trị temp không đọc được: từ chối | ĐẠT | ĐẠT |
| K5-392 | M12.13 (VersionKey) Giá trị VersionKey không đọc được: từ chối | ĐẠT | ĐẠT |
| K5-393 | M12.14 (Latitude, NaN) Latitude = NaN: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-394 | M12.14 (Latitude, Infinity) Latitude = Infinity: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-395 | M12.14 (Latitude, -Infinity) Latitude = -Infinity: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-396 | M12.14 (Longitude, NaN) Longitude = NaN: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-397 | M12.14 (Longitude, Infinity) Longitude = Infinity: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-398 | M12.14 (Longitude, -Infinity) Longitude = -Infinity: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-399 | M12.14 (GeoReferenceNorthAngle, NaN) GeoReferenceNorthAngle = NaN: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-400 | M12.14 (GeoReferenceNorthAngle, Infinity) GeoReferenceNorthAngle = Infinity: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-401 | M12.14 (GeoReferenceNorthAngle, -Infinity) GeoReferenceNorthAngle = -Infinity: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-402 | M12.14 (ModelTranslationX, NaN) ModelTranslationX = NaN: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-403 | M12.14 (ModelTranslationX, Infinity) ModelTranslationX = Infinity: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-404 | M12.14 (ModelTranslationX, -Infinity) ModelTranslationX = -Infinity: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-405 | M12.14 (ModelTranslationY, NaN) ModelTranslationY = NaN: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-406 | M12.14 (ModelTranslationY, Infinity) ModelTranslationY = Infinity: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-407 | M12.14 (ModelTranslationY, -Infinity) ModelTranslationY = -Infinity: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-408 | M12.14 (sai kiểu) Longitude là chuỗi: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-409 | M12.14 (LocationSource) LocationSource là số: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-410 | M12.15 GSU_ContributorsInfo có thêm khóa: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-411 | M12.16 (LastModifiedByKey) GSU_ContributorsInfo thiếu khóa LastModifiedByKey: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-412 | M12.16 (VersionKey) GSU_ContributorsInfo thiếu khóa VersionKey: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-413 | M12.16 (kiểu) VersionKey là chuỗi: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-414 | M12.17 GSU_ContributorsInfo đúng khuôn nhưng nằm ở definition: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-415 | M12.18 (group) GSU_ContributorsInfo đúng khuôn nhưng nằm ở group: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-416 | M12.18 (component) GSU_ContributorsInfo đúng khuôn nhưng nằm ở component: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-417 | M12.18 (temp ở tag) temp đúng khuôn nhưng nằm ở tag mặc định: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-418 | M12.18 (GeoReference ở tag) GeoReference đúng khuôn nhưng nằm ở tag mặc định: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-419 | M12.19 VRayInfo, kèm ba từ điển hợp lệ: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-420 | M12.20 VRayPlugins, kèm ba từ điển hợp lệ: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-421 | M12.21 (DuAn) Từ điển lạ tên "DuAn": từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-422 | M12.21 (Temp) Từ điển lạ tên "Temp": từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-423 | M12.21 (temp ) Từ điển lạ tên "temp ": từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-424 | M12.21 (temp2) Từ điển lạ tên "temp2": từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-425 | M12.21 (georeference) Từ điển lạ tên "georeference": từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-426 | M12.21 (GeoReference2) Từ điển lạ tên "GeoReference2": từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-427 | M12.21 (My_GeoReference) Từ điển lạ tên "My_GeoReference": từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-428 | M12.21 (GSU_Contributors) Từ điển lạ tên "GSU_Contributors": từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-429 | M12.21 (TempShadowInfo) Từ điển lạ tên "TempShadowInfo": từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-430 | M12.21 (từ điển con) temp đúng khuôn nhưng chứa từ điển con: từ chối, nêu lý do | ĐẠT | ĐẠT |
| K5-431 | M12.22 Danh sách từ điển không đọc được: từ chối | ĐẠT | ĐẠT |
| K5-432 | M12.22 (khóa) Danh sách khóa không đọc được: từ chối | ĐẠT | ĐẠT |
| K5-433 | M12.23 Chạy phép kiểm 3 lần trên model có cả ba từ điển: không từ điển nào đổi | ĐẠT | ĐẠT |
| K5-434 | M12.24 Như bài 23: modified? không đổi | ĐẠT | ĐẠT |
| K5-435 | M12.25 Như bài 23: entities, definitions, materials, tags, scenes không đổi | ĐẠT | ĐẠT |
| K5-436 | M12.26 Model bị từ chối vì VRayInfo: giữ nguyên trạng thái, không cấp quyền | ĐẠT | ĐẠT |
| K5-437 | M12.27 Xem tọa độ rồi Cancel, hủy ô gõ, hoặc Enter hai lần: không cấp quyền | ĐẠT | ĐẠT |
| K5-438 | M12.28 (đổi Latitude) đổi Latitude trong lúc hỏi, và sau khi đã gõ DONG; modified? vẫn false: quyền không có giá trị | ĐẠT | ĐẠT |
| K5-439 | M12.28 (đổi mã người sửa cuối) đổi mã người sửa cuối trong lúc hỏi, và sau khi đã gõ DONG; modified? vẫn false: quyền không có giá trị | ĐẠT | ĐẠT |
| K5-440 | M12.28 (thêm từ điển lạ) thêm từ điển lạ trong lúc hỏi, và sau khi đã gõ DONG; modified? vẫn false: quyền không có giá trị | ĐẠT | ĐẠT |
| K5-441 | M12.28 (vẽ một cạnh) vẽ một cạnh trong lúc hỏi, và sau khi đã gõ DONG; modified? vẫn false: quyền không có giá trị | ĐẠT | ĐẠT |
| K5-442 | M13 Giả lập có đủ 5 nhóm với số mục như SketchUp thật: 14, 2, 2, 0, 15 | ĐẠT | ĐẠT |
| K5-443 | M13 NamedOptions rỗng: đọc được, vẫn ghi tên nhóm kèm danh sách rỗng | ĐẠT | ĐẠT |
| K5-444 | M13 NamedOptions rỗng, Kiểm môi trường (lệnh 1): gõ DONG xong thì chạy tiếp tới cùng | ĐẠT | ĐẠT |
| K5-445 | M13 NamedOptions rỗng, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): gõ DONG xong thì chạy tiếp tới cùng | ĐẠT | ĐẠT |
| K5-446 | M13 NamedOptions có phần tử: đọc được, ghi đúng phần tử, và bị thấy là đã đổi so với lúc rỗng | ĐẠT | ĐẠT |
| K5-447 | M13 NamedOptions đang có phần tử rồi thành rỗng: bị thấy là đã đổi | ĐẠT | ĐẠT |
| K5-448 | M13 NamedOptions có sẵn phần tử hợp lệ từ đầu, Kiểm môi trường (lệnh 1): không bị chặn vì lý do này | ĐẠT | ĐẠT |
| K5-449 | M13 NamedOptions có sẵn phần tử hợp lệ từ đầu, ca BASE đầu tiên, đã kiểm môi trường (lệnh 3): không bị chặn vì lý do này | ĐẠT | ĐẠT |
| K5-450 | M13 UnitsOptions rỗng: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-451 | M13 PageOptions rỗng: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-452 | M13 SlideshowOptions rỗng: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-453 | M13 PrintOptions rỗng: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-454 | M13 NamedOptions có size = 1 nhưng duyệt được 0 mục: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-455 | M13 NamedOptions có size = -1 nhưng duyệt được 0 mục: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-456 | M13 NamedOptions có size = 0 nhưng duyệt được 1 mục: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-457 | M13 NamedOptions có size trả về nil: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-458 | M13 NamedOptions có size trả về số thực 0.0: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-459 | M13 NamedOptions có size trả về chuỗi "0": không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-460 | M13 NamedOptions có size trả về false: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-461 | M13 NamedOptions: size báo lỗi RuntimeError: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-462 | M13 UnitsOptions: each_pair báo lỗi RuntimeError: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-463 | M13 PageOptions: each_pair báo lỗi RuntimeError: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-464 | M13 SlideshowOptions: each_pair báo lỗi RuntimeError: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-465 | M13 NamedOptions: each_pair báo lỗi RuntimeError: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-466 | M13 PrintOptions: each_pair báo lỗi RuntimeError: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-467 | M13 NamedOptions: size báo lỗi NotImplementedError: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-468 | M13 UnitsOptions: each_pair báo lỗi NotImplementedError: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-469 | M13 PageOptions: each_pair báo lỗi NotImplementedError: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-470 | M13 SlideshowOptions: each_pair báo lỗi NotImplementedError: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-471 | M13 NamedOptions: each_pair báo lỗi NotImplementedError: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-472 | M13 PrintOptions: each_pair báo lỗi NotImplementedError: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-473 | M13 NamedOptions có giá trị kiểu lạ: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng | ĐẠT | ĐẠT |
| K5-474 | M13 Đổi một giá trị trong UnitsOptions lúc đang hỏi, modified? vẫn false, cả hai lối vào: phát hiện, báo ĐÃ THAY ĐỔI và nêu đơn vị | ĐẠT | ĐẠT |
| K5-475 | M13 Đổi một giá trị trong UnitsOptions giữa hai ca: dừng, không đóng, không sang ca sau | ĐẠT | ĐẠT |
| K5-476 | M13 Đổi một giá trị trong PageOptions lúc đang hỏi, modified? vẫn false, cả hai lối vào: phát hiện, báo ĐÃ THAY ĐỔI và nêu đơn vị | ĐẠT | ĐẠT |
| K5-477 | M13 Đổi một giá trị trong PageOptions giữa hai ca: dừng, không đóng, không sang ca sau | ĐẠT | ĐẠT |
| K5-478 | M13 Đổi một giá trị trong SlideshowOptions lúc đang hỏi, modified? vẫn false, cả hai lối vào: phát hiện, báo ĐÃ THAY ĐỔI và nêu đơn vị | ĐẠT | ĐẠT |
| K5-479 | M13 Đổi một giá trị trong SlideshowOptions giữa hai ca: dừng, không đóng, không sang ca sau | ĐẠT | ĐẠT |
| K5-480 | M13 Đổi một giá trị trong NamedOptions lúc đang hỏi, modified? vẫn false, cả hai lối vào: phát hiện, báo ĐÃ THAY ĐỔI và nêu đơn vị | ĐẠT | ĐẠT |
| K5-481 | M13 Đổi một giá trị trong NamedOptions giữa hai ca: dừng, không đóng, không sang ca sau | ĐẠT | ĐẠT |
| K5-482 | M13 Đổi một giá trị trong PrintOptions lúc đang hỏi, modified? vẫn false, cả hai lối vào: phát hiện, báo ĐÃ THAY ĐỔI và nêu đơn vị | ĐẠT | ĐẠT |
| K5-483 | M13 Đổi một giá trị trong PrintOptions giữa hai ca: dừng, không đóng, không sang ca sau | ĐẠT | ĐẠT |
| K5-484 | M13 Đổi camera lúc đang hỏi: báo ĐÃ THAY ĐỔI, nêu đúng tên, không nói không đọc được | ĐẠT | ĐẠT |
| K5-485 | M13 Đổi bóng đổ lúc đang hỏi: báo ĐÃ THAY ĐỔI, nêu đúng tên, không nói không đọc được | ĐẠT | ĐẠT |
| K5-486 | M13 Đổi thuộc tính DuAn lúc đang hỏi: báo ĐÃ THAY ĐỔI, nêu đúng tên, không nói không đọc được | ĐẠT | ĐẠT |
| K5-487 | M13 Đổi không còn là model đã hỏi lúc đang hỏi: báo ĐÃ THAY ĐỔI, nêu đúng tên, không nói không đọc được | ĐẠT | ĐẠT |
| K5-488 | M13 Vừa đổi camera vừa không đọc được đơn vị: báo cả hai, tách riêng | ĐẠT | ĐẠT |
| K5-489 | M13 Không đọc được sau khi đã cho phép: phiên bị chặn, không nói là đã đổi | ĐẠT | ĐẠT |
| K5-490 | M13 rendering_options rỗng: vẫn là không đọc được như trước, kể cả khi size = 0 | ĐẠT | ĐẠT |
| K5-491 | M13 rendering_options báo lỗi khi duyệt: không đọc được, dừng | ĐẠT | ĐẠT |
| K5-492 | M13 rendering_options đổi một giá trị: phát hiện | ĐẠT | ĐẠT |
| K5-493 | M13 shadow_info rỗng: vẫn là không đọc được như trước, kể cả khi size = 0 | ĐẠT | ĐẠT |
| K5-494 | M13 shadow_info báo lỗi khi duyệt: không đọc được, dừng | ĐẠT | ĐẠT |
| K5-495 | M13 shadow_info đổi một giá trị: phát hiện | ĐẠT | ĐẠT |
| K5-496 | M13 Nhãn ô gõ: ngắn hơn phần SketchUp thật hiện được (43 ký tự), có DONG, ĐÓNG và KHÔNG LƯU | ĐẠT | ĐẠT |
| K5-497 | M13 Gõ "DON" thay vì DONG: vẫn là hủy | ĐẠT | ĐẠT |
| K5-498 | M13 Gõ "DONGG" thay vì DONG: vẫn là hủy | ĐẠT | ĐẠT |
| K5-499 | M13 Gõ "D ONG" thay vì DONG: vẫn là hủy | ĐẠT | ĐẠT |
| K5-500 | M13 Gõ "ĐÓNG" thay vì DONG: vẫn là hủy | ĐẠT | ĐẠT |
| K5-501 | M13 Gõ "" thay vì DONG: vẫn là hủy | ĐẠT | ĐẠT |
| K5-502 | M13 Gõ "có" thay vì DONG: vẫn là hủy | ĐẠT | ĐẠT |
| K5-503 | M12F.1 Model mới của cấu hình đang chạy có đúng tập từ điển nền đã khai | ĐẠT | ĐẠT |
| K5-504 | M12F.2 (GeoReference, GeoReferenceNorthAngle) Cùng một cách dựng: đủ khóa thì được nhận, thiếu riêng khóa này thì bị từ chối vì đúng khóa này | ĐẠT | ĐẠT |
| K5-505 | M12F.2 (GeoReference, Latitude) Cùng một cách dựng: đủ khóa thì được nhận, thiếu riêng khóa này thì bị từ chối vì đúng khóa này | ĐẠT | ĐẠT |
| K5-506 | M12F.2 (GeoReference, LocationSource) Cùng một cách dựng: đủ khóa thì được nhận, thiếu riêng khóa này thì bị từ chối vì đúng khóa này | ĐẠT | ĐẠT |
| K5-507 | M12F.2 (GeoReference, Longitude) Cùng một cách dựng: đủ khóa thì được nhận, thiếu riêng khóa này thì bị từ chối vì đúng khóa này | ĐẠT | ĐẠT |
| K5-508 | M12F.2 (GeoReference, ModelTranslationX) Cùng một cách dựng: đủ khóa thì được nhận, thiếu riêng khóa này thì bị từ chối vì đúng khóa này | ĐẠT | ĐẠT |
| K5-509 | M12F.2 (GeoReference, ModelTranslationY) Cùng một cách dựng: đủ khóa thì được nhận, thiếu riêng khóa này thì bị từ chối vì đúng khóa này | ĐẠT | ĐẠT |
| K5-510 | M12F.2 (GeoReference, UsesGeoReferencing) Cùng một cách dựng: đủ khóa thì được nhận, thiếu riêng khóa này thì bị từ chối vì đúng khóa này | ĐẠT | ĐẠT |
| K5-511 | M12F.2 (GSU_ContributorsInfo, LastModifiedByKey) Cùng một cách dựng: đủ khóa thì được nhận, thiếu riêng khóa này thì bị từ chối vì đúng khóa này | ĐẠT | ĐẠT |
| K5-512 | M12F.2 (GSU_ContributorsInfo, VersionKey) Cùng một cách dựng: đủ khóa thì được nhận, thiếu riêng khóa này thì bị từ chối vì đúng khóa này | ĐẠT | ĐẠT |
| K5-513 | M12F.3 Model chỉ có temp: đúng một từ điển, đúng nội dung, được nhận | ĐẠT | ĐẠT |
| K5-514 | M12F.3 Model chỉ có GSU_ContributorsInfo: đúng một từ điển, đúng nội dung, được nhận | ĐẠT | ĐẠT |
| K5-515 | M12F.4 Cách dựng cũ (ghi thêm khóa vào từ điển có sẵn) bị phép kiểm fixture bắt | ĐẠT | ĐẠT |
| K5-516 | M12F.5 Bài "chỉ có temp" mà model còn từ điển khác: bị bắt | ĐẠT | ĐẠT |
| K5-517 | M12F.6 Hai từ điển trùng tên: bị bắt, và hàm dựng từ chối sửa | ĐẠT | ĐẠT |
| K5-518 | M12F.7 Sai kiểu dữ liệu, đúng tên khóa: bị bắt | ĐẠT | ĐẠT |
| K5-519 | M12F.8 Fixture sai hoặc chưa khai: bài bị tính là không đạt vì LỖI FIXTURE, dù công cụ có từ chối đúng | ĐẠT | ĐẠT |
| K5-520 | M12F.9 Đối chứng: từ điển đủ khóa mà mong bị từ chối thì bài phải hỏng, không tự đạt | ĐẠT | ĐẠT |

## kiem6.rb, bài cũ, giữ nguyên ID và kỳ vọng

Thường 381/381. META 374/374.

| ID | Bài | Thường | META |
|---|---|---|---|
| N1-SAVE-1 | N1-SAVE-1 save trả về false: dừng, L4, không gọi thêm API | ĐẠT | ĐẠT |
| N1-SAVE-2 | N1-SAVE-2 save trả về nil: dừng, L4, không gọi thêm API | ĐẠT | ĐẠT |
| N1-SAVE-3 | N1-SAVE-3 save trả về chuỗi "true": dừng, L4, không gọi thêm API | ĐẠT | ĐẠT |
| N1-SAVE-4 | N1-SAVE-4 save trả về 1: dừng, L4, không gọi thêm API | ĐẠT | ĐẠT |
| N1-SAVE-5 | N1-SAVE-5 save trả về true nhưng không tạo tệp: dừng, L4, không gọi thêm API | ĐẠT | ĐẠT |
| N1-SAVE-6 | N1-SAVE-6 save trả về true nhưng đường dẫn không đổi: dừng, L4, không gọi thêm API | ĐẠT | ĐẠT |
| N1-SAVE-7 | N1-SAVE-7 save làm đổi tên model: dừng, L4, không gọi thêm API | ĐẠT | ĐẠT |
| N1-SAVE-8 | N1-SAVE-8 save làm xuất hiện từ điển GSU: dừng, L4, không gọi thêm API | ĐẠT | ĐẠT |
| N1-SAVE-9 | N1-SAVE-9 save sinh sự kiện mở file: dừng, L4, không gọi thêm API | ĐẠT | ĐẠT |
| N1-SAVE-10 | N1-SAVE-10 model bị thay ngay trong lúc save: dừng, L4, không gọi thêm API | ĐẠT | ĐẠT |
| N1-SAVE-11 | N1-SAVE-11 save báo lỗi: dừng, L4, không gọi thêm API | ĐẠT | ĐẠT |
| N1-SC-1 | N1-SC-1 save_copy trả về false dù đã tạo file: dừng, L4, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-SC-2 | N1-SC-2 save_copy trả về nil dù đã tạo file: dừng, L4, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-SC-3 | N1-SC-3 save_copy trả về 1 dù đã tạo file: dừng, L4, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-SC-4 | N1-SC-4 save_copy trả về true nhưng không có file: dừng, L4, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-SC-5 | N1-SC-5 save_copy làm đổi đường dẫn model: dừng, L4, không gọi thêm API | ĐẠT | ĐẠT |
| N1-SC-6 | N1-SC-6 save_copy sinh sự kiện tạo model: dừng, L3, không gọi thêm API | ĐẠT | ĐẠT |
| N1-SC-7 | N1-SC-7 save_copy báo lỗi: dừng, L4, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-CLOSE-1 | N1-CLOSE-1 close trả về true: dừng, L3, không gọi thêm API | ĐẠT | ĐẠT |
| N1-CLOSE-2 | N1-CLOSE-2 close trả về false: dừng, L3, không gọi thêm API | ĐẠT | ĐẠT |
| N1-CLOSE-3 | N1-CLOSE-3 close trả về 0: dừng, L3, không gọi thêm API | ĐẠT | ĐẠT |
| N1-CLOSE-4 | N1-CLOSE-4 close không sinh sự kiện: dừng, L3, không gọi thêm API | ĐẠT | ĐẠT |
| N1-CLOSE-5 | N1-CLOSE-5 close sinh hai sự kiện: dừng, L3, không gọi thêm API | ĐẠT | ĐẠT |
| N1-CLOSE-6 | N1-CLOSE-6 sau close, riêng mốc layer vẫn khớp: dừng, L3, không gọi thêm API | ĐẠT | ĐẠT |
| N1-CLOSE-7 | N1-CLOSE-7 sau close, riêng mốc style vẫn khớp: dừng, L3, không gọi thêm API | ĐẠT | ĐẠT |
| N1-CLOSE-8 | N1-CLOSE-8 sau close, riêng mốc entities vẫn khớp: dừng, L3, không gọi thêm API | ĐẠT | ĐẠT |
| N1-CLOSE-9 | N1-CLOSE-9 model mới sau close có một tag lạ: dừng, L3, không gọi thêm API | ĐẠT | ĐẠT |
| N1-CLOSE-10 | N1-CLOSE-10 model mới sau close có từ điển khác model trống đầu phiên: dừng, L3, không gọi thêm API | ĐẠT | ĐẠT |
| N1-CLOSE-11 | N1-CLOSE-11 model mới sau close đã bị đánh dấu sửa: dừng, L3, không gọi thêm API | ĐẠT | ĐẠT |
| N1-OPEN-1 | N1-OPEN-1 open_file trả về true: dừng, L4, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-OPEN-2 | N1-OPEN-2 open_file trả về false: dừng, L4, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-OPEN-3 | N1-OPEN-3 open_file trả về 2: dừng, L4, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-OPEN-4 | N1-OPEN-4 open_file trả về 0.0: dừng, L4, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-OPEN-5 | N1-OPEN-5 open_file trả về chuỗi "0": dừng, L4, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-OPEN-6 | N1-OPEN-6 open_file trả về nil: dừng, L4, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-OPEN-7 | N1-OPEN-7 open_file mở ra đường dẫn khác: dừng, L4, không gọi thêm API | ĐẠT | ĐẠT |
| N1-OPEN-8 | N1-OPEN-8 open_file không sinh sự kiện: dừng, L3, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-OPEN-9 | N1-OPEN-9 open_file sinh hai sự kiện: dừng, L3, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-OPEN-10 | N1-OPEN-10 modified? là true ngay khi mở: dừng, L2, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-OPEN-11 | N1-OPEN-11 sau open_file, riêng mốc layer của model trống vẫn khớp: dừng, L3, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-OPEN-12 | N1-OPEN-12 sau open_file, riêng mốc style của model trống vẫn khớp: dừng, L3, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-OPEN-13 | N1-OPEN-13 sau open_file, riêng mốc entities của model trống vẫn khớp: dừng, L3, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-OPEN-14 | N1-OPEN-14 nội dung file mở lại khác lúc lưu: dừng, L2, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-OPEN-15 | N1-OPEN-15 model mở lại khác tên model: chữ ký BASE không thấy, dữ liệu bổ sung phải thấy: dừng, L2, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-OPEN-16 | N1-OPEN-16 definition chưa đặt bị thêm khi mở lại: dừng, L2, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-DOC-1 | N1-DOC-1 Hai lần đọc trước khi lưu nháp khác nhau: dừng, L3, không đọc lần ba, không đóng, không gọi API, ghi KHÔNG ỔN ĐỊNH | ĐẠT | ĐẠT |
| N1-DOC-2 | N1-DOC-2 Hai lần đọc sau khi lưu nháp khác nhau: dừng, L3, không đọc lần ba, không đóng, không gọi API, ghi KHÔNG ỔN ĐỊNH | ĐẠT | ĐẠT |
| N1-DOC-3 | N1-DOC-3 Hai lần đọc trước save_copy khác nhau: dừng, L3, không đọc lần ba, không đóng, không gọi API, ghi KHÔNG ỔN ĐỊNH | ĐẠT | ĐẠT |
| N1-DOC-4 | N1-DOC-4 Hai lần đọc sau save_copy khác nhau: dừng, L3, không đọc lần ba, không đóng, không gọi API, ghi KHÔNG ỔN ĐỊNH | ĐẠT | ĐẠT |
| N1-DOC-5 | N1-DOC-5 Hai lần đọc trước thao tác sửa khác nhau: dừng, L3, không đọc lần ba, không đóng, không gọi API, ghi KHÔNG ỔN ĐỊNH | ĐẠT | ĐẠT |
| N1-DOC-6 | N1-DOC-6 Hai lần đọc file mở lại khác nhau: dừng, L3, không đóng model | ĐẠT | ĐẠT |
| N1-DOC-7 | N1-DOC-7 Đầu nhịp, model nghỉ có mục không đọc được: dừng ngay, chưa gọi API nào, không đóng | ĐẠT | ĐẠT |
| N1-VE-1 | N1-VE-1 nội dung đổi sau khi lưu _truoc, trước thao tác sửa: dừng, L2, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-VE-2 | N1-VE-2 GSU đổi sau khi lưu _truoc, trước thao tác sửa: dừng, L2, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-VE-3 | N1-VE-3 đường dẫn đổi sau khi lưu _truoc: dừng, L3, không gọi thêm API | ĐẠT | ĐẠT |
| N1-VE-4 | N1-VE-4 model bị thay sau khi lưu _truoc: dừng, L3, không gọi thêm API | ĐẠT | ĐẠT |
| N1-VE-5 | N1-VE-5 GSU đổi trong lúc sửa: dừng, L2, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-VE-6 | N1-VE-6 GSU mất trong lúc sửa: dừng, L2, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-VE-7 | N1-VE-7 trục bị dời trong lúc sửa: dừng, L2, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-VE-8 | N1-VE-8 đơn vị đổi trong lúc sửa: dừng, L2, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-VE-9 | N1-VE-9 scene thêm trong lúc sửa: dừng, L2, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-VE-10 | N1-VE-10 mặt cắt thêm trong lúc sửa: dừng, L2, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-VE-11 | N1-VE-11 tên model đổi trong lúc sửa: dừng, L2, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-VE-12 | N1-VE-12 thân thang đổi ở ca DOILC: dừng, L2, không gọi thêm API ngoài 1 lần đóng | ĐẠT | ĐẠT |
| N1-VE-13 | N1-VE-13 Ca DOILC bình thường: A, B của hai file giữ riêng, GSU xuất hiện ở lần lưu đầu và giữ nguyên ở lần sau, đúng 8 lệnh API | ĐẠT | ĐẠT |
| N1-VD-1 | N1-VD-1 Chuyển sai sơ đồ đều bị chặn | ĐẠT | ĐẠT |
| N1-VD-2 | N1-VD-2 Thiếu một mã thành công của open_file: không chạy | ĐẠT | ĐẠT |
| N2-1 | N2-1 Ba mốc khớp, đúng đường dẫn, không sự kiện lạ: đúng model đó | ĐẠT | ĐẠT |
| N2-3 | N2-3 Không mốc nào khớp, đường dẫn rỗng: đã thành model mới | ĐẠT | ĐẠT |
| N2-2 | N2-2 Không mốc nào khớp, cùng đường dẫn: đã được mở lại | ĐẠT | ĐẠT |
| N2-4 | N2-4 Không mốc nào khớp, đường dẫn khác: model khác | ĐẠT | ĐẠT |
| N2-5a | N2-5a Riêng mốc layer trái với hai mốc kia, cả khi model còn nguyên lẫn khi đã bị thay: không rõ | ĐẠT | ĐẠT |
| N2-5b | N2-5b Riêng mốc style trái với hai mốc kia, cả khi model còn nguyên lẫn khi đã bị thay: không rõ | ĐẠT | ĐẠT |
| N2-5c | N2-5c Riêng mốc entities trái với hai mốc kia, cả khi model còn nguyên lẫn khi đã bị thay: không rõ | ĐẠT | ĐẠT |
| N2-6 | N2-6 Ba mốc khớp nhưng sai đường dẫn: không rõ | ĐẠT | ĐẠT |
| N2-7 | N2-7 Ba mốc khớp, đúng đường dẫn, nhưng có sự kiện lạ: không rõ | ĐẠT | ĐẠT |
| N2-8 | N2-8 Sự kiện chuyển cửa sổ cũng là sự kiện lạ | ĐẠT | ĐẠT |
| N2-9 | N2-9 Mã không dùng equal?, valid?, object_id của model để quyết định; object_id chỉ ở một chỗ chẩn đoán của lệnh 1 | ĐẠT | ĐẠT |
| N2-10 | N2-10 Giả lập khớp số đo: đối tượng Model, object_id, valid? không đổi khi model bị thay | ĐẠT | ĐẠT |
| N3-01 | N3-01 save_copy làm đổi tên model: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-02 | N3-02 save_copy làm đổi camera: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-03 | N3-03 save_copy làm đổi trục: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-04 | N3-04 save_copy làm đổi đơn vị: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-05 | N3-05 save_copy làm đổi bóng đổ: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-06 | N3-06 save_copy làm đổi kiểu hiển thị: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-07 | N3-07 save_copy làm đổi ẩn hiện tag: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-08 | N3-08 save_copy làm đổi màu tag: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-09 | N3-09 save_copy làm đổi thêm vật liệu chưa dùng: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-10 | N3-10 save_copy làm đổi màu vật liệu: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-11 | N3-11 save_copy làm đổi thêm definition chưa đặt: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-12 | N3-12 save_copy làm đổi thêm scene: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-13 | N3-13 save_copy làm đổi thêm style: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-14 | N3-14 save_copy làm đổi thêm mặt cắt: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-15 | N3-15 save_copy làm đổi cờ modified?: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-16 | N3-16 save_copy làm đổi từ điển ở tag: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-17 | N3-17 save_copy làm đổi từ điển ở vật liệu: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-18 | N3-18 save_copy làm đổi từ điển ở style: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-19 | N3-19 save_copy làm đổi từ điển khác ở cấp model: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-20 | N3-20 save_copy làm đổi thuộc tính của thang: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-21 | N3-21 save_copy làm đổi persistent_id của một group: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-22 | N3-22 save_copy làm đổi vị trí một đỉnh, 0,000001 inch: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-23 | N3-23 save_copy làm đổi xóa một group con: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-24 | N3-24 save_copy làm đổi chữ ghi chú: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-25 | N3-25 Có mục không đọc được ở B: không đạt, dừng | ĐẠT | ĐẠT |
| N3-26 | N3-26 save_copy làm đổi một đỉnh trong definition CHƯA ĐẶT, không đổi ID nào: L2, dừng, nêu trong _delta.json | ĐẠT | ĐẠT |
| N3-D1 | N3-D1 Bảng delta dòng 1: đạt | ĐẠT | - |
| N3-D2 | N3-D2 Bảng delta dòng 2: đạt | ĐẠT | - |
| N3-D3 | N3-D3 Bảng delta dòng 3: đạt | ĐẠT | - |
| N3-D4 | N3-D4 Bảng delta dòng 4: không đạt | ĐẠT | - |
| N3-D5 | N3-D5 Bảng delta dòng 5: không đạt | ĐẠT | - |
| N3-D6 | N3-D6 Bảng delta dòng 5: không đạt | ĐẠT | - |
| N3-D7 | N3-D7 Bảng delta dòng 6: không đạt | ĐẠT | - |
| N3-D8 | N3-D8 Bảng delta dòng 7: không đạt | ĐẠT | - |
| N3-D9 | N3-D9 Bảng delta dòng 7: không đạt | ĐẠT | - |
| N3-D11 | N3-D11 Chỉ tha đúng hai chỗ của GSU ở cấp model, khớp nguyên đường dẫn, và chỉ khi A không có | ĐẠT | ĐẠT |
| N3-D12 | N3-D12 Một mục không đọc được ở CẢ A và B, giống hệt nhau: vẫn không đạt | ĐẠT | ĐẠT |
| N3-D10 | N3-D10 GSU đúng khuôn kèm một thay đổi khác: không đạt, chỉ tha đúng phần GSU | ĐẠT | ĐẠT |
| N4-J0 | N4-J0 Giá trị mật trùng cú pháp JSON: file vẫn đọc được, chữ trong giá trị được che, true vẫn là true | ĐẠT | ĐẠT |
| N4-K1 | N4-K1 GSU sai khuôn (NguoiSua là số) sau save_copy: L2, dừng, không lộ khóa thừa hay giá trị | ĐẠT | ĐẠT |
| N4-K2 | N4-K2 GSU sai khuôn (NguoiSua là nil) sau save_copy: L2, dừng, không lộ khóa thừa hay giá trị | ĐẠT | ĐẠT |
| N4-K3 | N4-K3 GSU sai khuôn (thiếu LastModifiedByKey) sau save_copy: L2, dừng, không lộ khóa thừa hay giá trị | ĐẠT | ĐẠT |
| N4-K4 | N4-K4 GSU sai khuôn (thiếu VersionKey) sau save_copy: L2, dừng, không lộ khóa thừa hay giá trị | ĐẠT | ĐẠT |
| N4-K5 | N4-K5 GSU sai khuôn (VersionKey = 1001) sau save_copy: L2, dừng, không lộ khóa thừa hay giá trị | ĐẠT | ĐẠT |
| N4-K6 | N4-K6 GSU sai khuôn (VersionKey = 1000.0) sau save_copy: L2, dừng, không lộ khóa thừa hay giá trị | ĐẠT | ĐẠT |
| N4-K7 | N4-K7 GSU sai khuôn (VersionKey là chuỗi) sau save_copy: L2, dừng, không lộ khóa thừa hay giá trị | ĐẠT | ĐẠT |
| N4-K8 | N4-K8 GSU sai khuôn (thừa một khóa) sau save_copy: L2, dừng, không lộ khóa thừa hay giá trị | ĐẠT | ĐẠT |
| N4-K9 | N4-K9 GSU sai khuôn (rỗng) sau save_copy: L2, dừng, không lộ khóa thừa hay giá trị | ĐẠT | ĐẠT |
| N4-S1 | N4-S1 GSU sai khuôn (NguoiSua là số) có sẵn trong A: dòng 6, dừng, nêu đúng lý do về khuôn | ĐẠT | ĐẠT |
| N4-S2 | N4-S2 GSU sai khuôn (NguoiSua là nil) có sẵn trong A: dòng 6, dừng, nêu đúng lý do về khuôn | ĐẠT | ĐẠT |
| N4-S3 | N4-S3 GSU sai khuôn (thiếu LastModifiedByKey) có sẵn trong A: dòng 6, dừng, nêu đúng lý do về khuôn | ĐẠT | ĐẠT |
| N4-S4 | N4-S4 GSU sai khuôn (thiếu VersionKey) có sẵn trong A: dòng 6, dừng, nêu đúng lý do về khuôn | ĐẠT | ĐẠT |
| N4-S5 | N4-S5 GSU sai khuôn (VersionKey = 1001) có sẵn trong A: dòng 6, dừng, nêu đúng lý do về khuôn | ĐẠT | ĐẠT |
| N4-S6 | N4-S6 GSU sai khuôn (VersionKey = 1000.0) có sẵn trong A: dòng 6, dừng, nêu đúng lý do về khuôn | ĐẠT | ĐẠT |
| N4-S7 | N4-S7 GSU sai khuôn (VersionKey là chuỗi) có sẵn trong A: dòng 6, dừng, nêu đúng lý do về khuôn | ĐẠT | ĐẠT |
| N4-S8 | N4-S8 GSU sai khuôn (thừa một khóa) có sẵn trong A: dòng 6, dừng, nêu đúng lý do về khuôn | ĐẠT | ĐẠT |
| N4-S9 | N4-S9 GSU sai khuôn (rỗng) có sẵn trong A: dòng 6, dừng, nêu đúng lý do về khuôn | ĐẠT | ĐẠT |
| N4-J1 | N4-J1 Giá trị GSU là "true": mọi file JSON vẫn đọc được, vẫn dừng vì sai khuôn | ĐẠT | ĐẠT |
| N4-J2 | N4-J2 Giá trị GSU là "null": mọi file JSON vẫn đọc được, vẫn dừng vì sai khuôn | ĐẠT | ĐẠT |
| N4-J3 | N4-J3 Giá trị GSU là "\",\"dat\":\"": mọi file JSON vẫn đọc được, vẫn dừng vì sai khuôn | ĐẠT | ĐẠT |
| N4-J4 | N4-J4 Giá trị GSU là "khoa": mọi file JSON vẫn đọc được, vẫn dừng vì sai khuôn | ĐẠT | ĐẠT |
| N4-J5 | N4-J5 Giá trị GSU là "String": mọi file JSON vẫn đọc được, vẫn dừng vì sai khuôn | ĐẠT | ĐẠT |
| N4-J6 | N4-J6 Giá trị GSU là "1000": mọi file JSON vẫn đọc được, vẫn dừng vì sai khuôn | ĐẠT | ĐẠT |
| N4-K10 | N4-K10 GSU có từ điển con: L2, dừng | ĐẠT | ĐẠT |
| N4-A1 | N4-A1 GSU đúng khuôn ở definition, CÓ SẴN trong A: vẫn không đạt, dòng 7, dừng | ĐẠT | ĐẠT |
| N4-B1 | N4-B1 GSU ở definition, chỉ trong B: không đạt, dừng | ĐẠT | ĐẠT |
| N4-R1 | N4-R1 GSU ở definition, chỉ trong file mở lại: không đạt, dừng | ĐẠT | ĐẠT |
| N4-A2 | N4-A2 GSU đúng khuôn ở group, CÓ SẴN trong A: vẫn không đạt, dòng 7, dừng | ĐẠT | ĐẠT |
| N4-B2 | N4-B2 GSU ở group, chỉ trong B: không đạt, dừng | ĐẠT | ĐẠT |
| N4-R2 | N4-R2 GSU ở group, chỉ trong file mở lại: không đạt, dừng | ĐẠT | ĐẠT |
| N4-A3 | N4-A3 GSU đúng khuôn ở group lồng trong, CÓ SẴN trong A: vẫn không đạt, dòng 7, dừng | ĐẠT | ĐẠT |
| N4-B3 | N4-B3 GSU ở group lồng trong, chỉ trong B: không đạt, dừng | ĐẠT | ĐẠT |
| N4-R3 | N4-R3 GSU ở group lồng trong, chỉ trong file mở lại: không đạt, dừng | ĐẠT | ĐẠT |
| N4-A4 | N4-A4 GSU đúng khuôn ở mặt, CÓ SẴN trong A: vẫn không đạt, dòng 7, dừng | ĐẠT | ĐẠT |
| N4-B4 | N4-B4 GSU ở mặt, chỉ trong B: không đạt, dừng | ĐẠT | ĐẠT |
| N4-R4 | N4-R4 GSU ở mặt, chỉ trong file mở lại: không đạt, dừng | ĐẠT | ĐẠT |
| N4-A5 | N4-A5 GSU đúng khuôn ở cạnh, CÓ SẴN trong A: vẫn không đạt, dòng 7, dừng | ĐẠT | ĐẠT |
| N4-B5 | N4-B5 GSU ở cạnh, chỉ trong B: không đạt, dừng | ĐẠT | ĐẠT |
| N4-R5 | N4-R5 GSU ở cạnh, chỉ trong file mở lại: không đạt, dừng | ĐẠT | ĐẠT |
| N4-A6 | N4-A6 GSU đúng khuôn ở vật liệu, CÓ SẴN trong A: vẫn không đạt, dòng 7, dừng | ĐẠT | ĐẠT |
| N4-B6 | N4-B6 GSU ở vật liệu, chỉ trong B: không đạt, dừng | ĐẠT | ĐẠT |
| N4-R6 | N4-R6 GSU ở vật liệu, chỉ trong file mở lại: không đạt, dừng | ĐẠT | ĐẠT |
| N4-A7 | N4-A7 GSU đúng khuôn ở tag, CÓ SẴN trong A: vẫn không đạt, dòng 7, dừng | ĐẠT | ĐẠT |
| N4-B7 | N4-B7 GSU ở tag, chỉ trong B: không đạt, dừng | ĐẠT | ĐẠT |
| N4-R7 | N4-R7 GSU ở tag, chỉ trong file mở lại: không đạt, dừng | ĐẠT | ĐẠT |
| N4-A8 | N4-A8 GSU đúng khuôn ở style, CÓ SẴN trong A: vẫn không đạt, dòng 7, dừng | ĐẠT | ĐẠT |
| N4-B8 | N4-B8 GSU ở style, chỉ trong B: không đạt, dừng | ĐẠT | ĐẠT |
| N4-R8 | N4-R8 GSU ở style, chỉ trong file mở lại: không đạt, dừng | ĐẠT | ĐẠT |
| N4-A9 | N4-A9 GSU ở component, có sẵn trong A: không đạt | ĐẠT | ĐẠT |
| N4-A10 | N4-A10 GSU ở scene, có sẵn trong A: không đạt | ĐẠT | ĐẠT |
| N4-V1 | N4-V1 LastModifiedByKey có giá trị, giữ nguyên suốt: đạt cả ca thường và ca có _truoc | ĐẠT | ĐẠT |
| N4-V2 | N4-V2 GSU của file mở lại giá trị khác: S5 không đạt, dừng | ĐẠT | ĐẠT |
| N4-V3 | N4-V3 GSU của file mở lại mất hẳn: S5 không đạt, dừng | ĐẠT | ĐẠT |
| N4-V4 | N4-V4 GSU của file mở lại chuỗi rỗng thành nil: S5 không đạt, dừng | ĐẠT | ĐẠT |
| N4-V5 | N4-V5 GSU đổi giá trị ở lần save_copy thứ hai: dòng 5, dừng | ĐẠT | ĐẠT |
| N4-C7a | N4-C7a BASE-087 khi definitions.load không mang GSU: đạt | ĐẠT | ĐẠT |
| N4-C7b | N4-C7b BASE-087 khi definitions.load mang GSU vào definition: không đạt, dừng lượt | ĐẠT | ĐẠT |
| N4-T1 | N4-T1 GSU có LastModifiedByKey rỗng ở model TRỐNG: vẫn bị coi là không trống, khuôn cũ không đổi | ĐẠT | ĐẠT |
| N5-1a | N5-1a Lượt đạt, giá trị có ký tự đặc biệt: không có ở file, Console, hộp thoại, dưới mọi dạng viết và mã băm | ĐẠT | ĐẠT |
| N5-2a1 | N5-2a1 Lượt hỏng (dong_5): không lộ trong bằng chứng, chẩn đoán, thông báo | ĐẠT | ĐẠT |
| N5-2a2 | N5-2a2 Lượt hỏng (r_khac): không lộ trong bằng chứng, chẩn đoán, thông báo | ĐẠT | ĐẠT |
| N5-2a3 | N5-2a3 Lượt hỏng (loi_doc): không lộ trong bằng chứng, chẩn đoán, thông báo | ĐẠT | ĐẠT |
| N5-1b | N5-1b Lượt đạt, giá trị tiếng-Việt: không có ở file, Console, hộp thoại, dưới mọi dạng viết và mã băm | ĐẠT | ĐẠT |
| N5-2b1 | N5-2b1 Lượt hỏng (dong_5): không lộ trong bằng chứng, chẩn đoán, thông báo | ĐẠT | ĐẠT |
| N5-2b2 | N5-2b2 Lượt hỏng (r_khac): không lộ trong bằng chứng, chẩn đoán, thông báo | ĐẠT | ĐẠT |
| N5-2b3 | N5-2b3 Lượt hỏng (loi_doc): không lộ trong bằng chứng, chẩn đoán, thông báo | ĐẠT | ĐẠT |
| N5-1c | N5-1c Lượt đạt, giá trị dạng-UUID: không có ở file, Console, hộp thoại, dưới mọi dạng viết và mã băm | ĐẠT | ĐẠT |
| N5-2c1 | N5-2c1 Lượt hỏng (dong_5): không lộ trong bằng chứng, chẩn đoán, thông báo | ĐẠT | ĐẠT |
| N5-2c2 | N5-2c2 Lượt hỏng (r_khac): không lộ trong bằng chứng, chẩn đoán, thông báo | ĐẠT | ĐẠT |
| N5-2c3 | N5-2c3 Lượt hỏng (loi_doc): không lộ trong bằng chứng, chẩn đoán, thông báo | ĐẠT | ĐẠT |
| N5-1d | N5-1d Lượt đạt, giá trị nhiều-dòng: không có ở file, Console, hộp thoại, dưới mọi dạng viết và mã băm | ĐẠT | ĐẠT |
| N5-2d1 | N5-2d1 Lượt hỏng (dong_5): không lộ trong bằng chứng, chẩn đoán, thông báo | ĐẠT | ĐẠT |
| N5-2d2 | N5-2d2 Lượt hỏng (r_khac): không lộ trong bằng chứng, chẩn đoán, thông báo | ĐẠT | ĐẠT |
| N5-2d3 | N5-2d3 Lượt hỏng (loi_doc): không lộ trong bằng chứng, chẩn đoán, thông báo | ĐẠT | ĐẠT |
| N5-3 | N5-3 Khóa LastModifiedByKey nằm trong một từ điển khác: vẫn bị che ở chữ ký và mọi file | ĐẠT | ĐẠT |
| N5-4 | N5-4 Model của người dùng có GSU thừa khóa: từ chối, không nêu tên khóa thừa hay giá trị | ĐẠT | ĐẠT |
| N5-5 | N5-5 Lỗi không liên quan GSU: thông báo gốc được giữ | ĐẠT | ĐẠT |
| N5-S1 | N5-S1 Che theo cấu trúc: giá trị 2 ký tự, số, mảng trong từ điển GSU và khóa thừa | ĐẠT | ĐẠT |
| N5-S2 | N5-S2 Che theo cấu trúc: giá trị trong danh sách khác biệt, mọi kiểu khóa | ĐẠT | ĐẠT |
| N5-S3 | N5-S3 VersionKey đúng 1000 thì được ghi, để người đọc thấy đúng khuôn | ĐẠT | ĐẠT |
| N5-S4 | N5-S4 Lỗi lạ có nhắc GSU với giá trị CHƯA TỪNG đọc: ẩn cả câu, giữ loại lỗi | ĐẠT | ĐẠT |
| N5-6 | N5-6 Mã nguồn: ngoài cua_ra.rb không nơi nào ghi Console, hộp thoại, thanh trạng thái | ĐẠT | ĐẠT |
| N5-7 | N5-7 Mã nguồn: ngoài cua_ra.rb không nơi nào mở file để ghi, trừ file khóa rỗng | ĐẠT | ĐẠT |
| N5-8 | N5-8 Mã nguồn: không nơi nào lấy thẳng thông báo ngoại lệ, đều qua CuaRa.loi | ĐẠT | ĐẠT |
| N5-9 | N5-9 GSU không nằm trong bộ so chung: chữ ký so vẫn báo khác khi GSU khác | ĐẠT | ĐẠT |
| N6-1 | N6-1 Hai file có hình khác nhau nhưng cùng mã cũ: sau khi che mã khác nhau, bộ so thấy khác | ĐẠT | ĐẠT |
| N6-2 | N6-2 Mã trong file đúng là SHA256 của nội dung ĐÃ CHE | ĐẠT | ĐẠT |
| N6-3 | N6-3 Hình chỉ khác nhau ở giá trị bí mật: mã trong file giống nhau, tức là mã không mang dấu vết giá trị | ĐẠT | ĐẠT |
| N6-4 | N6-4 Nút trỏ tới hình không có trong bảng: báo lỗi, không ghi file | ĐẠT | ĐẠT |
| N6-5 | N6-5 Che không làm đổi dữ liệu gốc trong bộ nhớ | ĐẠT | ĐẠT |
| N7-1 | N7-1 Plugin không dựng được: L1, đủ chín điều kiện, chạy tiếp ca sau, không báo đạt | ĐẠT | ĐẠT |
| N7-2 | N7-2 L1 nhưng (1) bằng chứng của ca lỗi không ghi đủ: dừng cả lượt, không sang ca sau | ĐẠT | ĐẠT |
| N7-3 | N7-3 L1 nhưng (2) không chắc quyền sở hữu khi đóng: dừng cả lượt, không sang ca sau | ĐẠT | ĐẠT |
| N7-4 | N7-4 L1 nhưng (3) model mới sau khi đóng không trống: dừng cả lượt, không sang ca sau | ĐẠT | ĐẠT |
| N7-5 | N7-5 L1 nhưng (4) một mốc của model mới không khớp: dừng cả lượt, không sang ca sau | ĐẠT | ĐẠT |
| N7-6b | N7-6b Tệp lạ được để nguyên, không bị xóa | ĐẠT | ĐẠT |
| N7-6 | N7-6 L1 nhưng (5) có tệp lạ trong thư mục tạm: dừng cả lượt, không sang ca sau | ĐẠT | ĐẠT |
| N7-7 | N7-7 L1 nhưng (6) tệp tạm của ca không xóa được: dừng cả lượt, không sang ca sau | ĐẠT | ĐẠT |
| N7-8 | N7-8 L1 nhưng (7) hộp thoại của plugin chưa trả lại: dừng cả lượt, không sang ca sau | ĐẠT | ĐẠT |
| N7-9 | N7-9 L1 nhưng (7) công cụ Ruby còn bật: dừng cả lượt, không sang ca sau | ĐẠT | ĐẠT |
| N7-10 | N7-10 L1 nhưng (8) biến plugin không trả lại được: dừng cả lượt, không sang ca sau | ĐẠT | ĐẠT |
| N7-11 | N7-11 L1 nhưng (9) hai lần chụp lại model nghỉ khác nhau: dừng cả lượt, không sang ca sau | ĐẠT | ĐẠT |
| N7-12 | N7-12 Mỗi loại lỗi xếp đúng L1 đến L5 | ĐẠT | ĐẠT |
| N7-15 | N7-15 Lỗi thường ở bước ghi hồ sơ, không có loại riêng: coi là L3, dừng, không có hồ sơ | ĐẠT | ĐẠT |
| N7-13 | N7-13 Chạy tiếp lượt đã dừng vì L2: chụp lại ca đó, thư mục cũ được giữ lại, nhật ký API đánh số tiếp | ĐẠT | ĐẠT |
| N7-14 | N7-14 Lượt đạt: không có file _dut.json, _loi.json | ĐẠT | ĐẠT |
| N8-1 | N8-1 5000 khác biệt khi mở lại: _mo_lai.json ghi đủ 5000 ở cả hai phép so, hồ sơ ghi đúng số | ĐẠT | ĐẠT |
| N8-2 | N8-2 5000 khóa đổi trong lúc save_copy: _delta.json ghi đủ, tính lại độc lập vẫn không đạt | ĐẠT | ĐẠT |
| N8-3 | N8-3 Mã nguồn: chỗ duy nhất rút gọn khác biệt là báo cáo .md của lệnh 7, có ghi còn bao nhiêu dòng | ĐẠT | ĐẠT |
| N9-1 | N9-1 Ca trước để lại tệp lạ trong thư mục tạm: phát hiện, dừng, không sang ca sau | ĐẠT | ĐẠT |
| N9-2 | N9-2 Ca trước để lại tệp tạm trong sổ chưa xóa: phát hiện, dừng, không sang ca sau | ĐẠT | ĐẠT |
| N9-3 | N9-3 Ca trước để lại vùng chọn: phát hiện, dừng, không sang ca sau | ĐẠT | ĐẠT |
| N9-4 | N9-4 Ca trước để lại công cụ Ruby đang bật: phát hiện, dừng, không sang ca sau | ĐẠT | ĐẠT |
| N9-5 | N9-5 Ca trước để lại PickTool.@@last: phát hiện, dừng, không sang ca sau | ĐẠT | ĐẠT |
| N9-6 | N9-6 Ca trước để lại LQD_Stair.@rail_stair: phát hiện, dừng, không sang ca sau | ĐẠT | ĐẠT |
| N9-7 | N9-7 Ca trước để lại cửa sổ lan can của plugin: phát hiện, dừng, không sang ca sau | ĐẠT | ĐẠT |
| N9-8 | N9-8 Ca trước để lại hàm hộp thoại bị thay: phát hiện, dừng, không sang ca sau | ĐẠT | ĐẠT |
| N9-11 | N9-11 Tệp lạ xuất hiện ở bước cuối lượt: báo CHƯA dọn sạch, không báo Xong, tệp lạ còn nguyên | ĐẠT | ĐẠT |
| N9-9 | N9-9 Hai ca dùng mẫu cùng tên "Song A": mỗi ca một thư viện riêng theo ID, cả hai đạt và tái hiện đúng | ĐẠT | ĐẠT |
| N9-10 | N9-10 Extension khác được bật giữa lượt: dừng trước khi chụp ca sau | ĐẠT | ĐẠT |
| N11-T1a | N11-T1a Không ghi được dòng "trước" của save (đĩa đầy): KHÔNG gọi save, không gọi API nào nữa, dừng L2 | ĐẠT | ĐẠT |
| N11-S1a | N11-S1a Không ghi được dòng "sau" của save (đĩa đầy): dừng ngay, THIẾU BẰNG CHỨNG, không gọi close | ĐẠT | ĐẠT |
| N11-T1b | N11-T1b Không ghi được dòng "trước" của save (file bị khóa): KHÔNG gọi save, không gọi API nào nữa, dừng L2 | ĐẠT | ĐẠT |
| N11-S1b | N11-S1b Không ghi được dòng "sau" của save (file bị khóa): dừng ngay, THIẾU BẰNG CHỨNG, không gọi close | ĐẠT | ĐẠT |
| N11-T1c | N11-T1c Không ghi được dòng "trước" của save (IOError): KHÔNG gọi save, không gọi API nào nữa, dừng L2 | ĐẠT | ĐẠT |
| N11-S1c | N11-S1c Không ghi được dòng "sau" của save (IOError): dừng ngay, THIẾU BẰNG CHỨNG, không gọi close | ĐẠT | ĐẠT |
| N11-T2a | N11-T2a Không ghi được dòng "trước" của save_copy (đĩa đầy): KHÔNG gọi save_copy, không gọi API nào nữa, dừng L2 | ĐẠT | ĐẠT |
| N11-S2a | N11-S2a Không ghi được dòng "sau" của save_copy (đĩa đầy): dừng ngay, THIẾU BẰNG CHỨNG, không gọi close | ĐẠT | ĐẠT |
| N11-T2b | N11-T2b Không ghi được dòng "trước" của save_copy (file bị khóa): KHÔNG gọi save_copy, không gọi API nào nữa, dừng L2 | ĐẠT | ĐẠT |
| N11-S2b | N11-S2b Không ghi được dòng "sau" của save_copy (file bị khóa): dừng ngay, THIẾU BẰNG CHỨNG, không gọi close | ĐẠT | ĐẠT |
| N11-T2c | N11-T2c Không ghi được dòng "trước" của save_copy (IOError): KHÔNG gọi save_copy, không gọi API nào nữa, dừng L2 | ĐẠT | ĐẠT |
| N11-S2c | N11-S2c Không ghi được dòng "sau" của save_copy (IOError): dừng ngay, THIẾU BẰNG CHỨNG, không gọi close | ĐẠT | ĐẠT |
| N11-T3a | N11-T3a Không ghi được dòng "trước" của close (đĩa đầy): KHÔNG gọi close, không gọi API nào nữa, dừng L2 | ĐẠT | ĐẠT |
| N11-S3a | N11-S3a Không ghi được dòng "sau" của close (đĩa đầy): dừng ngay, THIẾU BẰNG CHỨNG, không gọi close | ĐẠT | ĐẠT |
| N11-T3b | N11-T3b Không ghi được dòng "trước" của close (file bị khóa): KHÔNG gọi close, không gọi API nào nữa, dừng L2 | ĐẠT | ĐẠT |
| N11-S3b | N11-S3b Không ghi được dòng "sau" của close (file bị khóa): dừng ngay, THIẾU BẰNG CHỨNG, không gọi close | ĐẠT | ĐẠT |
| N11-T3c | N11-T3c Không ghi được dòng "trước" của close (IOError): KHÔNG gọi close, không gọi API nào nữa, dừng L2 | ĐẠT | ĐẠT |
| N11-S3c | N11-S3c Không ghi được dòng "sau" của close (IOError): dừng ngay, THIẾU BẰNG CHỨNG, không gọi close | ĐẠT | ĐẠT |
| N11-T4a | N11-T4a Không ghi được dòng "trước" của open_file (đĩa đầy): KHÔNG gọi open_file, không gọi API nào nữa, dừng L2 | ĐẠT | ĐẠT |
| N11-S4a | N11-S4a Không ghi được dòng "sau" của open_file (đĩa đầy): dừng ngay, THIẾU BẰNG CHỨNG, không gọi close | ĐẠT | ĐẠT |
| N11-T4b | N11-T4b Không ghi được dòng "trước" của open_file (file bị khóa): KHÔNG gọi open_file, không gọi API nào nữa, dừng L2 | ĐẠT | ĐẠT |
| N11-S4b | N11-S4b Không ghi được dòng "sau" của open_file (file bị khóa): dừng ngay, THIẾU BẰNG CHỨNG, không gọi close | ĐẠT | ĐẠT |
| N11-T4c | N11-T4c Không ghi được dòng "trước" của open_file (IOError): KHÔNG gọi open_file, không gọi API nào nữa, dừng L2 | ĐẠT | ĐẠT |
| N11-S4c | N11-S4c Không ghi được dòng "sau" của open_file (IOError): dừng ngay, THIẾU BẰNG CHỨNG, không gọi close | ĐẠT | ĐẠT |
| N11-G1 | N11-G1 Cỡ file nhật ký không tăng đủ: coi là không ghi được, dừng | ĐẠT | ĐẠT |
| N11-G2 | N11-G2 Mất nhật ký khi model tạm còn mở: để nguyên model, giữ tệp tạm, hộp thoại nêu tên tệp và bước dở | ĐẠT | ĐẠT |
| N11-G3 | N11-G3 Chưa chỉ định chỗ ghi nhật ký: từ chối gọi API | ĐẠT | ĐẠT |
| N11-G4 | N11-G4 Nhật ký đã hỏng một lần: mọi lệnh sau đều bị từ chối, dù file nay ghi được | ĐẠT | ĐẠT |
| N11-K1 | N11-K1 Lượt đạt: số lệnh trong nhật ký đúng bằng số lệnh SketchUp nhận, mỗi số một cặp, liên tục, đúng thứ tự | ĐẠT | ĐẠT |
| N11-K2 | N11-K2 Nhật ký mất một dòng sau: phép kiểm phát hiện | ĐẠT | ĐẠT |
| N11-K3 | N11-K3 Nhật ký mất cả cặp ở giữa: phép kiểm phát hiện | ĐẠT | ĐẠT |
| N11-K4 | N11-K4 Nhật ký đảo thứ tự một cặp: phép kiểm phát hiện | ĐẠT | ĐẠT |
| N11-K5 | N11-K5 Nhật ký lặp một dòng: phép kiểm phát hiện | ĐẠT | ĐẠT |
| N11-K6 | N11-K6 Đường dẫn trong nhật ký chỉ là phần tương đối | ĐẠT | ĐẠT |
| N12-1 | N12-1 Trước phiên chưa có biến nào: sau lượt (gồm BUG-02) biến biến mất hẳn, không để lại nil | ĐẠT | ĐẠT |
| N12-2 | N12-2 Trước phiên là nil: sau lượt vẫn là nil | ĐẠT | ĐẠT |
| N12-3 | N12-3 Trước phiên có thông số: sau lượt trả lại đúng khóa, kiểu, giá trị | ĐẠT | ĐẠT |
| N12-4 | N12-4 @rail_stair giữ group còn sống: từ chối chạy, yêu cầu khởi động lại, không gọi API, không tự sửa biến | ĐẠT | ĐẠT |
| N12-4b | N12-4b Biến còn nguyên như trước | ĐẠT | ĐẠT |
| N12-5 | N12-5 @rail_stair giữ group của model cũ ĐÃ ĐÓNG: từ chối chạy, yêu cầu khởi động lại, không gọi API, không tự sửa biến | ĐẠT | ĐẠT |
| N12-6 | N12-6 @@last chứa entity của model cũ đã đóng: từ chối chạy, yêu cầu khởi động lại, không gọi API, không tự sửa biến | ĐẠT | ĐẠT |
| N12-7 | N12-7 @@last chứa chính Model: từ chối chạy, yêu cầu khởi động lại, không gọi API, không tự sửa biến | ĐẠT | ĐẠT |
| N12-8 | N12-8 bảng @rail_dialog của plugin đang mở: từ chối chạy, yêu cầu khởi động lại, không gọi API, không tự sửa biến | ĐẠT | ĐẠT |
| N12-9 | N12-9 bảng @song_dialog của plugin đang mở: từ chối chạy, yêu cầu khởi động lại, không gọi API, không tự sửa biến | ĐẠT | ĐẠT |
| N12-10 | N12-10 bảng chọn kiểu của plugin đang mở: từ chối chạy, yêu cầu khởi động lại, không gọi API, không tự sửa biến | ĐẠT | ĐẠT |
| N12-11 | N12-11 BUG-02 lỗi đúng lúc @rail_stair đang trỏ tới group: L1, biến được trả lại, không còn tham chiếu chết, ca sau vẫn đạt | ĐẠT | ĐẠT |
| N12-12 | N12-12 Interrupt giữa BUG-02: biến vẫn được trả lại khi giải phóng | ĐẠT | ĐẠT |
| N12-13 | N12-13 Giá trị trả lại trông giống nhưng khác kiểu (Length thành số thực): không được coi là đã khôi phục, dừng | ĐẠT | ĐẠT |
| N12-15 | N12-15 Gán xong nhưng đọc lại không khớp, ở ca cuối cùng: thấy ngay ở ca đó | ĐẠT | ĐẠT |
| N12-14 | N12-14 So từng phần tử: "giống nhau" đòi đúng kiểu | ĐẠT | ĐẠT |
| N13-0 | N13-0 Lượt đủ 96, BAK-01, BAK-02 đạt | ĐẠT | ĐẠT |
| N13-1 | N13-1 Đủ 112 cặp, mỗi cặp mở bản gốc rồi bản sao lưu: 224 lần mở, 224 lần đóng, luôn xen kẽ nên mỗi lúc chỉ một model | ĐẠT | ĐẠT |
| N13-2 | N13-2 file gốc sai SHA256: không mở file nào, nêu đúng file | ĐẠT | ĐẠT |
| N13-3 | N13-3 file sao lưu sai SHA256: không mở file nào, nêu đúng file | ĐẠT | ĐẠT |
| N13-4 | N13-4 Thiếu hai file ở hai ca: liệt kê cả hai trong một lần, không mở file nào | ĐẠT | ĐẠT |
| N13-5 | N13-5 bước 1: SHA256 file gốc lệch ngay trước khi mở: dừng, không mở thêm file, 109 cặp ghi CHƯA KIỂM | ĐẠT | ĐẠT |
| N13-6 | N13-6 bước 2, 3: SHA256 file sao lưu lệch ngay trước khi mở: dừng, không mở thêm file, 109 cặp ghi CHƯA KIỂM | ĐẠT | ĐẠT |
| N13-7 | N13-7 bước 5: bản chép của file gốc sai SHA256: dừng, không mở thêm file, 109 cặp ghi CHƯA KIỂM | ĐẠT | ĐẠT |
| N13-8 | N13-8 bước 11: bản chép của file sao lưu sai SHA256: dừng, không mở thêm file, 109 cặp ghi CHƯA KIỂM | ĐẠT | ĐẠT |
| N13-9 | N13-9 bước 6: không mở được file gốc: dừng, không mở thêm file, 109 cặp ghi CHƯA KIỂM | ĐẠT | ĐẠT |
| N13-10 | N13-10 bước 7: chữ ký file gốc khác file chữ ký: dừng, không mở thêm file, 109 cặp ghi CHƯA KIỂM | ĐẠT | ĐẠT |
| N13-11 | N13-11 bước 7: GSU của file gốc nằm sai chỗ: dừng, không mở thêm file, 109 cặp ghi CHƯA KIỂM | ĐẠT | ĐẠT |
| N13-12 | N13-12 bước 8, 9: đóng bản gốc xong model mới không trống: dừng, không mở thêm file, 109 cặp ghi CHƯA KIỂM | ĐẠT | ĐẠT |
| N13-13 | N13-13 bước 12: không mở được file sao lưu: dừng, không mở thêm file, 109 cặp ghi CHƯA KIỂM | ĐẠT | ĐẠT |
| N13-14 | N13-14 bước 13: GSU bản sao lưu khác bản gốc, chỉ thấy được trong bộ nhớ: dừng, không mở thêm file, 109 cặp ghi CHƯA KIỂM | ĐẠT | ĐẠT |
| N13-15 | N13-15 bước 13: dữ liệu bổ sung của bản sao lưu khác bản gốc: dừng, không mở thêm file, 109 cặp ghi CHƯA KIỂM | ĐẠT | ĐẠT |
| N13-16 | N13-16 bước 14, 15: đóng bản sao lưu không sinh sự kiện: dừng, không mở thêm file, 109 cặp ghi CHƯA KIỂM | ĐẠT | ĐẠT |
| N13-17 | N13-17 Interrupt giữa BAK-03: ghi KHÔNG ĐẠT, 110 cặp CHƯA KIỂM | ĐẠT | ĐẠT |
| N13-18 | N13-18 Kết quả BAK-03 không chứa dữ liệu gốc của model | ĐẠT | ĐẠT |
| N13-19 | N13-19 BAK-01: _delta.json có khác biệt lạ dù cờ "dat" vẫn true và SHA256 đã sửa theo: không đạt | ĐẠT | ĐẠT |
| N13-20 | N13-20 BAK-01: _mo_lai.json có khác biệt dù hồ sơ ghi 0: không đạt | ĐẠT | ĐẠT |
| N13-21 | N13-21 BAK-01: hồ sơ thiếu kết quả GSU: không đạt | ĐẠT | ĐẠT |
| N13-22 | N13-22 BAK-01: nhật ký API thiếu một dòng: không đạt | ĐẠT | ĐẠT |
| N5-CK1 | N5-CK1 Bản công khai của lượt 96 ca: không SKP, không SHA256 hay cỡ SKP, không đường dẫn máy, có danh sách đã bỏ | ĐẠT | ĐẠT |
| N5-CK2 | N5-CK2 Đúng một mã cam kết, là SHA256 của SHA256SUMS mới nhất, kèm giới hạn | ĐẠT | ĐẠT |
| N5-CK3 | N5-CK3 Đã có bản công khai: không ghi đè | ĐẠT | ĐẠT |
| N5-CK4 | N5-CK4 Còn sót một địa chỉ email: không tạo bản công khai nào, không nêu giá trị bị sót | ĐẠT | ĐẠT |
| N5-CK5 | N5-CK5 Còn sót SHA256 của SKP viết lẫn trong chuỗi hex dài hơn: không tạo bản công khai nào, không nêu giá trị bị sót | ĐẠT | ĐẠT |
| N14-1 | N14-1 Đủ mọi ID của bảng 80 lần và 18 nhịp để yên, mỗi ID một file bằng chứng, kèm MT-CB, MT-CT, KET_QUA, SHA256SUMS | ĐẠT | ĐẠT |
| N14-2 | N14-2 Đúng 252 lệnh API: 2 save, 4 save_copy, 142 open_file, 104 close, đủ cặp dòng | ĐẠT | ĐẠT |
| N14-TM-01 | N14-TM-01 giá trị trả về sai ở lần 19 của "Tạo model mới": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-TM-02 | N14-TM-02 mốc layer sai ở lần 2 của "Tạo model mới": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-TM-03 | N14-TM-03 mốc style sai ở lần 20 của "Tạo model mới": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-TM-04 | N14-TM-04 mốc entities sai ở lần 11 của "Tạo model mới": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-TM-05 | N14-TM-05 sự kiện thiếu sai ở lần 18 của "Tạo model mới": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-TM-06 | N14-TM-06 sự kiện thừa sai ở lần 17 của "Tạo model mới": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-TM-07 | N14-TM-07 đường dẫn sai ở lần 8 của "Tạo model mới": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-TM-08 | N14-TM-08 model sau không trống sai ở lần 6 của "Tạo model mới": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-TM-09 | N14-TM-09 nội dung file mở khác sai ở lần 1 của "Tạo model mới": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-MK-10 | N14-MK-10 giá trị trả về sai ở lần 13 của "Mở file khác": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-MK-11 | N14-MK-11 mốc layer sai ở lần 14 của "Mở file khác": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-MK-12 | N14-MK-12 mốc style sai ở lần 5 của "Mở file khác": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-MK-13 | N14-MK-13 mốc entities sai ở lần 13 của "Mở file khác": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-MK-14 | N14-MK-14 sự kiện thiếu sai ở lần 6 của "Mở file khác": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-MK-15 | N14-MK-15 sự kiện thừa sai ở lần 20 của "Mở file khác": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-MK-16 | N14-MK-16 đường dẫn sai ở lần 7 của "Mở file khác": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-MK-17 | N14-MK-17 model sau không trống sai ở lần 8 của "Mở file khác": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-MK-18 | N14-MK-18 nội dung file mở khác sai ở lần 9 của "Mở file khác": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-ML-19 | N14-ML-19 giá trị trả về sai ở lần 10 của "Mở lại đúng file cũ": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-ML-20 | N14-ML-20 mốc layer sai ở lần 19 của "Mở lại đúng file cũ": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-ML-21 | N14-ML-21 mốc style sai ở lần 7 của "Mở lại đúng file cũ": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-ML-22 | N14-ML-22 mốc entities sai ở lần 14 của "Mở lại đúng file cũ": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-ML-23 | N14-ML-23 sự kiện thiếu sai ở lần 8 của "Mở lại đúng file cũ": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-ML-24 | N14-ML-24 sự kiện thừa sai ở lần 19 của "Mở lại đúng file cũ": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-ML-25 | N14-ML-25 đường dẫn sai ở lần 4 của "Mở lại đúng file cũ": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-ML-26 | N14-ML-26 model sau không trống sai ở lần 3 của "Mở lại đúng file cũ": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-ML-27 | N14-ML-27 nội dung file mở khác sai ở lần 17 của "Mở lại đúng file cũ": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-BS-28 | N14-BS-28 giá trị trả về sai ở lần 4 của "Mở bản sao cùng nội dung": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-BS-29 | N14-BS-29 mốc layer sai ở lần 1 của "Mở bản sao cùng nội dung": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-BS-30 | N14-BS-30 mốc style sai ở lần 15 của "Mở bản sao cùng nội dung": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-BS-31 | N14-BS-31 mốc entities sai ở lần 12 của "Mở bản sao cùng nội dung": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-BS-32 | N14-BS-32 sự kiện thiếu sai ở lần 12 của "Mở bản sao cùng nội dung": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-BS-33 | N14-BS-33 sự kiện thừa sai ở lần 12 của "Mở bản sao cùng nội dung": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-BS-34 | N14-BS-34 đường dẫn sai ở lần 18 của "Mở bản sao cùng nội dung": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-BS-35 | N14-BS-35 model sau không trống sai ở lần 19 của "Mở bản sao cùng nội dung": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-BS-36 | N14-BS-36 nội dung file mở khác sai ở lần 15 của "Mở bản sao cùng nội dung": từ chối, dừng tại đó, có bằng chứng của lần sai | ĐẠT | ĐẠT |
| N14-3a | N14-3a Riêng mốc layer của lần mở P thứ nhất vẫn khớp ở lần mở thứ hai, mọi phép kiểm khác đều đúng: từ chối | ĐẠT | ĐẠT |
| N14-3b | N14-3b Riêng mốc style của lần mở P thứ nhất vẫn khớp ở lần mở thứ hai, mọi phép kiểm khác đều đúng: từ chối | ĐẠT | ĐẠT |
| N14-3c | N14-3c Riêng mốc entities của lần mở P thứ nhất vẫn khớp ở lần mở thứ hai, mọi phép kiểm khác đều đúng: từ chối | ĐẠT | ĐẠT |
| N14-4 | N14-4 Mọi lần đều đạt nhưng tổng số lệnh API không phải 252: từ chối | ĐẠT | ĐẠT |
| N14-CT1 | N14-CT1 Chu trình đầy đủ: GSU sai khuôn: từ chối chụp | ĐẠT | ĐẠT |
| N14-CT2 | N14-CT2 Chu trình đầy đủ: GSU đổi ở lần lưu thứ hai: từ chối chụp | ĐẠT | ĐẠT |
| N14-CB1 | N14-CB1 Phần chuẩn bị: save_copy làm đổi thứ khác: từ chối chụp | ĐẠT | ĐẠT |
| N14-CB2 | N14-CB2 Xuất hiện tệp .skb lạ cạnh file thử: từ chối chụp | ĐẠT | ĐẠT |
| N14-EX1 | N14-EX1 Có extension khác đang nạp: từ chối trước khi hỏi model, chỉ nêu số lượng, không nêu tên | ĐẠT | ĐẠT |
| N14-EX2 | N14-EX2 Extension khác đã tắt: không chặn | ĐẠT | ĐẠT |
| N14-EX3 | N14-EX3 Không đọc được danh sách extension: không đạt | ĐẠT | ĐẠT |
| N14-L2 | N14-L2 Lệnh 2 đúng năm ca đã chốt, đúng thứ tự, không trùng, đều thuộc 96 ca, BASE-082 cuối cùng | ĐẠT | ĐẠT |
| N14-L2a | N14-L2a Lệnh 2 từ bảng lệnh: chạy đúng năm ca theo thứ tự, SIG-02 được gọi đúng một lần, sau khi BASE-082 xong | ĐẠT | ĐẠT |
| N14-L2b | N14-L2b SIG-02 của lệnh 2 chạy trên SKP BASE-082 của chính lượt này, đủ chín bài a đến i, bài nào cũng đạt | ĐẠT | ĐẠT |
| N14-L2c | N14-L2c Lệnh 2 kết luận ĐẠT ở file, hộp thoại và báo cáo; không có dòng "SIG-02 CHƯA CHẠY" | ĐẠT | ĐẠT |
| N14-L2d | N14-L2d BASE-082 lỗi khi dựng (L1): lệnh 2 KHÔNG ĐẠT, SIG-02 không được ghi là đạt hay bỏ qua | ĐẠT | ĐẠT |
| N14-L2e | N14-L2e Danh sách thiếu BASE-082: lệnh 2 KHÔNG ĐẠT, SIG-02 không được ghi là đạt hay bỏ qua | ĐẠT | ĐẠT |
| N14-L2f | N14-L2f File SKP của BASE-082 mất trước khi SIG-02 chạy: lệnh 2 KHÔNG ĐẠT, SIG-02 không được ghi là đạt hay bỏ qua | ĐẠT | ĐẠT |
| N14-L2g | N14-L2g Một bài SIG-02 bị lỗi: lệnh 2 KHÔNG ĐẠT, SIG-02 không được ghi là đạt hay bỏ qua | ĐẠT | ĐẠT |
| N14-L2h | N14-L2h SIG-02 chỉ ghi tám bài, bài nào cũng đạt: lệnh 2 KHÔNG ĐẠT, SIG-02 không được ghi là đạt hay bỏ qua | ĐẠT | ĐẠT |
| N14-L2i | N14-L2i SIG-02 sập giữa chừng: lệnh 2 KHÔNG ĐẠT, SIG-02 không được ghi là đạt hay bỏ qua | ĐẠT | ĐẠT |
| N14-L2j | N14-L2j BASE-087 có GSU sai cấp, lượt đứt trước BASE-082: lệnh 2 KHÔNG ĐẠT, SIG-02 không được ghi là đạt hay bỏ qua | ĐẠT | ĐẠT |
| N14-L2k | N14-L2k Người dùng dừng sau ca đầu: lệnh 2 KHÔNG ĐẠT, SIG-02 không được ghi là đạt hay bỏ qua | ĐẠT | ĐẠT |
| N14-L2l | N14-L2l SIG-02 bị bỏ hẳn, không được gọi: lệnh 2 KHÔNG ĐẠT, SIG-02 không được ghi là đạt hay bỏ qua | ĐẠT | ĐẠT |
| N14-P1 | N14-P1 Kết quả lệnh 1 không dùng được ở lần mở SketchUp khác | ĐẠT | ĐẠT |
| CUỐI | CUỐI Không lần nào thử xóa file của model đang mở | ĐẠT | ĐẠT |
| N5-CK6 | N5-CK6 Còn sót một tọa độ: không tạo bản công khai nào, không nêu giá trị bị sót | - | ĐẠT |
| N5-CK7 | N5-CK7 GeoReference đã bỏ ở mọi file | - | ĐẠT |

## kiem7.rb, bài cũ, giữ nguyên ID và kỳ vọng

Thường 107/107. META 107/107.

| ID | Bài | Thường | META |
|---|---|---|---|
| S1-01 | S1-01 Giữ bằng /, hỏi bằng \: nhận ra là cùng một tệp, không xóa | ĐẠT | ĐẠT |
| S1-02 | S1-02 Giữ bằng \, hỏi bằng /: nhận ra là cùng một tệp, không xóa | ĐẠT | ĐẠT |
| S1-03 | S1-03 Khác chữ hoa, chữ thường: nhận ra là cùng một tệp, không xóa | ĐẠT | ĐẠT |
| S1-04 | S1-04 Có . và .. ở phía giữ: nhận ra là cùng một tệp, không xóa | ĐẠT | ĐẠT |
| S1-05 | S1-05 Có . và .. ở phía hỏi: nhận ra là cùng một tệp, không xóa | ĐẠT | ĐẠT |
| S1-06 | S1-06 Khác tên, khác đuôi, khác thư mục: không nhận nhầm là tệp giữ, và được dọn | ĐẠT | ĐẠT |
| S1-07 | S1-07 Tệp của công cụ, không trong danh sách giữ: xóa được dù viết bằng \ | ĐẠT | ĐẠT |
| S1-08 | S1-08 Tệp lạ trong thư mục tạm và tệp ngoài thư mục tạm: không xóa, nêu đúng lý do | ĐẠT | ĐẠT |
| S1-09 | S1-09 Danh sách giữ có đường dẫn không chuẩn hóa được: coi như phải giữ, không xóa | ĐẠT | ĐẠT |
| S1-10 | S1-10 Tệp cần xóa có đường dẫn không chuẩn hóa được: không xóa, báo còn lại, không sập | ĐẠT | ĐẠT |
| S1-11 | S1-11 Tệp của model đang mở: không thử xóa, nêu lý do | ĐẠT | ĐẠT |
| S1-12 | S1-12 Trọn lệnh 1, danh sách giữ viết bằng dấu /: 80/80, P, Q, X còn nguyên sau mọi lần đóng model | ĐẠT | ĐẠT |
| S1-13 | S1-13 Trọn lệnh 1, danh sách giữ viết bằng dấu \: 80/80, P, Q, X còn nguyên sau mọi lần đóng model | ĐẠT | ĐẠT |
| S1-14 | S1-14 Trọn lệnh 1, danh sách giữ viết bằng chữ hoa: 80/80, P, Q, X còn nguyên sau mọi lần đóng model | ĐẠT | ĐẠT |
| S1-15 | S1-15 Trọn lệnh 1, danh sách giữ viết bằng có . và ..: 80/80, P, Q, X còn nguyên sau mọi lần đóng model | ĐẠT | ĐẠT |
| S1-16 | S1-16 Bỏ S-1, so nguyên văn như 1.4.0: hỏng giống hệt lệnh 1 trên SketchUp thật (dừng ở MT-TM-01, 0/80, 20/36, 6 lệnh API) | ĐẠT | ĐẠT |
| S1-17 | S1-17 Tệp nháp không trong danh sách giữ: được dọn ngay sau khi đóng model, cả .skp và .skb | ĐẠT | ĐẠT |
| S1-18 | S1-18 Quét mã: @giu_tep chỉ được so ở giu_tep?; phần dọn dẹp không dùng rm_rf hay remove_dir (cong_khai.rb có một chỗ từ 1.4.0, chỉ cho thư mục công khai do chính lệnh đó vừa tạo) | ĐẠT | ĐẠT |
| S2-01 | S2-01 Console giả lập giống thật: write gọi được, $stdout.puts báo private method | ĐẠT | ĐẠT |
| S2-02 | S2-02 Một dòng | ĐẠT | ĐẠT |
| S2-03 | S2-03 Nhiều dòng, nhiều tham số, mảng: đủ và đúng thứ tự, mỗi thông báo xuống dòng đúng một lần | ĐẠT | ĐẠT |
| S2-04 | S2-04 Chữ UTF-8, chuỗi nhị phân, byte hỏng: ghi được, đúng chữ | ĐẠT | ĐẠT |
| S2-05 | S2-05 Console lỗi ở dòng giữa: không ném lỗi, vẫn ghi dòng sau, có ghi nhận loại lỗi | ĐẠT | ĐẠT |
| S2-06 | S2-06 Vẫn che trước khi ghi | ĐẠT | ĐẠT |
| S2-07 | S2-07 Lệnh 1 lỗi trong khi Console cũng hỏng: lỗi gốc và kết quả dọn dẹp còn nguyên ở KET_QUA và hộp thoại | ĐẠT | ĐẠT |
| S2-10 | S2-10 Lỗi Console của lệnh 1 có trong KET_QUA.json: loại lỗi và số lần, không có nội dung | ĐẠT | ĐẠT |
| S2-11 | S2-11 Phiên sau, Console bình thường: lỗi Console của phiên trước không được tính | ĐẠT | ĐẠT |
| S2-12 | S2-12 Lượt chụp đứt trong khi Console hỏng: file DUT và nhật ký có lỗi Console, lỗi gốc còn nguyên | ĐẠT | ĐẠT |
| S2-08 | S2-08 Lệnh 1 lỗi, Console bình thường: in được lỗi gốc và vết, không có NoMethodError | ĐẠT | ĐẠT |
| S2-09 | S2-09 Quét mã: không còn $stdout.puts, puts, print, warn | ĐẠT | ĐẠT |
| S3-01 | S3-01 Dọn sạch bình thường: ĐẠT, DON_DEP đủ trường, có từng lần dọn đánh số liên tục, ba nơi khớp nhau | ĐẠT | ĐẠT |
| S3-02 | S3-02 KET_QUA.json và SHA256SUMS ghi sau DON_DEP.json, SHA256SUMS có cả hai | ĐẠT | ĐẠT |
| S3-03 | S3-03 Một tệp bị khóa, không xóa được: KHÔNG ĐẠT, nêu tên tệp, lý do, loại lỗi, ba nơi khớp nhau | ĐẠT | ĐẠT |
| S3-04 | S3-04 Lệnh xóa không báo lỗi nhưng tệp vẫn còn: KHÔNG ĐẠT, nêu tên tệp, lý do, loại lỗi, ba nơi khớp nhau | ĐẠT | ĐẠT |
| S3-05 | S3-05 Lỗi gốc xảy ra trước khi dọn, và có tệp không xóa được: KHÔNG ĐẠT, nêu tên tệp, lý do, loại lỗi, ba nơi khớp nhau | ĐẠT | ĐẠT |
| S3-06 | S3-06 Lỗi gốc xảy ra sau khi đã dọn một phần (CT-9): KHÔNG ĐẠT, nêu tên tệp, lý do, loại lỗi, ba nơi khớp nhau | ĐẠT | ĐẠT |
| S3-07 | S3-07 Lần dọn một phần có trong lịch sử: nêu tệp đã xóa và tệp còn | ĐẠT | ĐẠT |
| S3-08 | S3-08 Tệp lạ trong thư mục tạm lúc kết thúc: không xóa: KHÔNG ĐẠT, nêu tên tệp, lý do, loại lỗi, ba nơi khớp nhau | ĐẠT | ĐẠT |
| S3-09 | S3-09 Tệp bị giữ tạm thời rồi xóa được ở lần sau: lịch sử nêu lần chưa xóa được, kết luận theo tình trạng cuối, ba nơi khớp | ĐẠT | ĐẠT |
| S3-10 | S3-10 Lỗi phát sinh trong khi dọn: KHÔNG XÁC ĐỊNH, không đạt, giữ cả lỗi gốc, không lộ thư mục máy | ĐẠT | ĐẠT |
| S3-11 | S3-11 Dọn dẹp không xác định được thì không bao giờ báo ĐẠT | ĐẠT | ĐẠT |
| S3-12 | S3-12 Không ghi được DON_DEP.json dù đo đạt và dọn sạch: KHÔNG ĐẠT, nêu ở KET_QUA và hộp thoại | ĐẠT | ĐẠT |
| S3-13 | S3-13 Lệnh 1 đứt và không ghi được DON_DEP.json: hộp thoại có cả lỗi gốc và lỗi ghi | ĐẠT | ĐẠT |
| S3-14 | S3-14 Không ghi được KET_QUA.json: KHÔNG ĐẠT, có DON_DEP.json, hộp thoại nêu rõ | ĐẠT | ĐẠT |
| S3-15 | S3-15 Bị ngắt bằng Interrupt: đủ DON_DEP.json, KET_QUA.json, manifest khớp; có hộp thoại sau khi đã ghi bằng chứng; rồi Interrupt gốc được ném tiếp | ĐẠT | ĐẠT |
| S3-25 | S3-25 Hộp thoại hỏng khi đang báo Interrupt: vẫn ném đúng Interrupt gốc, bằng chứng đủ | ĐẠT | ĐẠT |
| S3-26 | S3-26 Hộp thoại hỏng khi đang báo lỗi thường: không che lỗi gốc, Console có cả hai | ĐẠT | ĐẠT |
| S3-16 | S3-16 Người dùng dừng giữa chừng: đủ DON_DEP.json, KET_QUA.json, manifest khớp; CHƯA HOÀN THÀNH, KHÔNG ĐẠT; có lý do dừng và số việc đã làm; không có quyền chụp | ĐẠT | ĐẠT |
| S3-27 | S3-27 Dừng sau khi đã thay model: số liệu trong file và hộp thoại đúng số thật | ĐẠT | ĐẠT |
| S3-28 | S3-28 Dừng lệnh 1 khi nó chạy kèm lệnh chụp: không chụp, không tạo lượt | ĐẠT | ĐẠT |
| S3-17 | S3-17 Lệnh 1 chạy kèm lệnh chụp mà dọn chưa sạch: không chụp, không tạo lượt | ĐẠT | ĐẠT |
| S3-18 | S3-18 Không đóng được model thử: không thử xóa tệp đang mở, nêu lý do, ba nơi khớp | ĐẠT | ĐẠT |
| S3-19 | S3-19 Mọi DON_DEP.json và KET_QUA.json: không có thư mục tạm hay thư mục trên máy | ĐẠT | ĐẠT |
| S3-20 | S3-20 BAK-03 đứt mà còn tệp tạm: nêu ở file và hộp thoại | ĐẠT | ĐẠT |
| S3-29 | S3-29 Đối chứng, mọi bước ghi được: ĐẠT ở cả bốn nơi, manifest đủ mọi file và khớp | ĐẠT | ĐẠT |
| S3-22 | S3-22 Đo đạt, không ghi được SHA256SUMS.txt: KET_QUA.json trên đĩa, bộ nhớ, hộp thoại đều KHÔNG ĐẠT, nêu đúng manifest | ĐẠT | ĐẠT |
| S3-30 | S3-30 Manifest ghi được một phần rồi lỗi: phần dở để nguyên, KET_QUA.json KHÔNG ĐẠT và nói không dùng manifest | ĐẠT | ĐẠT |
| S3-31 | S3-31 Manifest ghi không báo lỗi nhưng nội dung trên đĩa sai: đọc lại phát hiện, KHÔNG ĐẠT | ĐẠT | ĐẠT |
| S3-32 | S3-32 Không ghi được KET_QUA.json ngay từ đầu, cả lần ghi lại: không có file, KHÔNG ĐẠT, nêu đúng KET_QUA | ĐẠT | ĐẠT |
| S3-33 | S3-33 KET_QUA.json ghi dở rồi lỗi, lần sau ghi được: phần dở đổi tên giữ nguyên, KET_QUA.json mới ghi KHÔNG ĐẠT | ĐẠT | ĐẠT |
| S3-34 | S3-34 KET_QUA.json đã đủ từng byte nhưng lệnh ghi báo lỗi: đọc lại thấy đúng, coi là đã chốt, bốn nơi cùng ĐẠT | ĐẠT | ĐẠT |
| S3-35 | S3-35 Cả hai file đều không ghi được: hộp thoại nêu riêng từng lỗi | ĐẠT | ĐẠT |
| S3-36 | S3-36 Đã có sẵn SHA256SUMS.txt: không ghi đè, KHÔNG ĐẠT | ĐẠT | ĐẠT |
| S3-37 | S3-37 Đã có sẵn KET_QUA.json: để nguyên, không ghi đè, không đổi tên, KHÔNG ĐẠT, nói không dùng file đó | ĐẠT | ĐẠT |
| S3-38 | S3-38 Chạy thêm hai lần, một đạt một lỗi: không file bằng chứng cũ nào bị đổi | ĐẠT | ĐẠT |
| S3-39 | S3-39 Lúc đang dọn dẹp, trước khi chốt: chưa được coi là đã đạt | ĐẠT | ĐẠT |
| S3-23 | S3-23 Không stat được thư mục tạm lúc dọn: KHÔNG XÁC ĐỊNH, KHÔNG ĐẠT, không coi là sạch, để nguyên | ĐẠT | ĐẠT |
| S3-24 | S3-24 Không liệt kê được thư mục tạm lúc dọn: KHÔNG XÁC ĐỊNH, KHÔNG ĐẠT, không coi là sạch, để nguyên | ĐẠT | ĐẠT |
| S3-40 | S3-40 Không liệt kê được thư mục tạm từ đầu: dừng ngay ở phép kiểm đầu tiên: KHÔNG XÁC ĐỊNH, KHÔNG ĐẠT, không coi là sạch, để nguyên | ĐẠT | ĐẠT |
| S3-41 | S3-41 Một tệp tạm không xác minh được: KHÔNG XÁC ĐỊNH, KHÔNG ĐẠT, không coi là sạch, để nguyên | ĐẠT | ĐẠT |
| S3-42 | S3-42 Chỉ không xác minh được trong chốc lát sau khi xóa: hỏi lại, kết luận theo lần xác minh được | ĐẠT | ĐẠT |
| S3-21 | S3-21 Chưa từng chạy tới bước dọn thư mục tạm: KHÔNG XÁC ĐỊNH, không đạt | ĐẠT | ĐẠT |
| S4-01 | S4-01 Mọi tệp đúng SHA256: đạt | ĐẠT | ĐẠT |
| S4-02 | S4-02 Xóa tệp sau khi ghi SHA256: báo không tồn tại | ĐẠT | ĐẠT |
| S4-03 | S4-03 Đổi nội dung, giữ tên: báo SHA256 đã đổi | ĐẠT | ĐẠT |
| S4-04 | S4-04 Tệp còn nhưng không đọc được: báo đúng, kèm loại lỗi, không nói là mất hay đổi | ĐẠT | ĐẠT |
| S4-05 | S4-05 Lỗi đọc giữa chừng (IOError): cũng là không đọc được | ĐẠT | ĐẠT |
| S4-06 | S4-06 Tệp mất đúng lúc đang đọc: báo không tồn tại | ĐẠT | ĐẠT |
| S4-07 | S4-07 Nhiều tệp, mỗi tệp một tình trạng: nêu riêng từng tệp, không nêu tệp còn tốt | ĐẠT | ĐẠT |
| S4-11 | S4-11 Không xác minh được tệp còn hay mất do quyền truy cập: báo đúng loại, không nói là mất; không xóa | ĐẠT | ĐẠT |
| S4-13 | S4-13 Tệp còn, đọc được nội dung nhưng không đọc được metadata: không kết luận là mất, không xóa | ĐẠT | ĐẠT |
| S4-14 | S4-14 Vừa mất tệp, vừa không xác minh được, vừa không liệt kê được thư mục: nêu đủ cả ba | ĐẠT | ĐẠT |
| S4-15 | S4-15 Không xác minh được tệp đã có sẵn hay chưa: từ chối ghi sổ, nên về sau không thể xóa nhầm | ĐẠT | ĐẠT |
| S4-12 | S4-12 (Errno::EACCES) Dir.rmdir thất bại: KHÔNG XÁC ĐỊNH, không coi là đã xóa | ĐẠT | ĐẠT |
| S4-12 | S4-12 (Errno::EIO) Dir.rmdir thất bại: KHÔNG XÁC ĐỊNH, không coi là đã xóa | ĐẠT | ĐẠT |
| S4-12 | S4-12 (lstat đọc được) Dir.rmdir thất bại: CÒN FILE CHƯA DỌN, không coi là đã xóa | ĐẠT | ĐẠT |
| S4-16 | S4-16 Đối chứng: thư mục chắc chắn không còn (ENOENT) thì mới là sạch | ĐẠT | ĐẠT |
| S4-08 | S4-08 Tệp lạ vẫn bị báo như cũ | ĐẠT | ĐẠT |
| S4-09 | S4-09 P bị đổi nội dung giữa lệnh 1: dừng, L2, thông báo đúng loại | ĐẠT | ĐẠT |
| S4-10 | S4-10 P bị mất giữa lệnh 1: dừng, L2, thông báo đúng loại | ĐẠT | ĐẠT |
| S5-01 | S5-01 save, save_copy, open_file: model.path trả dấu \, không trả lại chuỗi đưa vào; sau close là chuỗi rỗng | ĐẠT | ĐẠT |
| S5-02 | S5-02 Cùng tệp, khác cách viết: chuẩn hóa ra bằng nhau; hai tệp khác nhau thì không | ĐẠT | ĐẠT |
| S5-03 | S5-03 Trọn lệnh 1 và hai ca chụp: mọi model.path mà công cụ đọc được đều là dấu \, không có dấu / | ĐẠT | ĐẠT |
| S5-04 | S5-04 Nhật ký vẫn ghi đường dẫn rút gọn, không lộ thư mục máy | ĐẠT | ĐẠT |
| S5-05 | S5-05 Quy tắc nằm trong lớp Model của bộ giả lập, không có cờ tắt, nên áp cho mọi bài | ĐẠT | ĐẠT |
| S6-01 | S6-01 save_copy khi model chưa lưu: báo lỗi | ĐẠT | ĐẠT |
| S6-02 | S6-02 save: trả true, modified? false, sinh .skb 0 byte, mốc giữ nguyên, không sự kiện | ĐẠT | ĐẠT |
| S6-03 | S6-03 save_copy khi chưa sửa: trả true, đường dẫn không đổi, không thêm GSU, không sinh .skb | ĐẠT | ĐẠT |
| S6-04 | S6-04 save_copy khi đang sửa: trả true, vẫn modified?, có GSU đủ hai khóa, mốc giữ nguyên | ĐẠT | ĐẠT |
| S6-05 | S6-05 close(true): trả nil, đúng một sự kiện "tạo mới" tới trước khi lệnh trả về, model mới trống, đường dẫn rỗng, chưa sửa | ĐẠT | ĐẠT |
| S6-06 | S6-06 Đối tượng Model không đổi khi thay model (object_id, equal?), cả ba mốc cũ đều hết khớp | ĐẠT | ĐẠT |
| S6-07 | S6-07 Tệp được nhả ngay khi close trả về: xóa được liền | ĐẠT | ĐẠT |
| S6-08 | S6-08 open_file: trả 0, đúng một sự kiện "mở file", đường dẫn dấu \, chưa sửa, không sinh .skb | ĐẠT | ĐẠT |
| S6-09 | S6-09 Tệp của model đang mở: không xóa được (Errno::EACCES) | ĐẠT | ĐẠT |
| S6-10 | S6-10 Kernel#puts dùng được trong khi $stdout.puts thì không | ĐẠT | ĐẠT |
| S6-11 | S6-11 Phiên bản SketchUp và Ruby của bộ giả lập đúng bản đã đo | ĐẠT | ĐẠT |
| CUỐI-7 | CUỐI-7 Không lần nào thử xóa file của model đang mở | ĐẠT | ĐẠT |

## kiem8.rb, bài C1 đến C10 của 1.4.2

Thường 144/144. META 144/144.

| ID | Bài | Thường | META |
|---|---|---|---|
| C1-01 | C1-01 Trọn lệnh 2 từ bảng lệnh, phiên chưa đo môi trường: ĐẠT ở file, hộp thoại, cách đọc của công cụ và người đọc độc lập | ĐẠT | ĐẠT |
| C1-02 | C1-02 [048] Thứ tự: CHUP_THU, ba file báo cáo, bảng SHA256, bản nháp, rồi đổi tên thành KET_QUA_LENH_2.json; không còn bản nháp | ĐẠT | ĐẠT |
| C1-03 | C1-03 Lúc ghi bảng SHA256, trên đĩa chưa có file kết luận; bảng đã có mã của nó và khớp | ĐẠT | ĐẠT |
| C1-04 | C1-04 Bảng gồm đúng mọi file của lượt, trừ nhật ký chung và chính nó; không trùng dòng, đều khớp | ĐẠT | ĐẠT |
| C1-05 | C1-05 trang_thai và dat là hai khóa cuối | ĐẠT | ĐẠT |
| C1-06 | C1-06 CHUP_THU ghi rõ là số đo, không phải kết luận, và chỉ sang file kết luận | ĐẠT | ĐẠT |
| C1-07 | C1-07 Báo cáo viết trước khi chốt: ghi CHƯA CHỐT, có số đo, chỉ sang file kết luận, không ghi đạt | ĐẠT | ĐẠT |
| C1-08 | C1-08 [048] Dòng báo cáo lập sau khi chốt lấy từ file có thẩm quyền: đạt | ĐẠT | ĐẠT |
| C1-09 | C1-09 Tạo được bản công khai: có file kết luận, không có bảng SHA256, không mã SHA256, không đường dẫn máy | ĐẠT | ĐẠT |
| C1-10 | C1-10 Bản sao nguyên vẹn của lượt ở nơi khác: vẫn đọc là đạt | ĐẠT | ĐẠT |
| C1-11 | C1-11 Lệnh 2 lần nữa trong cùng phiên: dùng lại kết quả môi trường, thư mục mới, lượt cũ không đổi | ĐẠT | ĐẠT |
| C1-12 | C1-12 Lượt không phải lệnh 2: không có file kết luận, báo cáo không có dòng lệnh 2, bảng SHA256 vẫn được ghi như trước | ĐẠT | ĐẠT |
| C2-01 | C2-01 Đối chứng: chốt trên bản chép, không gài lỗi: ĐẠT | ĐẠT | ĐẠT |
| C2-02 | C2-02 Không ghi được bảng SHA256: KHÔNG ĐẠT, nêu đúng file, ghi rõ không có bảng | ĐẠT | ĐẠT |
| C2-03 | C2-03 Bảng SHA256 lần nào cũng ghi dở: để nguyên phần dở, KHÔNG ĐẠT, không kèm bảng | ĐẠT | ĐẠT |
| C2-18 | C2-18 [048] Bảng SHA256 chỉ ghi dở lần đầu: vẫn KHÔNG ĐẠT, kèm bảng mới hợp lệ có cả phần dở | ĐẠT | ĐẠT |
| C2-04 | C2-04 Bảng SHA256 ghi không báo lỗi nhưng sai trên đĩa: đọc lại thấy, KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C2-05 | C2-05 [048] Không ghi được bản nháp kết luận, cả ba đợt: không có file kết luận, hộp thoại nói CHƯA CHỐT, không nói là đã ghi KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C2-06 | C2-06 [048] Bản nháp ghi dở một lần: phần dở để nguyên tên nháp, chốt KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C2-07 | C2-07 [048] Bản nháp lần nào cũng ghi dở: không có file kết luận, CHƯA CHỐT | ĐẠT | ĐẠT |
| C2-08 | C2-08 [048] Lệnh đổi tên báo lỗi nhưng file kết luận đã đúng từng byte: hỏi đĩa, ĐẠT, nhật ký không ghi là chốt hỏng | ĐẠT | ĐẠT |
| C2-09 | C2-09 Đã có sẵn file kết luận: để nguyên từng byte, KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C2-10 | C2-10 File có sẵn tự ghi là ĐẠT: để nguyên, không đọc thành đạt, có file thu hồi | ĐẠT | ĐẠT |
| C2-11 | C2-11 [048] Đã có bản nháp cũ: không ghi đè, dùng tên khác, bản cũ nằm trong bảng | ĐẠT | ĐẠT |
| C2-12 | C2-12 Không ghi được số đo CHUP_THU: KHÔNG ĐẠT, vẫn có kết luận và hộp thoại | ĐẠT | ĐẠT |
| C2-13 | C2-13 Không ghi được báo cáo: KHÔNG ĐẠT, vẫn có kết luận và hộp thoại | ĐẠT | ĐẠT |
| C2-14 | C2-14 [048] Đĩa đầy từ đầu: không có file kết luận, hộp thoại CHƯA CHỐT và nêu từng lỗi | ĐẠT | ĐẠT |
| C2-15 | C2-15 [048] Bản nháp ghi không báo lỗi nhưng sai trên đĩa: không được đổi tên thành kết luận | ĐẠT | ĐẠT |
| C2-16 | C2-16 Không ghi được dòng nhật ký sau khi chốt: kết luận và hộp thoại không đổi | ĐẠT | ĐẠT |
| C2-17 | C2-17 Hộp thoại hỏng sau khi chốt: kết luận trên đĩa không đổi, câu kết luận ra Console | ĐẠT | ĐẠT |
| C3-01 | C3-01 SKP bị đổi sau khi chụp, trước khi chốt: khác hồ sơ, KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C3-02 | C3-02 SKP bị mất trước khi chốt: KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C3-03 | C3-03 Không xác minh được một SKP: KHÔNG ĐẠT, không nói là mất | ĐẠT | ĐẠT |
| C3-04 | C3-04 Một SKP không đọc được để tính SHA256: KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C3-05 | C3-05 SKP bị đổi ngay sau khi ghi bảng SHA256: phát hiện trước khi ghi file kết luận | ĐẠT | ĐẠT |
| C3-06 | C3-06 [048] SKP bị đổi ngay sau điểm chốt: đọc lại thấy, thu hồi, file kết luận không bị sửa | ĐẠT | ĐẠT |
| C3-07 | C3-07 [048] File lạ xuất hiện ngay sau điểm chốt: thu hồi, nêu tên file; xóa file lạ đi cũng không đọc lại thành đạt | ĐẠT | ĐẠT |
| C3-08 | C3-08 [048] Không liệt kê được thư mục khi đọc lại sau điểm chốt: thu hồi, KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C3-09 | C3-09 Hồ sơ một ca không đọc được: không lập được số liệu, vẫn có kết luận KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C3-10 | C3-10 Đã chốt, rồi SKP bị đổi: không còn đọc là đạt | ĐẠT | ĐẠT |
| C3-11 | C3-11 Đã chốt, rồi file kết luận bị sửa một chữ: không còn đọc là đạt | ĐẠT | ĐẠT |
| C3-12 | C3-12 Đã chốt, rồi mất bảng SHA256: không còn đọc là đạt | ĐẠT | ĐẠT |
| C3-13 | C3-13 Đã chốt, rồi mất file kết luận: không còn đọc là đạt | ĐẠT | ĐẠT |
| C3-14 | C3-14 Bảng SHA256 không có dòng của file kết luận: không còn đọc là đạt | ĐẠT | ĐẠT |
| C3-15 | C3-15 Bảng SHA256 có hai dòng của file kết luận: không còn đọc là đạt | ĐẠT | ĐẠT |
| C3-16 | C3-16 File kết luận của lượt khác, mã đã được làm cho khớp: không còn đọc là đạt | ĐẠT | ĐẠT |
| C3-17 | C3-17 dat true nhưng trang_thai không phải ĐẠT, mã đã khớp: không còn đọc là đạt | ĐẠT | ĐẠT |
| C3-18 | C3-18 dat là chuỗi "true", mã đã khớp: không còn đọc là đạt | ĐẠT | ĐẠT |
| C3-19 | C3-19 Tên bảng SHA256 trỏ ra ngoài lượt: không còn đọc là đạt | ĐẠT | ĐẠT |
| C3-20 | C3-20 Không xác minh được file kết luận còn hay mất: không đạt, không gọi là chưa chốt | ĐẠT | ĐẠT |
| C4-01 | C4-01 Người dùng dừng sau ca đầu: CHƯA HOÀN THÀNH, KHÔNG ĐẠT, có số liệu tiến độ, bảng SHA256 khớp | ĐẠT | ĐẠT |
| C4-02 | C4-02 Chạy nốt lượt đó bằng lệnh 4, đủ năm ca đạt: file kết luận của lệnh 2 giữ nguyên từng byte, vẫn KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C4-03 | C4-03 Lượt đứt giữa chừng: có file kết luận KHÔNG ĐẠT, có DUT trong bảng SHA256, hộp thoại nêu lỗi | ĐẠT | ĐẠT |
| C4-04 | C4-04 Bị ngắt (Interrupt) khi đang chạy: ghi CHƯA HOÀN THÀNH, KHÔNG ĐẠT, bảng khớp, Interrupt được ném lại, không hiện hộp thoại | ĐẠT | ĐẠT |
| C4-05 | C4-05 Bị ngắt khi đang viết báo cáo: ghi CHƯA HOÀN THÀNH, ném lại | ĐẠT | ĐẠT |
| C4-06 | C4-06 Bị ngắt ngay sau khi ghi bảng SHA256, trước file kết luận: không có file ĐẠT, ném lại | ĐẠT | ĐẠT |
| C4-07 | C4-07 [048] Bị ngắt ngay sau khi đổi tên xong: đã qua điểm chốt nên giữ ĐẠT, không sửa gì, ném lại | ĐẠT | ĐẠT |
| C4-08 | C4-08 Bị ngắt ở hộp thoại, sau khi đã xác minh xong: kết luận đã chốt không đổi, ném lại | ĐẠT | ĐẠT |
| C4-09 | C4-09 Dọn dẹp chưa sạch: KHÔNG ĐẠT, nêu ở file và hộp thoại | ĐẠT | ĐẠT |
| C4-10 | C4-10 Lượt không có kết quả kiểm môi trường đạt: KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C4-11 | C4-11 Kiểm môi trường không đạt: lệnh 2 không tạo lượt, không có kết luận nào | ĐẠT | ĐẠT |
| C4-12 | C4-12 Lượt đứt mà không ghi được cả DUT: không có file kết luận, đọc là chưa chốt, hộp thoại báo lỗi và chưa hoàn thành | ĐẠT | ĐẠT |
| C5-01 | C5-01 So với 1.4.1: chỉ thêm chot_lenh_2.rb, chỉ sửa bao_cao, dieu_phoi, moi_truong; mã lệnh 1 giống hệt từng byte | ĐẠT | ĐẠT |
| C5-02 | C5-02 moi_truong.rb chỉ đổi số phiên bản | ĐẠT | ĐẠT |
| C5-03 | C5-03 goc/ giống hệt 1.4.1 | ĐẠT | ĐẠT |
| C5-04 | C5-04 chot_lenh_2.rb không gọi API của SketchUp, không xóa file nào; chỉ đổi tên đúng một chỗ, sang file kết luận | ĐẠT | ĐẠT |
| C6-01 | C6-01 Lượt vừa chốt: công cụ và người đọc độc lập đều đọc là đạt | ĐẠT | ĐẠT |
| C6-02 | C6-02 Thêm một file ở gốc sau khi chốt: KHÔNG HỢP LỆ, nêu tên file, người đọc độc lập cũng không nhận; bỏ file đó đi thì thư mục lại đúng bảng nên đọc lại là đạt | ĐẠT | ĐẠT |
| C6-03 | C6-03 Thêm một file .txt sau khi chốt: KHÔNG HỢP LỆ, nêu tên file, người đọc độc lập cũng không nhận; bỏ file đó đi thì thư mục lại đúng bảng nên đọc lại là đạt | ĐẠT | ĐẠT |
| C6-04 | C6-04 Thêm một file .json sau khi chốt: KHÔNG HỢP LỆ, nêu tên file, người đọc độc lập cũng không nhận; bỏ file đó đi thì thư mục lại đúng bảng nên đọc lại là đạt | ĐẠT | ĐẠT |
| C6-05 | C6-05 Thêm một file trong thư mục con sau khi chốt: KHÔNG HỢP LỆ, nêu tên file, người đọc độc lập cũng không nhận; bỏ file đó đi thì thư mục lại đúng bảng nên đọc lại là đạt | ĐẠT | ĐẠT |
| C6-06 | C6-06 Thêm một file ẩn sau khi chốt: KHÔNG HỢP LỆ, nêu tên file, người đọc độc lập cũng không nhận; bỏ file đó đi thì thư mục lại đúng bảng nên đọc lại là đạt | ĐẠT | ĐẠT |
| C6-07 | C6-07 Thêm một file ở thư mục con mới, ba cấp sau khi chốt: KHÔNG HỢP LỆ, nêu tên file, người đọc độc lập cũng không nhận; bỏ file đó đi thì thư mục lại đúng bảng nên đọc lại là đạt | ĐẠT | ĐẠT |
| C6-08 | C6-08 Thêm một bảng SHA256 khác sau khi chốt: KHÔNG HỢP LỆ, nêu tên file, người đọc độc lập cũng không nhận; bỏ file đó đi thì thư mục lại đúng bảng nên đọc lại là đạt | ĐẠT | ĐẠT |
| C6-09 | C6-09 Thêm nhat_ky.log nhưng ở thư mục con sau khi chốt: KHÔNG HỢP LỆ, nêu tên file, người đọc độc lập cũng không nhận; bỏ file đó đi thì thư mục lại đúng bảng nên đọc lại là đạt | ĐẠT | ĐẠT |
| C6-10 | C6-10 Thêm một bản nháp kết luận sau khi chốt: KHÔNG HỢP LỆ, nêu tên file, người đọc độc lập cũng không nhận; bỏ file đó đi thì thư mục lại đúng bảng nên đọc lại là đạt | ĐẠT | ĐẠT |
| C6-11 | C6-11 Có thứ không phải file thường (liên kết): không nhận | ĐẠT | ĐẠT |
| C6-12 | C6-12 Nhật ký chung được ghi thêm, đúng ngoại lệ đã quy định: vẫn đạt | ĐẠT | ĐẠT |
| C6-13 | C6-13 Thư mục con rỗng không phải bằng chứng: không làm đổi kết luận, đúng chính sách | ĐẠT | ĐẠT |
| C6-14 | C6-14 Không liệt kê được một thư mục con: không đạt, nêu loại lỗi | ĐẠT | ĐẠT |
| C6-15 | C6-15 Không đọc được loại của một file: không đạt | ĐẠT | ĐẠT |
| C6-16 | C6-16 Lập bảng và đọc dùng cùng một cách liệt kê: danh_sach của thư mục đúng bằng bảng cộng hai ngoại lệ | ĐẠT | ĐẠT |
| C6-17 | C6-17 Mã nguồn: chot_lenh_2.rb không còn cách liệt kê thứ hai | ĐẠT | ĐẠT |
| C6-18 | C6-18 Lệnh 4 (chạy tiếp) trên lượt lệnh 2 đã chốt ĐẠT: từ chối, không hỏi model, không file nào đổi, kết luận còn hiệu lực | ĐẠT | ĐẠT |
| C6-19 | C6-19 Lệnh 5 (BAK-01, BAK-02) trên lượt lệnh 2 đã chốt ĐẠT: từ chối, không hỏi model, không file nào đổi, kết luận còn hiệu lực | ĐẠT | ĐẠT |
| C6-20 | C6-20 Lệnh 6 (BAK-03) trên lượt lệnh 2 đã chốt ĐẠT: từ chối, không hỏi model, không file nào đổi, kết luận còn hiệu lực | ĐẠT | ĐẠT |
| C6-21 | C6-21 Báo cáo đọc lượt có file lạ: ghi KHÔNG ĐẠT, nêu file | ĐẠT | ĐẠT |
| C7-01 | C7-01 Chốt bình thường: đúng một lần đổi tên, từ bản nháp sang file kết luận | ĐẠT | ĐẠT |
| C7-02 | C7-02 Ngay trước điểm chốt: chưa có file kết luận, mọi phép kiểm thư mục đã xong và khớp | ĐẠT | ĐẠT |
| C7-03 | C7-03 Đổi tên lỗi nhất thời hai lần, như Windows đang giữ file: thử lại, ĐẠT | ĐẠT | ĐẠT |
| C7-04 | C7-04 Đổi tên lỗi suốt đợt đầu: trên đĩa chưa có gì phải hạ, chốt KHÔNG ĐẠT ở đợt sau | ĐẠT | ĐẠT |
| C7-05 | C7-05 Đổi tên lỗi mãi: CHƯA CHỐT ở cả ba nơi, không tuyên bố đã ghi KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C7-06 | C7-06 ĐẠT đã ghi, SKP bị đổi, từ đó mọi lần đổi tên và ghi file đều hỏng: ba nơi cùng nói không đạt | ĐẠT | ĐẠT |
| C7-07 | C7-07 Như trên, lỗi là file lạ: ba nơi cùng nói không đạt | ĐẠT | ĐẠT |
| C7-08 | C7-08 Như trên, lỗi là mất SKP: ba nơi cùng nói không đạt | ĐẠT | ĐẠT |
| C7-09 | C7-09 ĐẠT đã ghi, sau đó công cụ không đọc lại được và cũng không ghi được gì: hộp thoại nói KHÔNG XÁC MINH ĐƯỢC, không nói ĐẠT, cũng không tuyên bố là KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C7-10 | C7-10 Đọc lại lỗi nhất thời hai lần: hỏi lại, ĐẠT, không thu hồi | ĐẠT | ĐẠT |
| C7-11 | C7-11 Không đọc lại được bản nháp: không đổi tên, CHƯA CHỐT | ĐẠT | ĐẠT |
| C7-12 | C7-12 Bị ngắt TRƯỚC điểm chốt (sau khi ghi bản nháp): chốt CHƯA HOÀN THÀNH, ném lại | ĐẠT | ĐẠT |
| C7-13 | C7-13 Bị ngắt NGAY TẠI điểm chốt, chưa đổi tên: chốt CHƯA HOÀN THÀNH, ném lại | ĐẠT | ĐẠT |
| C7-14 | C7-14 Bị ngắt NGAY TẠI điểm chốt, đã đổi tên xong: giữ ĐẠT, ném lại | ĐẠT | ĐẠT |
| C7-15 | C7-15 Bị ngắt SAU điểm chốt, đang đọc lại: giữ ĐẠT, ném lại | ĐẠT | ĐẠT |
| C7-16 | C7-16 Bị ngắt trước điểm chốt và không ghi được gì nữa: CHƯA CHỐT, ném lại | ĐẠT | ĐẠT |
| C7-17 | C7-17 Trọn lệnh 2, bị ngắt ở hộp thoại cuối: không ghi DUT vào lượt đã chốt, chỉ thêm dòng ở nhật ký chung, kết luận vẫn đạt, ném lại | ĐẠT | ĐẠT |
| C7-18 | C7-18 Trọn lệnh 2, bị ngắt khi đang ghi bảng SHA256: CHƯA HOÀN THÀNH, không đạt, có DUT, ném lại | ĐẠT | ĐẠT |
| C7-19 | C7-19 File kết luận bị sửa thành false sau khi chốt: đọc là không đạt | ĐẠT | ĐẠT |
| C7-20 | C7-20 [050] Console hỏng khi lập kết luận: KHÔNG ĐẠT, có loại lỗi và số lần | ĐẠT | ĐẠT |
| C7-21 | C7-21 Mọi tình huống chốt đã thử trong lần chạy này: không có trường hợp nào người đọc độc lập ra đạt mà công cụ không ra đạt, hoặc ngược lại | ĐẠT | ĐẠT |
| C7-23 | C7-23 File kết luận lạ xuất hiện sau khi đã xác minh thư mục, ngay trước lúc đổi tên: không đè, không đổi tên, KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C7-22 | C7-22 File.rename đè được file có sẵn, nên phải kiểm trước khi đổi tên; C7-23 chứng minh có kiểm | ĐẠT | ĐẠT |
| C8-00 | C8-00 chay.rb nạp được module chot_lenh_2 | ĐẠT | ĐẠT |
| C8-01 | C8-01 Nạp chay.rb thêm hai lần: mỗi module đúng một lần, không có cảnh báo định nghĩa lại hằng | ĐẠT | ĐẠT |
| C8-02 | C8-02 Danh sách nạp trong chay.rb đúng bằng các file trong ma/, không trùng; chot_lenh_2 đứng sau bao_cao, trước dieu_phoi | ĐẠT | ĐẠT |
| C8-03 | C8-03 chay.rb so với 1.4.1: chỉ hai dòng chú thích đổi số phiên bản, và thêm đúng một tên module | ĐẠT | ĐẠT |
| C8-04 | C8-04 Thiếu file chot_lenh_2.rb: báo LoadError, không có bảng lệnh nào, nên không lệnh nào chạy được khi thiếu module; đặt lại file đúng rồi nạp lại thì đủ, không nạp trùng | ĐẠT | ĐẠT |
| C8-05 | C8-05 chot_lenh_2.rb hỏng cú pháp: báo SyntaxError, không có bảng lệnh nào, nên không lệnh nào chạy được khi thiếu module; đặt lại file đúng rồi nạp lại thì đủ, không nạp trùng | ĐẠT | ĐẠT |
| C8-06 | C8-06 chot_lenh_2.rb ném lỗi khi nạp: báo RuntimeError, không có bảng lệnh nào, nên không lệnh nào chạy được khi thiếu module; đặt lại file đúng rồi nạp lại thì đủ, không nạp trùng | ĐẠT | ĐẠT |
| C8-07 | C8-07 Lệnh 1 không đổi: 80/80, 36/36, 252 lệnh API, thư mục bằng chứng không có file nào của lệnh 2 | ĐẠT | ĐẠT |
| C9-01 | C9-01 Chưa có kết quả môi trường: lệnh 2 tự đo trước khi chụp, kết luận mang đúng thư mục đo đó | ĐẠT | ĐẠT |
| C9-02 | C9-02 Cùng tiến trình, kết quả còn hợp lệ: dùng lại, không đo thêm | ĐẠT | ĐẠT |
| C9-03 | C9-03 Kết quả của tiến trình SketchUp khác: không dùng, đo lại | ĐẠT | ĐẠT |
| C9-04 | C9-04 Kết quả cũ là không đạt: không dùng, đo lại | ĐẠT | ĐẠT |
| C9-05 | C9-05 Đo lại mà không đạt: không tạo lượt, không có kết luận lệnh 2 | ĐẠT | ĐẠT |
| C10-01 | C10-01 Console bình thường: ghi thử trước ca đầu, sau cả bảy nhịp và khi lập kết luận; ĐẠT, loi_console là null | ĐẠT | ĐẠT |
| C10-02 | C10-02 Console hỏng TRƯỚC khi chạy năm ca: dừng ngay, không chụp ca nào, KHÔNG ĐẠT, có DUT, model đã nhả | ĐẠT | ĐẠT |
| C10-03 | C10-03 Console hỏng lúc chính lệnh 2 đang đo môi trường, sau đó ghi lại được: vẫn dừng trước ca đầu, KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C10-04 | C10-04 Lỗi Console còn lại từ một phiên lệnh 1 trước, kết quả môi trường dùng lại: không tính cho lệnh 2, ĐẠT | ĐẠT | ĐẠT |
| C10-05 | C10-05 Console hỏng một lần TRONG ca thứ hai rồi ghi lại được: dừng sau ca đó, ba ca sau không chụp, KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C10-06 | C10-06 Console hỏng ở SIG-02, đủ năm ca đã đạt: KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C10-07 | C10-07 Console hỏng ở nhịp cuối, mọi phép đo đều đạt: KHÔNG ĐẠT chỉ vì Console | ĐẠT | ĐẠT |
| C10-08 | C10-08 Console hỏng KHI LẬP KẾT LUẬN: số đo, bảng và file kết luận vẫn được ghi, KHÔNG ĐẠT; CHUP_THU cũng không ghi đạt | ĐẠT | ĐẠT |
| C10-09 | C10-09 Console hỏng NGAY TRƯỚC điểm chốt, sau mọi phép kiểm khác: không đổi tên bản nháp ĐẠT, chốt KHÔNG ĐẠT ở đợt sau | ĐẠT | ĐẠT |
| C10-10 | C10-10 Console hỏng và không ghi được bảng SHA256: KHÔNG ĐẠT, nêu cả hai, lý do Console chỉ một lần | ĐẠT | ĐẠT |
| C10-11 | C10-11 Console hỏng và không ghi được kết luận nào: CHƯA CHỐT | ĐẠT | ĐẠT |
| C10-12 | C10-12 Sau điểm chốt, không ghi được nhật ký, Console còn tốt: kết luận không đổi, hộp thoại nói rõ | ĐẠT | ĐẠT |
| C10-13 | C10-13 Sau điểm chốt, GHI NHẬT KÝ hỏng và Console cũng hỏng: kết luận không đổi, hộp thoại nêu cả hai | ĐẠT | ĐẠT |
| C10-14 | C10-14 Hộp thoại cuối hỏng, Console còn tốt: câu kết luận ra Console, nhật ký ghi rõ, kết luận không đổi | ĐẠT | ĐẠT |
| C10-15 | C10-15 XUẤT THÔNG BÁO hỏng và Console cũng hỏng: nhật ký ghi cả hai, kết luận không đổi, không ném lỗi | ĐẠT | ĐẠT |
| C10-16 | C10-16 Cả nhật ký, hộp thoại và Console đều hỏng sau điểm chốt: không ném lỗi, kết luận trên đĩa không đổi | ĐẠT | ĐẠT |
| C10-17 | C10-17 Lượt đứt vì lỗi khác trong khi Console cũng hỏng: nêu lỗi gốc trước, lỗi Console sau | ĐẠT | ĐẠT |
| C10-18 | C10-18 Bị ngắt đúng lúc đang ghi Console trước điểm chốt: CHƯA HOÀN THÀNH, ném lại | ĐẠT | ĐẠT |
| C10-19 | C10-19 Phiên kế tiếp sau một phiên hỏng Console, Console đã bình thường: ĐẠT; lượt hỏng trước vẫn KHÔNG ĐẠT | ĐẠT | ĐẠT |
| C10-20 | C10-20 Lượt không phải lệnh 2: không ghi thử Console, chạy như trước | ĐẠT | ĐẠT |
| C10-21 | C10-21 Danh sách nơi gọi Console đúng như bảng trong thiết kế | ĐẠT | ĐẠT |
