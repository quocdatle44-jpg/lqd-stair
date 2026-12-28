# DECISIONS_QD_DK: nguyên văn quyết định và điều kiện

| | |
|---|---|
| Phiên bản | 2.5 |
| Ngày | 28/12/2026 |
| Nguồn | Hai tin nhắn của bạn ngày 28/12/2026, lúc 17:33 và 17:34 giờ Việt Nam |

Cột "Nguyên văn" lấy từ hai tin nhắn gốc, đọc lại trong kênh ngày 28/12/2026. Khi tài liệu khác diễn đạt khác, bảng này là căn cứ.

## 1. Bốn quyết định

| ID | Nguyên văn |
|---|---|
| QĐ-1 | Hệ thống file lan can: được phép sửa lỗi ở GĐ2, nhưng chỉ sửa cơ chế nhận diện đối tượng, quyền sở hữu, xóa, cập nhật và thông báo kết quả. Không thay đổi thuật toán dựng tay vịn, song, trụ và hình dạng lan can hiện tại. |
| QĐ-2 | Ba kiểu cầu thang sắt cũ: giữ nguyên hình học và cách dựng. Đặc biệt bảo toàn chiếu nghỉ hở, vị trí trụ lệch và các chi tiết hiện có. Không được tự ý cải tiến hoặc thay thế hình học của ba kiểu cũ. |
| QĐ-3 | Dầm thép hộp hai bên: ở GĐ3 phải có bản mã và tai đỡ tối thiểu. Đây là yêu cầu đối với kết cấu mới, không được làm thay đổi ba kiểu cầu thang sắt cũ. |
| QĐ-4 | Cầu thang console: chuyển sang GĐ6, chỉ triển khai khi hệ thống liên kết tường đã được xây dựng. |

## 2. Mười bốn điều kiện

| ID | Nguyên văn |
|---|---|
| ĐK-01 | GĐ1 phải bắt đầu bằng việc chụp chuẩn BASE trên SketchUp 2022 với plugin nguyên gốc 1.30.1. |
| ĐK-02 | Sao lưu đầy đủ file RBZ, file SKP, hình ảnh, thông số, nhật ký và SHA256 trước khi sửa mã. |
| ĐK-03 | Xử lý BUG-04 và các lỗi ghi sai dữ liệu trong GĐ1. |
| ĐK-04 | Không bắt đầu GĐ2 nếu GĐ1 chưa được kiểm thử và nghiệm thu. |
| ĐK-05 | Không bắt đầu GĐ3 nếu các lỗi nghiêm trọng về dữ liệu và quyền sở hữu chưa được xử lý. |
| ĐK-06 | Không thay đổi khóa dữ liệu cũ nếu chưa có phương án tương thích và kiểm thử. |
| ĐK-07 | Mỗi giai đoạn phải có mã nguồn, báo cáo kiểm thử và bản thử nghiệm riêng. |
| ĐK-08 | Phải có khả năng quay lại phiên bản trước nếu phát hiện lỗi. |
| ĐK-09 | Mọi chức năng chưa được chạy trong SketchUp thật phải ghi CHƯA XÁC MINH. |
| ĐK-10 | Không tuyên bố tương thích SketchUp 2022–2026 khi chưa kiểm thử trên các phiên bản tương ứng. |
| ĐK-11 | Hiện tại tôi chỉ duyệt GĐ0 và kiến trúc, lộ trình phát triển. |
| ĐK-12 | Tôi CHƯA cho phép triển khai GĐ1 ngay lập tức. Trước tiên hãy hoàn thiện và gửi lại DEVELOPMENT_ROADMAP.md và REGRESSION_TEST_PLAN.md phiên bản cuối cùng, bảo đảm tất cả bốn quyết định trên đã được phản ánh chính xác. |
| ĐK-13 | Sau khi tôi kiểm tra và xác nhận lần cuối, mới được bắt đầu GĐ1. |
| ĐK-14 | Không tự ý chuyển sang giai đoạn tiếp theo khi chưa có phê duyệt. |

Điều kiện ĐK-05 bị cắt ở cuối tin nhắn thứ nhất và được gửi đủ ở đầu tin nhắn thứ hai. Bảng dùng câu đủ.

## 3. Kết quả đối chiếu

| Phép so | Kết quả |
|---|---|
| 18 mục ở `DEVELOPMENT_ROADMAP.md` 2.1, mục 1.1, so bằng chương trình với hai tin nhắn đọc lại từ kênh | Trùng từng ký tự, 18 trên 18 |
| 18 mục ở bản 2.0 với bản 2.1 | Không đổi |
| Phạm vi từng giai đoạn, bản 2.0 với 2.1 | Giữ nguyên, trừ một chỗ chờ bạn chốt: phần ghi ID mới cho bản sao của BUG-18 làm ở GĐ2 thay vì GĐ1 (điểm C2). `backup` ở GĐ2 có thêm lệnh khôi phục |

Phép so chỉ chứng minh câu chữ không bị sửa. Chỗ cần bạn chốt cách hiểu nằm ở `DEVELOPMENT_ROADMAP.md` mục 8.

## 4. Quyết định ngày 28/12/2026, 18:21

Bộ tài liệu 2.1 được **duyệt có điều kiện**. Nguyên văn:

