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
      tt, l = trang_thai_tep(path)
      raise LoiSoHuu, "Tệp tạm đã tồn tại trước khi tạo: #{File.basename(path)}" if tt == :co
      raise LoiSoHuu, "Không xác minh được tệp tạm đã có sẵn hay chưa: #{File.basename(path)} (#{l})" unless tt == :khong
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

    # [:co], [:khong] hoặc [:khong_ro, loại lỗi]. Chỉ ENOENT mới chứng minh là không có. File.exist? và File.directory?
    # trả false cả khi không kiểm được, nên không dùng để kết luận là đã hết
    def trang_thai_tep(f)
      File.lstat(f)
      [:co]
    rescue Errno::ENOENT
      [:khong]
    rescue StandardError => e
      [:khong_ro, e.class.to_s]
    end

    # Sau khi xóa: Windows có thể báo lỗi truy cập trong lúc chờ xóa hẳn, nên hỏi lại vài lần
    def trang_thai_cho(f)
      tt = nil
      5.times do |i|
        sleep(0.1 * i) if i > 0
        tt = trang_thai_tep(f)
        break unless tt[0] == :khong_ro
      end
      tt
    end

    def ten_tep(f)
      f.to_s.dup.force_encoding('UTF-8').scrub('?').tr('\\', '/').split('/').last.to_s # không gọi File: đường dẫn có thể không hợp lệ
    end

    # Trả về các tệp còn lại. Tệp ngoài sổ, ngoài thư mục tạm, hoặc của model tạm còn mở thì không động tới.
    # Không xác minh được trạng thái thì để nguyên tệp và coi là còn. Thử lại vì Windows có thể nhả tệp chậm.
    # Mỗi lần gọi được ghi một mục vào sổ dọn dẹp. luc: đang dọn ở bước nào
    def xoa_tam(files, luc = 'khác')
      ds = files.compact.uniq { |f| begin; chuan_path(f); rescue StandardError; f; end }.reject { |f| trang_thai_tep(f)[0] == :khong }
      return [] if ds.empty?
      dang = tep_dang_mo
      mo = dang && (dang + (@model_tam || []).select(&:con_mo?).flat_map { |t| [chuan_path(t.path), chuan_path(skb(t.path))] })
      so = so_tep.map { |f| chuan_path(f) }
      ly = ds.map { |f| [f, ly_do_khong_xoa(f, so, mo)] }.to_h.compact
      giu, con = ds.partition { |f| ly[f] }
      loi = {}
      mu = {} # tệp chưa xác minh được, theo lần hỏi gần nhất
      5.times do |i|
        break if con.empty?
        sleep(0.1 * i) if i > 0
        con = con.select do |f|
          tt, l = trang_thai_tep(f)
          if tt == :co
            begin
              File.chmod(0o666, f) # tệp thử có thể đang chỉ đọc
              File.delete(f)
            rescue SystemCallError => e
              loi[f] = e.class.to_s
            end
            tt, l = trang_thai_tep(f)
          end
          tt == :khong_ro ? mu[f] = l : mu.delete(f)
          tt != :khong
        end
      end
      lai = giu + con
      ghi_lan_don(luc, ds - lai, lai.map do |f|
        x = { 'ten' => ten_tep(f), 'ly_do' => ly[f] || (mu[f] ? 'không xác minh được trạng thái' : 'không xóa được'), 'loi' => mu[f] || loi[f] }
        mu[f] ? x.merge('khong_ro' => true) : x
      end)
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
      else
        con = d['file_con_lai'].map { |x| "#{x['ten']} (#{[x['ly_do'], x['loi']].compact.join(', ')})" }
        "Dọn dẹp: KHÔNG XÁC ĐỊNH ĐƯỢC trạng thái. #{(con + d['loi']).join('; ')}."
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

    # Danh sách rỗng chỉ khi chưa có thư mục tạm, thư mục đã chắc chắn không còn, hoặc liệt kê được và thấy trống.
    # Không xác minh hoặc không liệt kê được thì báo lỗi, không trả danh sách rỗng
    def tep_trong_tam
      return [] unless @tam
      tt, l = trang_thai_tep(@tam)
      return [] if tt == :khong
      raise LoiBangChung, "Không xác minh được thư mục tạm (#{l})" unless tt == :co
      Ghi.liet_ke(@tam).map { |f| File.join(@tam, f) }
    rescue SystemCallError, IOError => e
      raise LoiBangChung, "Không liệt kê được thư mục tạm (#{e.class})"
    end

    # Tệp không do công cụ ghi sổ
    def tep_la
      so = so_tep.map { |f| chuan_path(f) }
      tep_trong_tam.reject { |f| so.include?(chuan_path(f)) }
    end

    # Dọn cả thư mục tạm. Trả về những gì còn lại, không giả định là đã sạch.
    # @don_cuoi: tình trạng sau lần dọn này; nil nghĩa là chưa biết. Chỉ kết luận sạch khi thư mục chắc chắn không còn
    def don_tam
      @don_cuoi = nil
      con = @tam ? xoa_tam(tep_trong_tam, 'cuối phiên') : []
      ds = con.empty? ? [] : @so_don.last['con_lai']
      if con.empty? && @tam
        loi = nil
        begin
          Dir.rmdir(@tam) unless trang_thai_tep(@tam)[0] == :khong
        rescue SystemCallError => e
          loi = e.class.to_s
        end
        tt, l = trang_thai_cho(@tam)
        unless tt == :khong
          con = [@tam]
          ds = [{ 'ten' => '(thư mục tạm)', 'ly_do' => tt == :co ? 'không xóa được' : 'không xác minh được trạng thái', 'loi' => l || loi }]
          ds[0]['khong_ro'] = true if tt == :khong_ro
        end
      end
      if con.empty? && @tam
        @tam_cu = @tam
        @tam = nil
        @so_tep = []
      end
      @don_cuoi = { tt: con.empty? ? DON_SACH : ds.any? { |x| x['khong_ro'] } ? DON_KHONG_RO : DON_CON, con: ds }
      con
    rescue StandardError, NotImplementedError => e
      @don_cuoi = { tt: DON_KHONG_RO, con: [], loi: "lỗi khi đang dọn: #{CuaRa.loi(e)}" }
      ["#{@tam} (#{CuaRa.loi(e)})"]
    end
  end
end
