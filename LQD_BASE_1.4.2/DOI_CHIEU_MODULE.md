# Đối chiếu yêu cầu thiết kế với module và bài thử

Cột "Thiết kế" là mục trong `../thiet_ke/BASE_1.4.0/THIET_KE_LQD_BASE_1.4.0.md`. Bài T, S, D, E, F, M ở `kiem5.rb`; A, B, C ở `kiem3.rb`, `kiem4.rb`; N ở `kiem6.rb`; S1 đến S6 của 040 ở `kiem7.rb`.

| Thiết kế | Yêu cầu | Module, hàm | Bài thử |
|---|---|---|---|
| 2, P-1 | Lưu nháp trước khi `save_copy` | `vong_doi.rb` `nhan_tu_trong!` | N1-SAVE, N11-K1 |
| 2, P-2 | Chữ ký đọc sau `save_copy` | `dieu_phoi.rb` `luu_ban_sao` | N1-VE-13, N3 |
| 2, P-3; 3.4 | Không nhận dạng bằng `equal?`, `object_id`, `valid?` của model | `vong_doi.rb` `nhan_dang` | N2-9, N2-10 |
| 2, P-4 | Bắt buộc cả ba mốc | `vong_doi.rb` `loai_moc`, `chup_nghi!` | T5, T7, T8, N2-5 |
| 2, P-5 | Chỉ nhận hai mã thành công | `api_model.rb` `ma_mo`; `vong_doi.rb` `mo_tho` | N1-OPEN-1 đến 6, N1-VD-2 |
| 2, P-6; 7.2 | Không cắt khác biệt | `chup_trang_thai.rb`, `dieu_phoi.rb`, `sig02.rb` | N8 |
| 2, P-7, P-8; 5.6 | Che trước khi ghi, mã hình tính trên nội dung đã che | `cua_ra.rb` | N5, N6 |
| 2, P-9 | Ghi file nhị phân, không ghi đè | `cua_ra.rb` `file_moi` | kiem.rb "Ghi đè bị chặn" |
| 2, P-10; 4.4 | Xóa cả cặp `.skp`, `.skb`, chỉ sau khi đóng, chỉ trong sổ | `tep_tam.rb` | S9, N7-6, N9-1, N9-2, "CUỐI" |
| 2, P-11; 9.1 | Chỉ LQD_Stair được nạp | `moi_truong.rb` `extension_la`; `dieu_phoi.rb` `kiem_truoc_ca!` | N9-10, N14-EX |
| 2, P-12; 4.5 | Biến plugin | `bien_plugin.rb` | N12, N9-5 đến 7 |
| 3.1, 3.2 | Vòng đời, điều kiện từng lệnh | `vong_doi.rb`, `api_model.rb` | N1 |
| 3.2.1 | DA_LUU về NHAP | `dieu_phoi.rb` `ve_nhap!`, `kiem_sau_sua!` | N1-VE |
| 3.3 | Hai lần đọc, khác là dừng | `chup_trang_thai.rb` `on_dinh!`; `vong_doi.rb` `kiem_hai_lan!`; `dieu_phoi.rb` `kiem_mo_lai` | N1-DOC, N7-11 |
| 3.5 | Đúng một sự kiện | `vong_doi.rb` `loi_su_kien` | N1-CLOSE-4, 5; N1-OPEN-8, 9; T6 |
| 4.1, 4.2 | Trình tự ca | `dieu_phoi.rb` `viec_ca`, `dung_ca` | S8, S89, N11-K1, N1-VE-13 |
| 4.3 | Cô lập giữa hai ca | `dieu_phoi.rb` `kiem_sau_ca` | N9 |
| 4.6 | Mở bản chép, SHA256 | `vong_doi.rb` `mo_ban_sao` | N13-7, N13-8 |
| 5.1 | Ba bộ dữ liệu | `chup_trang_thai.rb` `chup`; `dieu_phoi.rb` `bo_sung` | N3, N1-OPEN-15, 16 |
| 5.2 | S1 đến S8 | `dieu_phoi.rb` `loi_delta`, `loi_doc_lai` | N1-OPEN-14 đến 16, N4-V, kiem4 nhóm A |
| 5.3, 5.4 | GSU | `gsu.rb` | N3-D, N4 |
| 5.5 | SIG-02 chín bài, lưu qua chuỗi A, B | `sig02.rb` | kiem.rb, kiem3 và kiem4 nhóm B |
| 6.1 | Quyền sở hữu | `vong_doi.rb` | S10, T10, C, M |
| 6.2 | L1 đến L5, L2 dừng lượt | `cua_ra.rb` `loai_loi`; `dieu_phoi.rb` `ket_l2`, `ghi_dut`, `giai_phong` | N7-12 đến 15, N3, S11 |
| 6.2.1 | Chín điều kiện | `dieu_phoi.rb` `dieu_kien_l1`; điều 9 ở `chup_nghi!` | N7-1 đến N7-11 |
| 6.4 | BAK-01 tính lại từ số liệu | `dieu_phoi.rb` `thieu_sig01`, `tinh_lai_delta` | N13-19 đến 22 |
| 6.5 | BAK-03 16 bước | `dieu_phoi.rb` `thieu_bak03`, `bak03_mot_cap` | N13-1 đến 18 |
| 7.3, 7.4 | Bản công khai, một mã cam kết | `cong_khai.rb` | N5-CK |
| 7.5 | Nhật ký trước, sau API | `api_model.rb` `NhatKyApi` | N11 |
| 8 | Ba file giữ nguyên từng byte | | `sha256sum`, báo cáo mục 6 |
| 9 | Bảng 80 lần, 36 lần để yên, chu trình đầy đủ, 252 lệnh | `thu_moi_truong.rb` | D, N14 |
| 14.2 | Lệnh 2 năm ca, BASE-082 cuối, rồi SIG-02 | `dieu_phoi.rb` `CHUP_THU`, `chay_tiep`, `chay_sig02` | N14-L2, L2a, L2b; N4-C7a, C7b |
| 14.2 | Kết luận riêng của lệnh 2: thiếu ca hoặc SIG-02 không đủ chín bài thì KHÔNG ĐẠT | `dieu_phoi.rb` `so_lieu_lenh_2`, `xet_chup_thu`; `chot_lenh_2.rb` | N14-L2c đến L2l; KN-167 đến KN-174 |

