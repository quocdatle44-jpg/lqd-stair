# encoding: UTF-8
# Từ điển GSU_ContributorsInfo do SketchUp tự ghi khi save_copy. Một quy tắc duy nhất cho mọi thời điểm của file có hình
# (thiết kế 1.4.0, mục 5.3): chỉ ở đúng cấp model, đúng hai khóa, không từ điển con. Ở bất kỳ nơi nào khác là không đạt.
# Giá trị LastModifiedByKey chỉ nằm trong bộ nhớ. Module này không bao giờ đưa giá trị, độ dài hay tên khóa thừa ra ngoài.
# Khuôn model TRỐNG nằm ở model_dau.rb, không đổi và không dùng chung với khuôn này.
module LqdBase
  module Gsu
    TEN = 'GSU_ContributorsInfo'.freeze
    NGUOI = 'LastModifiedByKey'.freeze
    BAN = 'VersionKey'.freeze
    KHUON = { NGUOI => ->(v) { v.is_a?(String) }, BAN => ->(v) { v.is_a?(Integer) && v == 1000 } }.freeze

    # { 'model' => nil hoặc { khóa => giá trị }, 'loi' => [câu trung tính] }. Không đọc được thì là lỗi, không bỏ qua
    def self.doc(m)
      d = TrangThai::Doc.new(m)
      kq = { 'model' => nil, 'loi' => [] }
      moi_noi(d, m).each do |noi, o|
        (d.g(o, :attribute_dictionaries) || []).each { |t| duyet(d, t, noi, noi == 'model', kq) }
      end
      kq['loi'].uniq!
      kq
    rescue StandardError, NotImplementedError => e
      { 'model' => nil, 'loi' => ["không đọc được từ điển #{TEN} (#{e.class})"] }
    end

    # Mọi nơi có thể mang từ điển thuộc tính
    def self.moi_noi(d, m)
      ls = d.g(m, :layers)
      [['model', m]] + d.moi_definition.map { |x| ['definition', x] } + ls.map { |x| ['tag', x] } +
        thu_muc(d, d.g(ls, :folders)).map { |x| ['thư mục tag', x] } + d.g(m, :styles).map { |x| ['style', x] } +
        d.g(m, :materials).map { |x| ['vật liệu', x] } + d.g(m, :pages).map { |x| ['scene', x] } +
        d.cac_bo.flat_map { |_, es| es.map { |x| [loai(x), x] } }
    end

    def self.thu_muc(d, fs)
      fs.flat_map { |f| [f] + thu_muc(d, d.g(f, :folders)) }
    end

    def self.loai(e)
      { Sketchup::Group => 'group', Sketchup::ComponentInstance => 'component', Sketchup::Face => 'mặt', Sketchup::Edge => 'cạnh' }
        .find { |k, _| e.instance_of?(k) }&.last || 'đối tượng'
    end

    def self.duyet(d, t, noi, o_model, kq)
      con = (d.g(t, :attribute_dictionaries) || []).to_a
      if d.can(t, :name) == TEN
        if o_model
          kq['loi'] << "có hơn một từ điển #{TEN} ở cấp model" if kq['model']
          kq['model'] = noi_dung(d, t)
          kq['loi'].concat(sai(kq['model'], !con.empty?))
        else
          kq['loi'] << "có từ điển #{TEN} ở #{noi}, chỉ được phép ở cấp model"
        end
      end
      con.each { |c| duyet(d, c, "từ điển con ở #{noi}", false, kq) }
    end

    def self.noi_dung(d, t)
      nho(nd = noi_dung_tho(d, t))
      nd
    end

    def self.noi_dung_tho(d, t)
      ks = d.g(t, :keys)
      raise TrangThai::LoiDoc, 'khóa không hợp lệ' unless ks.is_a?(Array) && ks.all? { |k| k.is_a?(String) } && ks.uniq.size == ks.size
      ks.map { |k| [k, d.g(t, :[], k)] }.to_h
    end

    # Ghi nhớ trong bộ nhớ những gì không được lọt ra ngoài
    def self.nho(nd)
      nd.each do |k, v|
        CuaRa.nho(k) unless KHUON.key?(k)
        CuaRa.nho(v) unless v.nil? || v == true || v == false || (k == BAN && KHUON[BAN].call(v))
      end
    end

    # Lý do sai khuôn, không nêu giá trị và không nêu tên khóa thừa
    def self.sai(nd, co_con = false)
      l = []
      thua = nd.keys - KHUON.keys
      l << "#{TEN} thừa #{thua.size} khóa" unless thua.empty?
      (KHUON.keys - nd.keys).each { |k| l << "#{TEN} thiếu khóa #{k}" }
      KHUON.each { |k, dung| l << "#{TEN}: #{k} sai kiểu hoặc sai giá trị (kiểu #{nd[k].class})" if nd.key?(k) && !dung.call(nd[k]) }
      l << "#{TEN} có từ điển con" if co_con
      l
    end

    # Cùng khóa, cùng kiểu, cùng giá trị
    def self.giong?(a, b)
      return a.nil? && b.nil? if a.nil? || b.nil?
      a.keys.sort == b.keys.sort && a.all? { |k, v| v.class == b[k].class && v == b[k] }
    end

    # Mã dòng của bảng delta, mục 5.3
    def self.dong_delta(a, b)
      return 7 if (a['loi'] + b['loi']).any? { |x| x.include?('chỉ được phép ở cấp model') }
      return 6 unless a['loi'].empty?
      return 4 if a['model'].nil? && !b['loi'].empty?
      return 5 if a['model'] && (!b['loi'].empty? || !giong?(a['model'], b['model']))
      return 1 if b['model'].nil?
      a['model'] ? 3 : 2
    end
  end
end
