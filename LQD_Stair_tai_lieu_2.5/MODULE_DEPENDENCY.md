# MODULE_DEPENDENCY: phụ thuộc giữa các module

Căn cứ: đọc lời gọi trong mã nguồn 1.30.1. Mũi tên nghĩa là "gọi tới".

## 1. Phụ thuộc hiện tại

```mermaid
flowchart TD
  loader["LQD_Stair.rb<br/>khởi chạy"] --> main["main.rb<br/>PickTool, build_stair"]
  main --> type_dialog["type_dialog.rb"]
  main --> mesh["mesh.rb"]
  main --> frame["frame.rb"]
  main --> rail["rail.rb"]
  main --> edit["edit.rb"]
  main --> posts["posts.rb"]
  main --> free_rail["free_rail.rb"]
  main --> rail_dialog["rail_dialog.rb"]
  frame --> mesh
  frame --> rail
  frame --> main
  rail --> main
  rail --> mesh
  preview["preview.rb"] --> rail
  edit --> main
  edit --> rail
  edit --> free_rail
  posts --> edit
  posts --> mesh
  posts --> rail
  posts --> preview
  posts --> free_rail
  free_rail --> edit
  free_rail --> main
  free_rail --> rail
  free_rail --> preview
  rail_dialog --> edit
  rail_dialog --> main
  rail_dialog --> posts
  rail_dialog --> kit["kit.rb"]
  rail_dialog --> rail
  kit --> edit
  kit --> rail
  kit --> rail_dialog
```

## 2. Lời gọi cụ thể

| Từ | Tới | Hàm hoặc hằng được dùng |
|---|---|---|
| `main.rb` | `mesh.rb` | `concrete`, `solid_stair`, `zigzag`, `outline`, `miter`, `rail_path`, `turn` |
| `main.rb` | `frame.rb` | `SPECS`, `thickness`, `build` |
| `main.rb` | `rail.rb` | `build`, `corner_style`, `user_items`, các danh sách mẫu |
| `main.rb` | `edit.rb` | `save_rail_options`, `save_song` |
| `main.rb` | `type_dialog.rb` | `show` |
| `main.rb` | `posts.rb`, `rail_dialog.rb`, `free_rail.rb` | `place_posts`, `change_rails`, `FreeRailTool` |
| `frame.rb` | `mesh.rb` | `rail_path`, `smooth_winder` |
| `frame.rb` | `rail.rb` | `box2`, `simplify`, `sweep_piece`, `tube` |
| `frame.rb` | `main.rb` | `layer_group` |
| `rail.rb` | `main.rb` | `add_face_safe`, `fix_normals` |
| `rail.rb` | `mesh.rb` | `seg_dist` |
| `edit.rb` | `main.rb` | `add_rails` |
| `edit.rb` | `free_rail.rb` | `free?`, `points`, `build` |
| `edit.rb` | `rail.rb` | Đường dẫn và đọc thư viện, `flatten_profile` |
| `posts.rb` | `edit.rb` | `selected_stair`, `rail_options`, `replace_rails` |
| `posts.rb` | `mesh.rb`, `rail.rb`, `preview.rb` | `rail_path`, `auto_spots`, `wire`, `snap` |
| `kit.rb` | `edit.rb`, `rail_dialog.rb` | `item_path`, `song_name`, `rail_choices` |
| `free_rail.rb` | `rail.rb`, `preview.rb` | `run`, `place`, `resolve`, `stations`, `wire_run`, `wire_post` |
| `free_rail.rb` | `main.rb`, `edit.rb` | `PickTool#defaults`, `selected_stair`, `rail_options`, `save_rail_options` |
| `rail_dialog.rb` | `edit.rb` | `replace_rails`, `rail_options`, `selected_stair`, `change_root`, `song_thumb` |
| `rail_dialog.rb` | `main.rb`, `posts.rb`, `kit.rb` | `PickTool#defaults`, `RAILS`, `place_posts`, `KitTool` |

`mesh.rb` và `type_dialog.rb` không gọi file nào khác của plugin.

## 3. Nhận xét

- **`mesh.rb` là lõi sạch nhất.** Nó không gọi SketchUp, nên kiểm thử được bên ngoài.
- **Có phụ thuộc vòng.** Ví dụ `main.rb` và `rail.rb` gọi lẫn nhau, `rail_dialog.rb` và `kit.rb` cũng vậy. Mã vẫn chạy vì lời gọi chỉ xảy ra sau khi đã nạp đủ file.
- **`main.rb` gánh hai việc:** công cụ dựng thang và các hàm tiện ích dùng chung như `layer_group`, `add_face_safe`, `fix_normals`.
- **Mặc định nằm trong một công cụ.** `PickTool#defaults` được ba file dùng, và nhớ lần dựng gần nhất qua `@@last` (`main.rb:615-623`). Đây là nguồn của BUG-04.
- **Nạp theo tên file.** `preview.rb` bổ sung hàm vào module `Rail`, nên phải nạp sau `rail.rb`.

## 4. Phụ thuộc đề xuất

Module mới chỉ gọi xuống module cũ. Module cũ chỉ biết tới `Steel` ở các điểm nối vẽ trong sơ đồ.

```mermaid
flowchart TD
  subgraph old["Đang có"]
    main["main.rb"]
    type_dialog["type_dialog.rb"]
    edit["edit.rb"]
    free_rail["free_rail.rb"]
    mesh["mesh.rb"]
    frame["frame.rb"]
    rail["rail.rb"]
  end
  subgraph steel["LQD_Stair::Steel"]
    editor["Editor"]
    updater["Updater"]
    factory["Factory"]
    stringer["Stringer"]
    tread["Tread"]
    landing["Landing"]
    connection["Connection"]
    geometry["Geometry"]
    store["Store"]
    ownership["Ownership"]
  end
  main -->|"kiểu thép"| factory
  main -->|"lệnh Sửa thang"| editor
  edit -->|"tìm lan can để xóa"| ownership
  main -->|"đánh dấu lan can"| ownership
  free_rail -->|"đánh dấu lan can"| ownership
  editor --> store
  editor --> updater
  updater --> factory
  updater --> ownership
  updater --> store
  updater -->|"add_rails"| main
  factory --> stringer
  factory --> tread
  factory --> landing
  factory --> connection
  factory --> store
  factory --> ownership
  stringer --> geometry
  tread --> geometry
  landing --> geometry
  connection --> geometry
  geometry --> mesh
  stringer --> rail
  factory -->|"ba kiểu sắt cũ"| frame
  tread -->|"floating_tread"| main
```

Quy tắc giữ cho sơ đồ này đúng:

1. `Geometry` không gọi SketchUp, để kiểm thử được bên ngoài.
2. `mesh.rb`, `frame.rb`, `preview.rb`, `kit.rb` không gọi vào `Steel`. `main.rb` và `free_rail.rb` được gọi `Ownership` để đánh dấu lan can khi dựng.
3. Chỉ `Ownership` được quyết định vật nào được xóa.
4. Chỉ `Store` được đọc và ghi khóa `steel`.
5. Chỉ `Updater` mở thao tác Undo khi sửa. Các module dựng hình không tự mở thao tác.
