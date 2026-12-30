# encoding: UTF-8
# Trạng thái đầy đủ của một model và phép so tuyệt đối (thiết kế 1.4.0, mục 5.1, 5.3).
# Dữ liệu gốc chỉ nằm trong bộ nhớ. Không có danh sách bỏ qua: mọi chỗ khác đều được liệt kê, rồi mới xét.
module LqdBase
  module ChupTrangThai
    GiaTri = Struct.new(:kieu, :gia_tri)
    KHONG_CO = CuaRa::KHONG_CO
    BO_MA_BAM = %w[noi_dung definition].freeze # hai mục này là mã băm; nội dung thật đã có ở chu_ky và dinh_nghia

    def self.chup(m)
      { 'trang_thai' => TrangThai.doc(m, true).reject { |k, _| BO_MA_BAM.include?(k) }, 'chu_ky' => ChuKy.doc(m), 'dinh_nghia' => ChuKy.dinh_nghia(m),
        'tu_dien' => tu_dien(m), 'ma_doi_tuong' => ma_doi_tuong(m), 'gsu' => Gsu.doc(m) }
    end

    # Mọi từ điển ở mọi cấp: { "nơi" => { tên => { khóa => [kiểu, giá trị] } } }. Hai từ điển trùng tên ở một nơi vẫn thấy được
    def self.tu_dien(m)
      d = TrangThai::Doc.new(m)
      dem = Hash.new(0)
      Gsu.moi_noi(d, m).map do |noi, o|
        n = "#{noi} #{dem[noi] += 1}"
        ds = (d.g(o, :attribute_dictionaries) || []).map { |t| mot_tu_dien(d, t) }
        [n, ds.group_by(&:first).flat_map { |ten, x| x.each_with_index.map { |(_, nd), i| [i.zero? ? ten : "#{ten} (trùng tên #{i + 1})", nd] } }.to_h]
      end.reject { |_, h| h.empty? }.to_h
    end

    def self.mot_tu_dien(d, t)
      ten = d.can(t, :name)
      nd = Gsu.noi_dung_tho(d, t)
      Gsu.nho(nd) if ten == Gsu::TEN
      CuaRa.nho(nd[Gsu::NGUOI]) if nd[Gsu::NGUOI]
      con = (d.g(t, :attribute_dictionaries) || []).map { |c| mot_tu_dien(d, c) }
      h = nd.map { |k, v| [k, GiaTri.new(v.class.name, gia_tri(v))] }.to_h
      h['(từ điển con)'] = con.to_h unless con.empty?
      [ten, h]
    end

    def self.gia_tri(v)
      case v
      when nil, true, false, String, Integer then v
      when Length, Float then v.to_f.to_s
      when Array then v.map { |x| [x.class.name, gia_tri(x)] }
      else v.respond_to?(:to_a) ? v.to_a.map { |x| x.respond_to?(:to_f) ? x.to_f.to_s : x.to_s } : v.inspect
      end
    end

    # persistent_id của mọi đối tượng, theo từng tập
    def self.ma_doi_tuong(m)
      d = TrangThai::Doc.new(m)
      d.cac_bo.map { |ten, es| [ten, es.map { |e| [e.class.name, d.can(e, :persistent_id)] }] }
    end

    # Đọc hai lần liền nhau, phải bằng nhau
    def self.on_dinh!(m, luc)
      a = chup(m)
      b = chup(m)
      l = so(a.reject { |k, _| k == 'gsu' }, b.reject { |k, _| k == 'gsu' }) + khong_doc(a) + khong_doc(b)
      return b if l.empty?
      e = LoiKhongOnDinh.new("KHÔNG ỔN ĐỊNH: hai lần đọc liền nhau #{luc} khác nhau ở #{l.size} chỗ (#{l.first(3).map { |x| x['cho'] }.join(', ')}). Dừng, không đọc lại, để nguyên model này")
      e.du_lieu = { 'luc' => luc, 'khac_biet' => l }
      raise e
    end

    def self.khong_doc(s)
      s['trang_thai'].select { |_, v| v.is_a?(Hash) && v.key?(TrangThai::KHONG_DOC) }.map do |k, v|
        { 'cho' => "trang_thai / #{k}", 'khoa' => TrangThai::KHONG_DOC, 'a' => nil, 'b' => v[TrangThai::KHONG_DOC] }
      end
    end

    # Mọi chỗ khác nhau giữa hai cấu trúc, so tuyệt đối cả kiểu. Không cắt
    def self.so(a, b, p = [], kq = [])
      return kq if a.equal?(b)
      if a.is_a?(Hash) && b.is_a?(Hash) then (a.keys | b.keys).each { |k| a.key?(k) && b.key?(k) ? so(a[k], b[k], p + [k.to_s], kq) : them(kq, p + [k.to_s], a.key?(k) ? a[k] : :khong, b.key?(k) ? b[k] : :khong) }
      elsif a.is_a?(Array) && b.is_a?(Array) && a.size == b.size then a.each_index { |i| so(a[i], b[i], p + [i.to_s], kq) }
      elsif a.class != b.class || a != b then them(kq, p, a, b)
      end
      kq
    end

    # Thêm hoặc mất cả một nhánh thì liệt kê tới từng khóa, để lớp che và phép xét GSU thấy được khóa
    def self.them(kq, p, a, b)
      co = a == :khong ? b : a
      if (a == :khong || b == :khong) && co.is_a?(Hash) && !co.empty?
        co.each { |k, v| them(kq, p + [k.to_s], a == :khong ? :khong : v, b == :khong ? :khong : v) }
        return
      end
      i = p.index(Gsu::TEN)
      n = p.index(Gsu::NGUOI)
      khoa = i ? ([Gsu::TEN] + p[(i + 1)..-1]).join('.') : (n ? p[[n - 1, 0].max..n].join('.') : p.last)
      kq << { 'cho' => (i ? p[0..i] : p).join(' / '), 'khoa' => khoa, 'a' => a == :khong ? KHONG_CO : a, 'b' => b == :khong ? KHONG_CO : b }
    end

    # Xét delta A, B quanh save_copy theo bảng 5.3. { 'dat', 'dong', 'ly_do', 'khac_biet' (đủ), 'ngoai_du_kien' }
    def self.xet_delta(a, b)
      kb = so(a.reject { |k, _| k == 'gsu' }, b.reject { |k, _| k == 'gsu' }) # GSU được xét riêng bằng bảng, nội dung đã có ở tu_dien và chu_ky
      dong = Gsu.dong_delta(a['gsu'], b['gsu'])
      ngoai = kb.reject { |d| dong == 2 && cho_gsu?(d) }
      ly = []
      ly.concat((a['gsu']['loi'] + b['gsu']['loi']).uniq)
      ly << "GSU rơi vào dòng #{dong} của bảng delta" unless [1, 2, 3].include?(dong)
      ly << "#{ngoai.size} khác biệt ngoài dự kiến: #{ngoai.map { |d| d['cho'] }.uniq.first(5).join('; ')}" unless ngoai.empty?
      kd = khong_doc(a) + khong_doc(b)
      ly << "có mục không đọc được: #{kd.map { |d| d['cho'] }.uniq.join('; ')}" unless kd.empty?
      { 'dat' => ly.empty?, 'dong' => dong, 'ly_do' => ly, 'khac_biet' => kb + kd, 'ngoai_du_kien' => ngoai.size + kd.size }
    end

    # Đúng hai chỗ mà từ điển GSU ở cấp model hiện ra trong bản chụp. Khớp nguyên đường, không khớp gần đúng
    CHO_GSU = ["chu_ky / thuoc_tinh_model / #{Gsu::TEN}", "tu_dien / model 1 / #{Gsu::TEN}"].freeze
    def self.cho_gsu?(d)
      d['a'] == KHONG_CO && CHO_GSU.include?(d['cho'])
    end
  end
end
