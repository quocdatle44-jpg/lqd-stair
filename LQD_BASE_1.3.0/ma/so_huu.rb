# encoding: UTF-8
# Quyền sở hữu model: công cụ chỉ đóng hoặc sửa model do chính nó mở.
#
# Giới hạn của API SketchUp 2022: trên Windows chỉ có một model đang mở, và SketchUp có thể
# dùng lại cùng một đối tượng Ruby Sketchup::Model cho model kế tiếp. Vì vậy so đối tượng là
# điều kiện cần nhưng không đủ. Công cụ dùng nhiều dấu hiệu, lệch MỘT dấu hiệu là coi như
# không chắc: dừng, để nguyên model đang mở. Không ghi gì vào model để đánh dấu.
module LqdBase
  # Model đang mở không chắc là của công cụ: dừng cả lượt, không đóng, không sửa
  class LoiSoHuu < StandardError; end

  # Nghe việc mở, tạo, chuyển model. Chỉ ghi nhận, không sửa gì trong model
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

  # Một model tạm do công cụ mở. moc là layer gốc của model đó: model đóng thì moc hết hiệu lực,
  # kể cả khi SketchUp dùng lại đối tượng Model
  ModelTam = Struct.new(:path, :doi_tuong, :moc, :trang_thai) do
    def con_mo?
      trang_thai == :mo && moc && moc.valid? ? true : false
    end
  end

  class << self
    # ---------- Phiên làm việc ----------
    def bat_dau_phien!
      ket_phien
      raise LoiSoHuu, 'Chỉ bắt đầu được từ một model mới, chưa sửa' unless MoiTruong.mo_hinh_an_toan?
      @phien = "#{Process.pid}-#{rand(16**8).to_s(16)}"
      @su_kien_la = []
      @cho_phep = nil
      @model_tam = []
      @quan_sat = QuanSat.new
      Sketchup.add_observer(@quan_sat)
      nhan_model(Sketchup.active_model)
    end

    # Hết phiên thì bỏ quyền sở hữu. Lượt sau phải kiểm và nhận lại từ đầu
    def ket_phien
      Sketchup.remove_observer(@quan_sat) if @quan_sat
    rescue StandardError => e
      puts "Không gỡ được phần quan sát model: #{e.message}"
    ensure
      @quan_sat = nil
      @phien = nil
      @cua_minh = nil
      @cho_phep = nil
      @su_kien_la = []
    end

    # Sự kiện do chính công cụ gây ra được khai trước (đường dẫn dự kiến).
    # Sự kiện nào ngoài dự kiến đều làm mất quyền sở hữu
    def co_su_kien(loai, model)
      return unless @phien
      path = chuan_path(model.path)
      (@nhat_ky_su_kien ||= []) << [loai, path, !@cho_phep.nil?] if (@nhat_ky_su_kien ||= []).size < 200
      return if @cho_phep && @cho_phep.include?(path)
      (@su_kien_la ||= []) << "#{loai}: #{path.empty? ? 'model chưa đặt tên' : File.basename(path)}"
    rescue StandardError => e
      (@su_kien_la ||= []) << "#{loai}: không đọc được (#{e.message})"
    end

    def cho_phep_su_kien(*paths)
      @cho_phep = (@cho_phep || []) | paths.map { |p| chuan_path(p) }
    end

    # Gọi ở đầu mỗi nhịp: từ đây mọi sự kiện đều là của người dùng
    def dong_cua_so_su_kien
      @cho_phep = nil
    end

    def chuan_path(path)
      path.to_s.empty? ? '' : MoiTruong.chuan(path.to_s)
    end

    # ---------- Dấu nhận biết ----------
    def dau_model(m)
      { phien: @phien, doi_tuong: m, moc: m.layers[0], path: chuan_path(m.path), van_tay: ChuKy.van_tay(m) }
    end

    # Chỉ gọi khi công cụ vừa tự tạo hoặc tự mở model này
    def nhan_model(m)
      @cua_minh = dau_model(m)
      m
    end

    # Danh tính: có đúng là model đó không (chưa xét nội dung). Trả về các dấu hiệu lệch
    def lech_danh_tinh
      c = @cua_minh
      return ['công cụ chưa nhận model nào'] unless c
      m = Sketchup.active_model
      return ['không có model đang mở'] unless m
      l = []
      l << 'khác phiên làm việc' unless c[:phien] == @phien
      l << "có thao tác mở model ngoài công cụ (#{@su_kien_la.first(3).join('; ')})" unless (@su_kien_la || []).empty?
      l << 'khác đối tượng model' unless m.equal?(c[:doi_tuong]) && m.valid?
      l << 'model của công cụ đã bị đóng hoặc thay bằng model khác' unless c[:moc].valid? && c[:moc] == m.layers[0]
      l << 'khác đường dẫn' unless chuan_path(m.path) == c[:path]
      l
    end

    # Danh tính và nội dung, gồm cả hình bên trong group, component
    def lech_so_huu
      l = lech_danh_tinh
      return l unless l.empty?
      m = Sketchup.active_model
      l << 'đang mở một group hoặc component để sửa' unless m.active_path.nil? || m.active_path.empty?
      l << 'nội dung model đã bị sửa ngoài công cụ' unless ChuKy.van_tay(m) == @cua_minh[:van_tay]
      l
    end

    def cua_minh?
      lech_so_huu.empty?
    end

    def kiem_so_huu!
      bao_mat_so_huu(lech_so_huu)
    end

    def bao_mat_so_huu(lech)
      return if lech.empty?
      m = Sketchup.active_model
      ten = m && !m.path.to_s.empty? ? File.basename(m.path.to_s.tr('\\', '/')) : 'model chưa đặt tên'
      raise LoiSoHuu, "Không chắc model đang mở (#{ten}) là của công cụ: #{lech.join('; ')}. Công cụ đã dừng, để nguyên model này"
    end

    # Bọc mọi đoạn mà công cụ tự sửa model. Nội dung được phép đổi, danh tính thì không.
    # Đường dẫn giống nhau thôi không đủ để nhận lại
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
      @cua_minh[:van_tay] = ChuKy.van_tay(Sketchup.active_model)
    end

    # Chỉ dùng cho bài gài lỗi: là của công cụ, VÀ có trong sổ model tạm, VÀ nằm trong thư mục tạm
    def chi_model_tam!(m)
      kiem_so_huu!
      ok = @tam && chuan_path(m.path).start_with?(MoiTruong.chuan(@tam) + '/') && m.equal?(Sketchup.active_model) &&
           (@model_tam || []).any? { |t| t.con_mo? && chuan_path(t.path) == chuan_path(m.path) && t.moc == m.layers[0] }
      raise LoiSoHuu, 'Từ chối sửa: model không phải model tạm do công cụ mở' unless ok
    end

    # ---------- Mở, đóng ----------
    # Nơi DUY NHẤT gọi Model#close
    def dong_model
      kiem_so_huu!
      cu = Sketchup.active_model.path.to_s
      moc = @cua_minh[:moc]
      cho_phep_su_kien('')
      Sketchup.active_model.close(true)
      @cua_minh = nil
      (@model_tam || []).each { |t| t.trang_thai = :dong if t.moc == moc }
      m = Sketchup.active_model
      raise LoiSoHuu, 'Sau khi đóng, SketchUp không mở model mới trống như dự kiến' unless m && m.path.to_s.empty? && !m.modified?
      nhan_model(m)
      xoa_tam([cu]) if @tam && chuan_path(cu).start_with?(MoiTruong.chuan(@tam) + '/')
      m
    end

    # Mở model mới và bỏ nhân vật mẫu của template
    def model_moi
      m = dong_model
      m.entities.clear!
      m.definitions.purge_unused
      m.materials.purge_unused
      m.layers.purge_unused
      nhan_model(m)
    end

    # Chỉ mở bản sao tạm, không bao giờ mở file trong thư mục kết quả
    def mo_ban_sao(path)
      dong_model
      @so_tam = (@so_tam || 0) + 1
      ban = File.join(tam, "tam_#{@so_tam}_#{rand(16**6).to_s(16)}_#{File.basename(path)}")
      so = ModelTam.new(ban, nil, nil, :chua_mo)
      (@model_tam ||= []) << so
      xong = false
      begin
        FileUtils.cp(path, ban)
        File.chmod(0o644, ban)
        cho_phep_su_kien('', ban)
        so.trang_thai = :dang_mo
        Sketchup.version.to_i >= 21 ? Sketchup.open_file(ban, with_status: true) : Sketchup.open_file(ban)
        m = Sketchup.active_model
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
        thu_hoi(so) unless xong
      end
    end

    def ghi_so(so, m)
      so.doi_tuong = m
      so.moc = m.layers[0]
      so.trang_thai = :mo
    end

    # Lỗi xảy ra sau khi file có thể đã mở. Tên file tạm là ngẫu nhiên, vừa tạo trong chính nhịp
    # này, nên model đang mở đúng tên đó chắc chắn là của công cụ. Không ném lỗi, để giữ lỗi gốc
    def thu_hoi(so)
      m = Sketchup.active_model
      if m && chuan_path(m.path) == chuan_path(so.path)
        ghi_so(so, m) unless so.moc
        nhan_model(m)
        dong_model
      end
    rescue StandardError => e
      ghi_su_co("Không đóng được model tạm #{so.path}: #{e.message}")
    ensure
      con = xoa_tam([so.path])
      ghi_su_co("Còn file tạm: #{con.join(', ')}") unless con.empty?
    end

    def ghi_su_co(text)
      (@su_co ||= []) << text
      puts text
    end

    def lay_su_co
      ds = @su_co || []
      @su_co = []
      ds
    end

    # Số model tạm đã ghi sổ, và các model tạm mở từ mốc đó
    def moc_so
      (@model_tam || []).size
    end

    def model_tam_tu(moc)
      (@model_tam || []).drop(moc)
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
