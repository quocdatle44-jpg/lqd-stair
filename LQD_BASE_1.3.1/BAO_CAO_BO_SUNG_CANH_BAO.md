# Báo cáo ngắn: bổ sung cảnh báo trước kiểm môi trường thật

LQD BASE 1.3.1. Ngày 29/12/2026. So với commit `3d9addef7cc2c25e839ed41475166e61ddadd745`.

## Đã làm

Hộp xác nhận model đang mở có thêm đoạn:

> CẢNH BÁO: CÓ HAI LOẠI DỮ LIỆU CÔNG CỤ KHÔNG KIỂM TRA ĐƯỢC:
> - Hệ phân loại (classification) đã nạp vào model
> - Hình watermark trong style
>
> Nếu model này có, công cụ KHÔNG phát hiện ra và chúng SẼ MẤT, không lấy lại được từ model này. Không chắc thì bấm Cancel, tự kiểm tra hoặc lưu model trước.

Đoạn này nằm trong hộp thứ nhất. Ô gõ `DONG` chỉ hiện sau khi người dùng bấm OK ở hộp đó. Hàm được sửa là `hoi_xac_nhan` trong `ma/model_dau.rb`; hàm này thuộc `LqdBase`, không thuộc `ModelDau`.

## Kết quả thử

| Bộ | Loại | Đạt | Hỏng |
|---|---|---|---|
| Bài cảnh báo, nhóm M11 (mới) | Giả lập | 6 | 0 |
| Các bài khác về model đang mở, nhóm M1 đến M10 | Giả lập | 92 | 0 |
| 262 bài của 1.3.1 | Giả lập | 262 | 0 |
| 155 bài hồi quy | 148 giả lập, 7 Ruby thuần | 155 | 0 |
| SketchUp 2022 | Kiểm thử SketchUp thật | **CHƯA CHẠY** | |

M11 thử cả 5 lối vào (lệnh 1, 2, 3, 4, 6): cảnh báo hiện đủ, trước ô gõ `DONG`, lúc đó model chưa bị đụng tới. Bài thứ sáu: bấm Cancel thì ô gõ không hiện, model nguyên vẹn.

Kiểm ngược: bỏ từng dòng cảnh báo, cả 2 lần M11 đều báo hỏng.

Từng bài: `ket_qua_kiem_thu/sua_model_dau_kiem5_nhom_M.txt`. Một số bài hồi quy chạy đủ 96 trường hợp trong giả lập; đó là bài thử của mã, không phải chụp BASE.

## Xác nhận phạm vi

- Trong `ma/`, chỉ `model_dau.rb` đổi, và chỉ thêm 3 dòng chữ vào nội dung hộp thoại. Không xóa hay sửa dòng nào khác.
- Không đổi: phép kiểm model trống, cơ chế cấp quyền, quyền một lần, `equal?`, T4/T5, P2, vòng đời model, chữ ký BASE, ngưỡng 0,01 mm, 96 ID.
- Không đổi: plugin, RBZ, `LQD_BASE_1.2.0/`, `LQD_BASE_1.3.0/`.
- File khác có đổi: `kiem5.rb` và `kiem_nguoc.py` (thêm bài), `kiem_thu_gia_lap/README.md` (số bài), file kết quả, `CHANGELOG.md`, `README.md` (thêm dòng dẫn tới báo cáo này), `SHA256SUMS.txt`.
- Diff: `THAY_DOI_SO_VOI_3d9adde.diff`.
- Không chạy SketchUp thật, không chụp BASE, không chạy bước 2 hay bước 3 trên SketchUp, không bắt đầu GĐ2.
