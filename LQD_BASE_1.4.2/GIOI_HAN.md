# Giới hạn chưa xác minh được

Mã 1.4.2 **chưa chạy trong SketchUp thật**. Mã lệnh 1 của nó giống hệt 1.4.1, bản đã chạy lệnh 1 một lần trên SketchUp thật và ĐẠT (80/80, 36/36, 252 lệnh). Lần đó đi hết nhánh bình thường, không đi qua nhánh lỗi nào. **Lệnh 2, SIG-02 và mọi ca BASE chưa từng chạy trên SketchUp thật.** Đạt trong giả lập không phải là đạt trên SketchUp.

Trong 12 điểm C-1 đến C-12 ở `../thiet_ke/BASE_1.4.0/THIET_KE_LQD_BASE_1.4.0.md`, mục 11, lệnh 1 đã có số đo cho C-1 và C-12. Quan trọng nhất trong số còn lại, đều chỉ biết được ở lệnh 2:

| Điểm | Nếu thực tế khác |
|---|---|
| C-6: camera, bóng, style của model có thang có giữ nguyên khi mở lại không | SIG-01 không đạt ở S7, lượt dừng |
| C-7: `save_as` rồi `definitions.load` có đưa GSU vào definition không | BASE-087 không đạt, lượt dừng |
| C-10: thời gian chạy. Mỗi lần lưu đọc toàn bộ model 5 lần | Đo ở lệnh 2 |

Trường hợp còn lại của cách chốt kết luận lệnh 2: `../thiet_ke/BASE_1.4.2/THIET_KE_LQD_BASE_1.4.2.md`, mục 11.

Chỗ bộ giả lập **chưa** làm giống máy thật: `../thiet_ke/BASE_1.4.1/DOI_CHIEU_API_THAT.md`, phần B và C.

Thêm khi viết mã:

| Điều | Ghi chú |
|---|---|
| `Tools#active_tool_name` trả về gì khi một công cụ Ruby đang bật | Công cụ tìm chữ "ruby" trong tên. Tên khác thì phép kiểm này không thấy, nhưng model đã đóng và biến plugin đã được kiểm riêng |
| Giá trị `LastModifiedByKey` dưới 4 ký tự | Vẫn được che ở mọi chỗ có cấu trúc. Không thay được trong chuỗi tự do, vì sẽ làm hỏng chữ thường |
| Windows ghi file có thật sự xuống đĩa sau `fsync` không | Công cụ gọi `fsync` và kiểm cỡ file, không kiểm được phần cứng |

Các giới hạn 1, 2, 12, 14, 19 và phần "Không kiểm được khi xét model trống" ở `../LQD_BASE_1.3.1/GIOI_HAN.md` vẫn còn.
