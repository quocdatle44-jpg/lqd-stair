# BUG_REPORT: danh sách lỗi và rủi ro

Bản kiểm: LQD Stair 1.30.1. Có 26 mục: 5 nghiêm trọng, 7 cao, 10 trung bình, 4 thấp. Chưa sửa mục nào.

Nhãn căn cứ:

| Nhãn | Nghĩa |
|---|---|
| MÃ | Đọc trực tiếp trong mã, có file và dòng |
| GIẢ LẬP | Đã chạy chính các file của plugin bằng Ruby 3.1.6, 3.2.6 và 3.3.6 (không phải Ruby đích của SketchUp, xem `REGRESSION_TEST_PLAN.md` mục 2.1) với một SketchUp giả lập tối giản. Chứng minh được phép tính và dữ liệu, không chứng minh hành vi của SketchUp thật |
| TÀI LIỆU | Theo tài liệu SketchUp Ruby API |
| SUY LUẬN | Suy ra từ mã, chưa chạy |
| CHƯA XÁC MINH | Chỉ kết luận được trong SketchUp thật |

## 1. Bảng tổng hợp

| ID | Mức | Lỗi | Vị trí | Căn cứ | Sửa ở |
|---|---|---|---|---|---|
| BUG-01 | Nghiêm trọng | Xóa nhầm group của người dùng có tên bắt đầu bằng "Lan can" | `edit.rb:41-42` | MÃ, GIẢ LẬP | GĐ2 |
| BUG-02 | Nghiêm trọng | Bảng lan can đang hiện thang A có thể ghi đè lên thang B | `rail_dialog.rb:317-322`, `:338` | MÃ, GIẢ LẬP | GĐ2 |
| BUG-03 | Nghiêm trọng | Thiếu thư viện mẫu thì bảng tự đổi sang mẫu đầu danh sách | `rail_dialog.rb:100-104` | MÃ, GIẢ LẬP | GĐ2 |
| BUG-04 | Nghiêm trọng | Thang không có khóa `rail` bị ghi kiểu và chiều cao của thang khác | `rail_dialog.rb:271-279` | MÃ, GIẢ LẬP | GĐ1 |
| BUG-05 | Nghiêm trọng | Sửa lan can tự do xóa sạch mọi vật trong group | `edit.rb:60` | MÃ, GIẢ LẬP | GĐ2 |
| BUG-06 | Cao | Báo "Đã cập nhật lan can" khi thao tác đã bị hủy | `rail_dialog.rb:312-313` | MÃ, GIẢ LẬP | GĐ2 |
| BUG-07 | Cao | Chiếu nghỉ thang sắt không có khung đỡ | `frame.rb:90-119` | MÃ, GIẢ LẬP | GĐ4, chỉ kiểu mới |
| BUG-08 | Cao | Lưu số bậc và chiều dày khác với hình đã dựng | `main.rb:414-417`, `:464`, `:628-631` | MÃ, GIẢ LẬP | GĐ1, xử lý một phần: số đúng ở `steel`, khóa cũ vẫn lệch theo ĐK-06 |
| BUG-09 | Cao | Ghi đè mẫu nhưng SketchUp trước 2023 vẫn dùng mẫu cũ | `rail.rb:122` | MÃ, TÀI LIỆU | Chờ duyệt riêng, PD-1 |
| BUG-10 | Cao | Tên kiểu lạ âm thầm thành thang "Bậc rời" | `main.rb:427-460` | MÃ, GIẢ LẬP | GĐ1 |
| BUG-11 | Cao | Bấm Áp dụng làm tròn số đo và có thể mất vị trí trụ chỉnh tay | `rail_dialog.rb:288`, `edit.rb:32` | MÃ, GIẢ LẬP | GĐ2 |
| BUG-12 | Cao | Công cụ trụ ghi lại thông số cũ, mất thay đổi vừa làm ở bảng | `posts.rb:8-10`, `:125-128` | MÃ, GIẢ LẬP | GĐ2 |
| BUG-13 | Trung bình | Trụ đỡ thép không xoay theo thang, lệch xương ở góc xẻ | `frame.rb:99-116` | MÃ, GIẢ LẬP | GĐ3, chỉ kiểu mới |
| BUG-14 | Trung bình | Mỗi lần dựng đặt lại màu vật liệu người dùng đã chỉnh | `main.rb:307-312`, `rail.rb:748-755` | MÃ, GIẢ LẬP | Chờ duyệt riêng, PD-2 |
| BUG-15 | Trung bình | Chiều dày bậc vượt mức bị thay mà không báo | `frame.rb:31-34` | MÃ, GIẢ LẬP | GĐ2, chỉ thêm thông báo |
| BUG-16 | Trung bình | Không kiểm cạnh hở cho khối thép và gỗ | `main.rb:448` | MÃ | GĐ2 |
| BUG-17 | Trung bình | Thang cũ hoặc lan can tự do bị nhận nhầm làm mặt bằng: quét trúng thang đã đổi tên, click thẳng vào thang cũ, quét trúng `LQD_LanCan` | `main.rb:539`, `:592` | MÃ | GĐ1 |
| BUG-18 | Trung bình | Không có ID; thang chuyển thành Component thì plugin không nhận | `edit.rb:6-9` | MÃ | GĐ1 cấp ID và nhận diện; GĐ2 ghi ID mới khi sửa bản sao |
| BUG-19 | Trung bình | Hai cách hiểu chiều cao sàn trên | `main.rb:410`, `:420`, `rail.rb:992-1000` | MÃ, GIẢ LẬP | GĐ3, chỉ kiểu mới |
| BUG-20 | Trung bình | Hộp chọn kiểu còn mở thì lệnh mới dùng mặt bằng cũ | `type_dialog.rb:137` | MÃ, SUY LUẬN | GĐ3 |
| BUG-21 | Trung bình | Mặt bằng xoắn đủ một vòng không tự xếp thứ tự được | `main.rb:207-223` | MÃ, GIẢ LẬP | GĐ7 |
| BUG-22 | Trung bình | Mẫu lưu bằng SketchUp mới có thể không mở được ở bản cũ | `edit.rb:249`, `kit.rb:155`, `rail.rb:122` | MÃ, TÀI LIỆU | GĐ2 phần báo lỗi; phần lưu mẫu chờ duyệt riêng, PD-3 |
| BUG-23 | Thấp | Definition "vòng oval" cũ tích lại sau mỗi lần đổi chiều cao | `rail.rb:807-842` | MÃ, GIẢ LẬP | GĐ2 |
| BUG-24 | Thấp | Công cụ trụ không kiểm thang còn tồn tại sau Undo | `posts.rb:209-216` | MÃ, CHƯA XÁC MINH | GĐ2 |
| BUG-25 | Thấp | Không kiểm thang đang bị khóa trước khi sửa | `edit.rb:26-50` | MÃ, CHƯA XÁC MINH | GĐ2 |
| BUG-26 | Thấp | Bốn công cụ thiếu `suspend`, hai công cụ thiếu `getExtents` | `main.rb:476`, `posts.rb:4`, `kit.rb:4`, `free_rail.rb:73` | MÃ | Chờ duyệt riêng, PD-4 |

