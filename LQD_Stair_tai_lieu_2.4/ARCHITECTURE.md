# ARCHITECTURE: kiến trúc hiện tại và đề xuất

## 1. Kiến trúc hiện tại

```mermaid
flowchart TB
  subgraph ui["Giao diện và công cụ"]
    pick["PickTool, TypeDialog<br/>dựng thang"]
    railui["Bảng lan can, PostTool, KitTool<br/>sửa lan can"]
    freeui["FreeRailTool<br/>lan can tự do"]
  end
  subgraph logic["Điều phối"]
    build["build_stair<br/>main.rb"]
    replace["replace_rails, replace_free<br/>edit.rb"]
  end
  subgraph geo["Dựng hình"]
    mesh["Mesh<br/>3 kiểu bê tông"]
    tread["floating_tread<br/>tấm bậc"]
    frame["Frame<br/>khung hai xương"]
    rail["Rail<br/>lan can"]
  end
  model[("Group LQD_Stair<br/>khóa data, rail")]
  free[("Group LQD_LanCan<br/>khóa free, rail")]
  pick --> build
  railui --> replace
  build --> mesh
  build --> tread
  build --> frame
  build --> rail
  replace --> rail
  freeui --> rail
  mesh --> model
  tread --> model
  frame --> model
  rail --> model
  rail --> free
```

Đường sửa hiện nay chỉ tới lan can. Không có đường nào sửa thân thang.

### Luồng tạo thang

```mermaid
sequenceDiagram
  actor U as Người dùng
  participant P as PickTool
  participant T as TypeDialog
  participant B as build_stair
  participant M as Model
  U->>P: Quét mặt bằng, Enter
  P->>P: chain, expand
  P->>T: Chọn kiểu thang
  T-->>P: Kiểu đã chọn
  P->>U: Hỏi thông số
  P->>B: seq, tùy chọn
  B->>M: start_operation
  B->>M: Dựng thân, ghi data
  B->>M: Dựng lan can, ghi rail
  alt Có lỗi
    B->>M: abort_operation
    B->>U: Báo lỗi
  else Xong
    B->>M: commit_operation
    B->>U: Báo số bậc, cao bậc
  end
```

### Luồng sửa lan can

```mermaid
sequenceDiagram
  actor U as Người dùng
  participant D as Bảng lan can
  participant R as replace_rails
  participant M as Model
  U->>D: Bấm Áp dụng
  D->>D: Lấy thang đang chọn (BUG-02)
  D->>R: Tùy chọn mới
  R->>M: start_operation, make_unique
  R->>M: Xóa group tên "Lan can..." (BUG-01)
  R->>M: Dựng lan can, ghi rail
  R->>M: commit hoặc abort
  R-->>D: Không trả kết quả
  D->>U: Luôn báo đã cập nhật (BUG-06)
```

## 2. Kiến trúc đề xuất: LQD_Stair::Steel

Nguyên tắc: thêm một lớp mới cho thang sắt, gọi lại hàm cũ, và nối vào mã cũ ở ít điểm nhất.

```mermaid
flowchart TB
  subgraph ui2["Giao diện"]
    pick2["PickTool, TypeDialog"]
    editor["Steel::Editor<br/>nút Sửa thang"]
    railui2["Bảng lan can, PostTool"]
  end
  subgraph core["LQD_Stair::Steel, tạo mới"]
    updater["Updater<br/>kiểm tra, thay phần, phục hồi"]
    factory["Factory<br/>bảng kiểu thang"]
    parts["Stringer, Tread<br/>Landing, Connection"]
    geometry["Geometry<br/>phép tính thuần"]
    store["Store<br/>hồ sơ thông số"]
    ownership["Ownership<br/>quyền sở hữu"]
  end
  subgraph old["Đang có, giữ nguyên cách dựng"]
    build2["build_stair"]
    mesh2["Mesh"]
    frame2["Frame"]
    rail2["Rail"]
  end
  model2[("Group LQD_Stair<br/>data, rail giữ nguyên<br/>thêm khóa steel")]
  pick2 --> build2
  build2 -->|"kiểu sắt"| factory
  editor --> updater
  updater --> factory
  factory --> parts
  parts --> geometry
  geometry --> mesh2
  parts --> rail2
  factory -->|"ba kiểu sắt cũ"| frame2
  updater --> ownership
  updater --> store
  store --> model2
  ownership --> model2
  railui2 --> rail2
```

