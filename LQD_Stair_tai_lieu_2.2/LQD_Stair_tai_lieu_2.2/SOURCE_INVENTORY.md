# SOURCE_INVENTORY: danh sách và mô tả mã nguồn

Gói `LQD_Stair_v1_30_1.rbz` có 23 file: 12 file Ruby (4.499 dòng) và 11 ảnh PNG. Mọi file đều mở và đọc được.

- Kích thước gói: 85.494 byte. Tổng sau giải nén: 207.307 byte.
- SHA256 của gói: `f135a7dbfa6a869865c3cf65c51b0857a01fd7d3056a3760fd8448ff8fd821b1`
- Phiên bản khai trong mã: 1.30.1 (`LQD_Stair.rb:7`).
- SHA256 từng file: `SHA256_MANIFEST.txt`.

## 1. Những loại file không có

- Không có file HTML, CSS hay JavaScript riêng. Ba giao diện nằm trong chuỗi Ruby: `SONG_HTML` (`edit.rb:71-168`), `RAIL_HTML` (`rail_dialog.rb:6-181`) và `TypeDialog.html` (`type_dialog.rb:108-133`).
- Không có thư viện đi kèm. Mã chỉ dùng `sketchup.rb`, `extensions.rb` của SketchUp và `json`, `fileutils` của Ruby.
- Không có file chữ ký, file ngôn ngữ, file kiểm thử, README hay file `.skp` mẫu.
- Không có lệnh gọi mạng, `eval` hay lệnh hệ thống.

## 2. File Ruby

| File | Dòng | Byte | Vai trò | Nội dung |
|---|---:|---:|---|---|
| `LQD_Stair.rb` | 10 | 368 | File khởi chạy | Đăng ký extension LQD_Stair 1.30.1, trỏ tới LQD_Stair/main |
| `LQD_Stair/edit.rb` | 334 | 15631 | Đổi lan can và thư viện | Nhận diện thang, lưu và đọc khóa rail, thay lan can; cửa sổ thư viện mẫu |
| `LQD_Stair/frame.rb` | 124 | 5102 | Dựng khung thép | Ba kiểu thang sắt: hai xương, đà ngang, trụ đỡ |
| `LQD_Stair/free_rail.rb` | 256 | 8151 | Lan can tự do | FreeRail và FreeRailTool: vẽ lan can qua các điểm |
| `LQD_Stair/kit.rb` | 212 | 7895 | Công cụ lấy bộ mẫu | KitTool: lấy tay vịn, trụ, song từ model rồi lưu vào thư viện |
| `LQD_Stair/main.rb` | 821 | 31408 | File điều phối | Nạp 10 file còn lại; nhận mặt bằng, chia bậc, dựng thang, ghi dữ liệu; tạo lệnh, menu, thanh công cụ |
| `LQD_Stair/mesh.rb` | 645 | 27756 | Hình học thuần | Lưới bê tông ba kiểu, đường tay vịn, cắt đa giác. Không gọi SketchUp |
| `LQD_Stair/posts.rb` | 268 | 9222 | Công cụ trụ | PostTool: thêm, xóa, đổi mẫu từng trụ |
| `LQD_Stair/preview.rb` | 117 | 4856 | Xem trước lan can | Khung dây cho công cụ trụ và lan can tự do. Bổ sung hàm vào module Rail |
| `LQD_Stair/rail.rb` | 1183 | 50788 | Dựng lan can | Song, tay vịn, trụ, kính; quét tiết diện; đường dẫn và đọc thư viện mẫu |
| `LQD_Stair/rail_dialog.rb` | 358 | 19445 | Bảng quản lý lan can | Giao diện HTML và xử lý nút Áp dụng |
| `LQD_Stair/type_dialog.rb` | 171 | 7575 | Hộp chọn kiểu thang | Bảy thẻ kiểu thang với hình SVG vẽ bằng mã |

## 3. Ảnh

| File | Kích thước ảnh | Byte | Dùng cho |
|---|---|---:|---|
| `LQD_Stair/icons/lqd_free_24.png` | 24x24 | 984 | Lan can tự do |
| `LQD_Stair/icons/lqd_free_32.png` | 32x32 | 1018 | Lan can tự do |
| `LQD_Stair/icons/lqd_post_24.png` | 24x24 | 840 | Vị trí trụ |
| `LQD_Stair/icons/lqd_post_32.png` | 32x32 | 1023 | Vị trí trụ |
| `LQD_Stair/icons/lqd_rail_24.png` | 24x24 | 1268 | Đổi lan can |
| `LQD_Stair/icons/lqd_rail_32.png` | 32x32 | 1676 | Đổi lan can |
| `LQD_Stair/icons/lqd_song_24.png` | 24x24 | 1142 | Thư viện lan can |
| `LQD_Stair/icons/lqd_song_32.png` | 32x32 | 1471 | Thư viện lan can |
| `LQD_Stair/icons/lqd_stair_24.png` | 24x24 | 1062 | Dựng thang |
| `LQD_Stair/icons/lqd_stair_256.png` | 256x256 | 7588 | Không thấy mã nào dùng |
| `LQD_Stair/icons/lqd_stair_32.png` | 32x32 | 1038 | Dựng thang |

