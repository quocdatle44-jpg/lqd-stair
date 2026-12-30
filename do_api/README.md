# Dò API SketchUp 2022: save, save_copy, close, open_file

**Trạng thái: CHƯA ĐƯỢC PHÉP CHẠY LẠI.**

- Đã chạy **một lần** được phê duyệt trên SketchUp 2022 thật, ngày 29/12/2026, bằng bản ở commit `91a92cf`. Script dừng ở bước 4 trên 17, xong 3 bước. Lần phê duyệt đó đã dùng hết. Kết quả: `ket_qua_sketchup_that/do_api_lan_1/BAO_CAO.md`.
- Bản hiện tại đã sửa theo lượt trao đổi 015, 017, 019, 021, 023 và 025, chờ rà soát độc lập. Muốn chạy phải có phê duyệt trực tiếp mới của chủ dự án.
- Chưa có số liệu thật cho bước 5 đến 17: vẽ thêm rồi `save_copy` lần hai, `close(true)`, `open_file`.

**Đây là một lần đo có giới hạn:** mỗi bước làm một lần. Không phải 80 lần đo của lệnh 1. Chạy xong cũng không cấp quyền chạy lệnh nào của BASE, không nghiệm thu GĐ1. Hộp cảnh báo, hộp kết thúc, nhật ký và báo cáo đều ghi câu này.

Script riêng, không thuộc bộ BASE, không sửa file nào của `LQD_BASE_1.3.1/`. Nó đọc 5 file trong `LQD_BASE_1.3.1/ma` (kiểm SHA256 trước) để dùng đúng phép kiểm model trống và phép đọc trạng thái của BASE.

| File | Nội dung |
|---|---|
| `do_api.rb` | Script dò, 17 bước |
| `kiem_thu.rb` | Bài thử giả lập |
| `kiem_nguoc.py` | Gỡ từng lớp bảo vệ, xem bài thử có bắt được không |
| `ket_qua_kiem_thu/` | Kết quả giả lập |

## 17 bước

| Bước | Làm gì | Để biết |
|---|---|---|
| 1 | `save` model trống ra `p1.skp` | `path`, `modified?`, `equal?`, ba mốc, năm nhóm tùy chọn, từ điển, chữ ký có đổi không |
| 2 | `save_copy` ngay sau đó ra `c0.skp` | Có chạy được sau khi đã `save` không, có đổi model đang mở không |
| 3, 5 | Vẽ một group có một mặt | Tạo tình trạng "đang sửa, chưa lưu" như lúc chụp BASE |
| 4, 6 | `save_copy` ra `c1.skp`, `c2.skp` | Bản sao có đủ phần vừa vẽ không, `p1.skp` có bị đổi không |
| 7 | Chép `c2.skp` thành `c3.skp` | Chuẩn bị cho bước 13 |
| 8 | `close(true)` khi model đang sửa | Model nào hiện ra, sau bao lâu, sự kiện nào tới, mốc cũ còn khớp không |
| 9 | Mở `c1.skp` từ model trống | Khác gì so với lúc `save_copy`, `GSU_ContributorsInfo` có xuất hiện không |
| 10 | Mở `c2.skp` khi `c1.skp` đang mở | Thay model kiểu "mở file khác" |
| 11, 12 | Đóng, rồi mở lại đúng `c2.skp` | Thay model kiểu "mở lại đúng file cũ" |
| 13 | Mở `c3.skp` đè lên `c2.skp` | Thay model kiểu "bản sao cùng nội dung" |
| 14 | Đóng | |
| 15, 16 | `save` model vừa hiện ra, rồi đóng | Hướng A có lặp lại được cho ca thứ hai không |
| 17 | Không làm gì | Thay đổi và sự kiện đến trễ |

Mỗi bước có hai nhịp cách nhau 1 giây: nhịp một kiểm rồi gọi API, nhịp hai chờ model yên và kiểm kết quả. Chỉ sau nhịp hai bước đó mới tính là xong.

## Thay đổi dự kiến của từng bước

So từ ngay trước bước tới khi model yên. Thay đổi nào không có trong bảng thì dừng. Giá trị trước và sau luôn được ghi vào nhật ký **trước khi** quyết định dừng.