Yêu cầu ở `trao_doi/040` và `trao_doi/042` (thiết kế `../thiet_ke/BASE_1.4.1/`):

| Yêu cầu | Module, hàm | Bài thử | Kiểm ngược |
|---|---|---|---|
| S-1 danh sách giữ lại | `tep_tam.rb` `giu_tep?`, `ly_do_khong_xoa`, `xoa_tam`; `vong_doi.rb` `dong_model` | S1-01 đến S1-18 | KN-175 đến 180 |
| S-2 Console | `cua_ra.rb` `console` | S2-01 đến S2-09 | KN-181 đến 184 |
| S-3 kết quả dọn dẹp | `tep_tam.rb` `ghi_lan_don`, `don_tam`, `ket_qua_don`, `cau_don`; `thu_moi_truong.rb` `ghi_don`, `ket_thuc`; `dieu_phoi.rb` `bao_dut` | S3-01 đến S3-21 | KN-185 đến 195 |
| S-4 mất, đổi, không đọc được | `thu_moi_truong.rb` `loi_tep`, `kiem_tep!` | S4-01 đến S4-10 | KN-196 đến 198 |
| FIX-01 trình tự ghi | `thu_moi_truong.rb` `chot` và các hàm đi kèm; `cua_ra.rb` `chu_json` | S3-22, S3-29 đến S3-39 | KN-199 đến 209 |
| FIX-02 người dùng dừng | `thu_moi_truong.rb` `do_moi_truong`, `ket_luan`, `da_lam` | S3-16, S3-27, S3-28 | KN-210 đến 213, KN-194 |
| FIX-03 không xác minh được | `tep_tam.rb` `trang_thai_tep`, `xoa_tam`, `tep_trong_tam`, `don_tam`, `dang_ky`; `thu_moi_truong.rb` `loi_tep`, `kiem_tep!` | S3-23, 24, 40 đến 42; S4-11 đến S4-16 | KN-214 đến 224 |
| FIX-04 Interrupt | `thu_moi_truong.rb` `hong`; `dieu_phoi.rb` `bao_an_toan`, `bao_dut` | S3-15, 25, 26 | KN-225 đến 227 |
| FIX-05 lỗi Console | `cua_ra.rb` `console`, `bao_loi_console`; `vong_doi.rb` `bat_dau_phien!` | S2-05, 07, 10, 11, 12 | KN-228 đến 230 |
| S-5 đường dẫn Windows | `kiem_thu_gia_lap/gia_lap.rb` | S5-01 đến S5-05, S1-16 | S1-16 |
| S-6 đối chiếu API | `../thiet_ke/BASE_1.4.1/DOI_CHIEU_API_THAT.md` | S6-01 đến S6-11 | |