"Chỉ kiểu mới" nghĩa là ba kiểu sắt đang có giữ nguyên cấu trúc, theo quyết định ngày 28/12/2026.

## 2. Năm lỗi nghiêm trọng

### BUG-01: xóa nhầm theo tên

`replace_rails` lấy mọi group con có tên bắt đầu bằng "Lan can" rồi xóa.

- **Tái hiện (GIẢ LẬP):** thêm group "Lan can phụ của tôi" vào trong thang, đổi tên "Lan can trái" thành "LC doi ten", rồi đổi lan can.
- **Kết quả:** group của người dùng bị xóa. Lan can đã đổi tên ở lại và chồng lên lan can mới.
- **Hướng sửa:** đánh dấu quyền sở hữu bằng thuộc tính. Với thang cũ chỉ nhận khi vừa đúng tên "Lan can trái" hoặc "Lan can phải", vừa đúng tag `LQD_LanCan`; không khớp thì dừng và hỏi.

### BUG-02: áp nhầm sang thang khác

Nút Áp dụng lấy thang **đang chọn**, còn các ô trong bảng vẫn là của thang lúc mở bảng. Bảng không theo dõi việc đổi lựa chọn.

- **Tái hiện (GIẢ LẬP):** mở bảng với thang A (song "Gỗ vuông", bên trái). Chọn thang B (song "Inox tròn", bên phải). Bấm Áp dụng.
- **Kết quả:** thang B thành "Gỗ vuông", bên trái.
- **Hướng sửa:** gắn bảng với một thang cụ thể. Khi lựa chọn đổi thì nạp lại bảng hoặc hỏi lại.

### BUG-03: mất mẫu của người dùng

Khi mẫu trong thang không có trong thư viện, ô chọn nhận mục đầu tiên mà không báo. Việc này xảy ra khi mở file ở máy khác, hoặc khi ổ chứa thư viện bị rút, vì plugin tạm chuyển về thư mục mặc định (`rail.rb:49-52`).

