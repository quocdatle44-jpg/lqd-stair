# encoding: UTF-8
# Sổ tệp tạm của phiên. Tên được ghi vào sổ TRƯỚC khi tạo tệp. Chỉ xóa tệp có trong sổ và nằm trong thư mục tạm
# do chính phiên này tạo. Tệp lạ thì để nguyên và báo.
module LqdBase
  class << self
    def tam
      unless @tam
        d = File.join(Sketchup.temp_dir.dup.force_encoding('UTF-8').tr('\\', '/'), "LQD_BASE_#{Process.pid}_#{Time.now.to_i}_#{rand(16**6).to_s(16)}")
        Dir.mkdir(d) # đã có thì báo lỗi, không dùng chung
        @tam = d
        @so_tep = []
      end
      @tam
    end

    def trong_tam?(path)
      @tam && chuan_path(path).start_with?(MoiTruong.chuan(@tam) + '/') ? true : false
    end

    def so_tep
      @so_tep ||= []
    end

    # cap: tệp do save tạo, SketchUp tự tạo thêm .skb cùng tên
    def dang_ky(path, cap: false)
      raise LoiSoHuu, "Từ chối ghi sổ tệp ngoài thư mục tạm: #{File.basename(path)}" unless trong_tam?(path)
      raise LoiSoHuu, "Tệp tạm đã tồn tại trước khi tạo: #{File.basename(path)}" if File.exist?(path)
      so_tep << path unless so_tep.include?(path)
      so_tep << skb(path) if cap && !so_tep.include?(skb(path))
      path
    end

    def skb(path)
      path.sub(/\.skp\z/i, '.skb')
    end

    def ten_tam(dau, duoi = '.skp')
      File.join(tam, "#{dau}_#{rand(16**8).to_s(16).rjust(8, '0')}#{duoi}")
    end

    # Tệp đang được yêu cầu giữ lại (P, Q, X của lệnh 1). So bằng đường dẫn đã chuẩn hóa, vì SketchUp trên Windows
    # trả model.path bằng dấu \, còn công cụ ghi bằng dấu /. Không chuẩn hóa được thì coi là phải giữ
    def giu_tep?(f)
      (@giu_tep || []).any? { |x| chuan_path(x) == chuan_path(f) }
    rescue StandardError
      true
    end

    # nil: được phép xóa. Còn lại là lý do không xóa
    def ly_do_khong_xoa(f, so, mo)
      c = chuan_path(f)
      return 'không xác định được đường dẫn' if c.empty?
      return 'nằm ngoài thư mục tạm của phiên' unless trong_tam?(f)
      return 'không có trong sổ tệp của công cụ' unless so.include?(c)
      return 'không đọc được model đang mở' unless mo
      return 'đang được mở' if mo.include?(c)
      return 'được yêu cầu giữ lại' if giu_tep?(f)
      nil
    rescue StandardError
      'không xác định được đường dẫn'
    end

    def con_tep?(f)
      File.exist?(f)
    rescue StandardError
      true # không kiểm được thì không được coi là đã hết
    end

    def ten_tep(f)
      f.to_s.dup.force_encoding('UTF-8').scrub('?').tr('\\', '/').split('/').last.to_s # không gọi File: đường dẫn có thể không hợp lệ
    end

    # Trả về các tệp còn lại. Tệp ngoài sổ, ngoài thư mục tạm, hoặc của model tạm còn mở thì không động tới.
    # Thử lại vì Windows có thể nhả tệp chậm. Mỗi lần gọi được ghi một mục vào sổ dọn dẹp. luc: đang dọn ở bước nào
    def xoa_tam(files, luc = 'khác')
      ds = files.compact.uniq { |f| begin; chuan_path(f); rescue StandardError; f; end }.select { |f| con_tep?(f) }
      return [] if ds.empty?
      dang = tep_dang_mo
      mo = dang && (dang + (@model_tam || []).select(&:con_mo?).flat_map { |t| [chuan_path(t.path), chuan_path(skb(t.path))] })
      so = so_tep.map { |f| chuan_path(f) }
      ly = ds.map { |f| [f, ly_do_khong_xoa(f, so, mo)] }.to_h.compact
      giu, con = ds.partition { |f| ly[f] }
      loi = {}
      5.times do |i|
        break if con.empty?
        sleep(0.1 * i) if i > 0
        con = con.select do |f|
          begin
            File.chmod(0o666, f) # tệp thử có thể đang chỉ đọc
            File.delete(f)
          rescue SystemCallError => e
            loi[f] = e.class.to_s
          end
          con_tep?(f)
        end
      end
      lai = giu + con
      ghi_lan_don(luc, ds - lai, lai.map { |f| { 'ten' => ten_tep(f), 'ly_do' => ly[f] || 'không xóa được', 'loi' => loi[f] } })
      lai
    end

    # Sổ dọn dẹp của phiên: chỉ tên tệp, không ghi thư mục trên máy
    def ghi_lan_don(luc, xoa, con)
      (@so_don ||= []) << { 'lan' => (@so_don || []).size + 1, 'luc' => Time.now.strftime('%F %T.%L'), 'buoc' => luc, 'da_xoa' => xoa.map { |f| ten_tep(f) }, 'con_lai' => con }
    end

    def dat_lai_so_don
      @so_don = []
      @don_cuoi = nil
    end

    # Bỏ thư mục tạm trên máy khỏi một câu
    def an_tam(s)
      t = s.to_s
      [@tam, @tam_cu].compact.flat_map { |d| [d, d.tr('/', '\\')] }.uniq.each { |d| t = t.gsub(d, '<tạm>') }
      t
    end

    DON_SACH = 'SẠCH HOÀN TOÀN'.freeze
    DON_CON = 'CÒN FILE CHƯA DỌN'.freeze
    DON_KHONG_RO = 'KHÔNG XÁC ĐỊNH'.freeze

    # Kết quả dọn dẹp cuối cùng của phiên, để ghi DON_DEP.json và báo cho người dùng. sot: các câu mà giai_phong trả về.
    # Không chứng minh được là sạch thì không đạt
    def ket_qua_don(sot)
      c = @don_cuoi || { tt: DON_KHONG_RO, con: [], loi: 'chưa chạy tới bước dọn thư mục tạm' }
      loi = ([c[:loi]] + sot.reject { |x| x.start_with?('Còn file tạm: ') }).compact.map { |x| an_tam(x) }.uniq
      tt = c[:tt] == DON_SACH && !loi.empty? ? DON_KHONG_RO : c[:tt]
      { 'dat' => tt == DON_SACH, 'trang_thai' => tt, 'thoi_diem' => Time.now.strftime('%F %T %z'), 'ket_qua_xoa' => @so_don || [], 'file_con_lai' => c[:con], 'loi' => loi,
        'nguon' => BaoCao.nhan_nguon, 'ghi_chu' => 'ket_qua_xoa ghi từng lần xóa theo thứ tự. trang_thai, file_con_lai là tình trạng sau lần dọn cuối cùng. Chỉ ghi tên file' }
    end

    def cau_don(d)
      case d['trang_thai']
      when DON_SACH then 'Dọn dẹp: SẠCH HOÀN TOÀN.'
      when DON_CON then "Dọn dẹp: CÒN #{d['file_con_lai'].size} FILE CHƯA DỌN: #{d['file_con_lai'].map { |x| "#{x['ten']} (#{[x['ly_do'], x['loi']].compact.join(', ')})" }.join('; ')}.#{" #{d['loi'].join('; ')}." unless d['loi'].empty?}"
      else "Dọn dẹp: KHÔNG XÁC ĐỊNH ĐƯỢC trạng thái. #{d['loi'].join('; ')}."
      end
    end

    # Tệp của model đang mở thì không ai được xóa, dù không còn là model của công cụ. nil: không đọc được
    def tep_dang_mo
      m = Sketchup.active_model
      p = m ? m.path.to_s : ''
      p.empty? ? [] : [chuan_path(p), chuan_path(skb(p))]
    rescue StandardError, NotImplementedError
      nil
    end

    def tep_trong_tam
      @tam && File.directory?(@tam) ? Ghi.liet_ke(@tam).map { |f| File.join(@tam, f) } : []
    end

    # Tệp không do công cụ ghi sổ
    def tep_la
      so = so_tep.map { |f| chuan_path(f) }
      tep_trong_tam.reject { |f| so.include?(chuan_path(f)) }
    end

    # Dọn cả thư mục tạm. Trả về những gì còn lại, không giả định là đã sạch.
    # @don_cuoi: tình trạng sau lần dọn này; nil nghĩa là chưa biết
    def don_tam
      @don_cuoi = nil
      unless @tam && File.exist?(@tam)
        @don_cuoi = { tt: DON_SACH, con: [] }
        return []
      end
      con = xoa_tam(tep_trong_tam, 'cuối phiên')
      ds = con.empty? ? [] : @so_don.last['con_lai']
      if con.empty?
        begin
          Dir.rmdir(@tam)
        rescue SystemCallError => e
          if File.exist?(@tam)
            con = [@tam]
            ds = [{ 'ten' => '(thư mục tạm)', 'ly_do' => 'không xóa được', 'loi' => e.class.to_s }]
          end
        end
      end
      if con.empty?
        @tam_cu = @tam
        @tam = nil
        @so_tep = []
      end
      @don_cuoi = { tt: con.empty? ? DON_SACH : DON_CON, con: ds }
      con
    rescue StandardError, NotImplementedError => e
      @don_cuoi = { tt: DON_KHONG_RO, con: [], loi: "lỗi khi đang dọn: #{CuaRa.loi(e)}" }
      ["#{@tam} (#{CuaRa.loi(e)})"]
    end
  end
end