Yêu cầu ở `trao_doi/044` câu 2, `trao_doi/046`, `trao_doi/048` và `trao_doi/050` (thiết kế `../thiet_ke/BASE_1.4.2/`):

| Yêu cầu | Module, hàm | Bài thử |
|---|---|---|
| Lệnh 2 có kết luận có thẩm quyền | `chot_lenh_2.rb` `chot`, `doc`; `bao_cao.rb` | C1-01, 05 đến 08; C3-10 đến C3-20 |
| Manifest chứa SHA256 của kết luận, ghi trước kết luận | `ghi_bang` | C1-02 đến C1-04, C2-02 đến C2-04, C2-18 |
| FIX-01: đọc phải kiểm cả thư mục, một quy tắc liệt kê | `danh_sach`, `ngoai_le`, `lech_thu_muc`, `doc` | C6-01 đến C6-17, C6-21, C3-07, C3-08 |
| FIX-01: lượt đã chốt ĐẠT không bị lệnh khác ghi vào | `dieu_phoi.rb` `chan_lenh_2_da_dat?`, `ket_hang` | C6-18 đến C6-20, C7-17 |
| FIX-02: điểm chốt rõ ràng, không phải hạ file đã ghi | `mot_dot`, `doi_ten`, `chay` | C7-01 đến C7-05, C7-10 đến C7-18, C7-23, C2-05 đến C2-11 |
| FIX-02: hộp thoại, công cụ, người đọc độc lập nói cùng một điều | `doc_lai`, `cau` | mọi bài qua `nhat_quan?`; C7-06 đến C7-09, C7-21 |
| FIX-04: `chay.rb` nạp module | `chay.rb` | C8-00 đến C8-07 |
| Kiểm môi trường của lệnh 2 | `thu_moi_truong.rb` (không đổi), `dieu_phoi.rb` `so_lieu_lenh_2` | C9-01 đến C9-05, C4-10, C4-11 |
| Lỗi Console trước điểm chốt là dừng và KHÔNG ĐẠT | `dieu_phoi.rb` `kem_console`, `thu_console!`; `chot_lenh_2.rb` `xet_console`, `mot_dot` | C10-01 đến C10-11, C10-17 đến C10-19, C7-20 |
| Lỗi ở thao tác phụ sau điểm chốt không đổi kết luận, có báo | `dieu_phoi.rb` `xet_chup_thu`, `ket_lenh_2` | C10-12 đến C10-16 |
| Dừng, đứt, bị ngắt | `chay`, `dieu_phoi.rb` `xet_chup_thu`, `ket_lenh_2` | C4, C7-12 đến C7-18 |
| Chỉ sửa trong phạm vi được giao | | C5, C8-03 |

Yêu cầu riêng ở `trao_doi/034`, mục 3.2:

| Yêu cầu | Bài |
|---|---|
| Đối tượng Model không đổi khi thay model | N2-10; mặc định của mọi bài trong `kiem5.rb`, `kiem6.rb` |
| `save_copy` đòi model đã lưu | N1-SC-7, mọi ca |
| `save_copy` khi đang sửa có thể thêm GSU | N1-VE-13, N3-D2 |
| `save` tạo `.skb` | S9, kiem4 "Người dùng ... giữ nguyên phần đã sửa" |
| File đang mở bị khóa ghi | Giả lập từ chối mở để ghi và từ chối xóa; "CUỐI" |
| Mở đè MK, BS | N14-MK, N14-BS, T8 |
| Hai lần đọc không ổn định phải dừng | N1-DOC-1 đến 6 |
| GSU sai vị trí | N4-A, N4-B, N4-R |
| Không lộ dữ liệu | N5 |
| Lỗi ghi nhật ký trước, sau | N11-T, N11-S |
| Biến plugin và entity cũ | N12-4 đến 7, N12-11 |
| BAK-03 không mở thêm file sau lỗi | N13-5 đến 16 |
| Không cắt danh sách | N8 |
| Gỡ từng lớp bảo vệ | `ket_qua_kiem_thu/kiem_nguoc.txt` |

**Chỗ khác câu chữ của thiết kế:** bằng chứng lệnh 1 nằm ở `KIEM_MOI_TRUONG_<thời gian>/<ID>.json` thay cho `kiem_moi_truong/<ID>.json`, vì lệnh 1 chạy trước khi có thư mục lượt.
