# Thiết kế LQD BASE 1.4.2: kết luận có thẩm quyền của lệnh 2

Ngày: 31/12/2026, sửa lần 3 theo `trao_doi/050`. Lần 1 ở commit `56edfad2b29a7dc6ec79885118f74faec0fd2aa8`, lần 2 ở `b569fbc1fdc4b8e1f3bb483978cf4cfcf89e51dc`. Căn cứ: `trao_doi/044` câu 2, `trao_doi/046`, `trao_doi/048`, `trao_doi/050`. Kế thừa `../BASE_1.4.1/` và `../BASE_1.4.0/`; tài liệu này chỉ ghi phần đổi.

**Trạng thái: thiết kế, mã và bài thử giả lập, chờ rà soát. Chưa chạy trên SketchUp thật, chưa được phép chạy.**

## 1. Phạm vi

Chỉ sửa cơ chế **kết luận, bảng SHA256 và xác minh của lệnh 2**. Không đổi: năm ca, chín bài SIG-02, cách chụp, cách mở và đóng model, SIG-01, dung sai, 96 ID, lệnh 1, plugin, RBZ.

File được phép đổi so với 1.4.1: `chay.rb` (nạp thêm module, mục 10), `ma/chot_lenh_2.rb` (mới), `ma/dieu_phoi.rb`, `ma/bao_cao.rb`, `ma/moi_truong.rb` (chỉ số phiên bản).

## 2. Hai lỗi của bản lần 1

| Lỗi | Vì sao |
|---|---|
| FIX-01: thêm file vào lượt sau khi chốt mà vẫn đọc là ĐẠT | Phép tìm file ngoài bảng chỉ chạy lúc chốt, không nằm trong cách đọc |
| FIX-02: hộp thoại nói KHÔNG ĐẠT, đĩa còn file ĐẠT | Ghi file ĐẠT **rồi mới** xác minh, nên có lúc phải hạ một file đã ghi, mà việc hạ có thể hỏng |

## 3. Cách đọc kết luận

`KET_QUA_LENH_2.json` ở gốc thư mục lượt. **`dat: true` trong file chỉ là điều kiện cần**; chính file đó cũng ghi rõ điều này ở khóa `cach_doc`. Chỉ là ĐẠT khi đủ tất cả:

1. File đọc được, `lenh` là 2, `luot` đúng tên thư mục, `dat` là `true`, `trang_thai` là "ĐẠT".
2. `manifest.ten` đúng dạng `SHA256SUMS_NN.txt`, file đó có trong cùng thư mục, không có dòng trùng, có đúng một dòng của file kết luận.
3. **Danh sách file đang có trong thư mục, ở mọi cấp, đúng bằng danh sách trong bảng**, không thiếu, không thừa, trừ hai ngoại lệ ở mục 4.
4. Mọi file trong bảng đúng SHA256, kể cả file kết luận.

| Trạng thái | Nghĩa | Là ĐẠT? |
|---|---|---|
| ĐẠT | Đủ mọi điều kiện | Có |
| KHÔNG ĐẠT | File ghi là không đạt, hoặc có file thu hồi | Không |
| KHÔNG ĐẠT, KẾT LUẬN KHÔNG HỢP LỆ | File ghi là đạt nhưng thư mục không khớp bảng, hoặc sai khuôn | Không |
| KHÔNG XÁC MINH ĐƯỢC | Có lỗi đọc | Không |
| CHƯA CHỐT | Không có file kết luận | Không |

Trong mã chỉ có một chỗ đọc: `ChotLenh2.doc`. Hộp thoại, báo cáo và các lệnh khác đều dùng nó.

## 4. Một quy tắc liệt kê, hai ngoại lệ

`danh_sach` liệt kê mọi file ở mọi cấp. Lúc lập bảng, lúc xác minh trước khi chốt và lúc đọc đều gọi đúng hàm này.

- Ngoại lệ chỉ gồm `nhat_ky.log` **ở gốc**, vì còn được ghi thêm, và **chính bảng** mà kết luận nêu tên. Không có ngoại lệ theo đuôi file. Bảng SHA256 khác, bản nháp, file ẩn đều là file lạ.
- Thứ không phải file thường (liên kết) là không hợp lệ. Không đọc được một thư mục hay một file là không xác minh được.
- Thư mục con rỗng không tính, vì không mang nội dung và hay mất khi chép hay nén.
- **Không nhớ trạng thái:** thêm file lạ thì không đạt; bỏ đúng file đó đi, thư mục lại khớp bảng, thì đọc lại là đạt. Riêng khi chính công cụ phát hiện lệch lúc kết thúc lệnh 2, nó ghi file thu hồi (mục 6) nên không trở lại đạt được.

**Hệ quả:** lượt lệnh 2 đã chốt ĐẠT là thư mục đóng. Lệnh 4, 5, 6 từ chối ghi vào đó. Muốn sao lưu thì chép cả thư mục.

## 5. Trình tự và điểm chốt