### 2.1 Vai trò từng file

| File | Vai trò | Vì sao cần | Gọi lại mã cũ |
|---|---|---|---|
| `steel/store.rb` | ID, phiên bản hồ sơ, đọc, ghi, đọc thang cũ | Chưa có hồ sơ thân thang | Đọc khóa `data`, `rail` |
| `steel/ownership.rb` | Đánh dấu và tìm cấu kiện, phát hiện bản sao, xóa an toàn | Hiện chỉ dựa vào tên | |
| `steel/factory.rb` | Bảng kiểu thang, gọi các bộ dựng | Thay cho việc thêm nhánh `case` | `Frame.build`, `floating_tread` |
| `steel/geometry.rb` | Tim đường, răng cưa, đổi chiều rộng và mặt bậc, mặt bằng xoắn, kiểm lưới | `Mesh` chưa có các phép này | `Mesh.rail_path`, `clip`, `zigzag` |
| `steel/stringer.rb` | Xương hai bên, giữa, lệch, răng cưa, ngoài hông; thư viện tiết diện | `Frame` chỉ có hai xương cố định | `Rail.sweep_piece`, `Rail.tube` |
| `steel/tread.rb` | Bậc thép gấp, gân, kết hợp, lớp hoàn thiện | Chỉ có tấm phẳng | `floating_tread` |
| `steel/landing.rb` | Khung, dầm phụ, sườn chiếu nghỉ | Chưa có | |
| `steel/connection.rb` | Bản mã, tai đỡ, bu lông, gối đỡ | Chưa có | |
| `steel/updater.rb` | Dựng lại từng phần, phục hồi khi lỗi | Chưa có | `add_rails` |
| `steel/editor.rb` | Hộp thoại đọc và sửa thông số | Chưa có | |

Giữ đủ mười file như bạn đề xuất. Mỗi file có một việc riêng và không trùng với chức năng đang có. Không tạo module lan can mới, vì `Rail` dùng được cho mọi kiểu thang.

### 2.2 Điểm nối vào mã cũ

| File cũ | Thay đổi | Giai đoạn |
|---|---|---|
| `main.rb` | Một dòng nạp `steel/factory`; ghi hồ sơ sau khi dựng kiểu sắt; báo lỗi khi gặp kiểu lạ; bỏ qua thang theo thuộc tính thay vì theo tên | GĐ1 |
| `main.rb` | Nút Sửa thang; cho chọn lại mặt bằng | GĐ2 |
| `main.rb`, `type_dialog.rb` | Thêm kiểu mới, giữ bảy thẻ cũ | Từ GĐ3 |
| `main.rb`, `free_rail.rb` | Đánh dấu group lan can khi dựng, qua `Ownership` | GĐ2 |
| `edit.rb` | Tìm lan can qua `Ownership`; trả kết quả thành công hoặc thất bại | GĐ2 |
| `LQD_Stair.rb` | Số phiên bản | Khi đóng gói bản thử |
| `rail_dialog.rb` | Hàm `current_rails` cho BUG-04 | GĐ1 |
| `rail_dialog.rb`, `posts.rb` | Chỉ sửa các lỗi ở `DEVELOPMENT_ROADMAP.md` bảng 3.1 | GĐ2 |

Không sửa `rail.rb`, `preview.rb`, `kit.rb`, `mesh.rb`, `frame.rb`, trừ khi bạn duyệt riêng một việc PD ở `DEVELOPMENT_ROADMAP.md` mục 4. `free_rail.rb` chỉ sửa cho BUG-05.

Hình thang bê tông không đổi. Thang bê tông không có hồ sơ `steel` và không đi qua `Updater`. Riêng group lan can của nó được thêm dấu sở hữu từ GĐ2, vì nút sửa lan can dùng chung cho mọi thang.

## 3. Kiểu thang là tổ hợp các lựa chọn

`Factory` giữ một bảng. Mỗi kiểu chọn sẵn năm phần, nên thêm kiểu mới chủ yếu là thêm một dòng.

