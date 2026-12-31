# Bảng thay đổi LQD BASE 1.4.0 → 1.4.1

## Mã công cụ (`ma/`)

| File | Sửa gì | Vì sao | Bài chứng minh |
|---|---|---|---|
| `tep_tam.rb` | `giu_tep?`; `ly_do_khong_xoa`; sổ dọn dẹp; kết luận ba trạng thái; `don_tam` nêu loại lỗi | S-1, S-3 | S1-01 đến S1-18, S3 |
| `vong_doi.rb` | `dong_model` dùng `giu_tep?`, không bỏ qua kết quả của `xoa_tam`; đặt lại sổ khi bắt đầu phiên | S-1, S-3 | S1-12 đến S1-17, S3-07, S3-09 |
| `cua_ra.rb` | `console` dùng `write`, không ném lỗi | S-2 | S2 |
| `thu_moi_truong.rb` | `loi_tep` ba loại lỗi; `ghi_don`, `ket_thuc`; dọn xong mới ghi kết luận | S-3, S-4 | S3, S4 |
| `dieu_phoi.rb` | Truyền kết quả dọn dẹp cho nơi báo lượt đứt; lệnh 2 và BAK-03 cũng nhận; hộp thoại lệnh 1 đạt có dòng dọn dẹp | S-3 | S3-01, S3-20, N14-L2j |
| `sig02.rb` | Chỉ thêm tên bước "SIG-02" cho sổ dọn dẹp | S-3 | |
| `moi_truong.rb` | `PHIEN_BAN` thành 1.4.1 | Nhận diện phiên bản | |

### Lượt 042: FIX-01 đến FIX-05, vẫn là 1.4.1

| File | Sửa gì | Vì sao | Bài chứng minh |
|---|---|---|---|
| `thu_moi_truong.rb` | `chot`, `noi_dung`, `ghi_dung`, `ghi_manifest`, `ghi_lai_khong_dat` thay `ghi_ket_qua`; chỉ công nhận đã đạt sau khi chốt | FIX-01 | S3-22, S3-29 đến S3-39 |
| `thu_moi_truong.rb` | Người dùng dừng: đi qua `ket_thuc`; `trang_thai`, `da_lam` | FIX-02 | S3-16, S3-27, S3-28 |
| `tep_tam.rb` | `trang_thai_tep`, `trang_thai_cho` thay `con_tep?`; `xoa_tam`, `tep_trong_tam`, `don_tam`, `dang_ky` phân biệt "không có" với "không xác minh được" | FIX-03 | S3-23, 24, 40 đến 42; S4-11, 12, 15, 16 |
| `thu_moi_truong.rb` | `loi_tep` thêm loại "không xác minh được"; `kiem_tep!` nêu đủ dù không liệt kê được thư mục | FIX-03 | S4-11, 13, 14 |
| `vong_doi.rb` | Cờ `da_xoa_ban_chep` chỉ là true khi chắc chắn không còn; đặt lại lỗi Console khi mở phiên | FIX-03, FIX-05 | S2-11 |
| `dieu_phoi.rb` | `bao_an_toan`; in lỗi ra Console trước khi ghi bằng chứng; `loi_console` ở `DUT` và nhật ký | FIX-04, FIX-05 | S3-15, 25, 26; S2-12 |
| `cua_ra.rb` | Đếm lỗi Console theo phiên; `chu_json` để tính SHA256 trước khi ghi | FIX-01, FIX-05 | S2-05, S2-10, S2-11 |

`File.exist?` còn lại trong `ma/` là các phép hỏi "có file bắt buộc không"; trả false thì thành lỗi hoặc không đạt, không dẫn tới kết luận sạch.

Không đổi một byte: `danh_sach.rb`, `mat_bang.rb`, `thuc_hien.rb`, `chu_ky.rb`, `gsu.rb`, `chup_trang_thai.rb`, `trang_thai.rb`, `api_model.rb`, `model_dau.rb`, `bien_plugin.rb`, `giao_dien.rb`, `ghi.rb`, `bao_cao.rb`, `cong_khai.rb`, `goc/`. `chay.rb` chỉ đổi hai dòng chú thích.

## Mọi chỗ dùng `@giu_tep` và mọi phép so đường dẫn

| Chỗ | Trước | Nay |
|---|---|---|
| `vong_doi.rb` `dong_model` | Trừ mảng, chuỗi nguyên văn | `giu_tep?` |
| `tep_tam.rb` `xoa_tam` | `include?`, chuỗi nguyên văn | `giu_tep?` |
| `thu_moi_truong.rb`, `dieu_phoi.rb` | Chỉ gán danh sách, không so | Không đổi |
| `tep_tam.rb` sổ tệp, thư mục tạm, tệp đang mở, tệp lạ | Đã qua `chuan_path` | Không đổi |
| `vong_doi.rb`, `api_model.rb`: so `model.path` với đường dẫn vừa mở, sự kiện, nhật ký | Đã qua `chuan_path` | Không đổi |
| `vong_doi.rb` `ghi_dang_mo`; `dieu_phoi.rb` `lan_luu[:path] == path` | So hai chuỗi cùng do công cụ tạo, không có `model.path` | Không đổi |
| `dieu_phoi.rb` `luu_ban_sao` | So hai lần đọc `model.path` với nhau | Không đổi |

## Bài thử

| File | Sửa gì |
|---|---|
| `gia_lap.rb` | S-5, S-6. Thêm: phiên bản giả lập 22.0.316 như máy thật |
| `kiem7.rb` | Mới: S1 đến S6. Lượt 042: mở rộng S2-05, S2-07, S3-15, S3-16, thêm 32 bài |
| `kiem.rb`, `kiem4.rb`, `kiem5.rb`, `kiem6.rb`, `khung.rb` | Chỗ bài thử **tự đọc** `model.path` rồi tìm chữ `/nhap_`, `/tam_` thì đổi về `/` trước khi tìm. `kiem6.rb` bắt Console ở `write`. **Không đổi kỳ vọng, số bài hay ID nào** |
| `kiem_nguoc.py` | 4 phép cũ trỏ lại vào đoạn mã mới, cùng lớp bảo vệ; thêm 24 phép. Lượt 042: 3 phép trong số 24 trỏ lại, thêm 32 phép F1 đến F5 |

Diff đầy đủ: `trao_doi/041_diff_so_voi_1.4.0.diff`.
