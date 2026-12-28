# CHANGELOG: bộ tài liệu LQD Stair, từ 2.1 sang 2.2

Ngày: 28/12/2026. Trạng thái: duyệt có điều kiện, chờ bạn xác nhận là bản khóa cuối. Lịch sử 2.0 sang 2.1 ở `CHANGELOG_2_1.md`.

| Điều kiện của bạn | Thay đổi | Ở đâu |
|---|---|---|
| C1 | Sao lưu nguyên trạng ba khóa; chỉ đổi trường liên quan. DATA-02 kiểm thêm trường không liên quan | Lộ trình mục 5.1, 8; kế hoạch kiểm thử mục 4.1 |
| C2 | GĐ1 chỉ nhận diện; ID chỉ có hiệu lực khi commit thành công. SAFE-07 kiểm thêm ca hủy hoặc lỗi | Lộ trình mục 8; kế hoạch kiểm thử mục 6 |
| BUG-17 | FIX-17 tách thành A đến D; A, B là nội dung cũ, C, D là hai ca bạn thêm. Có ca đối chứng để loại cách sửa chỉ kiểm tên | Kế hoạch kiểm thử mục 6.1; lộ trình bảng 3.0.2; `BUG_REPORT.md` |
| PD-1 đến PD-5 | Giữ ngoài phạm vi GĐ1 | Lộ trình mục 8 |
| Phạm vi GĐ1 | Tách cửa "bộ công cụ chụp BASE" và cửa "sửa mã" | Lộ trình mục 2 |
| Cổng kiểm soát | Ghi đủ bốn điều kiện, và cần bạn duyệt riêng sau khi đạt | Lộ trình mục 2, 9 |
| Ghi nhận quyết định | Nguyên văn các quyết định lúc 18:21 | `DECISIONS_QD_DK.md` mục 4 |

Thay đổi do mình đề xuất, cần bạn xem:

- SIG-02, lỗi "thuộc tính lạ": thêm vào bản chữ ký thay vì ghi vào model, để không trái điều kiện chưa ghi Attribute Dictionary.
- SIG-02, lỗi "dời đỉnh 0,02 mm": có thể không thực hiện được vì nhỏ hơn dung sai của SketchUp. Ngưỡng không đổi; nếu gặp thì bài ghi CHƯA ĐỦ BẰNG CHỨNG và dừng để bạn quyết định.

Bốn quyết định QĐ-1 đến QĐ-4 và 14 điều kiện ĐK-01 đến ĐK-14 không đổi.
