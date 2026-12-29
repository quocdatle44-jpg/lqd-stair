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
    TRUC = [[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]].freeze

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
        ds.flat_map { |noi, o| (d.g(o, :attribute_dictionaries) || []).map { |t| "từ điển thuộc tính \"#{d.can(t, :name)}\" ở #{noi}" } }.uniq
      end,
      'trục' => ->(d, _) { d.truc.flatten.zip(TRUC.flatten).all? { |a, b| (a.to_f - b).abs < 1e-6 } ? [] : ['trục tọa độ đã bị dời'] },
      'vị trí địa lý' => ->(d, m) { d.g(m, :georeferenced?) ? ['model có gắn vị trí địa lý'] : [] },
      'group đang mở' => ->(d, _) { d.dang_sua.zero? ? [] : ['đang mở một group để sửa'] }
    }.freeze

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
          kq[:khong_doc] << "#{k} (#{e.class}: #{e.message})"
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
      { doi_tuong: m, moc: Moc.new(m), loai: Moc.on_dinh(m), tt: TrangThai.doc(m, true) }
    end

    # Model đang mở vẫn y nguyên là model đã được xác nhận
    def self.khop?(c)
      m = Sketchup.active_model
      return false unless c && m && m.equal?(c[:doi_tuong]) && !c[:loai].empty? && c[:loai].all? { |k| c[:moc].cung?(k, m) }
      so = TrangThai.so(c[:tt], TrangThai.doc(m, true))
      so[:doi].empty? && so[:khong_doc].empty?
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
      unless hoi_xac_nhan(ModelDau.khong_phan_biet(m)) == true
        bao('Đã hủy. Model đang mở được để nguyên.')
        return false
      end
      raise LoiSoHuu, 'Model đang mở đã đổi trong lúc hỏi xác nhận. Công cụ đã dừng, để nguyên model này' unless ModelDau.khop?(dau)
      @cho_dung = dau
      true
    end

    # Hai bước: đọc cảnh báo, rồi tự gõ chữ. Nhấn Enter hai lần không thành xác nhận
    def hoi_xac_nhan(muc)
      noi = "CÔNG CỤ SẼ ĐÓNG MODEL ĐANG MỞ MÀ KHÔNG LƯU.\n\nModel này sẽ được dùng làm bản nháp: vẽ thử vào, rồi đóng và bỏ hết. " \
            "Công cụ không tìm thấy hình vẽ, component, vật liệu, scene hay thuộc tính nào trong đó.\n\n" \
            "Các mục sau công cụ không biết là của template hay do bạn đặt, và cũng sẽ mất:\n#{muc.map { |t| "- #{t}" }.join("\n")}\n- Camera, đơn vị, kiểu hiển thị, bóng đổ\n\n" \
            "CẢNH BÁO: CÓ HAI LOẠI DỮ LIỆU CÔNG CỤ KHÔNG KIỂM TRA ĐƯỢC:\n- Hệ phân loại (classification) đã nạp vào model\n- Hình watermark trong style\n" \
            "Nếu model này có, công cụ KHÔNG phát hiện ra và chúng SẼ MẤT, không lấy lại được từ model này. " \
            "Không chắc thì bấm Cancel, tự kiểm tra hoặc lưu model trước.\n\n" \
            "OK để sang bước gõ xác nhận. Cancel để giữ nguyên model."
      return false unless UI.messagebox(noi, MB_OKCANCEL) == IDOK
      r = UI.inputbox(["Gõ #{ModelDau::CHU} để cho phép đóng model này mà không lưu"], [''], 'LQD BASE: xác nhận')
      r.is_a?(Array) && r[0].to_s.strip.upcase == ModelDau::CHU
    end

    # Quyền dùng model chỉ có giá trị một lần, cho đúng model đã xác nhận và còn y nguyên
    def dung_quyen_model_dau!
      c = @cho_dung
      @cho_dung = nil
      raise LoiSoHuu, 'Model đang mở chưa được bạn cho phép dùng làm bản nháp, hoặc đã đổi sau khi cho phép. Để nguyên model này' unless ModelDau.khop?(c)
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
