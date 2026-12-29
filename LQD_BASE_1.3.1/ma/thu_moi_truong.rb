# encoding: UTF-8
# Đo dấu hiệu nhận biết model trên chính SketchUp đang chạy, qua hàng đợi như lúc chụp thật.
#   Đối chứng âm: không ai đụng thì không dấu hiệu nào được báo.
#   Đối chứng dương: công cụ tự thay model theo bốn cách, dấu hiệu phải báo mọi lần.
# Kết quả QUYẾT ĐỊNH có được chụp hay không, không chỉ ghi lại.
# Đạt ở đây chỉ nói về những lần vừa đo, không chứng minh API luôn đúng.
module LqdBase
  class ThuMoiTruong
    LAN = 20
    NGHI = 10
    CACH = { 'tao_moi' => 'Tạo model mới', 'mo_khac' => 'Mở file khác', 'mo_lai' => 'Mở lại đúng file cũ', 'mo_ban_sao' => 'Mở bản sao cùng nội dung' }.freeze

    attr_reader :kq

    # on_dinh: các loại mốc đọc lại ngay vẫn ra cùng đối tượng
    def initialize(on_dinh)
      @on_dinh = on_dinh
      @am = 0
      @do = CACH.keys.map { |k| [k, []] }.to_h
      @loi = nil
      @kq = nil
    end

    # Mỗi phần tử là một nhịp kín
    def viec
      v = [-> { chuan_bi }]
      NGHI.times { v << -> { dung_yen } }
      CACH.each_key do |k|
        (LAN / 5).times { v << -> { 5.times { @do[k] << mot_lan(k) } } }
        2.times { v << -> { dung_yen } } # nhịp nghỉ để lộ sự kiện đến trễ
      end
      v
    end

    # Model nghỉ được kiểm ở đầu và cuối nhịp này. Lệch thì hàng đợi đứt và kết quả là từ chối
    def dung_yen
      @am += 2
      nil
    end

    # Ba file thử trong thư mục tạm. Đồng thời thử save_copy với model chưa từng lưu
    def chuan_bi
      b = LqdBase
      @p = File.join(b.tam, 'thu_p.skp')
      @q = File.join(b.tam, 'thu_q.skp')
      @x = File.join(b.tam, 'thu_khac.skp')
      b.nhan_tu_trong!
      b.don_template
      b.luu_ban_sao(Sketchup.active_model, @p)
      b.trong_luc_sua { Sketchup.active_model.entities.add_line(Geom::Point3d.new(0, 0, 0), Geom::Point3d.new(10, 0, 0)) }
      b.luu_ban_sao(Sketchup.active_model, @x)
      b.dong_tho
      b.sau_khi_thu
      FileUtils.cp(@p, @q)
    end

    # Mở file thử và nhận làm model của công cụ
    def mo(path)
      m = LqdBase.mo_tho(path)
      raise LoiMoFile, "Không mở được #{File.basename(path)}" unless m && LqdBase.chuan_path(m.path) == LqdBase.chuan_path(path)
      LqdBase.nhan_thu(m, path)
    rescue LoiMoFile, LoiSoHuu
      raise
    rescue StandardError => e
      raise LoiMoFile, "Không mở được #{File.basename(path)}: #{e.message}"
    end

    # Trả về số đo của một lần thay model
    def mot_lan(cach)
      b = LqdBase
      cu = mo(@p)
      b.kiem_so_huu!
      b.lay_su_kien
      t = b.gio
      cho = ''
      case cach
      when 'tao_moi'
        b.dong_tho
      when 'mo_khac', 'mo_ban_sao'
        cho = cach == 'mo_khac' ? @x : @q
        b.thay_bang(cho)
      when 'mo_lai'
        b.dong_tho
        b.sau_khi_thu
        b.lay_su_kien
        t = b.gio
        cho = @p
        b.mo_tho(@p)
      end
      m = Sketchup.active_model
      sk = b.lay_su_kien
      dung = sk.select { |e| e[:path] == b.chuan_path(cho) }
      r = { 'doi_tuong_model_moi' => !m.equal?(cu[:doi_tuong]), 'moc' => Moc::LOAI.keys.map { |k| [k, !cu[:moc].cung?(k, m)] }.to_h,
            'su_kien' => dung.size, 'su_kien_sai' => sk.size - dung.size - sk.count { |e| e[:path].empty? && !cho.empty? },
            'tre_ms' => dung.empty? ? nil : ((dung[0][:luc] - t) * 1000).round(3) }
      unless cho.empty?
        b.nhan_thu(m, cho)
        b.dong_tho
      end
      b.sau_khi_thu
      r
    end

    # loi: lỗi làm đứt hàng đợi, nếu có
    def ket_luan(loi = nil)
      tong = @do.values.map(&:size).sum
      moc = Moc::LOAI.keys.map { |k| [k, @do.values.flatten.count { |r| r['moc'][k] }] }.to_h
      tin = loi.nil? && tong == LAN * CACH.size ? moc.select { |k, n| n == tong && @on_dinh.include?(k) }.keys : []
      ly = []
      ly << "Bị đứt: #{loi.message}" if loi
      ly << "Chưa đủ số lần đo (#{tong}/#{LAN * CACH.size})" if tong < LAN * CACH.size
      ly << 'Đối chứng âm chưa đủ' if @am < NGHI * 2
      ly << 'Không có loại dấu mốc nào nhận ra mọi lần thay model; sự kiện một mình không đủ' if tin.empty? && loi.nil?
      @do.each do |k, ds|
        n = ds.count { |r| r['su_kien'] > 0 && r['su_kien_sai'].zero? }
        ly << "#{CACH[k]}: sự kiện đúng #{n}/#{LAN}" if n < LAN
      end
      tre = @do.values.flatten.map { |r| r['tre_ms'] }.compact
      @kq = { 'dat' => ly.empty?, 'ly_do' => ly, 'nguon' => BaoCao.nhan_nguon, 'luc' => Time.now.strftime('%F %T %z'),
              'luu_y' => 'Chỉ phản ánh các lần vừa đo, không chứng minh API luôn đúng',
              'doi_chung_am' => { 'so_lan_kiem' => @am, 'bao_sai' => loi.is_a?(LoiSoHuu) && loi.message.start_with?('Model nghỉ đã bị') ? 1 : 0 },
              'moc_khong_on_dinh' => Moc::LOAI.keys - @on_dinh,
              'doi_chung_duong' => @do.map do |k, ds|
                [k, { 'ten' => CACH[k], 'so_lan' => ds.size, 'moc_bao_dung' => Moc::LOAI.keys.map { |x| [x, ds.count { |r| r['moc'][x] }] }.to_h,
                      'su_kien_dung' => ds.count { |r| r['su_kien'] > 0 && r['su_kien_sai'].zero? }, 'doi_tuong_model_moi' => ds.count { |r| r['doi_tuong_model_moi'] } }]
              end.to_h,
              'moc_duoc_dung' => tin, 'tre_ms' => { 'nho_nhat' => tre.min, 'lon_nhat' => tre.max }, 'chi_tiet' => @do }
    end

    def tom_tat
      return "TỪ CHỐI. #{@kq['ly_do'].join('; ')}" unless @kq['dat']
      "Dấu mốc dùng được: #{@kq['moc_duoc_dung'].join(', ')}. Đo #{LAN * CACH.size} lần thay model, #{@kq['doi_chung_am']['so_lan_kiem']} lần để yên"
    end
  end

  class << self
    # Ba hàm dưới chỉ dùng khi đo. Dấu mốc chưa đo nên chưa được dùng để kết luận
    def nhan_thu(m, path)
      so = (@model_tam ||= []).find { |t| t.path == path } || ModelTam.new(path).tap { |t| @model_tam << t }
      ghi_so(so, m)
      nhan_model(m)
      @cua_minh
    end

    # Mở file khác đè lên model thử chưa sửa, như người dùng bấm File > Open
    def thay_bang(path)
      kiem_so_huu!
      raise LoiSoHuu, 'Model thử đã bị sửa' if Sketchup.active_model.modified?
      sang(:dong)
      mo_tho(path)
      @cua_minh = nil
      (@model_tam || []).each { |t| t.trang_thai = :dong if chuan_path(t.path) != chuan_path(path) }
      sang(:trong)
    end

    def sau_khi_thu
      m = Sketchup.active_model
      raise LoiSoHuu, 'Sau khi đóng, SketchUp không ở model mới, trống' unless m && m.path.to_s.empty? && !m.modified?
      (@model_tam || []).each { |t| t.trang_thai = :dong }
      @cua_minh = nil
      dat_trong(m)
      sang(:trong)
    end

    attr_reader :moi_truong_do

    # Kết quả chỉ dùng trong lần chạy SketchUp này
    def moi_truong_da_dat?
      @moi_truong_do && @moi_truong_do['dat'] && @moi_truong_pid == Process.pid ? true : false
    end

    # Đo nếu chưa đo, đạt thì gọi khối lệnh. Không đạt thì từ chối
    def dam_bao_moi_truong(&sau)
      return sau.call if moi_truong_da_dat?
      do_moi_truong(&sau)
    end

    def do_moi_truong(&sau)
      @moi_truong_do = nil
      # Trong lúc đo chỉ dùng các loại mốc ổn định, và phải cùng xác nhận
      self.moc_tin = Moc.on_dinh(Sketchup.active_model)
      t = ThuMoiTruong.new(moc_tin)
      bat_dau_phien!
      lay_su_kien
      ghi = lambda do |loi|
        t.ket_luan(loi)
        @moi_truong_do = t.kq
        @moi_truong_pid = Process.pid
        self.moc_tin = t.kq['dat'] ? t.kq['moc_duoc_dung'] : nil
      end
      hong = lambda do |loi|
        ghi.call(loi)
        bao("Kiểm môi trường KHÔNG ĐẠT, chưa chụp gì.\n#{t.tom_tat}") if loi.is_a?(StandardError) || loi.is_a?(NotImplementedError)
      end
      chay_hang(t.viec, nil, ten: 'kiểm môi trường', khi_loi: hong, tu_bao: true, sau: lambda do |bi_dung, sot|
        if bi_dung
          self.moc_tin = nil
          next bao('Đã dừng kiểm môi trường, chưa chụp gì.')
        end
        @moi_truong_do['dat'] &&= sot.empty?
        @moi_truong_do['ly_do'] << "Chưa dọn sạch: #{sot.join('; ')}" unless sot.empty?
        unless @moi_truong_do['dat']
          self.moc_tin = nil
          next bao("Kiểm môi trường KHÔNG ĐẠT, chưa chụp gì.\n#{t.tom_tat}")
        end
        sau.call
      ensure
        bo_quyen
      end) do |bi_dung|
        unless bi_dung
          ghi.call(nil)
          chuyen_quyen! # phiên chụp nối ngay sau, trên model nghỉ công cụ vừa để lại
        end
      end
    rescue LoiSoHuu => e
      ket_phien
      bo_quyen
      self.moc_tin = nil
      @moi_truong_do = { 'dat' => false, 'ly_do' => [e.message], 'nguon' => BaoCao.nhan_nguon }
      bao("Kiểm môi trường KHÔNG ĐẠT, chưa chụp gì.\nTỪ CHỐI. #{e.message}")
    end
  end
end