| Mã kiểu | Tên hiển thị | Xương | Dáng xương | Bậc | Liên kết | Giai đoạn |
|---|---|---|---|---|---|---|
| `steel_box_wood` | Sắt hộp bậc gỗ | Hai, dưới bậc | Thẳng | Gỗ | Như hiện nay | Đang có |
| `steel_box_plate` | Sắt hộp bậc thép lá | Hai, dưới bậc | Thẳng | Thép tấm | Như hiện nay | Đang có |
| `steel_i_wood` | Thép hình | Hai, dưới bậc | Thẳng | Gỗ | Như hiện nay | Đang có |
| `steel_spine_center` | Một xương giữa | Giữa | Thẳng hoặc răng cưa | Chọn được | Tai đỡ hai cánh | GĐ3 |
| `steel_spine_offset` | Một hoặc hai xương lệch | Lệch theo số nhập | Thẳng hoặc răng cưa | Chọn được | Tai đỡ | GĐ3 |
| `steel_double_sawtooth` | Xương cá hai bên | Hai | Răng cưa | Chọn được | Mặt răng đỡ bậc | GĐ3 |
| `steel_twin_side_box` | Dầm thép hộp hai bên | Hai, ngoài hông | Thẳng | Nằm giữa hai dầm | Bản mã và tai đỡ | GĐ3 |
| `steel_folded_plate` | Bản thép ziczac | Không | Bản gấp | Liền bản | Liền bản | GĐ3 |
| `steel_cantilever` | Console | Không | Không | Chọn được | Liên kết tường | GĐ6 |
| `steel_industrial` | Công nghiệp | Hai, ngoài hông | Thẳng, chữ U | Thép gân | Bu lông | GĐ6 |
| `steel_spiral` | Xoắn thép | Cột giữa | Cột tròn | Bậc quạt | Ống ôm cột | GĐ7 |

"Thép kết hợp bê tông hoặc gỗ" là lựa chọn bậc, dùng được trên các khung có xương.

## 4. Dữ liệu

### 4.1 Hồ sơ mới

Ghi vào khóa mới `steel` trong từ điển `LQD_Stair`. Khóa `data`, `rail`, `free` giữ nguyên tên, đơn vị và cấu trúc.

```json
{
  "schema": 1,
  "id": "chuỗi UUID",
  "pid": 12345,
  "app": "phiên bản plugin đã ghi",
  "unit": "mm",
  "type": "steel_twin_side_box",
  "size": { "floor_height": 3300, "top": "floor_above_last", "base": 0,
            "width": 1000, "steps": 19, "riser": 165, "going": 270, "nose": 20 },
  "plan": { "faces": [], "divided": true, "reverse": false },
  "stringer": { "layout": "outside", "shape": "straight", "gap": 5, "top_offset": 50,
                "section": { "kind": "box", "b": 60, "h": 250, "t": 6 } },
  "tread": { "kind": "plank", "thick": 40, "material": "LQD_BacGo" },
  "landing": { "faces": [], "frame": {} },
  "connection": { "kind": "bracket", "b": 60, "h": 80, "t": 8, "count": 2 },
  "derived": [],
  "sync": { "data": "mã kiểm của chuỗi data", "rail": "mã kiểm của chuỗi rail" }
}
```

Các số chỉ minh họa định dạng, không phải tiết diện khuyến nghị.

- `size.top` ghi cách tính sàn trên. Kiểu mới: `floor_above_last`, cổ bậc bằng chiều cao tầng chia cho số bậc cộng 1. Ba kiểu sắt cũ: `level_with_last`, như hiện nay.
- `derived` liệt kê thông số suy ra từ hình của thang cũ, để hộp thoại ghi rõ "suy từ hình".
- Cấu hình lan can chỉ nằm ở khóa `rail`, không chép sang `steel`.
- `sync` cho biết `data` hoặc `rail` đã bị đổi bởi bản plugin khác. Cách xử lý ở `DEVELOPMENT_ROADMAP.md` mục 5.3.

### 4.2 Đủ mười ba thông số