| Loại bước | Được phép đổi | Còn phải đúng |
|---|---|---|
| `save` | đường dẫn, `modified?`, `GSU_ContributorsInfo`, đối tượng model và ba mốc | Đường dẫn đúng file vừa lưu, `modified?` là false, hình giữ nguyên |
| `save_copy` | `modified?`, `GSU_ContributorsInfo` | Đường dẫn, hình, đối tượng và mốc giữ nguyên |
| Vẽ | `modified?`, definition | Thêm đúng một group và một definition, mọi thứ cũ còn nguyên, `modified?` là true |
| Chép, xem | Không gì cả | |
| `close(true)` | Thay hẳn model | Model mới trống theo đủ 12 mục của BASE |
| `open_file` | Thay hẳn model. Từ lúc API trả về tới lúc yên: chỉ camera | Mã trả về đúng, đường dẫn đúng file, `modified?` là false |
| **Giữa hai bước, và ngay trước mỗi lần đóng hay mở** | **Không gì cả** | Đúng đối tượng, đúng mốc, đúng đường dẫn |

- **Đối tượng và mốc sau `save`** được phép đổi vì đó chính là điều cần đo. Lúc đó model vẫn được nhận ra bằng đường dẫn, hình và SHA256 của file.
- **`modified?` sau `save_copy`**: tài liệu không nói có đổi không.
- **So sánh luôn đủ, không giới hạn số khác biệt** (API-06). Nhật ký ghi mọi chỗ khác nhau, và quyết định dừng dựa trên toàn bộ danh sách đó.
- Model mở lại khác lúc `save_copy` thì **chỉ ghi, không dừng**: đó là kết quả cần đo, và file đã khớp SHA256 trước khi mở.

## `GSU_ContributorsInfo`

Trên máy thật, `save_copy` khi model đang sửa thêm từ điển này vào cả model đang mở lẫn file bản sao, với `LastModifiedByKey` rỗng và `VersionKey` 1000. Khi model chưa sửa thì không thêm.

**Khuôn riêng của script**, không dùng khuôn BASE:

- Đúng hai khóa `LastModifiedByKey` và `VersionKey`, không thừa, không thiếu, không có từ điển con.
- `LastModifiedByKey` là String, kể cả rỗng. `VersionKey` là Integer và **đúng 1000**; số khác thì dừng để xem xét.
- Mọi từ điển khác vẫn theo phép kiểm của BASE.

**Được đổi ở đâu:**

| Lúc | Xử lý |
|---|---|
| Bước `save`, `save_copy` | Được xuất hiện hoặc đổi, nếu đúng khuôn |
| Giữa hai bước, bước vẽ, chép, xem | Không được đổi, đổi là dừng |
| Bước `close(true)` | Không được đổi. Model mới phải trống theo khuôn BASE **và** có các từ điển giống hệt model trống lúc đầu |
| Bước `open_file` | Quy tắc riêng: ghi mục `gsu_khi_mo` gồm từ điển lúc `save_copy`, sau khi mở, giống nhau hay không. Khác mà đúng khuôn thì ghi rồi chạy tiếp, vì đó là điều cần đo. Từ lúc API trả về tới lúc model yên thì không được đổi |

**Khuôn model trống của BASE giữ nguyên**, dùng trước khi bắt đầu và sau `close(true)`. Từ điển có tên rỗng trong model trống vẫn bị từ chối.

**Che giá trị:** nhật ký, báo cáo và hộp thông báo chỉ cho biết `LastModifiedByKey` rỗng hay không, kiểu dữ liệu, và số thứ tự trong lần chạy để thấy có đổi không. Không ghi giá trị, độ dài hay SHA256 của nó.

