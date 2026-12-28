# encoding: UTF-8
# Dựng từng trường hợp bằng chính plugin gốc. Công cụ chỉ vẽ mặt bằng, chọn mặt,
# trả lời hộp thoại; mọi thuộc tính trên thang đều do plugin ghi.
module LqdBase
  class ThucHien
    LQD = ::LQD_Stair
    TU = 'LQD_Stair'.freeze

    attr_reader :bang_chung

    # luu: hàm lưu bản "trước"; thu_vien: thư mục mẫu riêng của lượt chạy
    def initialize(ca, nhat_ky, thu_vien, luu)
      @ca = ca
      @log = nhat_ky
      @tv = thu_vien
      @luu = luu
      @model = Sketchup.active_model
      @bang_chung = {}
    end

    def chay
      cu = LQD::PickTool.class_variable_defined?(:@@last) ? LQD::PickTool.class_variable_get(:@@last) : nil
      send(@ca[:cach])
    ensure
      LQD::PickTool.class_variable_set(:@@last, cu)
      @model.selection.clear
    end

    # ---------- Thao tác chung ----------
    def ve(faces)
      faces.map { |f| @model.entities.add_face(f.map { |x, y| Geom::Point3d.new(x.mm, y.mm, 0) }) }
    end

    # Đi đúng đường của người dùng: chọn mặt, chọn kiểu, trả lời hộp thoại, dựng
    def dung_thang(kieu, faces, nhap, moi_phien = true)
      LQD::PickTool.class_variable_set(:@@last, nil) if moi_phien
      truoc = @model.entities.to_a
      mat = ve(faces)
      @model.selection.clear
      @model.selection.add(mat)
      tool = LQD::PickTool.new
      tool.activate
      raise 'Plugin không xếp được thứ tự các mặt' unless tool.instance_variable_get(:@ordered)
      LQD::PickTool.class_variable_set(:@@last, tool.defaults.merge(type: kieu))
      GiaoDien.tra_loi = nhap.reject { |k, _| k == :steps && tool.instance_variable_get(:@divided) }
      tool.build_chosen
      con = GiaoDien.tra_loi
      raise "Plugin không hỏi các ô: #{con.keys.join(', ')}" unless con.empty?
      @model.selection.clear
      thang = (@model.entities.to_a - truoc).find { |e| e.is_a?(Sketchup::Group) }
      raise "Không dựng được thang. Thông báo cuối: #{@log.last && @log.last[1]}" unless thang
      thang
    end

    def chon(e)
      @model.selection.clear
      @model.selection.add(e)
    end

    def rail(e)
      t = e.get_attribute(TU, 'rail')
      t && JSON.parse(t)
    end

    # Mở bảng lan can với e, sửa vài ô rồi bấm Áp dụng
    def mo_bang(e)
      b = GiaoDien::Bang.new
      LQD.show_rails(b, e)
      b
    end

    def ap_dung(b, e, sua = {})
      LQD.apply_rails(b, e, b.o_nhap.merge(sua))
      @log << ['BẢNG LAN CAN', b.render['message'].to_s]
    end

    def ten_con(e)
      e.entities.grep(Sketchup::Group).map(&:name)
    end

    def hop_mm(e)
      b = e.bounds
      [b.width, b.height, b.depth].map { |x| (x.to_f * 25.4).round(3) }
    end

    # Đo từ hình, không đọc thuộc tính
    def do_thang(e)
      bac = e.entities.grep(Sketchup::Group).select { |g| g.name =~ /\ABậc \d+\z/ }
      day = bac.map { |g| (g.bounds.depth.to_f * 25.4).round(3) }.uniq
      { 'hop_bao_mm' => hop_mm(e), 'so_tam_bac' => bac.size, 'day_tam_bac_mm' => day,
        'nhom_con' => ten_con(e).group_by { |n| n.sub(/ \d+\z/, '') }.map { |k, v| [k, v.size] }.to_h }
    end

    def khoi(ents, ten, x, y, z, rong, cao)
      g = ents.add_group
      g.name = ten
      p = [[0, 0], [rong, 0], [rong, rong], [0, rong]].map { |a, b| [x + a, y + b] }
      d, t = [z, z + cao].map { |h| p.map { |a, b| Geom::Point3d.new(a.mm, b.mm, h.mm) } }
      g.entities.add_face(d)
      g.entities.add_face(t)
      4.times { |i| j = (i + 1) % 4; g.entities.add_face([d[i], d[j], t[j], t[i]]) }
      g
    end

    def ket(du)
      @bang_chung = du
    end

    # ---------- Nhóm thang, thông số, lan can ----------
    def dung
      faces = MatBang.lay(@ca[:mat_bang], **@ca[:kich_thuoc])[0]
      t = dung_thang(@ca[:kieu], faces, @ca[:nhap])
      ket('do_tu_hinh' => do_thang(t))
    end

    def ve_tu_do(diem)
      LQD::PickTool.class_variable_set(:@@last, nil)
      @model.selection.clear
      tool = LQD::FreeRailTool.new
      tool.activate
      tool.instance_variable_set(:@points, diem.map { |p| p.map { |v| v / 25.4 } })
      truoc = @model.entities.to_a
      tool.finish(@model.active_view)
      g = (@model.entities.to_a - truoc).find { |e| e.is_a?(Sketchup::Group) }
      raise "Không dựng được lan can tự do. #{@log.last && @log.last[1]}" unless g
      g
    end

    def tu_do
      g = ve_tu_do(@ca[:diem])
      ket('do_tu_hinh' => { 'hop_bao_mm' => hop_mm(g), 'so_doi_tuong' => g.entities.to_a.size })
    end

    def doi_lan_can
      dung
      t = @model.entities.grep(Sketchup::Group).first
      @luu.call
      b = mo_bang(t)
      ap_dung(b, t, 'song' => 'Gỗ vuông', 'song2' => 'Không', 'profile' => 'Gỗ chữ nhật 60x50', 'rail_height' => '1000')
      raise 'Lan can không đổi' unless rail(t)['song'] == 'Gỗ vuông'
      ket('do_tu_hinh' => do_thang(t))
    end

    # ---------- Tái hiện BUG-01 đến BUG-12 ----------
    def thang_mau(kieu = 'Bản đan', nhap = {}, mb = 'THANG', dx = 0, moi_phien = true)
      faces, n = MatBang.lay(mb)
      dung_thang(kieu, MatBang.doi(faces, dx, 0), { height: n * 165.0, steps: n, rail: 'Hai bên' }.merge(nhap), moi_phien)
    end

    def bug01
      t = thang_mau
      khoi(t.entities, 'Lan can phụ của tôi', 2000, 0, 0, 200, 300)
      t.entities.grep(Sketchup::Group).find { |g| g.name == 'Lan can trái' }.name = 'LC doi ten'
      @luu.call
      truoc = ten_con(t).select { |n| n =~ /Lan can|LC/ }
      ap_dung(mo_bang(t), t)
      sau = ten_con(t).select { |n| n =~ /Lan can|LC/ }
      ket('truoc' => truoc, 'sau' => sau,
          'tai_hien' => !sau.include?('Lan can phụ của tôi') && sau.include?('LC doi ten') && sau.include?('Lan can trái'))
    end

    def bug02
      a = thang_mau('Bản đan', rail: 'Trái', preset: 'Gỗ vuông hiện đại')
      b = thang_mau('Bản đan', { rail: 'Phải', preset: 'Inox thanh ngang' }, 'THANG', 3000)
      @luu.call
      truoc = rail(b)
      bang = mo_bang(a)
      cu = LQD.instance_variable_get(:@rail_stair)
      LQD.instance_variable_set(:@rail_stair, a)
      chon(b)
      dich = LQD.dialog_stair # thang mà nút Áp dụng của plugin sẽ nhận
      ap_dung(bang, dich)
      LQD.instance_variable_set(:@rail_stair, cu)
      loc = ->(r) { [r['song'], r['rail']] }
      ket('B_truoc' => loc.call(truoc), 'A' => loc.call(rail(a)), 'B_sau' => loc.call(rail(b)),
          'tai_hien' => dich == b && loc.call(rail(b)) == loc.call(rail(a)) && loc.call(truoc) != loc.call(rail(b)))
    end

    # Lưu một khối thành mẫu song bằng chính hàm của plugin, vào thư viện riêng
    def luu_mau(ten, rong)
      g = khoi(@model.entities, "nguon #{ten} #{rong}", -3000, rong * 10, 0, rong, 1000)
      chon(g)
      LQD.write_item(GiaoDien::Bang.new, 'Song', ten, 'Ghi đè?')
      f = File.join(@tv, 'Song', "#{ten}.skp")
      raise 'Không lưu được mẫu vào thư viện riêng' unless File.exist?(f)
      f
    end

    def dat_mau(nhap)
      thang_mau('Bản đan', { song: 'TV: Song A', song2: 'Không' }.merge(nhap))
    end

    def bug03
      f = luu_mau('Song A', 20)
      t = dat_mau({})
      @luu.call
      truoc = rail(t)['song']
      File.delete(f) # mẫu trong thư mục riêng của lượt chạy, do chính ca này tạo
      b = mo_bang(t)
      o = b.o_nhap['song']
      ap_dung(b, t)
      ket('song_truoc' => truoc, 'o_chon_hien' => o, 'song_sau' => rail(t)['song'], 'tai_hien' => rail(t)['song'] != truoc)
    end

    def bug04
      a = thang_mau('Bản đan', height: 1980.0)
      thang_mau('Thép hình', { height: 3300.0, rail: 'Không' }, 'THANG', 3000)
      @luu.call
      # Công cụ không được xóa khóa rail trong model. Thay vào đó che khóa này khi plugin
      # đọc thang A (chỉ trên đối tượng Ruby trong bộ nhớ), nên plugin thấy như thang không có rail
      a.define_singleton_method(:get_attribute) do |tu, k, *m|
        tu == 'LQD_Stair' && k == 'rail' ? m.first : super(tu, k, *m)
      end
      begin
        ap_dung(mo_bang(a), a)
      ensure
        a.singleton_class.send(:remove_method, :get_attribute)
      end
      r = rail(a)
      ket('cach_tao' => 'Che khóa rail khi đọc, không xóa trong model', 'kieu_that' => 'Bản đan', 'cao_that_mm' => 1980.0,
          'rail_type' => r['type'], 'rail_height_mm' => (r['height'].to_f * 25.4).round(3), 'tai_hien' => r['type'] != 'Bản đan')
    end

    def bug05
      g = ve_tu_do([[0, 0, 0], [2000, 0, 0]])
      khoi(g.entities, 'Đồ của tôi', 0, 500, 0, 200, 200)
      @luu.call
      truoc = ten_con(g).include?('Đồ của tôi')
      ap_dung(mo_bang(g), g)
      sau = ten_con(g).include?('Đồ của tôi')
      ket('truoc' => truoc, 'sau' => sau, 'tai_hien' => truoc && !sau)
    end

    def bug06
      t = thang_mau
      @luu.call
      truoc = t.get_attribute(TU, 'rail')
      b = mo_bang(t)
      ap_dung(b, t, 'song' => 'TV: khong co mau nay') # plugin báo lỗi và hủy thao tác
      ket('thong_bao_loi' => @log.select { |k, _| k == 'THÔNG BÁO' }.last[1].lines.first.strip,
          'bang_bao' => b.render['message'], 'rail_khong_doi' => t.get_attribute(TU, 'rail') == truoc,
          'tai_hien' => t.get_attribute(TU, 'rail') == truoc && b.render['message'].include?('Đã cập nhật'))
    end

    def bug07
      t = thang_mau('Sắt hộp bậc gỗ', { rail: 'Không' }, 'L')
      nghi = t.entities.grep(Sketchup::Group).find { |g| g.name == 'Bậc 9' }
      khung = t.entities.grep(Sketchup::Group).find { |g| g.name.start_with?('Khung thép') }
      day = nghi.bounds.min.z.to_f
      # Bắn tia từ dưới chiếu nghỉ xuống, lưới 20 mm, bỏ 150 mm sát hai mép có đà ngang
      khe = []
      (0..42).each do |i|
        (8..49).each do |j|
          x, y = i * 20, 270 * 8 + j * 20
          hit = @model.raytest([Geom::Point3d.new(x.mm, y.mm, day - 0.04), Geom::Vector3d.new(0, 0, -1)])
          khe << (day - hit[0].z.to_f) * 25.4 if hit && hit[1].include?(khung)
        end
      end
      khe.sort!
      ket('khe_nho_nhat_mm' => khe.min && khe.min.round(2), 'khe_giua_mm' => khe[khe.size / 2] && khe[khe.size / 2].round(2), 'khe_lon_nhat_mm' => khe.max && khe.max.round(2), 'so_tia_trung_khung' => khe.size,
          'tai_hien' => !khe.empty? && khe.min > 1.0)
    end

    def bug08
      faces, n = MatBang.lay('CHIASAN')
      t = dung_thang('Sắt hộp bậc gỗ', faces, height: n * 165.0) # để nguyên 21 bậc, dày 120 mm
      d = do_thang(t)
      r = rail(t)
      ket('hinh' => d.values_at('so_tam_bac', 'day_tam_bac_mm'), 'rail_steps' => r['steps'],
          'rail_thick_mm' => (r['thick'].to_f * 25.4).round(3), 'rail_mortar_mm' => (r['mortar'].to_f * 25.4).round(3),
          'tai_hien' => r['steps'] != d['so_tam_bac'] && d['day_tam_bac_mm'] != [(r['thick'].to_f * 25.4).round(3)])
    end

    # Song mẫu là khối vuông cao 1000 mm; nhận theo hình vì tên definition do SketchUp đặt
    def be_rong_song(t)
      g = t.entities.grep(Sketchup::Group).find { |x| x.name == 'Lan can trái' }
      rong = g.entities.select { |e| e.respond_to?(:definition) && e.definition.name !~ /\ALQD / }.map do |e|
        w, d, h = [:width, :height, :depth].map { |k| e.definition.bounds.send(k).to_f * 25.4 }
        w.round(3) if (h - 1000).abs < 0.5 && (w - d).abs < 0.01
      end.compact.uniq
      raise "Không nhận ra song mẫu trong lan can (#{rong.inspect})" unless rong.size == 1
      rong[0]
    end

    def bug09
      luu_mau('Song A', 20)
      t = dat_mau(rail: 'Trái')
      @luu.call
      truoc = be_rong_song(t)
      luu_mau('Song A', 50)
      ap_dung(mo_bang(t), t)
      sau = be_rong_song(t)
      ket('mau_moi_rong_mm' => 50.0, 'song_truoc_mm' => truoc, 'song_sau_mm' => sau, 'tai_hien' => sau == truoc)
    end

    def bug10
      t = thang_mau('Thang xuong ca', rail: 'Không')
      r = rail(t)
      ket('nhom_con' => do_thang(t)['nhom_con'], 'rail_type' => r['type'],
          'tai_hien' => do_thang(t)['so_tam_bac'] == 17 && r['type'] == 'Thang xuong ca')
    end

    def bug11
      t = thang_mau('Bản đan', rail_height: 912.6, inset: 52.4)
      tool = LQD::PostTool.new(t, LQD.rail_options(t))
      them = tool.instance_variable_get(:@spots).map { |k, v| [k, v.map(&:dup)] }.to_h
      s = them['L'].first.dup
      s[1] += 1500 / 25.4
      s[2] += 800 / 25.4
      s[3] += 800 / 25.4
      them['L'] << s
      tool.apply(them) # thêm một trụ chỉnh tay
      @luu.call
      truoc = rail(t)
      ap_dung(mo_bang(t), t) # chỉ mở rồi bấm Áp dụng
      sau = rail(t)
      mm = ->(r, k) { (r[k].to_f * 25.4).round(4) }
      ket('cao_tay_vin_mm' => [mm.call(truoc, 'rail_height'), mm.call(sau, 'rail_height')],
          'cach_mep_mm' => [mm.call(truoc, 'inset'), mm.call(sau, 'inset')],
          'tru_chinh_tay' => [!truoc['posts'].nil?, !sau['posts'].nil?],
          'tai_hien' => mm.call(sau, 'rail_height') == 913.0 && !truoc['posts'].nil? && sau['posts'].nil?)
    end

    def bug12
      t = thang_mau
      @luu.call
      song = rail(t)['song']
      tool = LQD::PostTool.new(t, LQD.rail_options(t)) # công cụ trụ đang mở
      ap_dung(mo_bang(t), t, 'song' => 'Gỗ vuông')
      giua = rail(t)['song']
      tool.onReturn(@model.active_view)
      ket('song' => [song, giua, rail(t)['song']], 'tai_hien' => giua == 'Gỗ vuông' && rail(t)['song'] == song)
    end
  end
end
