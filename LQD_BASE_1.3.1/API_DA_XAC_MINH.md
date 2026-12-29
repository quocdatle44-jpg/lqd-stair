# API SketchUp mà LQD BASE 1.3.1 dùng

Đối chiếu từng hàm với kho mã tài liệu API chính thức của SketchUp (`SketchUp/ruby-api-stubs`, đọc ngày 28/12/2026). Cột số là phiên bản đầu tiên có hàm, theo tài liệu. Mọi hàm đều có từ SketchUp 2022 trở về trước.

**Đối chiếu này chỉ xác nhận hàm có tồn tại.** Nó không xác nhận hành vi. Các hành vi chưa có tài liệu nằm ở `GIOI_HAN.md`.

| Lớp | Hàm (phiên bản đầu tiên) |
|---|---|
| `Sketchup` | `active_model` (6.0), `open_file` (2021.0), `version` (6.0), `temp_dir` (2014), `find_support_file` (6.0), `extensions` (8.0 M2), `add_observer` (6.0), `remove_observer` (6.0), `status_text=` (6.0) |
| `AppObserver` | `onNewModel` (6.0), `onOpenModel` (6.0), `onActivateModel` (2015) |
| `Model` | `path` (6.0), `modified?` (6.0), `valid?` (6.0), `close` (2015), `save_copy` (2014), `entities` (6.0), `definitions` (6.0), `materials` (6.0), `layers` (6.0), `styles` (6.0), `pages` (6.0), `rendering_options` (6.0), `shadow_info` (6.0), `options` (6.0), `axes` (2016), `active_view` (6.0), `active_layer` (6.0), `active_path` (7.0), `name` (6.0), `description` (6.0), `bounds` (6.0), `selection` (6.0), `raytest` (6.0), `attribute_dictionaries` (6.0), `georeferenced?` (7.1), `start_operation` (6.0), `abort_operation` (6.0) |
| `Entities` | `active_section_plane` (2014), `add_group` (6.0), `add_line` (6.0), `add_face` (6.0), `erase_entities` (6.0), `transform_by_vectors` (6.0), `each` (6.0) |
| `Entity` | `valid?` (6.0), `persistent_id` (2017), `attribute_dictionaries` (6.0), `get_attribute` (6.0), `set_attribute` (6.0), `model` (6.0) |
| `Drawingelement` | `layer` (6.0), `material` (6.0), `hidden?` (6.0), `bounds` (6.0) |
| `View` | `camera` (6.0), `camera=` (6.0), `write_image` (7) |
| `Camera` | `eye` (6.0), `target` (6.0), `up` (6.0), `perspective?` (6.0), `is_2d?` (2015), `center_2d` (2015), `scale_2d` (2015), `fov` (6.0), `fov_is_height?` (2015), `height` (6.0), `height=` (6.0), `aspect_ratio` (6.0), `image_width` (6.0), `description` (6.0) |
| `Pages` | `selected_page` (6.0), `size` (6.0) |
| `Page` | `name` (6.0), `description` (6.0), `delay_time` (6.0), `transition_time` (6.0), `include_in_animation?` (2018), `camera` (6.0), `axes` (2016), `style` (6.0), `rendering_options` (6.0), `shadow_info` (6.0), `layers` (6.0), `layer_folders` (2021.0), `hidden_entities` (6.0), `use_axes?` (6.0), `use_camera?` (6.0), `use_hidden_geometry?` (2020.1), `use_hidden_objects?` (2020.1), `use_hidden_layers?` (6.0), `use_rendering_options?` (6.0), `use_section_planes?` (6.0), `use_shadow_info?` (6.0), `use_style?` (6.0) |
| `Styles` | `selected_style` (6.0), `active_style_changed` (6.0) |
| `Style` | `name` (6.0), `description` (6.0) |
| `RenderingOptions` | `each_pair` (6.0) |
| `ShadowInfo` | `each_pair` (6.0) |
| `OptionsProvider` | `name` (6.0), `each_pair` (6.0), `size` (6.0) |
| `Layers` | `folders` (2021.0) |
| `Layer` | `name` (6.0), `visible?` (6.0), `color` (2014), `page_behavior` (6.0), `line_style` (2019), `folder` (2021.0) |
| `LayerFolder` | `name` (2021.0), `visible?` (2021.0), `visible_on_new_pages?` (2021.0), `folders` (2021.0) |
| `LineStyle` | `name` (2019) |
| `Axes` | `to_a` (2016) |
| `SectionPlane` | `get_plane` (6.0), `active?` (2014), `name` (2018), `symbol` (2018) |
| `ConstructionLine` | `start` (6.0), `end` (6.0), `position` (6.0), `direction` (6.0), `stipple` (6.0) |
| `ConstructionPoint` | `position` (6.0) |
| `Text` | `text` (6.0), `point` (6.0), `vector` (6.0), `display_leader?` (6.0), `leader_type` (6.0), `arrow_type` (6.0), `line_weight` (6.0) |
| `DimensionLinear` | `start` (2014), `end` (2014), `offset_vector` (2014), `text_position` (2014), `arrow_type` (2014), `text` (2014) |
| `DimensionRadial` | `leader_break_point` (2014), `leader_points` (2014), `arrow_type` (2014), `text` (2014) |
| `Image` | `path` (6.0), `transformation` (2014), `width` (6.0), `height` (6.0) |
| `AttributeDictionary` | `name` (6.0), `keys` (6.0), `[]` (6.0), `attribute_dictionaries` (6.0) |
| `ComponentDefinition` | `name` (6.0), `description` (6.0), `entities` (6.0), `count_instances` (6.0) |
| `Group` | `name` (6.0), `transformation` (6.0), `transform!` (6.0), `definition` (2015), `entities` (6.0) |
| `Color` | `to_a` (6.0) |
| `UI` | `start_timer` (6.0), `messagebox` (6.0), `inputbox` (6.0), `select_directory` (2015) |

## Hàm cố ý không dùng

| Hàm | Lý do |
|---|---|
| `AppObserver#onCloseModel` | Có từ 2027.0 |
| `Model#active_section_planes` | Có từ 2026.0. Dùng `Entities#active_section_plane` |
| `Model#save` | Luôn dùng `save_copy`; không có đường lưu thay thế |
| `Entities#clear!`, `purge_unused` | Từ bản sửa sau rà soát: công cụ không xóa gì khỏi model đang mở, model có dữ liệu thì từ chối |
| `Sketchup.file_new`, `Sketchup.send_action` | Không cần; giảm số đường có thể thay model |

## Sửa lại một điều đã viết trong thiết kế

Thiết kế 1.3.1 nói chỉ `Entity` có phép so sánh `==` không được tài liệu mô tả. Chưa đủ: tài liệu còn cho thấy **`Layer` định nghĩa riêng `==`** để hỏi hai layer có giống nhau không. Tài liệu không nói kết quả khi hai layer thuộc hai model khác nhau. Vì vậy `==` không được dùng để nhận biết model ở bất kỳ đâu; bài T3 giữ điều này.