| Bước | Việc | Lỗi ở bước này |
|---|---|---|
| 1 | Tính số liệu từ file đã ghi; ghi thử và xét Console (mục 8); ghi `CHUP_THU`; viết báo cáo (dòng lệnh 2 ghi CHƯA CHỐT) | Kết quả trong bộ nhớ thành KHÔNG ĐẠT, đi tiếp |
| 2 | Đối chiếu file năm ca với hồ sơ | Như trên |
| 3 | Tạo nội dung kết luận trong bộ nhớ, tính SHA256 | |
| 4 | Ghi bảng SHA256, có sẵn mã của kết luận. Đọc lại từng byte | Đợt này hỏng |
| 5 | Ghi **bản nháp** `KET_QUA_LENH_2_NHAP_NN.txt`. Đọc lại từng byte | Đợt này hỏng |
| 6 | Xác minh cả thư mục với bảng: không thiếu, không thừa, đúng mã. Xét Console lần cuối | Đợt này hỏng |
| **7** | **ĐIỂM CHỐT: đổi tên bản nháp thành `KET_QUA_LENH_2.json`** | Đợt này hỏng, trừ khi hỏi đĩa thấy đã đổi xong |
| 8 | Đọc lại theo mục 3 | Mục 6 |
| 9 | Thao tác phụ: một dòng nhật ký chung, rồi hộp thoại nói đúng điều vừa đọc ở bước 8 | Mục 8, phần sau điểm chốt |

**Trước bước 7, trên đĩa không có file kết luận nào**, nên không bao giờ phải hạ file. Đợt hỏng thì chỉ đổi kết quả trong bộ nhớ thành KHÔNG ĐẠT rồi chốt đợt sau: đợt 2 với bảng mới, đợt 3 không kèm bảng nếu bảng không ghi được. Cả ba đợt hỏng thì không có file kết luận: **CHƯA CHỐT**, và hộp thoại nói đúng như vậy, không nói là đã ghi KHÔNG ĐẠT.

**Sau bước 7, file kết luận không bao giờ bị công cụ sửa, đổi tên hay ghi lại.**

Đổi tên có thể đè file có sẵn, nên ngay trước đó phải chắc là chưa có. File có sẵn không do lần chốt này tạo thì để nguyên. Windows có thể giữ file vừa ghi trong chốc lát, nên đổi tên được thử lại tối đa ba lần.

## 6. Sau điểm chốt mà đọc lại không ra ĐẠT

Lỗi đọc nhất thời thì đọc lại, tối đa ba lần. Vẫn không ra ĐẠT thì ghi thêm `KET_QUA_LENH_2_THU_HOI.json`. Đây là một file **mới**, không cần sửa file đã chốt. Nó làm kết luận mất hiệu lực theo hai cách: `doc` thấy nó là KHÔNG ĐẠT; người đọc không biết nó là gì thì vẫn thấy một file ngoài bảng.

| Vì sao đọc lại không ra ĐẠT | Ghi được file thu hồi | Không ghi được |
|---|---|---|
| File bị đổi, mất, hoặc có file lạ | KHÔNG ĐẠT | Vẫn không đạt với mọi người đọc, vì thư mục không khớp bảng |
| Lỗi đọc kéo dài | KHÔNG ĐẠT | Hộp thoại nói KHÔNG XÁC MINH ĐƯỢC; không nói đạt, cũng không tuyên bố không đạt |

## 7. Lỗi và ngắt, so với điểm chốt

| Lúc xảy ra | Lỗi | Interrupt |
|---|---|---|
| Trước | Chốt KHÔNG ĐẠT ở đợt sau, hoặc CHƯA CHỐT | Chốt CHƯA HOÀN THÀNH (`dat` false), ném lại. Không ghi được thì CHƯA CHỐT |
| Ngay tại điểm chốt | Hỏi đĩa: file kết luận đúng từng byte là đã chốt; chưa có là chưa chốt | Như bên trái |
| Sau | Mục 6 | Giữ kết luận đã chốt, vì mọi phép kiểm đã xong trước đó. Ném lại. Không ghi `DUT` vào lượt; ghi một dòng ở `nhat_ky.log` |

Người dùng dừng: CHƯA HOÀN THÀNH, `dat` false, có trạng thái từng ca. Lượt đứt vì lỗi: KHÔNG ĐẠT, có `DUT` trong bảng, không viết báo cáo. Lượt chụp gặp Interrupt không hiện hộp thoại (044 câu 1). **Lệnh 4** chạy nốt lượt không đạt thì kết luận của lệnh 2 giữ nguyên; muốn đạt phải chạy lượt mới (048 câu 3).

## 8. Lỗi Console

Theo 048 điều kiện 30 và 050 mục IV: **Console hỏng trước điểm chốt là dừng và KHÔNG ĐẠT.** Hỏng một lần là đủ, kể cả khi sau đó đã ghi lại được.

**Console phải được ghi thử.** Mọi nơi gọi Console trong bộ công cụ đều chỉ chạy khi đã có lỗi khác, nên ở một lượt bình thường không có dòng nào được ghi, và "không có lỗi Console" chưa chứng minh Console còn tốt. Vì vậy riêng lệnh 2 ghi một dòng ở từng mốc bắt buộc:

