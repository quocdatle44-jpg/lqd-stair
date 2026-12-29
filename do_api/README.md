# Dò API SketchUp 2022: save, save_copy, close, open_file

**Trạng thái: chờ rà soát. CHƯA ĐƯỢC PHÉP CHẠY trên SketchUp thật.** Chưa có số liệu nào từ máy thật.

Script riêng, không thuộc bộ BASE. Không sửa file nào của `LQD_BASE_1.3.1/`. Nó đọc 5 file trong `LQD_BASE_1.3.1/ma` (kiểm SHA256 trước) để dùng đúng phép kiểm model trống và phép đọc trạng thái của BASE.

| File | Nội dung |
|---|---|
| `do_api.rb` | Script dò, 17 bước |
| `kiem_thu.rb` | Bài thử giả lập |
| `kiem_nguoc.py` | Gỡ từng lớp bảo vệ, xem bài thử có bắt được không |
| `ket_qua_kiem_thu/` | Kết quả giả lập |

## 17 bước

| Bước | Làm gì | Để biết |
|---|---|---|
| 1 | `save` model trống ra `p1.skp` | `path`, `modified?`, `equal?`, ba mốc, năm nhóm tùy chọn, từ điển, chữ ký có đổi không |
| 2 | `save_copy` ngay sau đó ra `c0.skp` | Có chạy được sau khi đã `save` không, có đổi model đang mở không |
| 3, 5 | Vẽ một group có một mặt | Tạo tình trạng "đang sửa, chưa lưu" như lúc chụp BASE |
| 4, 6 | `save_copy` ra `c1.skp`, `c2.skp` | Đúng trình tự hướng A cần: bản sao có đủ phần vừa vẽ không, `p1.skp` có bị đổi không |
| 7 | Chép `c2.skp` thành `c3.skp` | Chuẩn bị cho bước 13 |
| 8 | `close(true)` khi model đang sửa | Model nào hiện ra, sự kiện nào tới, mốc cũ còn khớp không |
| 9 | Mở `c1.skp` từ model trống | Chữ ký có giống lúc `save_copy` không, `GSU_ContributorsInfo` có xuất hiện không |
| 10 | Mở `c2.skp` khi `c1.skp` đang mở | Thay model kiểu "mở file khác" |
| 11, 12 | Đóng, rồi mở lại đúng `c2.skp` | Thay model kiểu "mở lại đúng file cũ" |
| 13 | Mở `c3.skp` đè lên `c2.skp` | Thay model kiểu "bản sao cùng nội dung" |
| 14 | Đóng | |
| 15, 16 | `save` model vừa hiện ra, rồi đóng | Hướng A có lặp lại được cho ca thứ hai không |
| 17 | Không làm gì | Thay đổi và sự kiện đến trễ |

Mỗi bước chỉ làm một lần. Kết quả nói về lần đo đó, không thay cho 80 lần đo của lệnh 1.

## Ghi lại những gì

`nhat_ky.jsonl`, mỗi dòng một sự việc, ghi xuống đĩa ngay:

- `bat_dau`: ghi **trước** khi gọi API, để biết đang ở đâu nếu SketchUp treo.
- `xong` hoặc `loi`: giá trị trả về, thời gian, sự kiện, model, so với trước bước, cỡ và SHA256 của mọi file.
- `giua_hai_buoc`: thứ gì tự đổi trong 1 giây sau bước trước.

`SHA256SUMS.txt` ghi khi kết thúc.

## An toàn

1. Chỉ bắt đầu khi: SketchUp 2022, 5 file BASE đúng SHA256, không extension nào khác LQD_Stair được nạp, model trống theo đủ 12 mục của BASE.
2. Hỏi hai bước như lệnh 1: hộp cảnh báo có đủ 7 giá trị GeoReference, rồi gõ `DONG`. Kiểm lại model sau khi hỏi.
3. Chỉ `save`, `save_copy`, mở, đóng file do chính nó tạo trong một thư mục mới `C:/Temp/LQD_KETQUA/do_api_<giờ>`. Không ghi đè, không xóa file nào.
4. Không bao giờ đóng model chưa có file. Mọi lệnh đóng đều là đóng file tạm của script.
5. Trước mỗi bước so lại model. Hình, đường dẫn, definition, scene, tag, chữ, tên, đối tượng model hoặc mốc khác đi thì dừng, để nguyên model.
6. `modified?`, từ điển cấp model, camera, style, hiển thị, bóng, trục, đơn vị khác đi thì **ghi lại rồi chạy tiếp**. Lý do: đó là những thứ cần đo, và model lúc đó là file tạm của script hoặc model trống.
7. Không mở đè lên model còn cờ `modified?`, vì SketchUp sẽ hiện hộp hỏi lưu.
8. Bước nào lỗi thì ghi lỗi và dừng. Không thử cách khác, không tự dọn.

## Điều cần biết trước khi cho chạy

- Danh sách Recent files của SketchUp có thể có thêm vài file của script và đẩy bớt file cũ ra khỏi danh sách.
- Cần tắt extension, đổi template và khôi phục như lần 3 của lệnh 1.
- File SKP có thể mang mã tài khoản trong `GSU_ContributorsInfo`. Nhật ký đã che giá trị này, chỉ ghi độ dài và 12 ký tự SHA256. **File SKP thì không che được**, nên chỉ đưa lên repo công khai khi chủ dự án đồng ý.
- Nếu dừng giữa chừng, file tạm có thể còn đang mở trong SketchUp. Đóng tay, không cần lưu.

## Bài thử

128 bài đạt ở mỗi cấu hình (model mới có và không có từ điển đặt sẵn). Gỡ 19 lớp bảo vệ, cả 19 đều có bài báo hỏng. **Tất cả là giả lập**: chúng chỉ cho biết script làm đúng trình tự và dừng đúng lúc, không cho biết SketchUp thật chạy thế nào.

```
ruby kiem_thu.rb ../LQD_BASE_1.3.1 <thư mục tạm, SẼ BỊ XÓA>
python3 kiem_nguoc.py <lệnh ruby 2.7> <thư mục tạm>
```
