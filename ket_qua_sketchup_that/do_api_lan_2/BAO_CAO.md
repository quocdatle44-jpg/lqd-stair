# Dò API trên SketchUp 2022 thật, lần 2

Ngày 30/12/2026, 09:27:25 đến 09:28:02. SketchUp 22.0.316, Ruby 2.7.2, Windows 10. `Encoding.default_internal` là nil.

`do_api.rb` đã chạy: SHA256 `5c9cbb40ddfa7345977c831706b0a905ed98637530a2e713ac0a8c43bf199318`, đúng bản ở commit `f18d926` mà ChatGPT kết luận ĐẠT (`trao_doi/027_tu_chatgpt.md`). Chủ dự án duyệt trực tiếp đúng một lần chạy này.

## Kết luận

**XONG 17 trên 17 bước. Không bước nào bị dừng.** Bước cuối: `17_kiem_cuoi`. Không có nguyên nhân dừng. Không chạy lệnh nào của BASE, không chụp BASE, không nghiệm thu GĐ1.

Đây là **một lần đo có giới hạn**, mỗi bước làm một lần. Không chứng minh API luôn như vậy.

## Từng bước

| Bước | API trả về | Thời gian | Model sau đó |
|---|---|---|---|
| 1. `save` model trống | `true` | 74,2 ms | Chỉ đường dẫn đổi |
| 2. `save_copy` ngay sau `save` | `true` | 16,1 ms | Không gì đổi |
| 3. Vẽ group | `true` | 2,5 ms | Thêm một group, `modified?` là true |
| 4. `save_copy` khi đang sửa | `true` | 13,4 ms | Chỉ thêm `GSU_ContributorsInfo` |
| 5. Vẽ thêm group | `true` | 0,6 ms | Thêm một group |
| 6. `save_copy` lần hai | `true` | 14,1 ms | Không gì đổi |
| 7. Chép `c2` thành `c3` | (không phải API) | 1,9 ms | Không gì đổi |
| 8. `close(true)` khi đang sửa | `nil` | 80,1 ms | Model mới, trống |
| 9. Mở `c1` từ model trống | `0` | 67,8 ms | `c1`, 1 group |
| 10. Mở `c2` khi `c1` đang mở | `0` | 65,3 ms | `c2`, 2 group |
| 11. `close(true)` | `nil` | 79,9 ms | Model mới, trống |
| 12. Mở lại đúng `c2` | `0` | 67,2 ms | `c2`, 2 group |
| 13. Mở `c3` khi `c2` đang mở | `0` | 75,0 ms | `c3`, 2 group |
| 14. `close(true)` | `nil` | 86,6 ms | Model mới, trống |
| 15. `save` model vừa hiện ra | `true` | 45,1 ms | Chỉ đường dẫn đổi |
| 16. `close(true)` | `nil` | 71,5 ms | Model mới, trống |
| 17. Kiểm cuối | (không gọi API) | | Trống, `modified?` là false |

Sáu file SKP còn khớp lúc tạo, do script kiểm lúc kết thúc, và Claude kiểm lại sau khi SketchUp đã đóng.

## Điều đo được

