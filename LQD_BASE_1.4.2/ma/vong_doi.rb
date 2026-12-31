# encoding: UTF-8
# Vòng đời model và quyền sở hữu (thiết kế 1.4.0, mục 3).
#
# Nhịp kín: mọi model của công cụ được mở, dùng và đóng trong CÙNG một khối lệnh. Giữa hai nhịp chỉ có "model nghỉ":
# model mới, trống, chưa sửa. Lệch hoặc không chắc: dừng, không đóng. Không ghi gì vào model để đánh dấu.
#
# Nhận dạng bằng ba mốc layer, style, entities cùng lúc, đường dẫn, trạng thái, và sự kiện làm bổ trợ.
# KHÔNG dùng equal?, object_id, valid? của Sketchup.active_model: đã đo là không đổi khi model bị thay.
module LqdBase
  # Nghe việc mở, tạo, chuyển model. Chỉ ghi nhận
  class QuanSat < Sketchup::AppObserver
    def onNewModel(model)
      LqdBase.co_su_kien('tạo mới', model)
    end

    def onOpenModel(model)
      LqdBase.co_su_kien('mở file', model)
    end

    def onActivateModel(model)
      LqdBase.co_su_kien('chuyển cửa sổ', model)
    end
  end

  # Ba mốc của một vòng đời model. Bắt buộc dùng cả ba
  class Moc
    LOAI = {
      'layer' => ->(m) { m.layers[0] },
      'style' => ->(m) { m.styles.selected_style },
      'entities' => ->(m) { m.entities }
    }.freeze

    def initialize(model)
      @giu = LOAI.map { |k, f| [k, f.call(model)] }.to_h
    end

    # true: vẫn là cùng một đối tượng còn hiệu lực. equal? ở đây là của chính layer, style, entities, không phải của model.
    # Không dùng == vì Layer định nghĩa riêng ==
    def cung?(loai, model)
      o = @giu[loai]
      !o.nil? && (!o.respond_to?(:valid?) || o.valid?) && o.equal?(LOAI[loai].call(model))
    end

    # Loại mốc đọc lại ngay vẫn ra cùng một đối tượng
    def self.on_dinh(model)
      a = new(model)
      LOAI.keys.select { |k| 3.times.all? { a.cung?(k, model) } }
    end

    def con_song?
      @giu.values.any? { |o| o.respond_to?(:valid?) && o.valid? }
    end
  end

  # Một model tạm do công cụ mở
  ModelTam = Struct.new(:path, :moc, :trang_thai) do
    # Chưa xác nhận đã đóng, và mốc còn hiệu lực: coi như còn mở
    def con_mo?
      trang_thai == :mo && moc && moc.con_song? ? true : false
    end
  end

  # nghi, kiem, trong, nhap, da_luu, mo, dong, dut: đúng sơ đồ mục 3.1. ngoai: ngoài phiên
  VONG_DOI = {
    ngoai: %i[nghi nhap mo dong trong], nghi: %i[kiem ngoai dut], kiem: %i[trong dut ngoai], trong: %i[nhap mo nghi dut ngoai],
    nhap: %i[da_luu dong dut ngoai], da_luu: %i[nhap dong dut ngoai], mo: %i[dong mo dut ngoai], dong: %i[trong dut ngoai], dut: %i[ngoai dong trong dut]
  }.freeze

  class << self
    attr_accessor :moc_tin # ba mốc đã được lệnh 1 đo đạt trong lần chạy SketchUp này
    attr_accessor :thu_muc_ra # thư mục kết quả đang ghi, để rút gọn đường dẫn trong nhật ký

    # ---------- Vòng đời ----------
    def buoc
      @buoc || :ngoai
    end

    def sang(moi)
      raise LoiVongDoi, "Sai trình tự: #{buoc} sang #{moi}" unless VONG_DOI[buoc].include?(moi)
      @buoc = moi
      (@nhat_ky_buoc ||= []) << moi.to_s
    end

    def lay_nhat_ky_buoc
      ds = @nhat_ky_buoc || []
      @nhat_ky_buoc = []
      ds
    end

    def bat_dau_phien!
      ket_phien
      CuaRa.quen_loi_console
      dung_quyen_model_dau! # người dùng phải đã cho phép dùng đúng model này
      raise LoiMoFile, "SketchUp này không có đủ hai mã thành công của open_file (#{ma_mo.size}/2), không chạy" unless ma_mo.size == 2
      NhatKyApi.bat_dau # chưa chỉ định chỗ ghi nhật ký thì chưa gọi được API nào
      BienPlugin.chup!
      GiaoDien.nho_goc!
      @phien = "#{Process.pid}-#{rand(16**8).to_s(16)}"
      @model_tam = []
      @su_co = []
      dat_lai_so_don
      @ban_chep = []
      @quan_sat = QuanSat.new
      Sketchup.add_observer(@quan_sat)
      chup_nghi!
      @tu_dien_dau = ChupTrangThai.tu_dien(Sketchup.active_model)
      sang(:nghi)
    rescue StandardError
      ket_phien
      raise
    end

    # Hết phiên thì bỏ mọi quyền sở hữu
    def ket_phien
      Sketchup.remove_observer(@quan_sat) if @quan_sat
    rescue StandardError => e
      CuaRa.console("Không gỡ được phần quan sát model: #{CuaRa.loi(e)}")
    ensure
      @quan_sat = @phien = @cua_minh = @cua_so = @nghi = @trong = @tu_dien_dau = nil
      @su_kien_la = []
      @nhat_ky_buoc = []
      @trong_nhip = false
      @da_doi_model = false
      @buoc = :ngoai
      BienPlugin.bo
    end

    # Một nhịp kín. Khối lệnh phải tự đóng mọi model nó mở
    def nhip_kin
      raise LoiVongDoi, 'Nhịp lồng nhau: nhịp trước chưa xong' if @trong_nhip
      @trong_nhip = true
      begin
        dong_cua_so_su_kien
        @nhat_ky_buoc = []
        sang(:kiem)
        kiem_nghi!
        @da_doi_model = false
        @trong = @nghi
        sang(:trong)
        kq = yield
        xac_nhan_nghi!
        kq
      ensure
        @trong_nhip = false
      end
    end

    # ---------- Model nghỉ ----------
    def chup_nghi!
      m = Sketchup.active_model
      raise LoiSoHuu, "Dấu nhận biết model không ổn định: chỉ có #{Moc.on_dinh(m).join(', ')}. Cần đủ ba mốc layer, style, entities" unless Moc.on_dinh(m) == Moc::LOAI.keys
      tt = TrangThai.doc(m, true)
      kd = TrangThai.khong_doc_duoc(tt)
      raise LoiSoHuu, "Không đọc được trạng thái model nghỉ, không an toàn để chạy: #{kd.join('; ')}" unless kd.empty?
      raise LoiSoHuu, 'Model nghỉ phải là model mới, chưa sửa' unless tt['duong_dan'].empty? && tt['modified'] == false
      kiem_that_trong!
      kiem_hai_lan!(tt, TrangThai.doc(m, true), 'của model nghỉ')
      @nghi = { phien: @phien, moc: Moc.new(m), path: '', tt: tt }
    end

    # Hai lần đọc khác nhau: dừng ngay, không đọc lần ba
    def kiem_hai_lan!(a, b, luc)
      so = TrangThai.so(a, b)
      return if so[:doi].empty? && so[:khong_doc].empty?
      e = LoiKhongOnDinh.new("KHÔNG ỔN ĐỊNH: hai lần đọc liền nhau #{luc} khác nhau (#{TrangThai.mo_ta(so).join('; ')}). Dừng, để nguyên model này")
      e.du_lieu = { 'luc' => luc, 'khac_biet' => TrangThai.mo_ta(so) }
      raise e
    end

    # Các chỗ lệch của model nghỉ. Công cụ không bao giờ sửa model nghỉ, nên lệch là do bên ngoài
    def lech_nghi
      return ['chưa có model nghỉ'] unless @nghi
      l = lech_danh_tinh(@nghi)
      return l unless l.empty?
      TrangThai.mo_ta(TrangThai.so(@nghi[:tt], TrangThai.doc(Sketchup.active_model, true)))
    end

    def kiem_nghi!
      l = lech_nghi
      raise LoiSoHuu, "Model nghỉ đã bị thay đổi từ bên ngoài (#{l.join('; ')}). Công cụ đã dừng, để nguyên model này" unless l.empty?
    end

    # Cuối nhịp: không còn model nào của công cụ, và đang ở model mới chưa sửa
    def xac_nhan_nghi!
      raise LoiVongDoi, 'Hết nhịp mà vẫn còn giữ model của công cụ' if @cua_minh
      con = model_con_mo
      raise LoiVongDoi, "Hết nhịp mà còn model tạm chưa đóng. #{con.join('; ')}" unless con.empty?
      # Nhịp không thay model thì model nghỉ cũ phải y nguyên, không chụp lại dấu mới
      @da_doi_model ? (kiem_trong!; chup_nghi!) : kiem_nghi!
      sang(:nghi)
    end

    # ---------- Sự kiện ----------
    def gio
      Process.clock_gettime(Process::CLOCK_MONOTONIC)
    end

    def co_su_kien(loai, model)
      return unless @phien || @cua_so
      path = chuan_path(model.path)
      return @cua_so << { loai: loai, path: path, goc: model.path.to_s, luc: gio } if @cua_so
      (@su_kien_la ||= []) << "#{loai}: #{path.empty? ? 'model chưa đặt tên' : File.basename(path)}"
    rescue StandardError => e
      (@su_kien_la ||= []) << "#{loai}: không đọc được (#{CuaRa.loi(e)})"
    end

    # Chỉ sự kiện đến trong lúc gọi API mới là của công cụ. Đúng sai xét sau, khi đã ghi nhật ký
    def trong_cua_so(_cho)
      @cua_so = []
      yield
      @cua_so
    ensure
      @cua_so_cuoi = @cua_so || []
      dong_cua_so_su_kien
    end

    def lay_su_kien_cua_so
      @cua_so_cuoi || []
    end

    # Sau lệnh này mọi sự kiện đều là từ bên ngoài
    def dong_cua_so_su_kien
      @cua_so = nil
    end

    # Đúng một sự kiện, đúng loại, đúng đường dẫn. Không chờ gì thì phải không có sự kiện nào
    def loi_su_kien(kq, loai = nil, path = nil)
      ds = kq.su_kien || []
      return ds.empty? ? [] : ["#{kq.lenh} sinh #{ds.size} sự kiện ngoài dự kiến"] unless loai
      return [] if ds.size == 1 && ds[0][:loai] == loai && ds[0][:path] == chuan_path(path)
      ["#{kq.lenh} phải có đúng một sự kiện \"#{loai}\", nhận được #{ds.size} (#{ds.map { |s| s[:loai] }.join(', ')})"]
    end

    def chuan_path(path)
      path.to_s.empty? ? '' : MoiTruong.chuan(path.to_s)
    end

    # ---------- Danh tính ----------
    def dau_model(m)
      { phien: @phien, moc: Moc.new(m), path: chuan_path(m.path), van_tay: ChuKy.van_tay(m), tt: TrangThai.doc(m) }
    end

    # Chỉ gọi khi công cụ vừa tự tạo hoặc tự mở model này trong chính khối lệnh đang chạy
    def nhan_model(m, buoc_moi = :mo)
      dau = dau_model(m)
      sang(buoc_moi)
      @cua_minh = dau
      m
    end

    # Hướng A: lưu model nghỉ đang trống thành tệp nháp rồi mới dùng. Model nghỉ đầu tiên là của người dùng, đã được
    # cho phép; các model nghỉ sau do SketchUp tạo khi công cụ đóng model của nó. Model này sẽ bị đóng cuối ca
    def nhan_tu_trong!
      kiem_trong!
      m = Sketchup.active_model
      a = ChupTrangThai.on_dinh!(m, 'trước khi lưu nháp')
      f = dang_ky(ten_tam('nhap'), cap: true)
      so = ModelTam.new(f, nil, :chua_mo)
      @model_tam << so
      @da_doi_model = true
      begin
        kq = api_save(f)
      rescue LoiCongCu
        raise
      rescue StandardError => e
        raise LoiLuu, "save báo lỗi với tệp nháp: #{CuaRa.loi(e)}"
      ensure
        ghi_dang_mo(f)
      end
      m = Sketchup.active_model
      l = loi_su_kien(kq)
      l << "save trả về #{gon_tra_ve(kq.tra_ve).inspect}, cần true" unless kq.tra_ve == true
      l << 'save không tạo được tệp nháp' unless File.size?(f)
      l << 'đường dẫn sau save không đúng' unless chuan_path(m.path) == chuan_path(f)
      l << 'mốc nhận dạng đổi sau save' unless kq.moc_con.values == [true, true, true]
      if l.empty?
        b = ChupTrangThai.on_dinh!(m, 'sau khi lưu nháp')
        doi = ChupTrangThai.so(a, b).reject { |d| d['cho'] == 'trang_thai / duong_dan' }
        l << "save làm đổi thêm #{doi.size} chỗ: #{doi.map { |d| d['cho'] }.uniq.join('; ')}" unless doi.empty?
      end
      unless l.empty?
        e = LoiLuu.new("Lưu model trống thành tệp nháp không đúng dự kiến: #{l.join('; ')}. Để nguyên model này")
        e.du_lieu = { 'khac_biet' => doi || [] }
        raise e
      end
      ghi_so(so, m)
      nhan_model(m, :nhap)
    end

    def dang_giu?
      !@cua_minh.nil?
    end

    # Luôn đủ ba loại
    def loai_moc
      Moc::LOAI.keys
    end

    # Model đang mở so với dấu c (bảng 3.4):
    #   dung        đúng model đó
    #   mo_lai      cùng đường dẫn nhưng là vòng đời khác
    #   model_moi   model mới chưa đặt tên
    #   bi_thay     model khác
    #   khong_ro    các dấu hiệu mâu thuẫn hoặc thiếu: không được đóng
    def nhan_dang(c)
      m = Sketchup.active_model
      return :khong_ro unless c && m && c[:phien] == @phien
      cung = loai_moc.map { |k| c[:moc].cung?(k, m) }
      cung_path = chuan_path(m.path) == c[:path]
      return :dung if cung.all? && cung_path && (@su_kien_la || []).empty?
      return :khong_ro unless cung.none?
      return :model_moi if m.path.to_s.empty?
      cung_path ? :mo_lai : :bi_thay
    end

    LOI_DANG = {
      mo_lai: 'cùng đường dẫn nhưng đã được mở lại, không còn là model của công cụ', model_moi: 'đã bị đóng hoặc thay bằng một model mới',
      bi_thay: 'đã bị đóng hoặc thay bằng model khác', khong_ro: 'các dấu hiệu nhận biết mâu thuẫn hoặc không đủ'
    }.freeze

    def lech_danh_tinh(c = @cua_minh)
      return ['công cụ chưa nhận model nào'] unless c
      return ['không có model đang mở'] unless Sketchup.active_model
      d = nhan_dang(c)
      return [] if d == :dung
      l = [LOI_DANG[d]]
      l << "có thao tác mở model ngoài công cụ (#{@su_kien_la.uniq.join('; ')})" unless (@su_kien_la || []).empty?
      l
    end

    # Danh tính, nội dung và trạng thái
    def lech_so_huu
      l = lech_danh_tinh
      return l unless l.empty?
      m = Sketchup.active_model
      l << 'nội dung model đã bị sửa ngoài công cụ' unless ChuKy.van_tay(m) == @cua_minh[:van_tay]
      l + TrangThai.mo_ta(TrangThai.so(@cua_minh[:tt], TrangThai.doc(m)))
    end

    def cua_minh?
      lech_so_huu.empty?
    end

    def kiem_so_huu!
      bao_mat_so_huu(lech_so_huu)
    end

    # Dùng giữa lúc công cụ đang sửa: nội dung được phép đổi, danh tính thì không
    def kiem_danh_tinh!
      bao_mat_so_huu(lech_danh_tinh)
    end

    def bao_mat_so_huu(lech)
      return if lech.empty?
      m = Sketchup.active_model
      ten = m && !m.path.to_s.empty? ? File.basename(m.path.to_s.tr('\\', '/')) : 'model chưa đặt tên'
      raise LoiSoHuu, "Không chắc model đang mở (#{ten}) là của công cụ: #{lech.join('; ')}. Công cụ đã dừng, để nguyên model này"
    end

    # Bọc mọi đoạn công cụ tự sửa model, gồm chụp ảnh và đổi camera.
    # Nội dung và trạng thái được phép đổi, danh tính thì không
    def trong_luc_sua
      kiem_so_huu!
      begin
        yield
      rescue StandardError
        nhan_noi_dung_moi! # lệch danh tính thì LoiSoHuu, lỗi gốc nằm ở cause
        raise
      rescue Exception # rubocop:disable Lint/RescueException
        begin
          nhan_noi_dung_moi!
        rescue StandardError
          nil # giữ nguyên Interrupt; không nhận lại thì sau này sẽ không đóng
        end
        raise
      else
        nhan_noi_dung_moi!
      end
    end

    def nhan_noi_dung_moi!
      bao_mat_so_huu(lech_danh_tinh)
      m = Sketchup.active_model
      @cua_minh[:van_tay] = ChuKy.van_tay(m)
      @cua_minh[:tt] = TrangThai.doc(m)
    end

    # Phép đọc làm bật cờ modified? (đã bị tính là không đạt). Chỉ chấp nhận đúng một thay đổi đó
    def chi_doi_co_sua!(moi)
      bao_mat_so_huu(lech_danh_tinh)
      m = Sketchup.active_model
      so = TrangThai.so(@cua_minh[:tt], TrangThai.doc(m))
      l = so[:doi] - ['modified']
      bao_mat_so_huu(["thay đổi ngoài dự kiến khi đọc: #{(l + so[:khong_doc]).join(', ')}"]) unless l.empty? && so[:khong_doc].empty?
      bao_mat_so_huu(['nội dung đổi khi đọc']) unless ChuKy.van_tay(m) == @cua_minh[:van_tay]
      @cua_minh[:tt] = @cua_minh[:tt].merge('modified' => moi)
    end

    # Chỉ dùng cho bài gài lỗi: là của công cụ, có trong sổ model tạm, và nằm trong thư mục tạm
    def chi_model_tam!(m)
      kiem_so_huu!
      ok = trong_tam?(m.path) && chuan_path(m.path) == chuan_path(Sketchup.active_model.path) &&
           (@model_tam || []).any? { |t| t.con_mo? && chuan_path(t.path) == chuan_path(m.path) && loai_moc.all? { |k| t.moc.cung?(k, m) } }
      raise LoiSoHuu, 'Từ chối sửa: model không phải model tạm do công cụ mở' unless ok
    end

    # ---------- Đóng ----------
    # Kiểm quyền sở hữu, đủ ba mốc, đường dẫn, nội dung, trạng thái, sự kiện, rồi mới gọi close
    def dong_tho
      kiem_so_huu!
      cu = @cua_minh
      sang(:dong)
      @da_doi_model = true
      kq = api_close
      [cu, kq]
    rescue LoiCongCu
      raise
    rescue StandardError => e
      raise LoiDongModel, "Không đóng được model tạm #{cu && File.basename(cu[:path])}: #{CuaRa.loi(e)}"
    end

    # Đóng model của công cụ, xác nhận đã đóng thật và model mới trống, rồi mới xóa tệp tạm của nó
    def dong_model
      duong = Sketchup.active_model && Sketchup.active_model.path.to_s
      cu, kq = dong_tho
      m = Sketchup.active_model
      raise LoiSoHuu, 'Sau khi đóng, SketchUp không ở model mới, trống như dự kiến' unless m && m.path.to_s.empty? && !m.modified?
      con = loai_moc.select { |k| cu[:moc].cung?(k, m) }
      raise LoiSoHuu, "Đã gọi đóng nhưng dấu mốc cũ vẫn còn hiệu lực (#{con.join(', ')}): không xác nhận được là đã đóng" unless con.empty?
      raise LoiSoHuu, "close trả về #{gon_tra_ve(kq.tra_ve).inspect}, cần nil" unless kq.tra_ve.nil?
      l = loi_su_kien(kq, 'tạo mới', '')
      raise LoiSoHuu, "Sau khi đóng: #{l.join('; ')}" unless l.empty?
      da_dong(cu)
      @cua_minh = nil
      dat_trong(m)
      kiem_that_trong!
      raise LoiSoHuu, 'Model mới có từ điển thuộc tính khác model trống đầu phiên' unless @tu_dien_dau.nil? || ChupTrangThai.tu_dien(m) == @tu_dien_dau
      sang(:trong)
      # Tệp phải giữ thì không đưa vào danh sách xóa. Chưa xóa được thì đã có trong sổ dọn dẹp (tên, lý do, loại lỗi);
      # lần dọn cuối phiên thử lại, và kết luận theo tình trạng lúc đó
      con = trong_tam?(duong) ? xoa_tam([duong, skb(duong)].reject { |f| giu_tep?(f) }, 'sau khi đóng model') : []
      CuaRa.console("Chưa xóa được sau khi đóng model: #{con.map { |f| ten_tep(f) }.join(', ')}") unless con.empty?
      m
    end

    def da_dong(cu)
      (@model_tam || []).each { |t| t.trang_thai = :dong if t.trang_thai == :mo && chuan_path(t.path) == cu[:path] }
    end

    # Model trống ngay sau khi đóng, chỉ tồn tại trong nhịp
    def dat_trong(m)
      @trong = { phien: @phien, moc: Moc.new(m), path: '', tt: nil }
    end

    # Đang ở đúng model trống của nhịp này, chưa ai sửa
    def kiem_trong!
      l = @trong ? lech_danh_tinh(@trong) : ['không ở model trống của nhịp']
      l << 'model trống đã bị sửa' if l.empty? && Sketchup.active_model.modified?
      raise LoiSoHuu, "Không tiếp tục được: #{l.join('; ')}. Để nguyên model đang mở" unless l.empty?
      kiem_that_trong!
    end

    # Không dọn, không xóa gì. Model có sẵn dữ liệu thì từ chối. Chỉ khác model trống ở chỗ đã có tệp nháp
    def don_template
      kiem_so_huu!
      l = ModelDau.ly_do(Sketchup.active_model) - ModelDau::CHI_VI_DA_LUU
      raise LoiSoHuu, "Model nháp không trống (#{l.join('; ')}). Công cụ đã dừng, không xóa gì" unless l.empty?
      Sketchup.active_model
    end

    # ---------- Mở ----------
    # Model đang mở phải là model trống của nhịp. de: chỉ phần đo của lệnh 1 được mở đè lên tệp thử chưa sửa
    def mo_tho(path, de: false)
      raise LoiSoHuu, "Từ chối mở tệp ngoài thư mục tạm: #{File.basename(path)}" unless trong_tam?(path)
      if de
        raise LoiVongDoi, 'Chỉ lệnh 1 được mở đè' unless @dang_do && dang_giu?
        kiem_so_huu!
        raise LoiSoHuu, 'Model thử đã bị sửa' if Sketchup.active_model.modified?
      else
        kiem_trong! # kiểm lần cuối, ngay trước khi mở
      end
      truoc = de ? @cua_minh : @trong
      @da_doi_model = true
      begin
        kq = api_open(path)
      rescue LoiCongCu
        raise
      rescue StandardError => e
        raise LoiMoFile, "Không mở được #{File.basename(path)}: #{CuaRa.loi(e)}"
      ensure
        ghi_dang_mo(path)
      end
      m = Sketchup.active_model
      raise LoiMoFile, "Không mở được #{File.basename(path)}: open_file trả về #{gon_tra_ve(kq.tra_ve).inspect}, không phải mã thành công" unless kq.tra_ve.is_a?(Integer) && ma_mo.include?(kq.tra_ve)
      raise LoiMoFile, "Không mở được #{File.basename(path)}" unless m && chuan_path(m.path) == chuan_path(path)
      con = loai_moc.select { |k| truoc[:moc].cung?(k, m) }
      raise LoiSoHuu, "Đã mở file nhưng mốc của model trước vẫn còn khớp (#{con.join(', ')})" unless con.empty?
      l = loi_su_kien(kq, 'mở file', path)
      raise LoiSoHuu, "Sau khi mở: #{l.join('; ')}" unless l.empty?
      m
    end

    # Chỉ mở bản chép trong thư mục tạm, không bao giờ mở file kết quả (mục 4.6). sha: SHA256 lúc vừa lưu
    def mo_ban_sao(path, sha = nil)
      dang_giu? ? dong_model : kiem_trong!
      truoc = @trong
      goc = Ghi.sha(path)
      raise LoiBangChung, "SHA256 của #{File.basename(path)} khác lúc vừa lưu, không mở" if sha && sha != goc
      @so_tam = (@so_tam || 0) + 1
      ban = dang_ky(ten_tam("tam_#{@so_tam}_#{File.basename(path, '.skp')}"))
      so = ModelTam.new(ban, nil, :chua_mo)
      (@model_tam ||= []) << so
      qh = { 'file' => File.basename(path), 'sha256' => goc, 'ban_chep' => File.basename(ban), 'luc_chep' => Time.now.strftime('%F %T.%L') }
      (@ban_chep ||= []) << qh
      xong = false
      begin
        FileUtils.cp(path, ban)
        File.chmod(0o644, ban)
        qh['sha256_ban_chep'] = Ghi.sha(ban)
        raise LoiBangChung, "Bản chép của #{File.basename(path)} sai SHA256, không mở" unless qh['sha256_ban_chep'] == goc
        so.trang_thai = :dang_mo
        qh['luc_mo'] = Time.now.strftime('%F %T.%L')
        m = mo_tho(ban)
        ghi_so(so, m)
        nhan_model(m, :mo)
        xong = true
        m
      rescue LoiMoFile => e
        raise LoiMoFile, "Không mở lại được #{File.basename(path)}. #{CuaRa.chu_loi(e)}"
      rescue LoiCongCu
        raise
      rescue StandardError => e
        raise LoiMoFile, "Không mở lại được #{File.basename(path)}: #{CuaRa.loi(e)}"
      ensure
        thu_hoi(so, truoc) unless xong
      end
    end

    # Quan hệ giữa file kết quả và các bản chép đã mở, để ghi vào hồ sơ
    def lay_ban_chep
      ds = @ban_chep || []
      @ban_chep = []
      ds.each { |q| q['da_xoa_ban_chep'] = @tam.nil? || trang_thai_tep(File.join(@tam, q['ban_chep']))[0] == :khong }
    end

    # Ngay sau save hoặc open_file: tệp nào đang được mở thì vào sổ là đang mở, trước mọi phép kiểm.
    # Nhờ vậy bước sau có lỗi thì cũng không ai xóa tệp của model còn mở
    def ghi_dang_mo(path)
      m = Sketchup.active_model
      return unless m && chuan_path(m.path) == chuan_path(path)
      so = (@model_tam ||= []).find { |t| t.path == path && t.trang_thai != :dong } || ModelTam.new(path).tap { |t| @model_tam << t }
      so.moc = Moc.new(m)
      so.trang_thai = :mo
    end

    def ghi_so(so, m)
      so.moc = Moc.new(m)
      so.trang_thai = :mo
    end

    # Lỗi xảy ra sau khi file có thể đã mở. Chỉ nhận lại để đóng khi đủ: tên file ngẫu nhiên vừa tạo trong chính lệnh này,
    # cả ba mốc của model trống trước đó đã đổi, không có sự kiện lạ, nhật ký còn ghi được. Không ném lỗi, để giữ lỗi gốc
    def thu_hoi(so, truoc)
      m = Sketchup.active_model
      if m && chuan_path(m.path) == chuan_path(so.path)
        ro = (@su_kien_la || []).empty? && truoc && loai_moc.none? { |k| truoc[:moc].cung?(k, m) }
        ghi_so(so, m) unless so.moc
        raise LoiNhatKy, 'nhật ký API đã hỏng nên không gọi close' if NhatKyApi.hong
        raise LoiSoHuu, 'không đủ dấu hiệu để nhận model vừa mở' unless ro
        nhan_model(m, :mo) unless dang_giu?
        dong_model
      end
    rescue StandardError => e
      ghi_su_co("Không đóng được model tạm #{so.path}: #{CuaRa.loi(e)}")
    ensure
      con = xoa_tam([so.path], 'thu hồi model mở lỗi')
      ghi_su_co("Còn file tạm: #{con.join(', ')}") unless con.empty?
    end

    # Lỗi khi dọn dẹp, ghi riêng, không trộn với lỗi gốc
    def ghi_su_co(text)
      (@su_co ||= []) << text
      CuaRa.console("LỖI DỌN DẸP: #{text}")
    end

    def lay_su_co
      ds = @su_co || []
      @su_co = []
      ds
    end

    def moc_so
      (@model_tam || []).size
    end

    def model_tam_tu(moc)
      (@model_tam || []).drop(moc)
    end

    def model_con_mo
      (@model_tam || []).select(&:con_mo?).map { |t| "Model tạm còn mở: #{t.path}" }
    end
  end
end