## 4. Module, class và method

Có 212 method cấp module và 90 method của class. Số sau dấu hai chấm là dòng khai báo.

### `edit.rb`

- **LQD_Stair** (17): `stair?`:6, `selected_stair`:11, `save_rail_options`:16, `rail_options`:20, `replace_rails`:26, `replace_free`:53, `item_path`:170, `song_name`:175, `song_thumb`:181, `refresh_library`:190, `selected_profile`:208, `write_item`:235, `rename_item`:257, `delete_item`:272, `set_library`:283, `change_root`:289, `save_song`:310

### `frame.rb`

- **Frame** (9): `mm`:6, `i_section`:11, `box`:17, `thickness`:31, `section`:36, `pitch_line`:42, `beam_ends`:49, `height_at`:63, `build`:77

### `free_rail.rb`

- **FreeRail** (8): `free?`:6, `points`:10, `path`:14, `spots`:19, `layout`:27, `ground`:40, `build`:53, `wire`:64
- **FreeRailTool** (22): `activate`:74, `options`:84, `status`:92, `resume`:98, `deactivate`:103, `enableVCB?`:107, `onMouseMove`:111, `onLButtonDown`:121, `onLButtonDoubleClick`:126, `onReturn`:130, `onUserText`:134, `onKeyDown`:147, `onKeyUp`:160, `onCancel`:165, `point`:177, `flat`:181, `add`:185, `layout`:192, `preview`:198, `getExtents`:214, `draw`:220, `finish`:234

### `kit.rb`

- **KitTool** (21): `initialize`:13, `activate`:17, `status`:25, `resume`:29, `deactivate`:34, `pick`:39, `containers`:46, `chosen`:51, `onMouseMove`:58, `onKeyDown`:63, `onReturn`:71, `onCancel`:75, `getMenu`:79, `onLButtonDown`:84, `advance`:103, `cross`:115, `profile_of`:120, `export`:145, `save`:161, `apply_to_dialog`:186, `draw`:198

### `main.rb`

- **LQD_Stair** (33): `lerp`:16, `flat`:20, `simplify`:25, `seg_dist`:34, `dist_to_poly`:43, `orient_flight`:48, `add_face_safe`:70, `add_quad`:89, `solid`:94, `fix_normals`:109, `split_risers`:138, `expand`:150, `contact`:179, `contact_segment`:184, `chain`:207, `main_links`:227, `detect_landings`:246, `mid`:264, `ends`:269, `opposite`:279, `median_going`:289, `divided?`:294, `big_rectangle?`:300, `material`:307, `layer_group`:314, `prism`:323, `finishes`:329, `unique`:354, `clean`:359, `handrail`:371, `add_rails`:383, `floating_tread`:389, `build_stair`:407
- **PickTool** (24): `activate`:477, `update`:488, `resume`:503, `deactivate`:507, `onCancel`:511, `onKeyDown`:522, `collect`:530, `find`:545, `add`:549, `onLButtonDown`:554, `onMouseMove`:560, `onLButtonUp`:566, `box_select`:578, `click_select`:592, `defaults`:615, `ask`:625, `input`:639, `ask_rail`:646, `onReturn`:671, `build_chosen`:690, `getMenu`:709, `pick_height`:721, `draw`:731, `draw_arrow`:755

### `mesh.rb`

- **Mesh** (28): `same`:8, `seg_dist`:12, `cross`:21, `length`:27, `planar?`:31, `triangulate`:38, `outline`:47, `miter`:60, `clip`:86, `area`:103, `convex?`:107, `frame`:116, `cut_cell`:128, `weld`:183, `height_at`:199, `concrete`:220, `solid_stair`:311, `zigzag`:319, `side_path`:341, `rail_path`:372, `winders`:394, `u_turns`:415, `smooth_winder`:426, `step_winder`:460, `offset_inside`:515, `turn`:544, `corners`:552, `mesh`:572