| Mốc bắt buộc, trước điểm chốt | Hỏng thì |
|---|---|
| Lúc lệnh 2 tự đo môi trường | Dừng trước ca đầu, không chụp ca nào |
| Trước ca đầu | Như trên |
| Sau từng nhịp: năm ca, SIG-02, kiểm lại plugin | Dừng sau nhịp đó, các nhịp sau không chạy |
| Khi lập kết luận | Lý do vào `ly_do`, `dat` false, vẫn chốt |
| Ngay trước khi đổi tên | Không đổi tên bản nháp ĐẠT; chốt KHÔNG ĐẠT ở đợt sau |

Lỗi còn lại của một phiên trước không được tính: mỗi phiên bắt đầu bằng việc quên lỗi cũ. Nếu kết quả môi trường được dùng lại từ một phiên lệnh 1 trước đó thì lỗi Console của phiên ấy cũng không tính; Console được thử lại ngay từ mốc "bắt đầu".

**Sau điểm chốt** chỉ còn thao tác phụ. Hỏng thì báo rõ, không bao giờ đụng vào file kết luận:

| Thao tác phụ hỏng | Báo ở đâu |
|---|---|
| Dòng nhật ký chung | Hộp thoại, dòng "LƯU Ý, sau khi đã lập kết luận" |
| Dòng nhật ký chung và Console | Như trên, nêu cả hai |
| Hộp thoại | Câu kết luận ra Console, và một dòng ở nhật ký chung |
| Hộp thoại và Console | Một dòng ở nhật ký chung, nêu cả hai |
| Cả ba | Không còn nơi nào để báo. File kết luận trên đĩa không đổi |

Mọi nơi gọi Console trong `ma/` (C10-21 khóa danh sách này):

| File | Nơi gọi | Khi nào |
|---|---|---|
| `chot_lenh_2.rb` | `chay` | Ghi thử khi lập kết luận |
| `dieu_phoi.rb` | `thu_console!` | Ghi thử trước ca đầu và sau từng nhịp |
| `dieu_phoi.rb` | `bao_dut`, hai chỗ | Lượt đứt; không ghi được `DUT` |
| `dieu_phoi.rb` | `ghi_dut`, `chay_sig02` | Không ghi được chẩn đoán hoặc kết quả SIG-02 |
| `dieu_phoi.rb` | `ghi_nhat_ky`, `bao_an_toan` | Thao tác phụ hỏng |
| `dieu_phoi.rb` | `bang_lenh` | Lỗi trước khi có lượt |
| `vong_doi.rb` | ba chỗ | Gỡ phần quan sát, xóa file tạm, dọn dẹp hỏng |

Lệnh 1 và các lệnh khác không đổi: vẫn chỉ ghi lại lỗi Console.

## 9. Kiểm môi trường

Không đổi mã: lệnh 2 gọi `dam_bao_moi_truong`, còn kết quả hợp lệ trong cùng tiến trình thì dùng lại, không thì tự đo đủ trước khi chụp. Kết luận có thêm điều kiện: lượt phải mang kết quả kiểm môi trường **đạt**.

## 10. `chay.rb`

Thêm đúng một tên `chot_lenh_2` vào danh sách nạp, sau `bao_cao` và trước `dieu_phoi`; đổi số phiên bản ở hai dòng chú thích. Mục đích: `dieu_phoi.rb` và `bao_cao.rb` gọi `ChotLenh2`.

Module này không nạp được thì `chay.rb` báo lỗi ngay và **không có bảng lệnh nào**, vì `dieu_phoi` nạp sau cùng. Nghĩa là lệnh 1 cũng không chạy được khi bộ công cụ thiếu file; đây là chủ ý. Đặt lại file đúng rồi nạp lại thì đủ, không nạp trùng.

## 11. Trường hợp còn lại

| Trường hợp | Kết quả |
|---|---|
| Đã chốt ĐẠT, sau đó đọc lại lỗi cả ba lần, **và** không ghi được file thu hồi, rồi về sau ổ đĩa đọc lại được bình thường | Lúc đó hộp thoại nói KHÔNG XÁC MINH ĐƯỢC. Về sau đọc lại hợp lệ thì ra ĐẠT. Kết luận này đúng, vì mọi phép kiểm đã đạt trước điểm chốt |
| Mở file bằng mắt, chỉ nhìn `dat: true` mà không kiểm bảng | Có thể hiểu nhầm nếu thư mục bị đổi **sau** khi chốt. Khóa `cach_doc` nằm ngay đầu file để cảnh báo |
| Một tiến trình khác tạo file kết luận đúng vào khoảng giữa lúc kiểm và lúc đổi tên | Bị đè. Lượt đang được khóa nên cửa sổ SketchUp khác không vào được trong lúc chụp |
| Cố ý sửa cả bằng chứng lẫn bảng SHA256 | Không phát hiện được. SHA256 không phải chữ ký số |
| Sau điểm chốt, cả nhật ký chung, hộp thoại và Console cùng hỏng | Người dùng không thấy thông báo nào. Kết luận trên đĩa vẫn đọc được |
| Phần đã có của `nhat_ky.log` bị sửa | Không phát hiện được, vì file này nằm ngoài bảng |
