# encoding: UTF-8
# Model đang mở trước khi công cụ chạy là CỦA NGƯỜI DÙNG, không phải của công cụ.
# SketchUp trên Windows chỉ mở một model mỗi cửa sổ, nên mở file khác hay đóng model đều làm mất
# model đang mở. Vì vậy công cụ chỉ được dùng nó khi đủ cả hai:
#   1. Model trống thật, theo từng mục dưới đây. modified? == false không phải bằng chứng.
#   2. Người dùng gõ chữ xác nhận.
# Mọi hàm ở đây chỉ đọc. Không đọc được một mục thì coi như có dữ liệu.
module LqdBase
  module ModelDau
    CHU = 'DONG'.freeze
    CHI_VI_DA_LUU = ['model đã được lưu thành file'].freeze # mục duy nhất được khác ở tệp nháp của công cụ
    TRUC = [[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]].freeze

    # Ba từ điển SketchUp đặt sẵn ở cấp model, thấy trong template gốc của SketchUp 2022.
    # Chỉ được bỏ qua khi đúng TỪNG khóa và kiểu dưới đây, và nằm trực tiếp ở model.
    # Tọa độ của GeoReference không so với giá trị mẫu nào; người dùng phải tự xem trong hộp xác nhận.
    GEO = 'GeoReference'.freeze
    KHUON = {
      'temp' => { 'temp' => ->(v) { v.is_a?(Integer) && v.zero? } },
      GEO => { 'Latitude' => ->(v) { so_that?(v) }, 'Longitude' => ->(v) { so_that?(v) }, 'LocationSource' => ->(v) { v.is_a?(String) },
               'GeoReferenceNorthAngle' => ->(v) { so_that?(v) }, 'ModelTranslationX' => ->(v) { so_that?(v) },
               'ModelTranslationY' => ->(v) { so_that?(v) }, 'UsesGeoReferencing' => ->(v) { v == false } },
      'GSU_ContributorsInfo' => { 'LastModifiedByKey' => ->(v) { v.is_a?(String) && !v.empty? }, 'VersionKey' => ->(v) { v.is_a?(Integer) } }
    }.freeze

    def self.so_that?(v)
      v.is_a?(Integer) || (v.is_a?(Float) && v.finite?)
    end

    MUC = {
      'file' => ->(d, m) { d.can(m, :path).empty? ? [] : ['model đã được lưu thành file'] },
      'cờ sửa' => ->(d, _) { d.modified ? ['model đã bị sửa mà chưa lưu'] : [] },
      'đối tượng' => ->(d, m) { dem(d.g(m, :entities).to_a) },
      'component và group' => ->(d, m) { ten(d, 'definition', d.g(m, :definitions).to_a) },
      'vật liệu' => ->(d, m) { ten(d, 'vật liệu', d.g(m, :materials).to_a) },
      'tag' => lambda do |d, m|
        ls = d.g(m, :layers)
        ten(d, 'tag', ls.to_a.drop(1)) + ten(d, 'thư mục tag', d.g(ls, :folders).to_a)
      end,
      'scene' => ->(d, m) { ten(d, 'scene', d.g(m, :pages).to_a) },
      'style' => lambda do |d, m|
        ss = d.g(m, :styles)
        ds = ss.to_a
        l = ds.size > 1 ? ten(d, 'style', ds) : []
        l << 'style đã sửa mà chưa cập nhật' if d.g(ss, :active_style_changed)
        l
      end,
      'thuộc tính' => lambda do |d, m|
        ds = [['model', m]]
        ds += d.g(m, :layers).map { |x| ['tag', x] } + d.g(m, :styles).map { |x| ['style', x] }
        ds += d.g(m, :materials).map { |x| ['vật liệu', x] } + d.g(m, :pages).map { |x| ['scene', x] }
        ds += d.g(m, :definitions).map { |x| ['definition', x] } + d.cac_bo.flat_map { |_, es| es.map { |x| ['đối tượng', x] } }
        ds.flat_map { |noi, o| (d.g(o, :attribute_dictionaries) || []).map { |t| xet_tu_dien(d, m, t, noi) } }.compact.uniq
      end,
      'trục' => ->(d, _) { d.truc.flatten.zip(TRUC.flatten).all? { |a, b| (a.to_f - b).abs < 1e-6 } ? [] : ['trục tọa độ đã bị dời'] },
      'vị trí địa lý' => ->(d, m) { d.g(m, :georeferenced?) ? ['model có gắn vị trí địa lý'] : [] },
      'group đang mở' => ->(d, _) { d.dang_sua.zero? ? [] : ['đang mở một group để sửa'] }
    }.freeze

    # nil: đúng là từ điển đặt sẵn, được bỏ qua. Chuỗi: lý do từ chối. Không đọc được thì báo lỗi, tức là từ chối
    def self.xet_tu_dien(d, m, t, noi)
      ten = d.can(t, :name)
      nhan = "từ điển thuộc tính \"#{ten}\" ở #{noi}"
      khuon = KHUON[ten]
      return nhan unless khuon && noi == 'model'
      sai = sai_khuon(d, t, khuon)
      sai << 'georeferenced? không phải false' if ten == GEO && d.g(m, :georeferenced?) != false
      sai.empty? ? nil : "#{nhan}, khác khuôn đặt sẵn (#{sai.join('; ')})"
    end

    def self.sai_khuon(d, t, khuon)
      nd = doc_tu_dien(d, t)
      sai = []
      gsu = khuon.equal?(KHUON[Gsu::TEN])
      thua = nd.keys - khuon.keys
      sai << (gsu ? "thừa #{thua.size} khóa" : "thừa khóa #{thua.join(', ')}") unless thua.empty?
      sai << "thiếu khóa #{(khuon.keys - nd.keys).join(', ')}" unless (khuon.keys - nd.keys).empty?
      khuon.each { |k, dung| sai << (gsu ? "#{k} sai kiểu hoặc sai giá trị (kiểu #{nd[k].class})" : "#{k} = #{nd[k].inspect}") if nd.key?(k) && !dung.call(nd[k]) }
      sai << 'có từ điển con' unless (d.g(t, :attribute_dictionaries) || []).to_a.empty?
      sai
    end

    def self.doc_tu_dien(d, t)
      ks = d.g(t, :keys)
      raise TrangThai::LoiDoc, 'khóa thuộc tính không hợp lệ' unless ks.is_a?(Array) && ks.all? { |k| k.is_a?(String) } && ks.uniq.size == ks.size
      nd = ks.map { |k| [k, d.g(t, :[], k)] }.to_h
      Gsu.nho(nd) if d.can(t, :name) == Gsu::TEN
      CuaRa.nho(nd[Gsu::NGUOI]) if nd[Gsu::NGUOI]
      nd
    end

    # Mọi từ điển ở cấp model kèm giá trị: để hiện cho người dùng, và để biết có ai đổi sau khi hỏi
    def self.thuoc_tinh_model(m)
      d = TrangThai::Doc.new(m)
      (d.g(m, :attribute_dictionaries) || []).map { |t| [d.can(t, :name), doc_tu_dien(d, t)] }
    end

    # Phần cảnh báo về GeoReference, với giá trị thật đang có. Rỗng nếu model không có từ điển này
    def self.canh_bao_geo(thuoc_tinh)
      _, nd = thuoc_tinh.find { |ten, _| ten == GEO }
      return '' unless nd
      raise TrangThai::LoiDoc, 'GeoReference không đủ giá trị để hiển thị' unless KHUON[GEO].keys.all? { |k| nd.key?(k) && !nd[k].nil? }
      "CẢNH BÁO: MODEL CÓ DỮ LIỆU GeoReference:\n#{KHUON[GEO].keys.map { |k| "- #{k}: #{nd[k]}" }.join("\n")}\n" \
        'SketchUp báo model chưa bật georeferencing. Công cụ KHÔNG xác định được tọa độ này do template tạo ra hay do bạn thiết lập. ' \
        "Dữ liệu này SẼ MẤT. Hãy tự kiểm tra trước khi đồng ý đóng model không lưu. Không chắc chắn thì bấm Cancel.\n\n"
    end

    def self.dem(es)
      es.group_by { |e| e.class.name.split('::').last }.map { |k, v| "#{v.size} #{k}" }
    end

    def self.ten(d, loai, ds)
      ds.empty? ? [] : ["#{ds.size} #{loai} (#{ds.first(3).map { |x| d.can(x, :name) }.join(', ')}#{', ...' if ds.size > 3})"]
    end

    # { co: [dữ liệu tìm thấy], khong_doc: [mục không đọc được] }. Cả hai rỗng mới là model trống
    def self.xet(m)
      d = TrangThai::Doc.new(m)
      kq = { co: [], khong_doc: [] }
      MUC.each do |k, f|
        begin
          kq[:co].concat(f.call(d, m))
        rescue StandardError, NotImplementedError => e
          kq[:khong_doc] << "#{k} (#{CuaRa.loi(e)})"
        end
      end
      kq
    end

    def self.ly_do(m)
      x = xet(m)
      x[:co] + x[:khong_doc].map { |k| "không đọc được #{k}" }
    end

    # Các mục model nào cũng có giá trị, nên không biết được là của template hay do người dùng đặt
    def self.khong_phan_biet(m)
      d = TrangThai::Doc.new(m)
      ten, mo_ta = d.ten_mo_ta
      ["Tên model: #{ten.empty? ? '(trống)' : ten}", "Mô tả: #{mo_ta.empty? ? '(trống)' : mo_ta[0, 200]}",
       "Style: #{d.can(d.g(d.g(m, :styles), :selected_style), :name)}"]
    end

    def self.dau(m)
      { moc: Moc.new(m), loai: Moc.on_dinh(m), tt: TrangThai.doc(m, true), thuoc_tinh: thuoc_tinh_model(m) }
    end

    # Model đang mở phải vẫn y nguyên là model đã được xác nhận, không thì báo lỗi.
    # Quyết định và lời thông báo dùng chung một lần đọc
    def self.doi_khop!(c, khi)
      x = chan_doan(c)
      raise LoiSoHuu, cau_chan_doan(x, khi) unless x[:doi].empty? && x[:khong_doc].empty?
    end

    # Vì sao không còn khớp. Hai loại tách riêng, loại nào có cũng là không được dùng model:
    #   doi: mục thực sự đã thay đổi. khong_doc: mục không đọc được, kèm nguyên nhân
    def self.chan_doan(c)
      kq = { doi: [], khong_doc: [] }
      m = Sketchup.active_model
      return kq.merge(khong_doc: ['model đang mở: không có']) unless c && m
      return kq.merge(khong_doc: ['dấu nhận biết model: cần cả ba mốc layer, style, entities ổn định']) if c[:loai] != Moc::LOAI.keys
      return kq.merge(doi: ['không còn là model đã hỏi']) unless c[:loai].all? { |k| c[:moc].cung?(k, m) }
      nay = TrangThai.doc(m, true)
      kq[:doi] = TrangThai.so(c[:tt], nay)[:doi].map { |k| TrangThai::TEN[k] || k }
      kq[:khong_doc] = [c[:tt], nay].flat_map { |t| muc_khong_doc(t) }.uniq
      kq[:doi] += doi_thuoc_tinh(c[:thuoc_tinh], thuoc_tinh_model(m))
      kq
    rescue StandardError, NotImplementedError => e
      kq[:khong_doc] << "trạng thái model: #{CuaRa.chu_loi(e)}" # không đọc được thì không coi là còn y nguyên
      kq
    end

    def self.muc_khong_doc(tt)
      tt.select { |_, v| v.is_a?(Hash) && v.key?(TrangThai::KHONG_DOC) }.map { |k, v| "#{TrangThai::TEN[k] || k}: #{v[TrangThai::KHONG_DOC].sub(/\ALqdBase::TrangThai::LoiDoc: /, '')}" }
    end

    def self.doi_thuoc_tinh(cu, moi)
      return [] if cu == moi
      ten = (cu.map(&:first) | moi.map(&:first)).reject { |t| cu.assoc(t) == moi.assoc(t) }
      [ten.empty? ? 'thuộc tính của model' : "thuộc tính #{ten.join(', ')}"]
    end

    def self.cau_chan_doan(x, khi)
      l = []
      l << "Model đã thay đổi: #{x[:doi].join(', ')} (#{khi})." unless x[:doi].empty?
      l << "Không đọc được #{x[:khong_doc].join('; ')}." unless x[:khong_doc].empty?
      "#{l.join(' ')} Công cụ dừng và để nguyên model."
    end
  end

  class << self
    # Bước xác nhận riêng, chạy trước mọi can thiệp. Trả về true khi được phép dùng model đang mở
    def xin_model_dau!
      @cho_dung = nil
      m = Sketchup.active_model
      raise LoiSoHuu, 'Không có model đang mở' unless m
      x = ModelDau.xet(m)
      raise LoiSoHuu, "Không xác định được model đang mở có dữ liệu hay không, nên không dùng: #{x[:khong_doc].join('; ')}. Model được để nguyên" unless x[:khong_doc].empty?
      unless x[:co].empty?
        bao("Không chạy. Model đang mở có dữ liệu:\n#{x[:co].map { |t| "- #{t}" }.join("\n")}\n\nModel được để nguyên: không sửa, không xóa, không đóng.\nHãy lưu model nếu cần, rồi mở một model trống. Cách chuẩn bị: HUONG_DAN.md, mục 1.")
        return false
      end
      dau = ModelDau.dau(m)
      unless hoi_xac_nhan(ModelDau.khong_phan_biet(m), dau[:thuoc_tinh]) == true
        bao('Đã hủy. Model đang mở được để nguyên.')
        return false
      end
      ModelDau.doi_khop!(dau, 'đã đổi trong lúc hỏi xác nhận')
      @cho_dung = dau
      true
    end

    # Hai bước: đọc cảnh báo, rồi tự gõ chữ. Nhấn Enter hai lần không thành xác nhận
    # thuoc_tinh: các từ điển ở cấp model, đã qua phép kiểm khuôn
    def hoi_xac_nhan(muc, thuoc_tinh)
      bo_qua = thuoc_tinh.map(&:first) - [ModelDau::GEO]
      muc += ["Thuộc tính SketchUp đặt sẵn: #{bo_qua.join(', ')}"] unless bo_qua.empty?
      noi = "CÔNG CỤ SẼ ĐÓNG MODEL ĐANG MỞ MÀ KHÔNG LƯU.\n\nModel này sẽ được lưu thành một tệp tạm rồi dùng làm bản nháp: vẽ thử vào, rồi đóng và bỏ hết. " \
            "Danh sách file gần đây của SketchUp sẽ có tên nhiều tệp tạm và không khôi phục được. " \
            "Công cụ không tìm thấy hình vẽ, component, vật liệu, scene hay thuộc tính lạ nào trong đó.\n\n" \
            "Các mục sau công cụ không biết là của template hay do bạn đặt, và cũng sẽ mất:\n#{muc.map { |t| "- #{t}" }.join("\n")}\n- Camera, đơn vị, kiểu hiển thị, bóng đổ\n\n" \
            "#{ModelDau.canh_bao_geo(thuoc_tinh)}" \
            "CẢNH BÁO: CÓ HAI LOẠI DỮ LIỆU CÔNG CỤ KHÔNG KIỂM TRA ĐƯỢC:\n- Hệ phân loại (classification) đã nạp vào model\n- Hình watermark trong style\n" \
            "Nếu model này có, công cụ KHÔNG phát hiện ra và chúng SẼ MẤT, không lấy lại được từ model này. " \
            "Không chắc thì bấm Cancel, tự kiểm tra hoặc lưu model trước.\n\n" \
            "OK để sang bước gõ xác nhận. Cancel để giữ nguyên model."
      return false unless CuaRa.hop(noi, MB_OKCANCEL) == IDOK
      r = CuaRa.hop_nhap(["Gõ #{ModelDau::CHU}: ĐÓNG, KHÔNG LƯU model này"], [''], 'LQD BASE: xác nhận')
      r.is_a?(Array) && r[0].to_s.strip.upcase == ModelDau::CHU
    end

    # Quyền dùng model chỉ có giá trị một lần, cho đúng model đã xác nhận và còn y nguyên
    def dung_quyen_model_dau!
      c = @cho_dung
      @cho_dung = nil
      raise LoiSoHuu, 'Model đang mở chưa được bạn cho phép dùng làm bản nháp. Để nguyên model này' unless c
      ModelDau.doi_khop!(c, 'đã đổi sau khi cho phép')
    end

    # Phiên trước vừa kết thúc và phiên sau nối ngay: chuyển quyền trên model nghỉ do chính công cụ để lại
    def chuyen_quyen!
      kiem_nghi!
      @cho_dung = ModelDau.dau(Sketchup.active_model)
    end

    def bo_quyen
      @cho_dung = nil
    end

    # Áp dụng cho mọi model trống, kể cả model SketchUp tự tạo từ template sau khi công cụ đóng model của nó
    def kiem_that_trong!
      l = ModelDau.ly_do(Sketchup.active_model)
      raise LoiSoHuu, "Model mới không trống (#{l.join('; ')}). Thường là do template mặc định có sẵn dữ liệu. Công cụ đã dừng, không xóa gì, để nguyên model này" unless l.empty?
    end
  end
end
