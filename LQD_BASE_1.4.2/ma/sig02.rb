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
      @ket_qua_dia = []
    end

    def model
      @m
    end

    def bac(i)
      @t.entities.grep(Sketchup::Group).find { |g| g.name == "Bậc #{i}" }
    end

    def nhom(ten)
      @t.entities.grep(Sketchup::Group).find { |g| g.name.start_with?(ten) }
    end

    def chay
      raise 'Bản sao tạm không có thang LQD_Stair' unless @t
      LqdBase.chi_model_tam!(@m)
      LqdBase.trong_luc_sua { gai_trong_bo_nho }
      @kq
    end

    def gai_trong_bo_nho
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
               'dat' => co && dung_cho && nhan && sach, 'ghi_chu' => ghi_chu, 'khac_biet' => so }
    end

    # Bài h, i: sửa thật trên SKP tạm, lưu, đóng, mở lại rồi mới đọc. Không đụng file BASE.
    # SKP tạm bị xóa sau mỗi bài
    def qua_dia(file_base, sha = nil)
      @base = file_base
      @sha = sha
      [mot_bai('h. Ghi thuộc tính lạ vào Attribute Dictionary của SKP tạm, lưu, mở lại', 'Bậc 6', 'Thuộc tính', 'LQD_BASE_THU.la') do |s|
        LqdBase.chi_model_tam!(s.model) # nơi duy nhất trong công cụ ghi thuộc tính
        s.bac(6).set_attribute('LQD_BASE_THU', 'la', 'thu 123')
        nil
      end,
       mot_bai('i. Dời một đỉnh 0,02 mm trong SKP tạm, lưu, mở lại', 'Bậc 3', 'Đỉnh', nil) do |s|
         s.doi_dinh_that(0.02)
       end]
    end

    # Dọn dẹp nằm trong ensure của từng bài: lỗi ở bước nào cũng đóng model tạm và xóa SKP tạm,
    # không chờ lượt BASE kết thúc. Một bài lỗi thì ghi KHÔNG ĐẠT, bài sau vẫn chạy
    def mot_bai(ten, cho, loai, khoa)
      r = nil
      file = []
      moc = LqdBase.moc_so # mọi model tạm mở từ đây là của bài này
      buoc = 'mở bản sao'
      begin
        m = LqdBase.mo_ban_sao(@base, @sha)
        goc_doc = ChuKy.doc(m)
        buoc = 'gài lỗi'
        LqdBase.chi_model_tam!(m)
        truoc = nil
        LqdBase.trong_luc_sua { truoc = yield(Sig02.new(m)) }
        buoc = 'lưu SKP tạm'
        file << (f = LqdBase.ten_tam('sig02'))
        LqdBase.luu_ban_sao(m, f)
        buoc = 'mở lại SKP tạm'
        delta = LqdBase.lan_luu[:delta]
        m2 = LqdBase.mo_ban_sao(f, LqdBase.lan_luu[:sha])
        buoc = 'đọc chữ ký'
        r = cham(ten, cho, loai, khoa, goc_doc, ChuKy.doc(m2), truoc)
        r['delta_khi_luu'] = { 'dat' => delta['dat'], 'dong' => delta['dong'], 'ngoai_du_kien' => delta['ngoai_du_kien'] }
        loi = Gsu.doc(m2)['loi']
        r.merge!('dat' => false, 'loi_gsu' => loi) unless loi.empty?
      rescue LoiLuu, LoiSoHuu, LoiBangChung => e
        r = hong(ten, buoc, e)
        raise
      rescue StandardError => e
        r = hong(ten, buoc, e)
      ensure
        r ||= hong(ten, buoc, nil) # bị ngắt đột ngột
        don(r, file, moc)
        @ket_qua_dia << r
      end
      r
    end

    # Kết quả đã có, kể cả khi bài đang chạy phải dừng
    def ket_qua
      @kq + @ket_qua_dia
    end

    def hong(ten, buoc, e)
      { 'loi_gai' => ten, 'dat' => false, 'loi_o_buoc' => buoc, 'loi' => e ? CuaRa.loi(e) : 'Bị ngắt đột ngột' }
    end

    # Không ném StandardError ra ngoài, để không che lỗi gốc. Dọn chưa sạch thì bài không đạt.
    # Model tạm nào còn mở mà không đóng an toàn được thì nêu tên, và không xóa file của nó
    def don(r, file, moc)
      begin
        if LqdBase.dang_giu?
          lech = NhatKyApi.hong ? ["#{NhatKyApi.hong}, không gọi close"] : LqdBase.lech_so_huu
          lech.empty? ? LqdBase.dong_model : r['khong_dong_model'] = "Để nguyên model đang mở: #{lech.join('; ')}"
        else
          LqdBase.kiem_trong! # đã đóng rồi: phải đang ở model trống của nhịp
        end
      rescue StandardError => e
        r['loi_khi_dong'] = CuaRa.loi(e)
      end
      so = LqdBase.model_tam_tu(moc)
      mo = so.select(&:con_mo?).map(&:path)
      con = LqdBase.xoa_tam(file + so.map(&:path), 'SIG-02')
      su_co = LqdBase.lay_su_co
      r['model_tam_con_mo'] = mo unless mo.empty?
      r['chua_xoa_duoc'] = con unless con.empty?
      r['su_co_khi_don'] = su_co unless su_co.empty?
      r['da_xoa_skp_tam'] = con.empty?
      r['da_don_sach'] = con.empty? && mo.empty? && !r['loi_khi_dong']
      r['dat'] = false unless r['da_don_sach'] && !r['khong_dong_model']
    end

    def cham(ten, cho, loai, khoa, goc_doc, sau, truoc)
      so = ChuKy.so(goc_doc, sau)
      ghi(ten, cho, loai, so, true, nil)
      r = @kq.pop
      r.delete('huy_xong_tro_lai_nhu_cu')
      r['dung_mot_khac_biet'] = so.size == 1 && so[0]['khoa'] == khoa if khoa
      r['gia_tri_doc_lai'] = so[0] && so[0]['b'] if khoa
      if truoc
        r['doi_truoc_khi_luu_mm'] = truoc.round(5)
        r['doi_sau_khi_mo_lai_mm'] = lech_lon_nhat(goc_doc, sau)
        r['ghi_chu'] = 'SketchUp không giữ phép dời này: CHƯA ĐỦ BẰNG CHỨNG. Ngưỡng 0,01 mm giữ nguyên' if (r['doi_sau_khi_mo_lai_mm'] || 0) <= ChuKy::So::NG_DINH
      end
      r['dat'] &&= r['dung_mot_khac_biet'] && r['gia_tri_doc_lai'] == 'thu 123' if khoa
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