- **Tái hiện (GIẢ LẬP):** thang dùng song "TV: Song A". Ô chọn hiện "Sắt tròn". Bấm Áp dụng là đổi mẫu.
- **Liên quan:** công cụ trụ dừng với lỗi "Không còn mẫu tay vịn" khi thiếu file tay vịn (`posts.rb:31`, `rail.rb:90-94`).
- **Hướng sửa:** luôn giữ giá trị đang lưu trong danh sách, ghi "thiếu mẫu", và khóa Áp dụng cho đến khi người dùng chọn.

### BUG-04: ghi sai dữ liệu thang cũ

Thang có `data` nhưng không có `rail` nhận mặc định của lần dựng gần nhất trong phiên.

- **Tái hiện (GIẢ LẬP):** thang bản đan cao 1980 mm, sau khi đổi lan can bị ghi kiểu "Thép hình", cao 9999 mm.
- **Hậu quả:** hình thang không đổi, nhưng mọi chức năng sửa sau này đọc phải số sai.
- **Hướng sửa:** không lấy thông số thân thang từ lần dựng khác. Kiểu và chiều cao phải đo từ hình.

### BUG-05: xóa sạch group lan can tự do

`replace_free` gọi `group.entities.clear!`. Mọi vật người dùng thêm vào group đó đều mất.

- **Tái hiện (GIẢ LẬP):** group "Đồ của tôi" biến mất sau khi đổi lan can.
- **Phạm vi:** chỉ lan can tự do. Thang thường không đi qua lệnh này.
- **Hướng sửa:** chỉ xóa phần có dấu sở hữu. Group cũ chưa có dấu thì hỏi trước.

## 3. Lỗi mức cao

- **BUG-06:** `replace_rails` tự bắt lỗi và hủy thao tác, nhưng không trả kết quả. `apply_rails` vẫn báo thành công.
- **BUG-07:** với bậc 165x270 và xương cao 100 mm, mặt dưới chiếu nghỉ cách mặt trên xương 173,6 mm. Tấm chỉ tựa ở mép vào và mép ra.
- **BUG-08:** thang 17 bậc lưu `steps` là 21; bậc gỗ dày 40 mm lưu `thick` là 120 mm; thang sắt vẫn lưu `mortar` 20 mm. Hướng sửa: ghi số đúng vào hồ sơ `steel` mới, giữ nguyên cách ghi khóa `rail` để không đổi dữ liệu cũ. Thang bê tông vẫn mang số lệch này trong `rail`; hiện không lệnh nào dùng nó để dựng thân thang.
- **BUG-09:** tài liệu của `DefinitionList#load` ghi rằng trước bản 2023.0, nạp lại cùng đường dẫn sẽ trả về mẫu cũ mà không báo. Mức ảnh hưởng thật trong plugin: CHƯA XÁC MINH.
- **BUG-10:** thử kiểu "Thang xuong ca": plugin dựng 10 tấm bậc rời và vẫn báo tên kiểu đó.
- **BUG-11:** cao tay vịn 912,6 mm thành 913; lùi mép 52,4 mm thành 52. Vì khoảng lùi đổi, vị trí trụ chỉnh tay bị bỏ. Với đúng 50 mm, phép so sánh số thực có thể vẫn lệch: CHƯA XÁC MINH.
- **BUG-12:** mở công cụ trụ, đổi song ở bảng thành "Gỗ vuông", rồi Enter ở công cụ trụ. Song quay về "Sắt tròn".

## 4. Lỗi trung bình và thấp