| Thông số | Trường |
|---|---|
| ID duy nhất | `id`, `pid` |
| Loại cầu thang | `type` |
| Chiều cao tầng, chiều rộng, số bậc, cao bậc, mặt bậc | `size` |
| Loại dầm | `stringer.layout`, `stringer.shape`, `stringer.section.kind` |
| Tiết diện dầm | `stringer.section` |
| Chiều dày cấu kiện | `section.t`, `tread.thick`, `connection.t` |
| Vật liệu | `material` của từng phần |
| Chiếu nghỉ | `landing` |
| Lan can | Khóa `rail` |

### 4.3 Quyền sở hữu

Mỗi group do plugin dựng có từ điển `LQD_Part`: vai trò (`stringer`, `tread`, `landing`, `connection`, `rail`), số thứ tự và ID thang.

- Chỉ xóa group con trực tiếp có đúng vai trò và đúng ID.
- Lan can của thang bê tông và lan can tự do chỉ mang vai trò `rail`, không có ID thang. Phạm vi xóa vẫn chỉ là group con trực tiếp của đúng thang đang sửa.
- Trong thang đã có hồ sơ, vật không có dấu là của người dùng và không bao giờ bị xóa. Ngoại lệ phải hỏi: group đúng tên "Lan can trái" hoặc "Lan can phải" và đúng tag, vì có thể do bản cũ dựng lại sau khi quay về phiên bản trước.
- Thang cũ chưa có dấu: chỉ nhận đúng các tên plugin từng đặt và đúng tag. Nếu số lượng không khớp số bậc thì dừng và hỏi.
- Bản sao: group sao chép mang theo thuộc tính, nên trùng ID. So `pid` đã lưu với `persistent_id` của group; khác nhau mà model còn thang cùng ID thì coi là bản sao. ID mới chỉ được ghi khi người dùng sửa bản sao đó, không ghi lúc mở hay đọc. `persistent_id` của Group có từ SketchUp 2017. Giá trị này sau `make_unique`, sao chép và cắt dán: CHƯA XÁC MINH.

### 4.4 Đọc thang cũ và bảo toàn dữ liệu

1. Mở Sửa thang chỉ đọc, không ghi gì vào model.
2. Kiểu lấy từ tên và tag của group con. Nếu trái với `rail.type` thì hiện cả hai cho người dùng chọn.
3. Số bậc và cao độ lấy từ `levels`; chiều rộng và mặt bậc đo từ `segs`; chiều dày đo từ hình.
4. Từ GĐ2, lần Áp dụng thật đầu tiên chép nguyên `data`, `rail`, `free` cũ sang khóa `backup` của từ điển `LQD_Stair`, trong cùng thao tác Undo. Cấu trúc và cách khôi phục ở `DEVELOPMENT_ROADMAP.md` mục 5.2.
5. Không chuyển đổi hàng loạt. Mỗi thang chỉ đổi khi người dùng sửa chính thang đó.
6. Gặp `schema` mới hơn thì chỉ cho xem.

## 5. Cập nhật an toàn và phục hồi

```mermaid
flowchart TD
  a["Đọc hồ sơ, gộp thông số mới"] --> b{"Thông số hợp lệ?"}
  b -->|"Không"| x["Báo lỗi, model chưa bị chạm"]
  b -->|"Có"| c["Tính toàn bộ hình trong bộ nhớ"]
  c --> d{"Lưới kín, đủ điểm đỡ?"}
  d -->|"Không"| x
  d -->|"Có"| e["start_operation, make_unique"]
  e --> f["Dựng phần mới trong group tạm"]
  f --> g{"Khối mới đạt?"}
  g -->|"Không"| r["abort_operation"]
  g -->|"Có"| h["Xóa phần cũ theo quyền sở hữu"]
  h --> i["Cập nhật data, lan can, hồ sơ"]
  i --> j["commit_operation"]
  i -->|"Có lỗi"| r
  r --> k["So với ảnh chụp trước khi sửa"]
  k --> l["Trả kết quả thất bại, báo người dùng"]
  j --> m["Trả kết quả thành công"]
```

Ràng buộc bắt buộc:

- **Không lồng thao tác.** Theo tài liệu API, mở thao tác mới sẽ tự kết thúc thao tác đang mở, làm mất khả năng phục hồi. Vì vậy `Updater` không được gọi `replace_rails`, mà gọi thẳng `add_rails` trong thao tác của mình.
- **Không dùng `entities.clear!`.**
- **Mọi hàm sửa trả về thành công hoặc thất bại.** Giao diện chỉ báo theo giá trị đó.
- **Vị trí và góc xoay của thang được giữ**, vì chỉ thay các group con bên trong.

