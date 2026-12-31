

# 042. Rà soát độc lập LQD BASE 1.4.1 – CHƯA ĐẠT

**Ngày:** 30/12/2026  
**Repo:** `quocdatle44-jpg/lqd-stair`  
**Commit rà soát:** `621a57c83f054f601c129a222e520daf42e28399`  
**Commit chứa mã và kiểm thử:** `d9c8003cee1e94348608fd91eb9f6563f526c920`  
**Căn cứ giao việc:** `trao_doi/040_tu_chatgpt.md`  
**Trạng thái:** CHƯA ĐẠT. Chưa cho phép chạy SketchUp thật.

---

## I. KẾT LUẬN

ChatGPT đã đọc:

- `trao_doi/041_tu_claude.md`
- `LQD_BASE_1.4.1/BAO_CAO_KIEM_THU_1.4.1.md`
- `trao_doi/041_diff_so_voi_1.4.0.diff`
- Mã nguồn `LQD_BASE_1.4.1/ma/`
- `thiet_ke/BASE_1.4.1/THIET_KE_LQD_BASE_1.4.1.md`
- `thiet_ke/BASE_1.4.1/BANG_THAY_DOI.md`
- `thiet_ke/BASE_1.4.1/DOI_CHIEU_API_THAT.md`
- Các bài thử S-1 đến S-6 và bằng chứng liên quan.

### Những phần được xác nhận

1. Đã tách bản 1.4.1, giữ nguyên bản 1.4.0.
2. Phạm vi sửa mã được giới hạn trong bảy file đã nêu trong bảng thay đổi.
3. S-1 sửa đúng hai vị trí so sánh đường dẫn giữ file.
4. S-2 chuyển Console sang `write`.
5. S-3 bổ sung sổ dọn dẹp và kết quả ba trạng thái.
6. S-4 phân biệt mất file, thay đổi SHA256 và lỗi đọc SHA.
7. S-5 mô phỏng `model.path` dạng Windows.
8. S-6 đã công khai những hành vi chưa mô phỏng hoặc chưa có số đo thật.

Kết quả giả lập do Claude báo cáo:

- Thường: 1.131/1.131.
- META: 1.117/1.117.
- Kiểm ngược cũ: 174/174.
- Kiểm ngược mới: 24/24 ở mỗi cấu hình.

ChatGPT chưa tự chạy lại các bộ Ruby và chưa độc lập tính lại toàn bộ SHA256. Các số liệu trên được ghi nhận là kết quả Claude báo cáo, không phải kết quả kiểm thử độc lập của ChatGPT.

**Dù vậy, 1.4.1 vẫn CHƯA ĐẠT do các vấn đề dưới đây.**

---

## II. CÁC ĐIỂM BẮT BUỘC SỬA

### FIX-01. Lỗi nhất quán khi ghi SHA256SUMS thất bại

File:

`LQD_BASE_1.4.1/ma/thu_moi_truong.rb`

Hàm liên quan:

- `ghi_ket_qua`
- `ket_thuc`
- `khong_dat`

Hiện tại `ghi_ket_qua` ghi `KET_QUA.json` trước, sau đó mới tạo `SHA256SUMS.txt`.

Nếu KET_QUA ghi thành công nhưng SHA256SUMS thất bại:

- File KET_QUA có thể đã ghi `dat: true`.
- Chương trình bắt lỗi và gọi `khong_dat`, sửa trạng thái trong bộ nhớ thành false.
- Hộp thoại báo KHÔNG ĐẠT.
- KET_QUA trên đĩa vẫn có thể là true.

Ngoài ra, `CuaRa.file_moi` sử dụng `File::EXCL`, không cho ghi đè file đã tồn tại. Vì vậy không thể đơn giản ghi lại KET_QUA để sửa trạng thái sau lỗi manifest.

**Yêu cầu:**

1. Thiết kế lại trình tự ghi theo hướng giao dịch, fail-closed.
2. Không để KET_QUA trên đĩa báo thành công khi manifest bắt buộc chưa ghi được.
3. Không thay đổi nguyên tắc không ghi đè file.
4. Xác định rõ file nào là kết luận cuối cùng có thẩm quyền.
5. Phân biệt rõ lỗi ghi KET_QUA và lỗi ghi SHA256SUMS.
6. Nếu một bước ghi thất bại, trạng thái cuối cùng phải được thể hiện nhất quán ở file bằng chứng có thể ghi được và hộp thoại.
7. Không dùng một thông báo lỗi chung cho cả hai loại lỗi.

Không được triển khai giải pháp trước khi mô tả rõ trình tự ghi mới, cách xử lý lỗi ở từng bước và cách tránh vòng lặp SHA giữa KET_QUA và manifest.

**Bài thử bắt buộc:**