- Câu báo của BASE có thể in nguyên giá trị khi sai khuôn. Câu nào nhắc tới từ điển hoặc khóa này thì script bỏ **toàn bộ câu đó**, thay bằng câu cố định kèm tên hai khóa chuẩn, nhãn của khóa thừa và kiểu dữ liệu. Không cắt chuỗi, vì giá trị có thể chứa mọi ký tự.
- Trong từ điển này, giá trị của khóa thừa và của `VersionKey` sai kiểu cũng bị che. Chỉ `VersionKey` là số nguyên mới được ghi số.
- **Lỗi trong lúc chạy** (API-10): thông báo lỗi của API được giữ nguyên văn để chẩn đoán, **trừ khi** có nhắc `GSU_ContributorsInfo` hoặc `LastModifiedByKey`. Khi đó toàn bộ nội dung được thay bằng một câu cố định, chỉ giữ loại ngoại lệ, ở mọi nơi: nhật ký, báo cáo, hộp kết thúc. Quy tắc này áp dụng cả cho lỗi do chính script báo. Lý do cụ thể khi đó xem trong `nhat_ky.jsonl`: mục `tu_dien`, `tu_dien_doi` và `xet_model_trong`.
- **Tên khóa thừa** (API-11) có thể mang thông tin cá nhân, nên được thay bằng `khóa_thừa_1`, `khóa_thừa_2`... Trong một lần chạy, mỗi tên có một số riêng, nên thêm, xóa hay đổi tên khóa vẫn bị phát hiện. Hai khóa chuẩn vẫn ghi đúng tên. Từ điển này nằm ở group, mặt hay definition cũng được che như vậy.
- **Mã SHA256 của hình** (API-13): BASE đặt tên mỗi hình bằng SHA256 của nội dung chưa che, gồm cả từ điển ở mặt và cạnh. Script thay các mã này bằng nhãn `hình_1`, `hình_2`..., đồng bộ ở bảng `hinh` và ở mọi node, kể cả group con. Nhãn được cấp theo nội dung **đã che** và giữ suốt lần chạy: giống nhau thì cùng nhãn, khác nhau thì khác nhãn, nên phép so vẫn phát hiện đủ.
- **Node trỏ tới hình không có trong bảng** (API-14), hoặc chữ ký sai cấu trúc: lần chụp đó không được dùng và script dừng, kể cả khi chỉ xảy ra ở lần chụp lúc `save_copy`. Không bỏ qua node, không tự đặt nhãn. Lỗi gốc của Ruby mang nguyên mã bị thiếu nên bị bỏ hẳn, thay bằng câu cố định "chữ ký có node trỏ tới một hình không có trong bảng, hoặc sai cấu trúc; chi tiết đã được ẩn". Lỗi của chính SketchUp khi đọc hình vẫn giữ nguyên văn.
- Trạng thái của BASE cũng có hai mã như vậy, ở mục `definition` và `noi_dung`. Chúng được thay bằng `nội_dung_1`, `nội_dung_2`...
- Vì vậy không mã nào mà BASE tính từ dữ liệu gốc của model ra nhật ký, báo cáo, Console hay hộp thoại. SHA256 của **file** `.skp` vẫn được ghi, vì đó là phép kiểm file thử (API-02).
- Che không làm mất việc dừng: số lý do từ chối giữ nguyên.

## `Model#close(true)` trên Windows

- Theo tài liệu, `close` trên Windows làm việc của File > New và **luôn trả về `nil`**. Script không coi `nil` là lỗi.
- Gọi xong chưa có nghĩa là đã có model mới. Script chờ tối đa 10 nhịp, mỗi nhịp 1 giây, tới khi có model mới, đường dẫn rỗng, trống theo đủ 12 mục. Mỗi lần chờ đều ghi lý do.
- Quá 10 nhịp, hoặc hiện ra một file khác: dừng, không gọi `open_file`.
- `true` nghĩa là bỏ thay đổi chưa lưu mà không hỏi. Vì vậy script chỉ đóng file tạm của chính nó, sau khi đã kiểm model không có thay đổi nào ngoài các bước của script.

## `Sketchup.open_file(..., with_status: true)`

Chỉ nhận đúng mã `LOAD_STATUS_SUCCESS` hoặc `LOAD_STATUS_SUCCESS_MORE_RECENT`, đọc từ chính SketchUp đang chạy và phải là Integer. `true`, số khác, hay bất cứ thứ gì khác đều bị coi là không thành công: ghi mã gốc rồi dừng. **Trước khi bắt đầu, phải đọc được đủ cả hai hằng số, đều là Integer và khác nhau** (API-07). Thiếu một, sai kiểu hoặc trùng giá trị thì script không bắt đầu, không tạo file nào. Hộp thoại chỉ hiện câu cố định "Không đọc được đủ hai mã thành công riêng biệt, dạng số nguyên, của open_file.", không nêu hằng số nào sai hay giá trị đọc được.

## File thử

- File vừa tạo phải đọc được cỡ và SHA256 thì mới được nhận. File bị khóa thì thử 5 lần trong nửa giây, vẫn không được thì dừng.
- Mọi file được kiểm lại cỡ và SHA256 giữa hai bước, và ngay trước khi chép hoặc mở. Khác, mất hoặc không đọc được thì dừng.
- Bản chép phải khớp file nguồn.
- `save` tạo thêm file `.skb` 0 byte, đã thấy trên máy thật (`p1.skb`). Script ghi nó vào nhật ký, không coi là file của mình và **không xóa**. Không tự ý xóa file này trong quá trình dò.

