# encoding: UTF-8
# Trạng thái model ngoài hình học: camera, scene, style, hiển thị, bóng, tag, trục, mặt cắt,
# đơn vị, tên, chữ, kích thước, đường gióng... Chỉ đọc, không bao giờ khôi phục.
# KHÔNG đưa vào chữ ký BASE. Chỉ dùng hàm có từ SketchUp 2022 trở về trước.
#
# Mỗi mục có một trong ba kết quả khi so: không đổi, đã đổi, KHÔNG ĐỌC ĐƯỢC.
# Không đọc được không bao giờ được coi là không đổi.
module LqdBase
  module TrangThai
    # Hàm không có, báo lỗi, hoặc trả dữ liệu không hợp lệ
    class LoiDoc < LoiCongCu; end

    KHONG_DOC = 'KHÔNG ĐỌC ĐƯỢC'.freeze

    class Doc
      def initialize(model)
        @m = model
      end

      MUC = %i[duong_dan modified ten_mo_ta camera scene style hien_thi bong tag vat_lieu truc mat_cat don_vi doi_tuong_phu dang_sua].freeze
      MUC_NGHI = (MUC + %i[noi_dung definition]).freeze

      def lay(nghi)
        (nghi ? MUC_NGHI : MUC).map { |k| [k.to_s, muc(k)] }.to_h
      end

      def muc(k)
        v = send(k)
        JSON.generate(v)
        v
      rescue StandardError, NotImplementedError => e
        { KHONG_DOC => CuaRa.loi(e) }
      end

      # Gọi hàm API. Không có hàm thì là không đọc được
      def g(o, ham, *a)
        raise LoiDoc, "#{ham}: đối tượng không có" if o.nil?
        raise LoiDoc, "#{o.class}##{ham} không có trong bản SketchUp này" unless o.respond_to?(ham)
        o.public_send(ham, *a)
      end

      # Như g nhưng không chấp nhận nil
      def can(o, ham, *a)
        v = g(o, ham, *a)
        raise LoiDoc, "#{ham} trả về nil" if v.nil?
        tho(v)
      end

      def tho(v)
        case v
        when nil, true, false, String, Integer then v
        when Symbol then v.to_s
        when Length, Float
          f = v.to_f
          raise LoiDoc, "số không hợp lệ: #{f}" unless f.finite?
          f
        when Array then v.map { |x| tho(x) }
        when Hash then v.map { |a, b| [a.to_s, tho(b)] }.sort_by(&:first)
        when Time then v.to_f
        when Geom::Point3d, Geom::Vector3d, Geom::Transformation then v.to_a.map { |x| tho(x.to_f) }
        when Sketchup::Color then v.to_a
        else raise LoiDoc, "kiểu dữ liệu lạ: #{v.class}"
        end
      end

      def tung_cap(o)
        kq = []
        raise LoiDoc, 'danh sách không có' if o.nil?
        o.each_pair { |k, v| kq << [k.to_s, tho(v)] }
        raise LoiDoc, 'danh sách rỗng' if kq.empty?
        kq.sort_by(&:first)
      end

      # ---------- Các mục ----------
      def duong_dan
        can(@m, :path)
      end

      def modified
        v = g(@m, :modified?)
        raise LoiDoc, "modified? trả về #{v.inspect}" unless v == true || v == false
        v
      end

      def ten_mo_ta
        [can(@m, :name), can(@m, :description)]
      end

      def camera
        doc_camera(g(g(@m, :active_view), :camera))
      end

      def doc_camera(c)
        pc = g(c, :perspective?)
        hai = g(c, :is_2d?)
        kq = [can(c, :eye), can(c, :target), can(c, :up), pc ? 1 : 0, hai ? 1 : 0, can(c, :aspect_ratio), can(c, :image_width), g(c, :description).to_s]
        # fov chỉ có nghĩa với phối cảnh, height chỉ có nghĩa với phép chiếu song song
        kq << (pc ? ['fov', can(c, :fov), g(c, :fov_is_height?) ? 1 : 0] : ['height', can(c, :height)])
        kq << [can(c, :center_2d), can(c, :scale_2d)] if hai
        kq
      end

      def scene
        ps = g(@m, :pages)
        chon = g(ps, :selected_page)
        [can(ps, :size), chon && can(chon, :name), ps.map { |p| doc_scene(p) }]
      end

      CO = %i[use_axes? use_camera? use_hidden_geometry? use_hidden_objects? use_hidden_layers? use_rendering_options? use_section_planes? use_shadow_info? use_style?].freeze

      def doc_scene(p)
        co = CO.map { |x| g(p, x) ? 1 : 0 }
        ch = CO.zip(co).to_h
        an = g(p, :hidden_entities)
        { 'ten' => can(p, :name), 'mo_ta' => g(p, :description).to_s, 'co' => co, 'cho' => can(p, :delay_time), 'chuyen' => can(p, :transition_time),
          'hoat_hinh' => g(p, :include_in_animation?) ? 1 : 0,
          'camera' => ch[:use_camera?] == 1 ? doc_camera(g(p, :camera)) : nil,
          'truc' => ch[:use_axes?] == 1 ? can(g(p, :axes), :to_a) : nil,
          'style' => ch[:use_style?] == 1 ? can(g(p, :style), :name) : nil,
          'hien_thi' => ch[:use_rendering_options?] == 1 ? tung_cap(g(p, :rendering_options)) : nil,
          'bong' => ch[:use_shadow_info?] == 1 ? tung_cap(g(p, :shadow_info)) : nil,
          'tag' => (g(p, :layers) || []).map { |l| can(l, :name) }.sort,
          'thu_muc_tag' => (g(p, :layer_folders) || []).map { |l| can(l, :name) }.sort,
          'an' => an && an.map { |e| can(e, :persistent_id) }.sort }
      end

      # active_style là bản tạm; sửa chưa lưu thể hiện ở active_style_changed và ở mục hiển thị
      def style
        ss = g(@m, :styles)
        [ss.map { |s| [can(s, :name), g(s, :description).to_s] }, can(g(ss, :selected_style), :name), g(ss, :active_style_changed) ? 1 : 0]
      end

      def hien_thi
        tung_cap(g(@m, :rendering_options))
      end

      def bong
        tung_cap(g(@m, :shadow_info))
      end

      def tag
        ls = g(@m, :layers)
        [can(g(@m, :active_layer), :name), ls.map { |l| doc_tag(l) }, g(ls, :folders).map { |f| doc_thu_muc(f) }]
      end

      def doc_tag(l)
        ne = g(l, :line_style)
        tm = g(l, :folder)
        [can(l, :name), g(l, :visible?) ? 1 : 0, can(l, :color), can(l, :page_behavior), ne && can(ne, :name), tm && can(tm, :name)]
      end

      def doc_thu_muc(f)
        [can(f, :name), g(f, :visible?) ? 1 : 0, g(f, :visible_on_new_pages?) ? 1 : 0, g(f, :folders).map { |x| doc_thu_muc(x) }]
      end

      # Mọi vật liệu, kể cả chưa dùng
      def vat_lieu
        g(@m, :materials).map do |x|
          t = g(x, :texture)
          [can(x, :name), can(x, :color), can(x, :alpha), t && File.basename(can(t, :filename))]
        end.sort_by(&:first)
      end

      def truc
        can(g(@m, :axes), :to_a)
      end

      def mat_cat
        a = g(g(@m, :entities), :active_section_plane)
        [a && can(a, :persistent_id), tat_ca(Sketchup::SectionPlane).map { |s| [can(s, :persistent_id), can(s, :get_plane), can(s, :name), can(s, :symbol), g(s, :active?) ? 1 : 0] }]
      end

      def don_vi
        kq = g(@m, :options).map { |p| [ten = can(p, :name), nhom_don_vi(ten, p)] }
        raise LoiDoc, 'không có nhóm tùy chọn nào' if kq.empty?
        kq.sort_by(&:first)
      end

      # Lỗi vẫn là lỗi, chỉ thêm tên nhóm để biết nhóm nào không đọc được
      def nhom_don_vi(ten, p)
        ten == 'NamedOptions' ? named_options(p) : tung_cap(p)
      rescue StandardError, NotImplementedError => e
        raise LoiDoc, "nhóm #{ten}: #{CuaRa.chu_loi(e)}"
      end

      # Riêng NamedOptions được phép rỗng: SketchUp 2022 thật luôn có nhóm này với 0 mục.
      # Chỉ tin là rỗng khi duyệt xong không lỗi VÀ size trả về đúng số nguyên bằng số mục đã duyệt.
      # Vẫn ghi tên nhóm kèm danh sách rỗng, nên có thêm mục là thấy đổi. Mọi nhóm khác rỗng vẫn là không đọc được
      def named_options(p)
        raise LoiDoc, 'each_pair không có trong bản SketchUp này' unless p.respond_to?(:each_pair)
        kq = []
        p.each_pair { |k, v| kq << [k.to_s, tho(v)] }
        n = g(p, :size)
        raise LoiDoc, "size trả về #{n.inspect}" unless n.is_a?(Integer)
        raise LoiDoc, "size là #{n} nhưng duyệt được #{kq.size} mục" unless n == kq.size
        kq.sort_by(&:first)
      end

      # Group hoặc component đang mở để sửa. nil là không mở gì (đúng tài liệu)
      def dang_sua
        v = g(@m, :active_path)
        v.nil? ? 0 : v.size
      end

      # Mọi đối tượng không phải cạnh, mặt, group, component. Chữ ký BASE chỉ ghi tên lớp của chúng
      def doi_tuong_phu
        cac_bo.flat_map { |ten, ents| ents.reject { |e| quen?(e) }.map { |e| [ten] + doc_phu(e) } }
      end

      def quen?(e)
        [Sketchup::Edge, Sketchup::Face, Sketchup::Group, Sketchup::ComponentInstance].any? { |k| e.is_a?(k) }
      end

      # Tập entities ngoài cùng và của mọi definition đang có
      def cac_bo
        [['', g(@m, :entities)]] + moi_definition.map { |d| [can(d, :name), g(d, :entities)] }
      end

      # Mọi definition: danh sách của model, cộng những gì đi tới được qua group và component lồng nhau.
      # Không chỉ tin danh sách của model, để không bỏ sót chỗ nào có thể giấu dữ liệu
      def moi_definition
        ds = g(@m, :definitions).to_a
        co = {}.compare_by_identity
        ds.each { |d| co[d] = true }
        cho = [g(@m, :entities)] + ds.map { |d| g(d, :entities) }
        until cho.empty?
          cho.shift.each do |e|
            next unless e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance)
            d = g(e, :definition)
            next if co[d] || ds.any? { |x| x == d }
            co[d] = true
            ds << d
            cho << g(d, :entities)
          end
        end
        ds
      end

      def tat_ca(lop)
        cac_bo.flat_map { |_, ents| ents.grep(lop) }
      end

      def doc_phu(e)
        chung = [e.class.name, can(e, :persistent_id), can(g(e, :layer), :name), g(e, :hidden?) ? 1 : 0, (v = g(e, :material)) && can(v, :name)]
        rieng = case e
                when Sketchup::ConstructionLine then [g(e, :start), g(e, :end)].map { |x| tho(x) } + [can(e, :position), can(e, :direction), can(e, :stipple)]
                when Sketchup::ConstructionPoint then [can(e, :position)]
                when Sketchup::Text then [can(e, :text), can(e, :point), tho(g(e, :vector)), g(e, :display_leader?) ? 1 : 0, can(e, :leader_type), can(e, :arrow_type), can(e, :line_weight)]
                when Sketchup::DimensionLinear then [can(e, :text), dau_mut(g(e, :start)), dau_mut(g(e, :end)), can(e, :offset_vector), can(e, :text_position), can(e, :arrow_type)]
                when Sketchup::DimensionRadial then [can(e, :text), can(e, :leader_break_point), can(e, :leader_points), can(e, :arrow_type)]
                when Sketchup::Image then [can(e, :path), can(e, :transformation), can(e, :width), can(e, :height)]
                when Sketchup::SectionPlane then [can(e, :get_plane)]
                else [can(g(e, :bounds), :min), can(g(e, :bounds), :max)] # lớp chưa biết: ít nhất theo vị trí
                end
        chung + rieng
      end

      # [đối tượng hoặc nil, điểm]
      def dau_mut(v)
        raise LoiDoc, 'đầu kích thước không hợp lệ' unless v.is_a?(Array) && v.size == 2
        [v[0] && can(v[0], :persistent_id), can(v, :last)]
      end

      def noi_dung
        ChuKy.van_tay(@m)
      end

      # Definition chưa được đặt vào model vẫn có thể bị sửa
      def definition
        d = ChuKy::Doc.new(@m)
        g(@m, :definitions).map { |x| [can(x, :name), g(x, :description).to_s, d.hinh(g(x, :entities))] }.sort_by(&:to_s)
      end
    end

    # nghi = true: đọc thêm nội dung và mọi definition, dùng cho model nghỉ
    def self.doc(model, nghi = false)
      Doc.new(model).lay(nghi)
    end

    def self.khong_doc_duoc(tt)
      tt.select { |_, v| v.is_a?(Hash) && v.key?(KHONG_DOC) }.map { |k, v| "#{k} (#{v[KHONG_DOC]})" }
    end

    # { doi: [mục đã đổi], khong_doc: [mục không đọc được ở a hoặc b] }
    def self.so(a, b)
      kd = (khong_doc_duoc(a) + khong_doc_duoc(b)).uniq
      bo = [a, b].flat_map { |t| t.select { |_, v| v.is_a?(Hash) && v.key?(KHONG_DOC) }.keys }
      { doi: (a.keys | b.keys).reject { |k| bo.include?(k) || (a.key?(k) && b.key?(k) && a[k] == b[k]) }, khong_doc: kd }
    end

    TEN = { 'duong_dan' => 'đường dẫn', 'modified' => 'cờ đã sửa', 'ten_mo_ta' => 'tên hoặc mô tả', 'camera' => 'camera', 'scene' => 'scene',
            'style' => 'style', 'hien_thi' => 'kiểu hiển thị', 'bong' => 'bóng đổ', 'tag' => 'tag', 'vat_lieu' => 'vật liệu', 'truc' => 'trục', 'mat_cat' => 'mặt cắt',
            'don_vi' => 'đơn vị', 'doi_tuong_phu' => 'chữ, kích thước, đường gióng', 'dang_sua' => 'group đang mở để sửa',
            'noi_dung' => 'nội dung hình học', 'definition' => 'component trong model' }.freeze

    def self.mo_ta(so)
      l = []
      l << "đã đổi: #{so[:doi].map { |k| TEN[k] || k }.join(', ')}" unless so[:doi].empty?
      l << "không đọc được: #{so[:khong_doc].join('; ')}" unless so[:khong_doc].empty?
      l
    end
  end
end