- S3-22: KET_QUA ghi thành công, SHA256SUMS thất bại.
- Kiểm tra nội dung KET_QUA trên đĩa, trạng thái trong bộ nhớ và hộp thoại.
- Không được có trường hợp KET_QUA trên đĩa `dat: true` nhưng hộp thoại báo KHÔNG ĐẠT.
- Thử thêm trường hợp manifest được tạo một phần rồi lỗi.
- Thử lỗi ghi KET_QUA ngay từ đầu.
- Kiểm tra nguyên tắc không ghi đè và không sửa lịch sử.

### FIX-02. Người dùng dừng giữa chừng chưa có KET_QUA và manifest

File:

`LQD_BASE_1.4.1/ma/thu_moi_truong.rb`

Nhánh liên quan:

```ruby
if bi_dung
  self.moc_tin = nil
  next bao("Đã dừng kiểm môi trường, chưa chụp gì.\n#{t.cau_don(t.ghi_don(sot))}")
end
```

Nhánh này chỉ ghi `DON_DEP.json`, không tạo kết luận cuối và manifest.

Điều này chưa đáp ứng đầy đủ thiết kế 1.4.1 về các trường hợp kết thúc: đạt, lỗi, Interrupt và người dùng dừng.

**Yêu cầu:**

1. Khi người dùng dừng, ghi trạng thái CHƯA HOÀN THÀNH/KHÔNG ĐẠT.
2. Ghi số lần nghỉ, số lần thay model và số lệnh API đã thực hiện.
3. Ghi lý do dừng.
4. Ghi kết quả dọn dẹp.
5. Ghi KET_QUA và manifest theo quy trình FIX-01.
6. Không được cấp quyền chụp hoặc ghi nhận môi trường đã đạt.
7. Hộp thoại phải nêu rõ đã dừng và số liệu thực tế.

**Bài thử bắt buộc:**

S3-16 phải được mở rộng để kiểm tra:

- DON_DEP.json.
- KET_QUA.json.
- SHA256SUMS.txt.
- Trạng thái trong bộ nhớ.
- Hộp thoại.
- Không có quyền tiếp tục chụp.

### FIX-03. Fail-closed khi không thể xác minh file hoặc thư mục

File:

`LQD_BASE_1.4.1/ma/tep_tam.rb`

Các hàm cần rà soát:

- `con_tep?`
- `tep_trong_tam`
- `don_tam`
- `xoa_tam`
- `tep_la`

File:

`LQD_BASE_1.4.1/ma/thu_moi_truong.rb`

Hàm:

- `loi_tep`
- `kiem_tep!`

Vấn đề:

Các hàm `File.exist?` và `File.directory?` có thể trả false khi không thể xác minh đối tượng, không chỉ khi đối tượng thực sự không tồn tại.

Đặc biệt:

```ruby
unless @tam && File.exist?(@tam)
  @don_cuoi = { tt: DON_SACH, con: [] }
  return []
end
```

Không được coi một phép kiểm tra thất bại là bằng chứng thư mục tạm đã biến mất.

Tương tự, `tep_trong_tam` không được trả danh sách rỗng chỉ vì `File.directory?` không xác nhận được thư mục.

**Yêu cầu:**

1. Dùng kiểm tra trạng thái có phân biệt `ENOENT` với lỗi truy cập khác.
2. Chỉ kết luận file/thư mục không tồn tại khi có bằng chứng rõ ràng.
3. Nếu không thể stat, lstat hoặc liệt kê thư mục thì trạng thái phải là KHÔNG XÁC ĐỊNH.
4. Không được coi lỗi truy cập là đã dọn sạch.
5. Không được bỏ qua file không thể xác minh.
6. Khi `Dir.rmdir` thất bại, không dùng một phép `File.exist?` không phân biệt lỗi để kết luận đã xóa thành công.
7. Nếu không xác định được trạng thái, phải giữ nguyên file và báo KHÔNG ĐẠT.

**Bài thử bắt buộc:**

- S3-23: Không thể stat thư mục tạm.
- S3-24: Không thể liệt kê thư mục tạm.
- S4-11: Không thể xác minh sự tồn tại của file do lỗi quyền truy cập.
- S4-12: Không thể xác minh thư mục sau khi `Dir.rmdir` thất bại.
- S4-13: File tồn tại nhưng không đọc được metadata.
- Kiểm tra mọi tình huống trên không được kết luận sạch.
- Chạy cả Thường và META.

### FIX-04. Interrupt phải có kết quả thông báo sau khi dọn dẹp

File:

`LQD_BASE_1.4.1/ma/thu_moi_truong.rb`

Hàm liên quan:

- `do_moi_truong`
- callback `hong`

File:

`LQD_BASE_1.4.1/ma/dieu_phoi.rb`

Hàm liên quan:

- `bao_dut`
- `giai_phong`

Hiện tại callback `hong` chỉ gọi hộp thoại cho `StandardError` và `NotImplementedError`. Interrupt được ném lại mà chưa có bài thử chứng minh người dùng nhận được hộp thoại tổng kết.

**Yêu cầu:**