### `posts.rb`

- **PostTool** (23): `initialize`:8, `load_stair_paths`:28, `activate`:38, `resume`:44, `deactivate`:48, `onCancel`:52, `world`:56, `post_line`:61, `screen_near`:67, `find`:79, `onMouseMove`:106, `onLButtonDown`:112, `onReturn`:121, `apply`:125, `set_kind`:131, `post_menu`:141, `getMenu`:157, `remember`:174, `undo`:178, `onKeyDown`:185, `wire`:197, `getExtents`:209, `draw`:218
- **LQD_Stair** (1): `place_posts`:253

### `preview.rb`

- **Rail** (7): `post_half`:6, `spot_half`:14, `wire_post`:18, `wire_rail`:31, `wire_run`:51, `wire`:71, `snap`:109

### `rail.rb`

- **Rail** (83): `default_root`:33, `custom_root`:39, `root=`:44, `root`:49, `library`:54, `copy_library`:61, `ext`:81, `user_items`:85, `read_profile`:90, `user_section`:97, `flatten_profile`:106, `place_user`:120, `mm`:133, `circle`:137, `box2`:141, `section`:146, `shape`:161, `sub`:182, `add`:183, `dot`:184, `unit`:186, `simplify`:192, `clean_line`:203, `fillet`:215, `shaped?`:249, `corner_style`:257, `sharp?`:263, `centerline`:268, `wreath`:281, `round_upright_bends`:334, `twist`:365, `upright?`:385, `split_upright`:391, `ease`:416, `sweep`:457, `join_posts`:473, `join_end`:480, `join_pieces`:500, `upright_section`:525, `sweep_piece`:532, `rail_lines`:578, `low?`:598, `bars`:604, `top`:615, `follow`:623, `foot`:652, `bar_sweep`:658, `handrail`:666, `stations`:671, `tread_runs`:686, `step_pitch`:693, `step_stations`:700, `turns`:724, `along?`:742, `material`:748, `point`:757, `tube`:762, `definition`:784, `oval_definition`:807, `place_oval`:844, `place`:854, `build`:870, `stepped?`:909, `end_kind`:915, `resolve`:921, `post_kind`:933, `auto_spots`:939, `floor_spot`:972, `top_rise`:984, `end_spot`:992, `end_link`:1004, `floor_link`:1014, `turn`:1022, `run`:1029, `plant`:1049, `tread_at`:1057, `tread_feet`:1074, `clear_index`:1120, `spaced`:1134, `feet`:1143, `clear_of_posts`:1150, `tread_z`:1157, `glass`:1162

### `rail_dialog.rb`

- **LQD_Stair** (13): `hex`:183, `silhouette`:188, `song_picture`:196, `gallery_item`:219, `show_gallery`:241, `switch_folder`:252, `rail_choices`:259, `current_rails`:271, `show_rails`:281, `rail_input`:295, `apply_rails`:306, `dialog_stair`:317, `change_rails`:324

### `type_dialog.rb`

- **TypeDialog** (13): `project`:20, `shade`:24, `face`:28, `prism`:34, `x0`:50, `steps`:54, `tread`:58, `stringer`:63, `drawing`:68, `flange`:102, `html`:108, `show`:136, `once`:162

## 5. Thứ tự nạp

`LQD_Stair.rb` đăng ký extension. Khi SketchUp bật extension, `main.rb` nạp lần lượt: `mesh`, `rail`, `preview`, `edit`, `posts`, `kit`, `free_rail`, `rail_dialog`, `frame`, `type_dialog`, `json` (`main.rb:2-12`). Lệnh và thanh công cụ được tạo một lần nhờ `file_loaded?` (`main.rb:777-820`).

## 6. Dữ liệu plugin tạo ra ngoài gói

| Nơi lưu | Nội dung | Mã |
|---|---|---|
| `Documents/LQD_Stair/Song`, `Tru` | Mẫu song, trụ dạng `.skp` | `rail.rb:33-58`, `edit.rb:235-255` |
| `Documents/LQD_Stair/TayVin` | Tiết diện tay vịn dạng `.json` | `rail.rb:81-102` |
| Cài đặt SketchUp, mục `LQD_Stair`, khóa `library_dir` | Thư mục thư viện người dùng chọn | `rail.rb:39-46` |
| Thư mục tạm, `lqd_song_thumb.png` | Ảnh xem trước | `edit.rb:181-188` |
| Thuộc tính trong file `.skp` của model | Khóa `data`, `rail`, `free` | `main.rb:461`, `edit.rb:17`, `free_rail.rb:243` |
