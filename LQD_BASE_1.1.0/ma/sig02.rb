# encoding: UTF-8
# SIG-02: gài lỗi vào BẢN SAO TẠM, xem công cụ so có phát hiện đủ không.
# Bài a đến g: mỗi lỗi nằm trong một thao tác rồi hủy ngay, không lưu.
# Bài h, i: lưu ra SKP tạm, mở lại, đọc, rồi xóa SKP tạm.
module LqdBase
  class Sig02
    def initialize(model)
      @m = model
      @t = model.entities.grep(Sketchup::Group).find { |g| g.name == 'LQD_Stair' }
      @kq = []
    end

    def bac(i)
      @t.entities.grep(Sketchup::Group).find { |g| g.name == "Bậc #{i}" }
    end

    def nhom(ten)
      @t.entities.grep(Sketchup::Group).find { |g| g.name.start_with?(ten) }
    end

    def chay
      raise 'Bản sao tạm không có thang LQD_Stair' unless @t
      @goc = ChuKy.doc(@m)
      [0.02, 0.05].each { |d| doi_dinh(d) }
      lam('b. Xoay group con 0,01°', 'Bậc 5', 'Phép biến đổi') do
        g = bac(5)
        g.transform!(Geom::Transformation.rotation(g.bounds.center, Geom::Vector3d.new(0, 0, 1), 0.01 * Math::PI / 180))
      end
      lam('c. Co giãn một Component 0,1%', 'Lan can trái', 'Phép biến đổi') do
        i = nhom('Lan can trái').entities.grep(Sketchup::ComponentInstance).first
        i.transform!(Geom::Transformation.scaling(i.transformation.origin, 1.001))
      end
      lam('d. Xóa một group lồng bên trong', 'Khung thép', 'Thiếu đối tượng') do
        k = nhom('Khung thép').entities
        k.erase_entities([k.grep(Sketchup::Group).last])
      end
      lam('e. Đổi tag', 'Bậc 2', 'Tag') { bac(2).layer = @m.layers['LQD_KhungThep'] }
      lam('f. Đổi vật liệu', 'Bậc 4', 'Vật liệu') { bac(4).material = @m.materials['LQD_KhungThep'] }
      thuoc_tinh
      @kq
    end

    def lam(ten, cho, loai)
      @m.start_operation("LQD BASE #{ten}", true)
      them = begin
        yield
        so = ChuKy.so(@goc, ChuKy.doc(@m))
      ensure
        @m.abort_operation
      end
      sach = ChuKy.so(@goc, ChuKy.doc(@m)).empty?
      ghi(ten, cho, loai, so, sach, nil)
      them
    end

    def ghi(ten, cho, loai, so, sach, ghi_chu)
      dung_cho = !so.empty? && so.all? { |d| d['cho'].include?("\"#{cho}") }
      co = so.any? { |d| d['loai'] == loai }
      nhan = so.all? { |d| d['nhan'] == 'NGOÀI Ý MUỐN' }
      @kq << { 'loi_gai' => ten, 'phat_hien' => co, 'dung_cho' => dung_cho, 'dung_nhan' => nhan, 'huy_xong_tro_lai_nhu_cu' => sach,
               'dat' => co && dung_cho && nhan && sach, 'ghi_chu' => ghi_chu, 'khac_biet' => so.first(6) }
    end

    # Bài h, i: sửa thật trên SKP tạm, lưu, đóng, mở lại rồi mới đọc. Không đụng file BASE.
    # SKP tạm bị xóa sau mỗi bài
    def qua_dia(file_base)
      @base = file_base
      [mot_bai('h. Ghi thuộc tính lạ vào Attribute Dictionary của SKP tạm, lưu, mở lại', 'Bậc 6', 'Thuộc tính', 'LQD_BASE_THU.la') do |s|
        s.bac(6).set_attribute('LQD_BASE_THU', 'la', 'thu 123')
        nil
      end,
       mot_bai('i. Dời một đỉnh 0,02 mm trong SKP tạm, lưu, mở lại', 'Bậc 3', 'Đỉnh', nil) do |s|
         s.doi_dinh_that(0.02)
       end]
    end

    def mot_bai(ten, cho, loai, khoa)
      m = LqdBase.mo_ban_sao(@base)
      goc_doc = ChuKy.doc(m)
      nguon = m.path.to_s
      truoc = yield(Sig02.new(m))
      f = File.join(LqdBase.tam, "sig02_#{rand(16**6)}.skp")
      LqdBase.luu_ban_sao(m, f)
      m2 = LqdBase.mo_ban_sao(f)
      mo = m2.path.to_s
      sau = ChuKy.doc(m2)
      so = ChuKy.so(goc_doc, sau)
      Sketchup.active_model.close(true)
      [nguon, f, mo].each { |x| File.delete(x) if File.exist?(x) }
      xoa = [nguon, f, mo].none? { |x| File.exist?(x) }
      ghi(ten, cho, loai, so, true, nil)
      r = @kq.pop
      r.delete('huy_xong_tro_lai_nhu_cu')
      r['da_xoa_skp_tam'] = xoa
      r['dung_mot_khac_biet'] = so.size == 1 && so[0]['khoa'] == khoa if khoa
      r['gia_tri_doc_lai'] = so[0] && so[0]['b'] if khoa
      if truoc
        r['doi_truoc_khi_luu_mm'] = truoc.round(5)
        r['doi_sau_khi_mo_lai_mm'] = lech_lon_nhat(goc_doc, sau)
        r['ghi_chu'] = 'SketchUp không giữ phép dời này: CHƯA ĐỦ BẰNG CHỨNG. Ngưỡng 0,01 mm giữ nguyên' if (r['doi_sau_khi_mo_lai_mm'] || 0) <= ChuKy::So::NG_DINH
      end
      r['dat'] &&= xoa && (!khoa || (r['dung_mot_khac_biet'] && r['gia_tri_doc_lai'] == 'thu 123'))
      r
    end

    # Độ dời thật của đỉnh ở "Bậc 3", tính từ hai bản đọc, không qua bộ so sánh
    def lech_lon_nhat(a, b)
      p, q = [a, b].map do |ck|
        t = ck['doi_tuong'].find { |n| n['ten'] == 'LQD_Stair' }
        n = t['con'].find { |x| x['ten'] == 'Bậc 3' }
        ck['hinh'][n['hinh']]['dinh'].map { |x| ChuKy.diem(n['phep'], x) }
      end
      p.map { |x| q.map { |y| Math.sqrt((0..2).sum { |i| (x[i] - y[i])**2 }) }.min }.max.*(25.4).round(5)
    end

    def doi_dinh_that(mm)
      g = bac(3)
      v = g.entities.grep(Sketchup::Edge).first.start
      x = v.position.x.to_f
      g.entities.transform_by_vectors([v], [Geom::Vector3d.new(mm.mm, 0, 0)])
      v.valid? ? (v.position.x.to_f - x) * 25.4 : 0.0
    end

    # Kế hoạch yêu cầu 0,02 mm. Dung sai của SketchUp là 0,001 inch (0,0254 mm), nên đọc lại
    # vị trí thật sau khi dời. Dời 0,05 mm chỉ là ca tham khảo, không thay ca 0,02 mm
    def doi_dinh(mm)
      g = bac(3)
      ten = "a. Dời một đỉnh #{mm.to_s.tr('.', ',')} mm"
      that = nil
      lam(ten, 'Bậc 3', 'Đỉnh') do
        v = g.entities.grep(Sketchup::Edge).first.start
        p = v.position.to_a.map(&:to_f)
        g.entities.transform_by_vectors([v], [Geom::Vector3d.new(mm.mm, 0, 0)])
        that = g.entities.grep(Sketchup::Edge).flat_map(&:vertices).map { |w| ((w.position.x.to_f - p[0]) * 25.4) if (w.position.y.to_f - p[1]).abs < 1e-6 && (w.position.z.to_f - p[2]).abs < 1e-6 }
                .compact.select { |d| d.abs <= mm * 1.5 }.max_by(&:abs)
      end
      r = @kq.last
      r['doi_that_mm'] = that && that.round(5)
      r['tham_khao'] = true if mm != 0.02
      return if r['dat'] || (that && that.abs > ChuKy::So::NG_DINH)
      r['ghi_chu'] = 'SketchUp không thực hiện phép dời này, nên chưa kiểm được công cụ so ở mức này: CHƯA ĐỦ BẰNG CHỨNG'
    end

    # Chỉ thử bộ so sánh: thuộc tính lạ thêm vào bản chữ ký trong bộ nhớ.
    # Thuộc tính ghi thật vào Attribute Dictionary được thử ở bài h
    def thuoc_tinh
      b = Marshal.load(Marshal.dump(@goc))
      nut = b['doi_tuong'].find { |n| n['ten'] == 'LQD_Stair' }
      nut['con'].find { |n| n['ten'] == 'Bậc 6' }['thuoc_tinh']['LA'] = { 'x' => 1 }
      that = %w[data rail].all? { |k| nut['thuoc_tinh']['LQD_Stair'][k] == @t.get_attribute('LQD_Stair', k) }
      ghi('g. Bộ so sánh: thêm thuộc tính lạ vào bản chữ ký', 'Bậc 6', 'Thuộc tính', ChuKy.so(@goc, b), true,
          "Đọc thuộc tính thật: #{that ? 'trùng nguyên văn data, rail' : 'KHÔNG trùng'}")
      @kq.last['dat'] &&= that
    end
  end
end
