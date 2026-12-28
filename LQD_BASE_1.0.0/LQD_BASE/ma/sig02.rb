# encoding: UTF-8
# SIG-02: gài 7 lỗi vào BẢN SAO TẠM đang mở, xem công cụ so có phát hiện đủ không.
# Mỗi lỗi nằm trong một thao tác rồi hủy ngay. Bản sao tạm không bao giờ được lưu.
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

    # Chưa được phép ghi Attribute Dictionary, nên thuộc tính lạ chỉ thêm vào bản chữ ký
    # trong bộ nhớ. Phần đọc thuộc tính thật được kiểm riêng bằng cách so nguyên văn với get_attribute
    def thuoc_tinh
      b = Marshal.load(Marshal.dump(@goc))
      nut = b['doi_tuong'].find { |n| n['ten'] == 'LQD_Stair' }
      nut['con'].find { |n| n['ten'] == 'Bậc 6' }['thuoc_tinh']['LA'] = { 'x' => 1 }
      that = %w[data rail].all? { |k| nut['thuoc_tinh']['LQD_Stair'][k] == @t.get_attribute('LQD_Stair', k) }
      ghi('g. Thêm một thuộc tính lạ (trên bản chữ ký, không ghi vào model)', 'Bậc 6', 'Thuộc tính', ChuKy.so(@goc, b), true,
          "Đọc thuộc tính thật: #{that ? 'trùng nguyên văn data, rail' : 'KHÔNG trùng'}")
      @kq.last['dat'] &&= that
    end
  end
end