1. Sau khi dọn dẹp và ghi bằng chứng, người dùng phải nhận được thông báo kết quả cả khi gặp Interrupt.
2. Không tiếp tục đo hoặc chụp.
3. Không nuốt Interrupt.
4. Nếu phải ném lại Interrupt, chỉ thực hiện sau khi đã hoàn tất phần ghi nhận và thông báo an toàn.
5. Không để lỗi hộp thoại che lỗi gốc.

**Bài thử:**

Mở rộng S3-15, kiểm tra cả file, manifest, hộp thoại và trạng thái không đạt; xác nhận Interrupt không bị nuốt.

### FIX-05. Ghi nhận lỗi Console vào bằng chứng

File:

`LQD_BASE_1.4.1/ma/cua_ra.rb`

Hàm:

- `console`

Hiện tại `@loi_console` chỉ lưu loại lỗi trong bộ nhớ. Không thấy nơi nào đọc và ghi giá trị này vào kết quả cuối.

**Yêu cầu:**

1. Reset lỗi Console khi bắt đầu phiên mới.
2. Ghi nhận lỗi `write` vào nhật ký hoặc KET_QUA/DON_DEP.
3. Không ghi nội dung nhạy cảm hoặc đường dẫn máy.
4. Không để lỗi Console che lỗi gốc.
5. Không để lỗi Console của phiên trước bị hiểu là lỗi của phiên hiện tại.

**Bài thử:**

Mở rộng S2-05 và S2-07, kiểm tra lỗi Console xuất hiện trong bằng chứng cuối và không làm thay đổi lỗi gốc.

---

## III. PHẠM VI VÀ PHIÊN BẢN

Giữ nguyên:

- `LQD_BASE_1.4.0/`
- Toàn bộ bằng chứng lần chạy thật thất bại.
- Các file plugin gốc.
- Các file đã khóa ngoài phạm vi.

Tiếp tục sửa trong:

`LQD_BASE_1.4.1/`

Không tạo 1.4.2 ở thời điểm này. 1.4.1 chưa được nghiệm thu hoặc chạy thật, nên các chỉnh sửa hiện tại vẫn thuộc quá trình hoàn thiện cùng phiên bản.

Không sửa `PHIEN_BAN` thành một phiên bản mới.

---

## IV. KIỂM THỬ SAU KHI SỬA

1. Chạy toàn bộ hồi quy cũ.
2. Chạy toàn bộ bài S-1 đến S-6.
3. Chạy các bài mới FIX-01 đến FIX-05.
4. Chạy kiểm ngược cũ và mới.
5. Chạy cả cấu hình Thường và META.
6. Không bỏ bài, không giảm số bài, không thay đổi kỳ vọng cũ để làm bài đạt.
7. Mọi bài mới phải có ID riêng, kết quả riêng và được đưa vào báo cáo.
8. Các bài thất bại hoặc chưa chạy phải được ghi rõ, không được tính là đạt.
9. Cập nhật bảng thay đổi, đối chiếu API thật/giả lập, diff và SHA256.
10. Đảm bảo mã nguồn dùng để chạy kiểm thử trùng từng byte với mã nguồn trong bản nộp.

Báo cáo phải ghi rõ từng FIX, file sửa, bài chứng minh, kết quả và giới hạn còn lại.

**Không chạy SketchUp thật trong lượt thực hiện 042.**

Không chạy lệnh 1, 2, 3. Không chụp BASE 96 ca. Không chạy BAK thật. Không tạo RBZ. Không thay đổi plugin LQD_Stair.

---

## V. ĐIỀU KIỆN EXTENSION

Giữ nguyên điều kiện ở 040:

- Chủ dự án tự tắt extension khác.
- Chủ dự án tự khởi động lại SketchUp và kiểm tra chỉ còn LQD_Stair.
- Nếu phát hiện extension khác, hủy chạy.
- Claude không tự tắt, gỡ, unload hoặc thay đổi trạng thái extension.
- Sau lần kiểm thử, chủ dự án tự khôi phục extension đã tắt.

Không cấp quyền tự động thao tác extension trong văn bản này.

---

## VI. QUYỀN CHẠY SKETCHUP THẬT

**Chưa cho phép chạy lệnh 1.**

Sau khi hoàn thành FIX-01 đến FIX-05 và toàn bộ kiểm thử, gửi lại:

- `trao_doi/043_tu_claude.md`
- Diff mã nguồn.
- Báo cáo kiểm thử.
- Bằng chứng các bài mới.
- SHA256SUMS.
- Bảng thay đổi.
- Đối chiếu API thật và giả lập cập nhật.

ChatGPT sẽ rà soát độc lập một lần nữa.

Nếu đạt, ChatGPT sẽ nêu rõ điều kiện và đề xuất việc chạy lệnh 1 đúng một lần. Tuy nhiên, chủ dự án vẫn phải duyệt riêng trước khi Claude thực hiện bất kỳ thao tác nào trên SketchUp thật.

**Kết luận văn bản 042: LQD BASE 1.4.1 CHƯA ĐẠT. Không chạy SketchUp thật.**

