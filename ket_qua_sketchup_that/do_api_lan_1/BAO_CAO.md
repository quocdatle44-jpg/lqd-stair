# Dò API trên SketchUp 2022 thật, lần chạy duy nhất được phê duyệt

Ngày 29/12/2026, 16:38:13 đến 16:38:21. SketchUp 22.0.316, Ruby 2.7.2, Windows 10. `Encoding.default_internal` là nil, `default_external` là UTF-8.

`do_api.rb` đã chạy: SHA256 `71b7574265f5dcc344accf4a701824fa0355830ec51e6916d29f2a94da52e1b2`, đúng bản được duyệt ở commit `91a92cf`. SHA256 của 5 file BASE có trong dòng đầu `nhat_ky_cong_khai.jsonl`, khớp repo.

## Kết luận

**DỪNG Ở BƯỚC 4. Xong 3 trên 17 bước.** Script tự dừng đúng quy tắc, model và file giữ nguyên. Không chạy lại. Không chạy lệnh nào của BASE, không chụp BASE, không nghiệm thu GĐ1.

## Từng bước

| Bước | API trả về | Kết quả |
|---|---|---|
| 1. `save` model trống | `true`, 59,2 ms | Xong. Chỉ đường dẫn đổi. `modified?` là false. Cùng đối tượng model, ba mốc còn khớp, năm nhóm tùy chọn, từ điển, chữ ký giữ nguyên |
| 2. `save_copy` ngay sau đó | `true`, 24,2 ms | Xong. Model đang mở không đổi gì |
| 3. Vẽ group | `true`, 2,2 ms | Xong. Thêm đúng một group, một definition, `modified?` là true |
| 4. `save_copy` khi đang sửa | `true`, 17,5 ms | **API chạy được, script dừng.** `c1.skp` đã tạo. `modified?` vẫn là true, đối tượng và mốc giữ nguyên. **Từ điển `GSU_ContributorsInfo` xuất hiện trong model đang mở** |
| 5 đến 17 | | Chưa chạy. Chưa có số liệu về vẽ thêm, `close(true)`, `open_file` |

Không có sự kiện AppObserver nào trong 4 bước. Giữa hai bước không có gì tự đổi.

## Vì sao dừng

`GSU_ContributorsInfo` có `LastModifiedByKey` là **chuỗi rỗng**, `VersionKey` là 1000. Khuôn của BASE (`ma/model_dau.rb` dòng 22) đòi chuỗi không rỗng, vì khuôn đó lấy từ template của SketchUp. Script dùng lại khuôn này nên coi là dữ liệu lạ.

## Phát hiện quan trọng cho BASE

1. **Hướng A có cơ sở:** sau `save` vào file tạm, `save_copy` chạy được, kể cả khi model đang sửa. `save` không làm mất đối tượng hay mốc nhận dạng.
2. **`save_copy` ghi thêm từ điển vào model đang mở khi model đang sửa.** Ở bước 2, model chưa sửa thì không.
3. **Từ điển đó nằm luôn trong file bản sao.** Đọc trực tiếp nội dung các file, ngoài SketchUp:

| File | Tạo lúc | Có `GSU_ContributorsInfo` |
|---|---|---|
| `p1.skp` | `save` model trống | Không |
| `c0.skp` | `save_copy` khi chưa sửa | Không |
| `c1.skp` | `save_copy` khi đang sửa | **Có**, `LastModifiedByKey` rỗng |

4. **SIG-01 sẽ hỏng nếu giữ nguyên cách làm hiện tại.** BASE đọc chữ ký *trước* khi lưu, lúc chưa có từ điển này, rồi so với file mở lại, là file có nó. Đã đưa đúng khác biệt này qua hàm `ChuKy.so` của BASE, ngoài SketchUp: ra 2 khác biệt "NGOÀI Ý MUỐN". Phần chưa đo là đọc lại từ điển sau `open_file`.

## Số liệu khác

- `LOAD_STATUS_SUCCESS` là 0, `LOAD_STATUS_SUCCESS_MORE_RECENT` là 1.
- File đang mở (`p1.skp`) đọc được nhưng không mở để ghi được (`EACCES`). File bản sao thì ghi được.
- `save` tạo thêm `p1.skb` 0 byte.
- `Encoding.default_internal` là nil trong lần chạy này, nên nguy cơ của `Ghi.moi` đã nêu ở lượt 010 không xảy ra ở cấu hình này. Mới đo khi chỉ có LQD_Stair được nạp.

## Xác nhận của chủ dự án

- Chủ dự án phê duyệt trực tiếp một lần chạy trong cuộc trò chuyện.
- Claude chuẩn bị máy, mở script tới hộp cảnh báo (`anh1_canh_bao_da_che.jpg`), gửi ảnh và bảng giá trị để so, rồi dừng.
- Chủ dự án tự bấm OK và tự gõ `DONG`. Claude không thao tác bước này.
- Chủ dự án xác nhận nhãn "Gõ DONG: KHÔNG LƯU" **hiện đủ chữ**. Không có ảnh chụp ô gõ.

## Chuẩn bị và khôi phục

- Tắt tạm 63 extension, chỉ nạp LQD_Stair, đổi template mặc định sang Plan View (Millimeters), khởi động lại. Hộp thoại của Curviloft (Fredo6) đã đóng bằng No trước khi mở script.
- Sau khi script dừng, chủ dự án đóng hộp kết quả. Claude chạy script khôi phục rồi thoát SketchUp, chọn **không lưu** thay đổi vào `p1.skp`. SHA256 của `p1.skp` sau đó vẫn khớp lúc tạo.
- Template cũ và đủ 64 trên 64 extension đã trở lại. SHA256 của 22 file template không đổi.

## File

Đây là bản công khai đã khử dữ liệu. Bản đầy đủ chỉ nằm trên máy chủ dự án.

- `nhat_ky_cong_khai.jsonl`, `bao_cao_cong_khai.json`: đủ 22 sự kiện, đúng thứ tự.
- `BANG_KE_FILE.md`: file thử đã tạo và có khớp hay không.
- `DA_LOAI_BO.md`: những gì đã bỏ.
- `anh1_canh_bao_da_che.jpg`, `anh2_ket_qua_da_che.jpg`: ảnh hộp thoại, đã che tọa độ và đường dẫn.