### Thay đổi nào dựng lại phần nào

| Thay đổi | Xương | Bậc | Chiếu nghỉ | Liên kết | Lan can |
|---|---|---|---|---|---|
| Chiều cao, số bậc, chiều rộng, mặt bậc | Có | Có | Có | Có | Có |
| Tiết diện, bố trí, dáng xương | Có | Không | Có | Có | Không |
| Chiều dày bậc | Có | Có | Có | Có | Không |
| Loại bậc, cùng chiều dày | Không | Có | Không | Có | Không |
| Khung chiếu nghỉ | Không | Không | Có | Có | Không |
| Loại, kích thước liên kết | Không | Không | Không | Có | Không |
| Vật liệu | Gán lại | Gán lại | Gán lại | Gán lại | Không |
| Mẫu lan can | Không | Không | Không | Không | Có |

Trụ lan can chỉnh tay đang lưu bằng tọa độ. Khi chiều cao hoặc mặt bằng đổi, `Updater` quy trụ về bậc và tỉ lệ dọc bậc, đặt lại, rồi báo trụ nào không đặt được.

### Sửa chiều rộng và mặt bậc

- Nhập số được khi vế thẳng, chiếu nghỉ chữ nhật, rẽ 90° hoặc 180°. Người dùng chọn phần đứng yên: mép trái, tim hoặc mép phải.
- Thang có bậc xẻ, cong hoặc xoắn từ mặt bằng vẽ sẵn thì chọn lại mặt bằng. ID, kiểu, tiết diện, liên kết và mẫu lan can được giữ.

## 6. Quy tắc hình học cho kiểu mới

- Tim xương giữa cần hàm riêng. Lấy khoảng lùi bằng nửa bề rộng cho kết quả sai ở góc xẻ: đường nhảy 660 mm cao trên 770 mm dài (GIẢ LẬP).
- Tim dầm ngoài hông lấy từ `Mesh.rail_path` với khoảng lùi âm. Thử âm 50 mm trên năm mặt bằng: đường nằm hẳn ngoài thang (GIẢ LẬP).
- Xương răng cưa không có chỗ đặt ở góc trong chữ L và đầu nhọn bậc xẻ, vì cạnh bậc ở đó dài 0 mm. Điểm đỡ chuyển sang khung chiếu nghỉ hoặc tai đỡ.
- Dầm thép hộp hai bên không được dựng nếu bậc chưa có liên kết ở cả hai đầu.
- Thang chữ U phải đủ khe cho hai dầm phía trong, thiếu thì báo trước khi dựng.
- Plugin chỉ dựng hình, không tính khả năng chịu lực. Tiết diện phải do kỹ sư kết cấu duyệt.

## 7. Khác với tài liệu trước

Tài liệu trước là báo cáo "LQD Stair 1.30.1: kiểm toán và phương án nâng cấp thang sắt", cùng ngày.

| Điểm | Trước | Nay | Lý do |
|---|---|---|---|
| Tên module | `SteelStairFactory`, `StairRecord`... | `LQD_Stair::Steel::Factory`, `Store`... | Theo cấu trúc bạn đề xuất |
| Quyền sở hữu | Nằm trong phần cập nhật | File riêng `ownership.rb` | Xóa nhầm là nhóm lỗi nặng nhất |
| Khóa lưu | `record`, cho mọi thang | `steel`, chỉ thang sắt | Đề bài mới yêu cầu tách khỏi thang bê tông |
| Sửa thân thang | Cả bảy kiểu cũ | Ba kiểu sắt cũ và kiểu mới | Như trên. Nhờ vậy không phải tách `build_stair` |
| Giai đoạn | GĐ0 đến GĐ6 | GĐ0 đến GĐ8 | Theo đề bài mới |

Ba quyết định bạn chốt ngày 28/12/2026 giữ nguyên. Chỉ quyết định về dầm thép hộp hai bên ảnh hưởng tới cách chia giai đoạn: kiểu này bắt buộc có liên kết, nên GĐ3 cần bản mã và tai đỡ tối thiểu trước khi GĐ6 làm đầy đủ.
