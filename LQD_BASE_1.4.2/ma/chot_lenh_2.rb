# encoding: UTF-8
# Kết luận có thẩm quyền của lệnh 2 (thiết kế 1.4.2, trao_doi/044 câu 2, trao_doi/046 câu 2).
# Trình tự: số đo CHUP_THU, báo cáo, bảng SHA256 (có sẵn mã của kết luận), rồi KET_QUA_LENH_2.json SAU CÙNG, rồi đọc lại
# tất cả từ đĩa. Bước nào lỗi thì kết luận là KHÔNG ĐẠT. Không có KET_QUA_LENH_2.json nghĩa là chưa chốt, không phải đạt
module LqdBase
  class ChotLenh2
    KQ = 'KET_QUA_LENH_2.json'.freeze
    DO_DANG = 'KET_QUA_LENH_2_DO_DANG.txt'.freeze
    MAU_MF = /\ASHA256SUMS_\d+\.txt\z/.freeze
    KHONG_DUNG = "không dùng #{KQ} trong thư mục này, nếu có".freeze
    LOI = [StandardError, NotImplementedError].freeze

    class << self
      # File không nằm trong bảng SHA256: nhật ký chung còn được ghi thêm về sau, và chính các bảng SHA256
      def ngoai_bang?(f)
        f == 'nhat_ky.log' || f.start_with?('SHA256SUMS')
      end

      # Cách đọc kết luận DUY NHẤT, chỉ dựa vào file trên đĩa. Trả về [:dat | :khong_dat | :chua_chot, lý do]
      # ĐẠT khi và chỉ khi: file đọc được, là lệnh 2 của đúng lượt này, dat true, có tên bảng SHA256, bảng có đúng một dòng
      # cho file kết luận, và mọi file trong bảng còn đủ, đúng SHA256
      def doc(dir)
        tt, l = LqdBase.trang_thai_tep(File.join(dir, KQ))
        return [:chua_chot, ["chưa có #{KQ}"]] if tt == :khong
        return [:khong_dat, ["không xác minh được #{KQ} (#{l})"]] unless tt == :co
        k = Ghi.doc_json(File.join(dir, KQ))
        return [:khong_dat, ["#{KQ} không đúng khuôn"]] unless k.is_a?(Hash)
        return [:khong_dat, k['ly_do'].is_a?(Array) && !k['ly_do'].empty? ? k['ly_do'] : ["#{KQ} không ghi là đạt"]] unless k['dat'] == true && k['trang_thai'] == 'ĐẠT'
        return [:khong_dat, ["#{KQ} không thuộc lệnh 2 của lượt này"]] unless k['lenh'] == 2 && k['luot'] == File.basename(dir)
        ly = lech_bang(dir, (k['manifest'] || {})['ten'])
        ly.empty? ? [:dat, []] : [:khong_dat, ly]
      rescue *LOI => e
        [:khong_dat, ["không đọc được #{KQ} hoặc bảng SHA256 (#{e.class})"]]
      end

      # Đối chiếu bảng SHA256 với đĩa. bo: file chưa ghi nên chưa đối chiếu
      def lech_bang(dir, ten, bo: nil)
        return ['không rõ tên bảng SHA256'] unless ten =~ MAU_MF
        ds = File.read(File.join(dir, ten), mode: 'rb').force_encoding('UTF-8').lines.map { |x| x.chomp.split('  ', 2) }
        l = []
        l << "#{ten} có dòng sai khuôn" unless ds.all? { |h, f| h =~ /\A[0-9a-f]{64}\z/ && !f.to_s.empty? }
        l << "#{ten} có file trùng dòng" unless ds.map(&:last).uniq.size == ds.size
        l << "#{ten} phải có đúng một dòng của #{KQ}" unless ds.count { |_, f| f == KQ } == 1
        return l unless l.empty?
        ds.reject { |_, f| f == bo }.map { |h, f| lech_mot(dir, f, h) }.compact
      end

      def lech_mot(dir, f, sha)
        p = File.join(dir, f)
        tt, l = LqdBase.trang_thai_tep(p)
        return "#{f} không tồn tại" if tt == :khong
        return "#{f} không xác minh được còn hay mất (#{l})" unless tt == :co
        "#{f} sai SHA256" unless Ghi.sha(p) == sha
      rescue *LOI => e
        "#{f} không đọc được để tính SHA256 (#{e.class})"
      end

      # Một dòng của bảng cổng trong báo cáo, nil nếu lượt này không phải lệnh 2.
      # Báo cáo của chính lệnh 2 được viết trước khi chốt, nên lúc đó chỉ được ghi là chưa chốt
      def dong_bao_cao(dir)
        ct = BaoCao.moi_nhat(dir, 'CHUP_THU')
        tt, ly = doc(dir)
        return nil if ct.nil? && tt == :chua_chot
        so = ct ? "#{ct['tom_tat']}. " : ''
        ly = ["báo cáo này viết trước khi chốt, xem #{KQ}"] if tt == :chua_chot
        ['Lệnh 2: năm ca và SIG-02', { dat: true, khong_dat: false }.fetch(tt, tt), "#{so}#{ly.join('; ')}"]
      end
    end

    attr_reader :kq

    # so: số đo và ly_do, tính từ file đã ghi. ngat: người dùng dừng hoặc bị ngắt, tức chưa hoàn thành
    def initialize(luot, so, ngat)
      @luot = luot
      @dir = luot.dir
      @kq = { 'lenh' => 2, 'luot' => luot.id, 'nguon' => BaoCao.nhan_nguon, 'phien_ban' => PHIEN_BAN, 'luc' => Time.now.strftime('%F %T %z') }
            .merge(so).merge('ly_do' => so['ly_do'].dup, 'chua_xong' => ngat ? true : false, 'dat' => so['ly_do'].empty?)
      @xong = false
      @cua_nguoi_khac = false
    end

    def khong_dat(ly)
      @kq['dat'] = false
      @kq['ly_do'] << ly
    end

    # bao_cao: có viết báo cáo hay không. Không ném StandardError. Interrupt thì hạ kết luận rồi ném lại
    def chay(bao_cao)
      ghi_buoc('số đo CHUP_THU') { @luot.kiem('CHUP_THU', 'vai_tro' => "Số đo trước khi chốt, KHÔNG phải kết luận. Kết luận ở #{KQ}", 'dat' => @kq['dat'], 'tom_tat' => @kq['tom_tat'], 'can' => @kq['can'], 'ly_do' => @kq['ly_do'].dup) }
      ghi_buoc('báo cáo') { BaoCao.viet(@luot) } if bao_cao
      doi_chieu_ho_so
      @kq['loi_console'] = CuaRa.bao_loi_console
      chot
      @xong = true
      self
    rescue Exception => e # rubocop:disable Lint/RescueException
      unless @xong
        khong_dat("Bị ngắt khi đang chốt kết luận (#{e.class})")
        @kq['chua_xong'] = true
        ghi_lai
      end
      raise
    end

    def ghi_buoc(ten)
      yield
    rescue *LOI => e
      khong_dat("KHÔNG GHI ĐƯỢC #{ten} (#{e.class})")
    end

    # File của năm ca phải đúng như lúc hồ sơ ghi lại, trước khi được đưa vào bảng SHA256
    def doi_chieu_ho_so
      ids = @kq['can']
      l = @luot.ho_so.select { |h| ids.include?(h['id']) }.flat_map do |h|
        (h['file'] || {}).values.map { |f| self.class.lech_mot(@luot.thu_muc(h['id']), f['ten'], f['sha256']) }.compact.map { |x| "khác hồ sơ #{h['id']}: #{x}" }
      end
      l.each { |x| khong_dat(x) }
    rescue *LOI => e
      khong_dat("Không đối chiếu được file với hồ sơ (#{e.class})")
    end

    def chot
      @mf = @luot.ten_moi('', 'SHA256SUMS', '.txt')
      @kq['manifest'] = { 'ten' => @mf, 'trang_thai' => 'HỢP LỆ', 'khong_gom' => ['nhat_ky.log', 'các bảng SHA256SUMS'] }
      nd = noi_dung
      begin
        ghi_bang(nd)
      rescue *LOI => e
        khong_dat("KHÔNG GHI ĐƯỢC HOẶC KHÔNG XÁC MINH ĐƯỢC #{@mf} (#{CuaRa.loi(e)})")
        @kq['manifest']['trang_thai'] = 'KHÔNG HỢP LỆ. Nếu có file này thì không dùng'
        nd = noi_dung
      end
      begin
        ghi_dung(KQ, nd)
      rescue *LOI => e
        unless dung_tren_dia?(KQ, nd) # báo lỗi nhưng file đã đủ và đúng từng byte thì đi tiếp
          @cua_nguoi_khac = e.is_a?(Errno::EEXIST) # file đó không phải do lần chốt này tạo, nên để nguyên
          return hong_ket_luan("KHÔNG GHI ĐƯỢC #{KQ} (#{e.class})")
        end
      end
      xac_minh if @kq['dat']
    end

    # trang_thai và dat ở cuối: file ghi dở không bao giờ có dat true ở cấp ngoài cùng
    def noi_dung
      tt = @kq['dat'] ? 'ĐẠT' : @kq['chua_xong'] ? 'CHƯA HOÀN THÀNH' : 'KHÔNG ĐẠT'
      @kq['trang_thai'] = tt
      CuaRa.chu_json(@kq.reject { |k, _| %w[trang_thai dat].include?(k) }.merge('trang_thai' => tt, 'dat' => @kq['dat'] ? true : false))
    end

    def ghi_dung(ten, nd)
      CuaRa.file_moi(File.join(@dir, ten), nd, da_che: true)
      raise IOError, "Đọc lại #{ten} khác nội dung đã ghi" unless dung_tren_dia?(ten, nd)
    end

    def dung_tren_dia?(ten, nd)
      File.binread(File.join(@dir, ten)) == nd.b
    rescue StandardError
      false
    end

    def can_co
      Ghi.liet_ke(@dir).reject { |f| self.class.ngoai_bang?(f) }
    end

    # nd: nội dung KET_QUA_LENH_2.json sắp ghi. Mã của nó vào bảng trước khi file xuất hiện
    def ghi_bang(nd)
      ds = can_co
      raise LoiBangChung, "Đã có #{KQ} trước khi chốt" if ds.include?(KQ)
      dong = ds.map { |f| [f, Ghi.sha(File.join(@dir, f))] } << [KQ, Digest::SHA256.hexdigest(nd)]
      ghi_dung(@mf, dong.sort.map { |f, h| "#{h}  #{f}\n" }.join)
      l = self.class.lech_bang(@dir, @mf, bo: KQ)
      raise LoiBangChung, l.first(5).join('; ') unless l.empty?
    end

    # Đọc lại từ đĩa bằng đúng cách mà người khác sẽ đọc, và không được có file nào ngoài bảng
    def xac_minh
      tt, ly = self.class.doc(@dir)
      ly += ngoai_bang if tt == :dat
      hong_ket_luan("Đọc lại xác minh không đạt: #{ly.first(5).join('; ')}") unless tt == :dat && ly.empty?
    end

    def ngoai_bang
      co = File.read(File.join(@dir, @mf), mode: 'rb').force_encoding('UTF-8').lines.map { |x| x.chomp.split('  ', 2)[1] }
      (can_co - co).map { |f| "#{f} không có trong #{@mf}" }
    rescue *LOI => e
      ["không liệt kê lại được thư mục (#{e.class})"]
    end

    def hong_ket_luan(ly)
      khong_dat(ly)
      ghi_lai
    end

    # File kết luận đã ghi mà không dùng được thì đổi tên, giữ nguyên nội dung, rồi thử ghi lại một lần với dat false
    def ghi_lai
      return @kq['ly_do'] << KHONG_DUNG if @cua_nguoi_khac
      @kq['manifest'] = (@kq['manifest'] || {}).merge('trang_thai' => "KHÔNG KHỚP #{KQ}, không dùng")
      cu, moi = File.join(@dir, KQ), File.join(@dir, DO_DANG)
      unless LqdBase.trang_thai_tep(cu)[0] == :khong
        raise LoiBangChung, "Đã có #{DO_DANG}" unless LqdBase.trang_thai_tep(moi)[0] == :khong
        File.rename(cu, moi)
      end
      ghi_dung(KQ, noi_dung)
    rescue *LOI
      @kq['ly_do'] << KHONG_DUNG
    end

    # Câu cho hộp thoại, lấy từ cùng dữ liệu đã ghi
    def cau
      return "LỆNH 2: ĐẠT. #{@kq['tom_tat']}.\nĐã đọc lại và xác minh #{KQ}." if @kq['dat']
      "LỆNH 2: KHÔNG ĐẠT#{' (CHƯA HOÀN THÀNH)' if @kq['chua_xong']}. #{@kq['tom_tat']}.\n#{@kq['ly_do'].map { |x| "- #{CuaRa.chu(x)}" }.join("\n")}"
    end
  end
end
