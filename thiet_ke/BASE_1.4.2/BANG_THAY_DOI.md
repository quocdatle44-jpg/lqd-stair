# Bảng thay đổi LQD BASE 1.4.1 → 1.4.2

| File trong `ma/` | Sửa gì | Bài chứng minh |
|---|---|---|
| `chot_lenh_2.rb` | **Mới.** Lập bảng SHA256, chốt, đọc lại, hạ kết luận; cách đọc duy nhất `ChotLenh2.doc` | C1 đến C4 |
| `dieu_phoi.rb` | `chay_tiep`: lệnh 2 kết thúc qua `ket_lenh_2`. `xet_chup_thu` tách phần tính số liệu thành `so_lieu_lenh_2`, giữ nguyên các điều kiện cũ, thêm điều kiện kiểm môi trường. Lệnh 3, 4 không đổi | C1-12, C4, N14-L2 |
| `bao_cao.rb` | Dòng "Lệnh 2" lấy từ file có thẩm quyền; thêm nhãn CHƯA CHỐT | C1-07, C1-08 |
| `moi_truong.rb` | Chỉ số phiên bản | C5-02 |

`chay.rb`: số phiên bản và nạp thêm `chot_lenh_2.rb`. **Mọi file còn lại trong `ma/`, gồm toàn bộ mã của lệnh 1, giống hệt 1.4.1 từng byte** (C5-01), và `goc/` cũng vậy (C5-03).

## Khác biệt nhìn thấy được

- Hộp thoại cuối của lệnh 2 không còn câu "Đã chụp n/96"; thay bằng số ca đạt trên năm.
- Báo cáo viết trong lệnh 2 ghi CHƯA CHỐT ở dòng lệnh 2, vì viết trước khi chốt. Bài cũ N14-L2c có tên "kết luận ĐẠT ở file, hộp thoại và báo cáo"; phép kiểm của nó ở báo cáo chỉ là có dòng đó, nên vẫn đạt và không bị sửa.
- Lượt lệnh 2 bị đứt nay có `SHA256SUMS_01.txt` và `KET_QUA_LENH_2.json`.

## Bài thử

`kiem8.rb` mới, nhóm C1 đến C5. `kiem_nguoc.py` thêm 40 phép "L2", và trỏ lại một phép cũ vì đoạn mã nó nhắm tới nay có ở hai chỗ. Không sửa bài, kỳ vọng, ID hay số bài nào của các file cũ.