1. **`close(true)` trả về `nil`, và model mới có ngay khi gọi xong**, cả 4 lần. Không phải chờ thêm. Model mới trống theo đủ 12 mục của BASE, và có từ điển giống model trống lúc đầu.
2. **`open_file` trả về `0` (`LOAD_STATUS_SUCCESS`) cả 4 lần**, kể cả khi một file khác đang mở, khi mở lại đúng file cũ, và khi mở bản sao cùng nội dung. Mở xong `modified?` là false.
3. **File mở lại giống hệt lúc `save_copy`:** chữ ký hình, kể cả `persistent_id`, và mọi từ điển đều bằng nhau trong cả 4 lần. Khác duy nhất là đường dẫn và cờ `modified?`.
4. **`GSU_ContributorsInfo` có mặt sau `save_copy` khi model đang sửa, và còn nguyên khi mở file.** `LastModifiedByKey` rỗng, `VersionKey` 1000 ở mọi lần. Lần `save_copy` thứ hai không đổi nó. Model mới sau `close` không có nó.
5. **Đối tượng Ruby `Sketchup.active_model` không đổi khi thay model.** Sau mỗi lần đóng hay mở, nó vẫn là cùng đối tượng, cùng `object_id`, và `valid?` vẫn là true. Vì vậy **không thể dùng `equal?`, `object_id` hay `valid?` của model để biết model đã bị thay**.
6. **Ba mốc nhận dạng của BASE thì phân biệt được.** Layer, style và entities đều không còn khớp sau cả 8 lần thay model, và đều còn khớp trong cả 9 bước không thay model.
7. **Sự kiện đến đủ và không trễ:** 4 lần đóng có đúng 4 `onNewModel`, 4 lần mở có đúng 4 `onOpenModel`, đều đến trong lúc gọi API. Không có `onActivateModel`, không có sự kiện nào ở bước khác.
8. **Giữa các bước không có gì tự đổi**, cả 17 lần kiểm. Khung nhìn cũng không đổi trễ sau khi mở file.
9. **SketchUp khóa ghi file đang mở và nhả ngay khi đóng.** File bản sao không bị khóa.
10. `save` tạo thêm file `.skb` 0 byte, cả `p1` và `p2`.

## Ý nghĩa với BASE

- **Hướng A có đủ cơ sở kỹ thuật ở lần đo này:** `save` model trống vào file tạm, vẽ, `save_copy`, `close(true)`, rồi mở lại. Bước 15 và 16 cho thấy model vừa hiện ra cũng `save` và đóng được, tức là có thể làm tiếp ca thứ hai.
- **SIG-01 vẫn cần xử lý từ điển này.** BASE đọc chữ ký trước khi lưu, lúc chưa có `GSU_ContributorsInfo`; file mở lại thì có. Lần này đã đo trực tiếp phần mở lại, nên khác biệt đó là chắc chắn ở cấu hình này. Chữ ký đọc **sau** `save_copy` thì khớp file mở lại.

## Chưa đo

- Chỉ đo với model rất nhỏ (2 group), template Plan View, và chỉ có LQD_Stair được nạp.
- Chưa đo component, vật liệu, thuộc tính riêng, hay `LastModifiedByKey` có giá trị.
- Chưa lặp lại nhiều lần. Đó là việc của 80 lần đo trong lệnh 1.

## Chuẩn bị, xác nhận và khôi phục

- Tắt tạm 63 extension, chỉ nạp LQD_Stair, đổi template mặc định sang Plan View (Millimeters), khởi động lại. Hộp thoại của Curviloft đóng bằng No trước khi mở script.
- Claude mở script tới hộp cảnh báo rồi dừng. **Chủ dự án tự bấm OK và tự gõ `DONG`.**
- Chủ dự án xác nhận nhãn "Gõ DONG: KHÔNG LƯU" **hiện đủ chữ**. Không có ảnh chụp ô gõ.
- Sau khi xong, Claude đóng hộp kết quả và chạy script khôi phục hai lần, vì 5 công cụ Fredo6 cần khởi động lại. Kết quả: template cũ, 64 trên 64 extension, file template không đổi.
- Claude ẩn 8 thanh công cụ nổi hiện ra sau khi bật lại plugin. Còn 2 thanh nhỏ chưa đóng.

## File

- `nhat_ky_cong_khai.jsonl`: đủ 88 sự kiện, đã khử dữ liệu. `bao_cao_cong_khai.json`, `BANG_KE_FILE.md`, `DA_LOAI_BO.md`.
- `anh1_canh_bao_da_che.jpg`, `anh2_ket_qua_da_che.jpg`: ảnh hộp thoại, đã che tọa độ và đường dẫn.
- Bản đầy đủ và các file SKP chỉ nằm trên máy chủ dự án.
