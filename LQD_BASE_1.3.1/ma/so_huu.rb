# encoding: UTF-8
# Quyền sở hữu model và vòng đời một nhịp.
#
# Nhịp kín: mọi model của công cụ được mở, dùng và đóng trong CÙNG một khối lệnh. Giữa hai nhịp
# chỉ có "model nghỉ": model mới, trống, chưa sửa, công cụ không đụng tới.
#   Lớp 1: thứ tự chạy. Model của công cụ không tồn tại qua nhịp.
#   Lớp 2: model nghỉ phải y nguyên thì mới làm nhịp kế tiếp.
#   Lớp 3: trước mỗi lần đóng vẫn kiểm danh tính và trạng thái, phòng khi có gì chen vào giữa nhịp.
# Lệch hoặc không chắc: dừng, không đóng. Không ghi gì vào model để đánh dấu.
module LqdBase
  # Không chắc model đang mở là của công cụ, hoặc model nghỉ đã đổi: dừng cả lượt
  class LoiSoHuu < StandardError; end
  # Không đóng được model tạm: dừng cả lượt, giữ file
  class LoiDongModel < LoiSoHuu; end
  # Sai trình tự của vòng đời nhịp
  class LoiVongDoi < LoiSoHuu; end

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

  # Mốc của một vòng đời model. Không loại mốc nào được tài liệu bảo đảm, nên kiểm môi trường
  # phải đo từng loại trước; chỉ loại đã đo đạt mới được dùng (LqdBase.moc_tin)
  class Moc
    LOAI = {
      'layer' => ->(m) { m.layers[0] },
      'style' => ->(m) { m.styles.selected_style },
      'entities' => ->(m) { m.entities }
    }.freeze

    def initialize(model)
      @giu = LOAI.map { |k, f| [k, f.call(model)] }.to_h
    end

    # true: vẫn là cùng một đối tượng còn hiệu lực. Dùng equal?, không dùng ==
    # (Layer định nghĩa riêng ==, tài liệu không nói gì về hai layer của hai model)
    def cung?(loai, model)
      o = @giu[loai]
      !o.nil? && (!o.respond_to?(:valid?) || o.valid?) && o.equal?(LOAI[loai].call(model))
    end

    # Loại mốc đọc lại ngay vẫn ra cùng một đối tượng. Loại nào không ổn định thì bỏ từ đầu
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

  # Máy trạng thái của một nhịp
  #   ngoai: ngoài phiên. nghi: giữa hai nhịp. kiem: đang kiểm model nghỉ
  #   trong: trong nhịp, đang ở model trống. giu: đang giữ một model của công cụ
  #   dong: đang đóng. xac_nhan: kiểm model nghỉ kế tiếp. dut: đã đứt
  VONG_DOI = {
    ngoai: %i[nghi giu dong trong], nghi: %i[kiem ngoai dut], kiem: %i[trong dut ngoai], trong: %i[giu xac_nhan dut ngoai],
    giu: %i[dong giu dut ngoai], dong: %i[trong dut ngoai], xac_nhan: %i[nghi dut ngoai], dut: %i[ngoai dong trong dut giu]
  }.freeze

  class << self
    attr_accessor :moc_tin # các loại mốc đã đo đạt trong lần chạy SketchUp này

    # ---------- Vòng đời ----------
    def buoc
      @buoc || :ngoai
    end

    def sang(moi)
      raise LoiVongDoi, "Sai trình tự: #{buoc} sang #{moi}" unless VONG_DOI[buoc].include?(moi)
      @buoc = moi
      (@nhat_ky_buoc ||= []) << moi.to_s if (@nhat_ky_buoc ||= []).size < 500
    end

    def lay_nhat_ky_buoc
      ds = @nhat_ky_buoc || []
      @nhat_ky_buoc = []
      ds
    end

    def bat_dau_phien!
      ket_phien
      dung_quyen_model_dau! # người dùng phải đã cho phép dùng đúng model này
      @phien = "#{Process.pid}-#{rand(16**8).to_s(16)}"
      @model_tam = []
      @su_co = []
      @nhat_ky_su_kien = []
      @quan_sat = QuanSat.new
      Sketchup.add_observer(@quan_sat)
      chup_nghi!
      sang(:nghi)
    rescue StandardError
      ket_phien
      raise
    end

    # Hết phiên thì bỏ mọi quyền sở hữu
    def ket_phien
      Sketchup.remove_observer(@quan_sat) if @quan_sat
    rescue StandardError => e
      puts "Không gỡ được phần quan sát model: #{e.message}"
    ensure
      @quan_sat = @phien = @cua_minh = @cho_phep = @nghi = @trong = nil
      @su_kien_la = []
      @nhat_ky_buoc = []
      @trong_nhip = false
      @da_doi_model = false
      @buoc = :ngoai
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
      tt = TrangThai.doc(m, true)
      kd = TrangThai.khong_doc_duoc(tt)
      raise LoiSoHuu, "Không đọc được trạng thái model nghỉ, không an toàn để chạy: #{kd.join('; ')}" unless kd.empty?
      raise LoiSoHuu, 'Model nghỉ phải là model mới, chưa sửa' unless tt['duong_dan'].empty? && tt['modified'] == false
      kiem_that_trong!
      @nghi = { phien: @phien, doi_tuong: m, moc: Moc.new(m), path: '', tt: tt }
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
      sang(:xac_nhan)
      # Nhịp không thay model thì model nghỉ cũ phải y nguyên, không chụp lại dấu mới
      @da_doi_model ? (kiem_trong!; chup_nghi!) : kiem_nghi!
      sang(:nghi)
    end

    # ---------- Sự kiện ----------
    def gio
      Process.clock_gettime(Process::CLOCK_MONOTONIC)
    end

    def co_su_kien(loai, model)
      return unless @phien
      path = chuan_path(model.path)
      (@nhat_ky_su_kien ||= []) << { loai: loai, path: path, luc: gio, trong_cua_so: !@cho_phep.nil? }
      return if @cho_phep && @cho_phep.include?(path)
      (@su_kien_la ||= []) << "#{loai}: #{path.empty? ? 'model chưa đặt tên' : File.basename(path)}"
    rescue StandardError => e
      (@su_kien_la ||= []) << "#{loai}: không đọc được (#{e.message})"
    end

    def cho_phep_su_kien(*paths)
      @cho_phep = (@cho_phep || []) | paths.map { |p| chuan_path(p) }
    end

    # Sau lệnh này mọi sự kiện đều là từ bên ngoài
    def dong_cua_so_su_kien
      @cho_phep = nil
    end

    def lay_su_kien
      ds = @nhat_ky_su_kien || []
      @nhat_ky_su_kien = []
      ds
    end

    def chuan_path(path)
      path.to_s.empty? ? '' : MoiTruong.chuan(path.to_s)
    end

    # ---------- Danh tính ----------
    def dau_model(m)
      { phien: @phien, doi_tuong: m, moc: Moc.new(m), path: chuan_path(m.path), van_tay: ChuKy.van_tay(m), tt: TrangThai.doc(m) }
    end

    # Chỉ gọi khi công cụ vừa tự tạo hoặc tự mở model này trong chính khối lệnh đang chạy
    def nhan_model(m)
      dau = dau_model(m)
      sang(:giu)
      @cua_minh = dau
      m
    end

    # Dùng ngay model nghỉ làm model làm việc. Model nghỉ đầu tiên là của người dùng, đã được cho phép;
    # các model nghỉ sau do SketchUp tạo khi công cụ đóng model của nó. Model này sẽ bị đóng cuối ca
    def nhan_tu_trong!
      kiem_trong!
      @da_doi_model = true
      nhan_model(Sketchup.active_model)
    end

    def dang_giu?
      !@cua_minh.nil?
    end

    def loai_moc
      moc_tin || Moc::LOAI.keys
    end

    # Model đang mở so với dấu c:
    #   dung        đúng model đó
    #   mo_lai      cùng đường dẫn nhưng là vòng đời khác
    #   model_moi   model mới chưa đặt tên
    #   bi_thay     model khác
    #   khong_ro    các dấu hiệu mâu thuẫn hoặc thiếu: không được đóng
    def nhan_dang(c)
      m = Sketchup.active_model
      return :khong_ro unless c && m && c[:phien] == @phien && !loai_moc.empty?
      cung = loai_moc.map { |k| c[:moc].cung?(k, m) }
      cung_path = chuan_path(m.path) == c[:path]
      la = (@su_kien_la || []).empty?
      return :dung if cung.all? && cung_path && la && m.valid? && m.equal?(c[:doi_tuong])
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
      l << "có thao tác mở model ngoài công cụ (#{@su_kien_la.first(3).join('; ')})" unless (@su_kien_la || []).empty?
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
      ok = @tam && chuan_path(m.path).start_with?(MoiTruong.chuan(@tam) + '/') && m.equal?(Sketchup.active_model) &&
           (@model_tam || []).any? { |t| t.con_mo? && chuan_path(t.path) == chuan_path(m.path) && loai_moc.all? { |k| t.moc.cung?(k, m) } }
      raise LoiSoHuu, 'Từ chối sửa: model không phải model tạm do công cụ mở' unless ok
    end

    # ---------- Đóng ----------
    # Nơi DUY NHẤT gọi Model#close. Chỉ dong_model và phần kiểm môi trường được gọi hàm này,
    # sau khi đã kiem_so_huu!
    def dong_tho
      kiem_so_huu!
      cu = @cua_minh
      sang(:dong)
      cho_phep_su_kien('')
      @da_doi_model = true
      Sketchup.active_model.close(true)
      cu
    rescue LoiSoHuu
      raise
    rescue StandardError => e
      raise LoiDongModel, "Không đóng được model tạm #{cu && cu[:path]}: #{e.message}"
    ensure
      dong_cua_so_su_kien # chỉ sự kiện đến trong lúc gọi đóng mới là của công cụ
    end

    # Đóng model của công cụ, xác nhận đã đóng thật, rồi mới xóa bản sao tạm của nó
    def dong_model
      duong = Sketchup.active_model && Sketchup.active_model.path.to_s
      cu = dong_tho
      m = Sketchup.active_model
      raise LoiSoHuu, 'Sau khi đóng, SketchUp không ở model mới, trống như dự kiến' unless m && m.path.to_s.empty? && !m.modified?
      con = loai_moc.select { |k| cu[:moc].cung?(k, m) }
      raise LoiSoHuu, "Đã gọi đóng nhưng dấu mốc cũ vẫn còn hiệu lực (#{con.join(', ')}): không xác nhận được là đã đóng" unless con.empty?
      da_dong(cu)
      @cua_minh = nil
      dat_trong(m)
      sang(:trong)
      xoa_tam([duong]) if @tam && chuan_path(duong).start_with?(MoiTruong.chuan(@tam) + '/')
      m
    end

    def da_dong(cu)
      (@model_tam || []).each { |t| t.trang_thai = :dong if t.trang_thai == :mo && chuan_path(t.path) == cu[:path] }
    end

    # Model trống ngay sau khi đóng, chỉ tồn tại trong nhịp
    def dat_trong(m)
      @trong = { phien: @phien, doi_tuong: m, moc: Moc.new(m), path: '', tt: nil }
    end

    # Đang ở đúng model trống của nhịp này, chưa ai sửa
    def kiem_trong!
      l = @trong ? lech_danh_tinh(@trong) : ['không ở model trống của nhịp']
      l << 'model trống đã bị sửa' if l.empty? && Sketchup.active_model.modified?
      raise LoiSoHuu, "Không tiếp tục được: #{l.join('; ')}. Để nguyên model đang mở" unless l.empty?
      kiem_that_trong!
    end

    # Không dọn, không xóa gì. Model có sẵn dữ liệu thì từ chối, xem kiem_that_trong!
    def don_template
      kiem_so_huu!
      kiem_that_trong!
      Sketchup.active_model
    end

    # ---------- Mở ----------
    # Nơi DUY NHẤT gọi Sketchup.open_file. Model đang mở phải là model trống của nhịp,
    # hoặc model tạm chưa sửa của công cụ (chỉ phần kiểm môi trường dùng cách này)
    def mo_tho(path)
      kiem_trong! unless dang_giu? # kiểm lần cuối, ngay trước khi mở
      cho_phep_su_kien('', path)
      @da_doi_model = true
      Sketchup.version.to_i >= 21 ? Sketchup.open_file(path, with_status: true) : Sketchup.open_file(path)
      Sketchup.active_model
    ensure
      dong_cua_so_su_kien
    end

    # Chỉ mở bản sao tạm, không bao giờ mở file trong thư mục kết quả
    def mo_ban_sao(path)
      dang_giu? ? dong_model : kiem_trong!
      truoc = @trong
      @so_tam = (@so_tam || 0) + 1
      ban = File.join(tam, "tam_#{@so_tam}_#{rand(16**6).to_s(16)}_#{File.basename(path)}")
      so = ModelTam.new(ban, nil, :chua_mo)
      (@model_tam ||= []) << so
      xong = false
      begin
        FileUtils.cp(path, ban)
        File.chmod(0o644, ban)
        so.trang_thai = :dang_mo
        m = mo_tho(ban)
        raise LoiMoFile, "Không mở lại được #{File.basename(path)}" unless m && chuan_path(m.path) == chuan_path(ban)
        ghi_so(so, m)
        nhan_model(m)
        xong = true
        m
      rescue LoiMoFile, LoiSoHuu
        raise
      rescue StandardError => e
        raise LoiMoFile, "Không mở lại được #{File.basename(path)}: #{e.message}"
      ensure
        thu_hoi(so, truoc) unless xong
      end
    end

    def ghi_so(so, m)
      so.moc = Moc.new(m)
      so.trang_thai = :mo
    end

    # Lỗi xảy ra sau khi file có thể đã mở. Chỉ nhận khi đủ cả ba: tên file ngẫu nhiên vừa tạo
    # trong chính lệnh này, model trống trước đó đã bị thay, và không có sự kiện lạ.
    # Không ném lỗi, để giữ lỗi gốc
    def thu_hoi(so, truoc)
      m = Sketchup.active_model
      if m && chuan_path(m.path) == chuan_path(so.path)
        ro = (@su_kien_la || []).empty? && truoc && loai_moc.none? { |k| truoc[:moc].cung?(k, m) }
        ghi_so(so, m) unless so.moc
        raise LoiSoHuu, 'không đủ dấu hiệu để nhận model vừa mở' unless ro
        nhan_model(m) unless dang_giu?
        dong_model
      end
    rescue StandardError => e
      ghi_su_co("Không đóng được model tạm #{so.path}: #{e.message}")
    ensure
      con = xoa_tam([so.path])
      ghi_su_co("Còn file tạm: #{con.join(', ')}") unless con.empty?
    end

    # Lỗi khi dọn dẹp, ghi riêng, không trộn với lỗi gốc
    def ghi_su_co(text)
      (@su_co ||= []) << text
      puts "LỖI DỌN DẸP: #{text}"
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

    # ---------- File tạm ----------
    def tam
      @tam ||= File.join(Sketchup.temp_dir.dup.force_encoding('UTF-8').tr('\\', '/'), "LQD_BASE_#{Process.pid}_#{Time.now.to_i}_#{rand(16**4)}")
      FileUtils.mkdir_p(@tam)
      @tam
    end

    # Chỉ xóa file trong thư mục tạm của công cụ. File của model tạm còn mở thì không động tới.
    # Thử lại vì Windows có thể nhả file chậm. Trả về các file còn lại
    def xoa_tam(files)
      goc = @tam && MoiTruong.chuan(@tam) + '/'
      mo = (@model_tam || []).select(&:con_mo?).map { |t| chuan_path(t.path) }
      giu, con = files.compact.uniq.select { |f| File.exist?(f) }
                      .partition { |f| goc.nil? || !chuan_path(f).start_with?(goc) || mo.include?(chuan_path(f)) }
      5.times do |i|
        break if con.empty?
        sleep(0.1 * i) if i > 0
        con = con.select do |f|
          begin
            File.delete(f)
          rescue SystemCallError
            nil
          end
          File.exist?(f)
        end
      end
      giu + con
    end

    # Dọn cả thư mục tạm. Trả về những gì còn lại, không giả định là đã sạch
    def don_tam
      return [] unless @tam && File.directory?(@tam)
      con = xoa_tam(Ghi.liet_ke(@tam).map { |f| File.join(@tam, f) })
      if con.empty?
        begin
          Dir.rmdir(@tam)
        rescue SystemCallError
          con = [@tam] if File.exist?(@tam)
        end
      end
      @tam = nil if con.empty?
      con
    rescue StandardError => e
      ["#{@tam} (#{e.message})"]
    end
  end
end