- **BUG-13:** trụ 40x40 luôn song song trục model. Ở góc xẻ ba bậc, tim trụ lệch tim xương tới 33,4 mm, trong khi nửa bề rộng xương là 25 mm.
- **BUG-14:** `mat.color=` chạy ở mọi lần dựng. Vật liệu có ảnh do người dùng gán có thể bị nhuộm màu: CHƯA XÁC MINH.
- **BUG-15:** nhập 81 mm cho bậc gỗ thì dựng 40 mm. Bậc thép lá nhập trên 12 mm thì dựng 5 mm.
- **BUG-16:** thông báo cuối chỉ đếm cạnh hở của khối bê tông.
- **BUG-17:** công cụ chọn mặt bỏ qua thang bằng cách so tên đúng `LQD_Stair`. Thang đổi tên sẽ góp các mặt bậc vào mặt bằng mới. Lệnh click (`click_select`, `main.rb:592`) không kiểm tra gì, nên click trúng thang cũ chưa đổi tên cũng lấy mặt bậc. Lan can tự do tên `LQD_LanCan` cũng không bị bỏ qua khi quét. Hai trường hợp sau bổ sung ngày 28/12/2026, mới đọc từ mã: CHƯA XÁC MINH trong SketchUp.
- **BUG-18:** bản sao của thang mang cùng dữ liệu, không phân biệt được với bản gốc.
- **BUG-19:** tầng 1650 mm, 10 bậc: mặt bậc cuối ở 1650 mm, còn trụ cuối "Trên sàn" đứng ở 1815 mm. Đã chốt cho kiểu mới: sàn trên cao hơn bậc cuối một bậc.
- **BUG-20:** `TypeDialog.show` chỉ đưa cửa sổ cũ lên trước và bỏ yêu cầu mới, nên nút Chọn chạy với mặt bằng của lệnh trước.
- **BUG-21:** 16 bậc x 22,5° khép kín một vòng thì `chain` trả về rỗng và plugin hỏi có dựng theo thứ tự đã chọn không. Từ 15 bậc trở xuống thì xếp được.
- **BUG-22:** mẫu được lưu theo phiên bản đang chạy. Tài liệu API ghi `load` báo lỗi với file mới hơn mà bản đang chạy không mở được.
- **BUG-23:** 10 lần đổi chiều cao để lại 10 definition "LQD Sắt vòng oval".
- **BUG-24, BUG-25:** mã không có bước kiểm tra. Hậu quả thật cần thử trong SketchUp.
- **BUG-26:** phát hiện bằng công cụ `rubocop-sketchup` 2.3.0 và đã đối chiếu với mã. `PickTool`, `PostTool`, `KitTool`, `FreeRailTool` đều không có `suspend`; `PickTool` và `KitTool` không có `getExtents`.

## 5. Bảy tình huống phải kiểm

| Tình huống | Trả lời | Lỗi | Căn cứ |
|---|---|---|---|
| Xóa nhầm đối tượng người dùng tự tạo | **Có** | BUG-01, BUG-05 | MÃ, GIẢ LẬP |
| Xóa nhầm cấu kiện của cầu thang khác | Lệnh xóa chỉ chạy trong group của một thang và gọi `make_unique` trước. Nhưng lan can của thang khác **có thể bị thay nhầm** | BUG-02 | MÃ, GIẢ LẬP |
| Mất dữ liệu khi chỉnh sửa | **Có** | BUG-03, BUG-04, BUG-11, BUG-12 | MÃ, GIẢ LẬP |
| Hình học nhân đôi sau nhiều lần cập nhật | Không xảy ra sau 30 lần đổi lan can. **Có** nếu người dùng đổi tên group lan can | BUG-01 | GIẢ LẬP |
| Undo, Redo không chính xác | Mỗi lần dựng và mỗi lần sửa gói trong đúng một thao tác, có hủy khi lỗi. Kết quả Undo, Redo thật: CHƯA XÁC MINH | BUG-24 | MÃ, GIẢ LẬP |
| Lỗi khi đổi thông số nhiều lần liên tiếp | Sau 10 lần đổi rồi trả về số cũ, hình lan can trùng ban đầu. Còn definition thừa. Thân thang chưa sửa được nên không có gì để thử | BUG-23 | GIẢ LẬP |
| Lỗi khi đóng và mở lại file | Thuộc tính đủ để dựng lại đúng lan can. Phụ thuộc thư viện mẫu nằm ngoài file. Mở file `.skp` thật: CHƯA XÁC MINH | BUG-03 | MÃ, GIẢ LẬP |

## 6. Thứ tự ưu tiên đề xuất

1. **Chụp chuẩn bản gốc** trong SketchUp thật, trước khi sửa dòng nào.
2. **Ngăn ghi sai dữ liệu** (GĐ1): BUG-04, BUG-08, BUG-10, BUG-17, BUG-18.
3. **Ngăn xóa nhầm và áp nhầm** (đầu GĐ2): BUG-01, BUG-02, BUG-03, BUG-05.
4. **Báo đúng kết quả và giữ thay đổi** (GĐ2): BUG-06, BUG-11, BUG-12, rồi các mục còn lại của GĐ2.
5. **Không lặp lại lỗi hình học ở kiểu mới** (GĐ3, GĐ4, GĐ7): BUG-13, BUG-19, BUG-20, BUG-07, BUG-21.

Bạn đã duyệt ngày 28/12/2026: sửa file lan can ở GĐ2, chỉ gồm nhận diện, quyền sở hữu, xóa, cập nhật và thông báo kết quả. Riêng BUG-04 sửa một hàm trong `rail_dialog.rb` ở GĐ1. Các việc ghi PD vượt giới hạn này nên chờ duyệt riêng, xem `DEVELOPMENT_ROADMAP.md` mục 4.