## Ghi lại những gì

- `nhat_ky.jsonl`: mỗi dòng một sự việc, ghi xuống đĩa ngay. Dòng đầu có thư mục đích, SHA256 của script và 5 file BASE, phiên bản, `Encoding.default_internal` và `Encoding.default_external` của Ruby, mã `open_file` được nhận, bảng thay đổi dự kiến. Trước mỗi lệnh API có dòng `bat_dau`, để biết đang ở đâu nếu SketchUp treo.
  Hai giá trị encoding chỉ để chẩn đoán: không chặn chạy, và script không tự đổi chúng.
- `bao_cao.json`: kết quả, bước cuối, giai đoạn, lỗi, model đang mở, từng file đã tạo với cỡ, SHA256 lúc tạo và tình trạng hiện tại.
- `SHA256SUMS.txt`.

## Điều kiện để bắt đầu

1. SketchUp 2022, có đủ hai hằng số `LOAD_STATUS_SUCCESS` và `LOAD_STATUS_SUCCESS_MORE_RECENT`, 5 file BASE đúng SHA256, không extension nào khác LQD_Stair được nạp.
2. `C:/Temp/LQD_KETQUA` tồn tại và ghi được. Thư mục chạy là thư mục mới, không trùng. Ghi dòng nhật ký đầu tiên thành công thì mới gọi API.
3. Model trống theo đủ 12 mục của BASE.
4. Người dùng xem hộp cảnh báo có đường dẫn đích và 7 giá trị GeoReference, bấm OK, rồi gõ `DONG`. Model được kiểm lại sau khi hỏi.

**Khi không bắt đầu được**, hộp thoại chỉ nêu loại ngoại lệ và một câu cố định theo từng lý do (bảng `LY_DO_TRUOC`), không nêu nội dung ngoại lệ, đường dẫn hay giá trị đọc được. Vì vậy hộp thoại không cho biết chi tiết, ví dụ có bao nhiêu extension còn bật hay model có gì bên trong. Khi đó chưa có thư mục, file hay lệnh API nào.

**Khi không gỡ được observer lúc kết thúc**, Console chỉ có câu cố định và loại ngoại lệ. Việc kết thúc vẫn diễn ra như bình thường.

Khi dừng, script không đóng model, không xóa file, không thử cách khác.

## Điều cần biết trước khi cho chạy

- **Script có thể dừng sớm.** Quy tắc "giữa hai bước không gì được đổi" có thể gặp một thay đổi vô hại mà SketchUp tự làm, ví dụ dựng xong khung nhìn hơi trễ. Khi đó lần chạy kết thúc với một phần số liệu, và phần đó vẫn dùng được.
- Danh sách Recent files có thể có thêm vài file của script và đẩy bớt file cũ ra khỏi danh sách.
- Cần tắt extension, đổi template và khôi phục như lần 3 của lệnh 1.
- **File SKP không đưa lên repo công khai**, vì có thể mang mã tài khoản. Chúng nằm lại trên máy chủ dự án. Nhật ký đã che giá trị này.
- Nếu người dùng mở bản vẽ của họ giữa chừng, script dừng và không ghi tên hay nội dung bản vẽ đó.
- Chỗ script không phân biệt được: người dùng tự tạo một model trống khác đúng trong lúc script đang chờ model mới sau `close(true)`. Model đó trống nên không mất gì.

## Bài thử

1137 bài đạt ở mỗi cấu hình (model mới giống template Plan View đã đo; và template khác mang sẵn cả ba từ điển). 165 lớp bảo vệ được gỡ lần lượt, lớp nào cũng có bài báo hỏng.

**Tất cả là giả lập.** Chúng chỉ cho biết script làm đúng trình tự và dừng đúng lúc, không cho biết SketchUp thật chạy thế nào. Hai mã 0 và 1 của `open_file` khớp số đọc được trên máy thật. Giả lập mô phỏng đúng bốn bước đã đo; từ bước 5 trở đi là giả định.

```
ruby kiem_thu.rb ../LQD_BASE_1.3.1 <thư mục tạm, SẼ BỊ XÓA>
python3 kiem_nguoc.py <lệnh ruby 2.7> <thư mục tạm>
```