| Hạng mục | Quyết định | Điều kiện |
|---|---|---|
| C1 – Backup dữ liệu cũ | Đồng ý | Sao lưu nguyên trạng data, rail, free trước lần chỉnh sửa đầu tiên; chỉ cập nhật trường liên quan đến thao tác đã xác nhận. |
| C2 – ID bản sao | Đồng ý | GĐ1 chỉ nhận diện, không ghi. Từ GĐ2 mới cấp ID riêng khi người dùng chỉnh sửa bản sao và chỉ ghi sau khi commit thành công. |
| BUG-17 | Đồng ý | Bổ sung cả hai trường hợp click trực tiếp vào thang cũ và quét trúng lan can tự do LQD_LanCan. |
| PD-1 đến PD-5 | Không chặn | Để ngoài phạm vi GĐ1, không tự ý mở rộng công việc. |
| Bộ tài liệu 2.1 | Duyệt có điều kiện | Cần ghi nhận rõ các điều kiện và cập nhật bài kiểm thử trước khi coi bộ tài liệu là bản khóa cuối cùng. |

FIX-17, nguyên văn:

> - FIX-17C: Click trực tiếp vào mặt bậc thang cũ chưa đổi tên. Lệnh click_select không được lấy mặt bậc đó làm mặt bằng để tạo thang mới.
> - FIX-17D: Quét chọn trúng lan can tự do LQD_LanCan. Các mặt nằm ngang thuộc lan can không được đưa vào tập mặt bằng.
>
> Cả hai cần kiểm tra trên đối tượng chưa đổi tên, đúng tên mặc định và sau khi lưu/mở lại file. Không được giải quyết bằng cách chỉ kiểm tra tên hiển thị; phải nhận diện đúng đối tượng thuộc plugin.

Phạm vi GĐ1, nguyên văn:

> Được phép: Làm bộ công cụ chụp BASE độc lập với plugin.
>
> Chưa được phép: Sửa mã plugin, ghi Attribute Dictionary vào mô hình, tạo Store, hoặc thay đổi hành vi của LQD Stair.

> Tôi cho phép bắt đầu GĐ1 ở phạm vi duy nhất là xây dựng bộ công cụ chụp BASE độc lập. Đây không phải là phê duyệt sửa mã plugin hay xác nhận LQD Stair đã tương thích SketchUp 2022–2026.

Cổng trước khi sửa mã, nguyên văn:

> - BAK-01, BAK-02, BAK-03: đạt.
> - SIG-01, SIG-02: đạt.
> - BASE đủ 96 trường hợp, dữ liệu và ảnh có liên kết rõ ràng.
> - Không có sai lệch chưa giải thích được.
>
> Chỉ khi các điều kiện trên đạt, chúng ta mới xem xét cho phép sửa mã plugin. Nếu có bài không đạt hoặc chưa đủ bằng chứng, phải dừng và xử lý trước.

## 5. Rà soát bộ công cụ BASE 1.0.0, ngày 28/12/2026, 21:00

Nguồn: bản rà soát của ChatGPT, bạn chuyển lại. Trạng thái: bộ công cụ **chưa nghiệm thu**, chưa được sửa mã plugin.

- Sáu vấn đề kỹ thuật đã được xử lý trong bản 1.1.0, chi tiết ở `KET_QUA_THU_GIA_LAP.md` của bộ công cụ.
- Vấn đề 3 yêu cầu ghi thuộc tính vào Attribute Dictionary của **SKP tạm**. Điều này nới một điểm của quyết định lúc 18:21 ("chưa được phép ghi Attribute Dictionary vào mô hình"), chỉ trong phạm vi bài SIG-02h: không phải file BASE, không phải model của người dùng, xóa ngay sau khi thử.
- Ngưỡng 0,01 mm giữ nguyên.

## 6. Rà soát bộ công cụ BASE 1.1.0, ngày 28/12/2026, 21:23

Nguồn: bản rà soát của ChatGPT, bạn chuyển lại. Trạng thái: **chưa nghiệm thu**.

- Chấp nhận ngoại lệ ghi Attribute Dictionary trên SKP tạm, chỉ cho SIG-02h. Tuyệt đối không ghi lên model người dùng, SKP BASE gốc hoặc plugin gốc.
- Giữ ngưỡng 0,01 mm. SketchUp không lưu được dịch chuyển 0,02 mm thì ghi CHƯA ĐỦ BẰNG CHỨNG.
- Ba điểm bổ sung (kiểm mọi SKP đã lưu, dọn dẹp độc lập, quyền sở hữu model) đã xử lý ở bản 1.2.0.
- Thứ tự tiếp theo: rà soát mã 1.2.0, chạy thử 3 trường hợp trên SketchUp 2022 thật, rồi mới chụp đủ 96.

## 7. Rà soát bộ công cụ BASE 1.2.0, ngày 28/12/2026, 21:45

Nguồn: bản rà soát của ChatGPT, bạn chuyển lại. Trạng thái: **chưa nghiệm thu**.

- Ba nhiệm vụ A, B, C đã xử lý ở bản 1.3.0. Phân loại từng yêu cầu ở `BAO_CAO_RA_SOAT_1.3.0.md` của bộ công cụ.
- Sau bản 1.3.0: dừng, chờ rà soát độc lập. Chưa cho phép chạy SketchUp 2022, chưa vào GĐ2, chưa sửa plugin.
- Giữ ngưỡng 0,01 mm, ID BASE-001 đến BASE-096 và kết quả lịch sử của 1.2.0.
