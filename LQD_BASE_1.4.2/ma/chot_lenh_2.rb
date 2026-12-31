# encoding: UTF-8
# Kết luận có thẩm quyền của lệnh 2 (thiết kế 1.4.2, trao_doi/046 câu 2, trao_doi/048 FIX-01, FIX-02).
#
# Điểm chốt (commit) là MỘT thao tác: đổi tên bản nháp thành KET_QUA_LENH_2.json. Mọi phép kiểm làm xong TRƯỚC đó.
# Trước điểm chốt: trên đĩa không có file kết luận, nên không có gì phải hạ. Sau điểm chốt: file không bao giờ bị sửa hay ghi lại.
# Câu ở hộp thoại lấy từ việc đọc lại đĩa bằng doc, không lấy từ bộ nhớ, nên không thể khác điều người khác đọc được
module LqdBase
  class ChotLenh2
    KQ = 'KET_QUA_LENH_2.json'.freeze
    NHAP = 'KET_QUA_LENH_2_NHAP'.freeze
    THU_HOI = 'KET_QUA_LENH_2_THU_HOI.json'.freeze
    NHAT_KY = 'nhat_ky.log'.freeze
    MAU_MF = /\ASHA256SUMS_\d+\.txt\z/.freeze
    LOI = [StandardError, NotImplementedError].freeze
    NHAN_TT = { dat: 'ĐẠT', khong_dat: 'KHÔNG ĐẠT', khong_hop_le: 'KHÔNG ĐẠT, KẾT LUẬN KHÔNG HỢP LỆ', khong_ro: 'KHÔNG XÁC MINH ĐƯỢC', chua_chot: 'CHƯA CHỐT' }.freeze
    LOI_DOC = [SystemCallError, IOError].freeze
    CACH_DOC = "dat true trong file này chỉ là điều kiện cần. Chỉ là ĐẠT khi bảng SHA256 nêu ở manifest.ten khớp MỌI file đang có trong thư mục, kể cả file này, không thiếu, không thừa, trừ các file ở manifest.ngoai_le".freeze

    class << self
      # ---------- Trạng thái thư mục: một quy tắc liệt kê cho lúc lập bảng, lúc kiểm trước khi chốt và lúc đọc ----------
      # Hai file duy nhất được nằm ngoài bảng: nhật ký chung ở gốc, vì còn được ghi thêm, và chính bảng đó
      def ngoai_le(bang)
        [NHAT_KY, bang]
      end

      # Mọi file, gồm thư mục con ở mọi cấp. Không đọc được thư mục nào, hoặc gặp thứ không phải file thường, thì ném lỗi
      def danh_sach(dir, con = '')
        Dir.entries(con.empty? ? dir : File.join(dir, con), encoding: 'UTF-8').sort.reject { |x| x == '.' || x == '..' }.flat_map do |x|
          f = con.empty? ? x : File.join(con, x)
          case File.lstat(File.join(dir, f)).ftype
          when 'directory' then danh_sach(dir, f)
          when 'file' then [f]
          else raise LoiBangChung, "#{f} không phải file thường"
          end
        end
      end

      # So cả thư mục với bảng. Trả về các chỗ lệch dạng [:sai | :khong_ro, câu]. Rỗng là khớp hoàn toàn
      # nhap: đang kiểm trước khi chốt, nên file kết luận phải CHƯA có, và bản nháp này được phép có
      def lech_thu_muc(dir, bang, nhap: nil)
        return [[:sai, 'không rõ tên bảng SHA256']] unless bang.is_a?(String) && bang =~ MAU_MF
        ds = File.read(File.join(dir, bang), mode: 'rb').force_encoding('UTF-8').lines.map { |x| x.chomp.split('  ', 2) }
        l = []
        l << "#{bang} có dòng sai khuôn" unless ds.all? { |h, f| h =~ /\A[0-9a-f]{64}\z/ && !f.to_s.empty? }
        l << "#{bang} có file trùng dòng" unless ds.map(&:last).uniq.size == ds.size
        l << "#{bang} phải có đúng một dòng của #{KQ}" unless ds.count { |_, f| f == KQ } == 1
        return l.map { |x| [:sai, x] } unless l.empty?
        can = nhap ? ds.reject { |_, f| f == KQ } : ds
        la = danh_sach(dir) - ngoai_le(bang) - can.map(&:last) - [nhap]
        la.map { |f| [:sai, "#{f} không có trong #{bang}"] } + can.map { |h, f| lech_mot(dir, f, h) }.compact
      rescue *LOI_DOC => e
        [[:khong_ro, "không đọc được thư mục lượt hoặc bảng SHA256 (#{e.class})"]]
      rescue *LOI => e
        [[:sai, "không kiểm được thư mục lượt: #{CuaRa.loi(e)}"]]
      end

      def lech_mot(dir, f, sha)
        p = File.join(dir, f)
        tt, l = LqdBase.trang_thai_tep(p)
        return [:sai, "#{f} không tồn tại"] if tt == :khong
        return [:khong_ro, "#{f} không xác minh được còn hay mất (#{l})"] unless tt == :co
        [:sai, "#{f} sai SHA256"] unless Ghi.sha(p) == sha
      rescue *LOI => e
        [:khong_ro, "#{f} không đọc được để tính SHA256 (#{e.class})"]
      end

      # ---------- Cách đọc kết luận DUY NHẤT, chỉ dựa vào đĩa ----------
      # Trả về [trạng thái, lý do]:
      #   :dat           mọi điều kiện đều đủ
      #   :khong_dat     file kết luận ghi là không đạt, hoặc đã bị thu hồi
      #   :khong_hop_le  file ghi là đạt nhưng thư mục không khớp bảng, hoặc file sai khuôn
      #   :khong_ro      có lỗi đọc nên không xác minh được
      #   :chua_chot     không có file kết luận
      # Chỉ :dat là đạt
      def doc(dir)
        th, l = LqdBase.trang_thai_tep(File.join(dir, THU_HOI))
        return [:khong_dat, ["đã bị thu hồi, xem #{THU_HOI}"]] if th == :co
        return [:khong_ro, ["không xác minh được #{THU_HOI} (#{l})"]] unless th == :khong
        tt, l = LqdBase.trang_thai_tep(File.join(dir, KQ))
        return [:chua_chot, ["chưa có #{KQ}"]] if tt == :khong
        return [:khong_ro, ["không xác minh được #{KQ} (#{l})"]] unless tt == :co
        k = Ghi.doc_json(File.join(dir, KQ))
        return [:khong_hop_le, ["#{KQ} không đúng khuôn"]] unless k.is_a?(Hash) && [true, false].include?(k['dat'])
        return [:khong_dat, k['ly_do'].is_a?(Array) && !k['ly_do'].empty? ? k['ly_do'] : ["#{KQ} ghi là không đạt"]] unless k['dat']
        return [:khong_hop_le, ["#{KQ} tự mâu thuẫn: dat true, trang_thai không phải ĐẠT"]] unless k['trang_thai'] == 'ĐẠT'
        return [:khong_hop_le, ["#{KQ} không thuộc lệnh 2 của lượt này"]] unless k['lenh'] == 2 && k['luot'] == File.basename(dir)
        lech = lech_thu_muc(dir, k['manifest'].is_a?(Hash) ? k['manifest']['ten'] : nil)
        return [:dat, []] if lech.empty?
        [lech.any? { |x, _| x == :sai } ? :khong_hop_le : :khong_ro, lech.map(&:last)]
      rescue *LOI_DOC => e
        [:khong_ro, ["không đọc được #{KQ} (#{e.class})"]]
      rescue *LOI => e
        [:khong_hop_le, ["#{KQ} không đúng khuôn (#{e.class})"]]
      end

      # Lượt đã có file kết luận: từ đây chỉ được ghi thêm vào nhật ký chung
      def da_co?(dir)
        LqdBase.trang_thai_tep(File.join(dir, KQ))[0] != :khong
      end

      # Lượt lệnh 2 mang kết luận đạt: ghi thêm bất cứ file nào cũng làm mất hiệu lực, nên các lệnh khác không được ghi vào
      def phai_giu_nguyen?(dir)
        !%i[khong_dat chua_chot].include?(doc(dir)[0])
      end

      # Một dòng của bảng cổng trong báo cáo, nil nếu lượt này không phải lệnh 2.
      # Báo cáo của chính lệnh 2 được viết trước khi chốt, nên lúc đó chỉ được ghi là chưa chốt
      def dong_bao_cao(dir)
        ct = BaoCao.moi_nhat(dir, 'CHUP_THU')
        tt, ly = doc(dir)
        return nil if ct.nil? && tt == :chua_chot
        so = ct ? "#{ct['tom_tat']}. " : ''
        ly = ["báo cáo này viết trước khi chốt, xem #{KQ}"] if tt == :chua_chot
        ['Lệnh 2: năm ca và SIG-02', { dat: true, khong_dat: false, khong_hop_le: false }.fetch(tt, tt), "#{so}#{ly.join('; ')}"]
      end
    end

    attr_reader :kq, :tt

    # so: số đo và ly_do, tính từ file đã ghi. ngat: người dùng dừng hoặc bị ngắt, tức chưa hoàn thành
    def initialize(luot, so, ngat)
      @luot = luot
      @dir = luot.dir
      @kq = { 'lenh' => 2, 'luot' => luot.id, 'nguon' => BaoCao.nhan_nguon, 'phien_ban' => PHIEN_BAN, 'luc' => Time.now.strftime('%F %T %z'), 'cach_doc' => CACH_DOC }
            .merge(so).merge('ly_do' => so['ly_do'].dup, 'chua_xong' => ngat ? true : false, 'dat' => so['ly_do'].empty?)
    end

    def khong_dat(ly)
      @kq['dat'] = false
      @kq['ly_do'] << ly
    end

    # bao_cao: có viết báo cáo hay không. Không ném StandardError. Interrupt trước điểm chốt: chốt là CHƯA HOÀN THÀNH rồi ném lại.
    # Interrupt trong hoặc sau điểm chốt: đĩa quyết định; đã đổi tên xong thì kết luận giữ nguyên
    def chay(bao_cao)
      CuaRa.console('LQD BASE, lệnh 2: lập kết luận') # ghi thử lần cuối trước điểm chốt
      xet_console
      ghi_buoc('số đo CHUP_THU') { @luot.kiem('CHUP_THU', 'vai_tro' => "Số đo trước khi chốt, KHÔNG phải kết luận. Kết luận ở #{KQ}", 'dat' => @kq['dat'], 'tom_tat' => @kq['tom_tat'], 'can' => @kq['can'], 'ly_do' => @kq['ly_do'].dup) }
      ghi_buoc('báo cáo') { BaoCao.viet(@luot) } if bao_cao
      doi_chieu_ho_so
      chot
      doc_lai
      self
    rescue Exception => e # rubocop:disable Lint/RescueException
      unless self.class.da_co?(@dir)
        khong_dat("Bị ngắt khi đang chốt kết luận (#{e.class})")
        @kq['chua_xong'] = true
        chot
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
        (h['file'] || {}).values.map { |f| self.class.lech_mot(@luot.thu_muc(h['id']), f['ten'], f['sha256']) }.compact.map { |_, x| "khác hồ sơ #{h['id']}: #{x}" }
      end
      l.each { |x| khong_dat(x) }
    rescue *LOI => e
      khong_dat("Không đối chiếu được file với hồ sơ (#{e.class})")
    end

    # Console là điều kiện bắt buộc cho tới điểm chốt (048 điều kiện 30, 050 mục IV): hỏng một lần trong phiên là KHÔNG ĐẠT,
    # kể cả khi sau đó đã ghi lại được. Gọi được nhiều lần, lý do chỉ ghi một lần
    def xet_console
      l = CuaRa.bao_loi_console
      @kq['loi_console'] = l
      return if l.nil? || @da_xet_console
      @da_xet_console = true
      khong_dat(self.class.cau_console(l))
    end

    def self.cau_console(l)
      "Console không ghi được trước khi chốt (#{l['loai']}, #{l['so_lan']} lần)"
    end

    # ---------- Chốt ----------
    # Đợt đầu chốt đúng kết quả đo. Hỏng ở đâu trước điểm chốt thì trên đĩa vẫn chưa có kết luận, nên chỉ cần đổi kết quả trong
    # bộ nhớ thành KHÔNG ĐẠT rồi chốt đợt mới, bảng mới. Bảng vẫn không ghi được thì chốt KHÔNG ĐẠT không kèm bảng.
    # Cả ba đợt đều hỏng: không có file kết luận, tức CHƯA CHỐT
    def chot
      [true, true, false].each do |co_bang|
        return if self.class.da_co?(@dir) # đã chốt, hoặc có file không do lần này tạo: để nguyên
        xet_console
        return if mot_dot(co_bang)
      end
    end

    def mot_dot(co_bang)
      @buoc = 'chuẩn bị'
      bang = co_bang ? @luot.ten_moi('', 'SHA256SUMS', '.txt') : nil
      @kq['manifest'] = bang ? { 'ten' => bang, 'trang_thai' => 'HỢP LỆ', 'ngoai_le' => self.class.ngoai_le(bang) } : { 'ten' => nil, 'trang_thai' => 'KHÔNG CÓ, vì không ghi được bảng SHA256' }
      nd = noi_dung
      ghi_bang(bang, nd) if bang
      @buoc = "ghi bản nháp của #{KQ}"
      nhap = @luot.ten_moi('', NHAP, '.txt')
      ghi_dung(nhap, nd)
      if bang
        @buoc = 'xác minh trước khi chốt'
        l = self.class.lech_thu_muc(@dir, bang, nhap: nhap)
        raise LoiBangChung, l.first(5).map(&:last).join('; ') unless l.empty?
      end
      @buoc = 'xét Console ngay trước khi chốt'
      raise LoiBangChung, self.class.cau_console(CuaRa.bao_loi_console) if @kq['dat'] && CuaRa.bao_loi_console
      @buoc = "đổi tên bản nháp thành #{KQ}"
      doi_ten(nhap, nd)
      true
    rescue *LOI => e
      khong_dat("KHÔNG CHỐT ĐƯỢC, bước #{@buoc} (#{CuaRa.loi(e)})")
      false
    end

    # ĐIỂM CHỐT. Windows có thể giữ file vừa ghi trong chốc lát nên thử lại vài lần. Lệnh báo lỗi thì hỏi đĩa: file đã đúng từng
    # byte là đã chốt
    def doi_ten(nhap, nd)
      4.times do |i|
        sleep(0.1 * i) if i > 0
        raise Errno::EEXIST, KQ if self.class.da_co?(@dir) # File.rename có thể đè file có sẵn
        begin
          return File.rename(File.join(@dir, nhap), File.join(@dir, KQ))
        rescue SystemCallError
          return if dung_tren_dia?(KQ, nd)
          raise if i == 3
        end
      end
    end

    # trang_thai và dat ở cuối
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

    # nd: nội dung kết luận sắp chốt. Mã của nó vào bảng trước khi file xuất hiện
    def ghi_bang(bang, nd)
      @buoc = "lập #{bang}"
      dong = (self.class.danh_sach(@dir) - self.class.ngoai_le(bang)).map { |f| [f, Ghi.sha(File.join(@dir, f))] } << [KQ, Digest::SHA256.hexdigest(nd)]
      @buoc = "ghi #{bang}"
      ghi_dung(bang, dong.sort.map { |f, h| "#{h}  #{f}\n" }.join)
    end

    # ---------- Sau điểm chốt ----------
    # Đọc lại bằng đúng cách người khác sẽ đọc. Lỗi đọc nhất thời thì hỏi lại.
    # File ghi là đạt mà đọc lại không ra đạt: ghi file thu hồi, để về sau dù thư mục có trở lại như cũ cũng không đọc thành đạt
    def doc_lai
      3.times do |i|
        sleep(0.1 * i) if i > 0
        @tt, @ly = self.class.doc(@dir)
        break if %i[dat khong_dat chua_chot].include?(@tt)
      end
      return if @tt != :khong_hop_le && @tt != :khong_ro
      ly = @ly
      begin
        Ghi.json(File.join(@dir, THU_HOI), 'lenh' => 2, 'luot' => @luot.id, 'luc' => Time.now.strftime('%F %T %z'), 'thu_hoi' => KQ, 'ly_do' => ly)
      rescue *LOI => e
        ly += ["không ghi được #{THU_HOI} (#{e.class})"]
      end
      @tt, l = self.class.doc(@dir)
      @ly = (ly + l).uniq
    end

    def trang_thai
      @tt == :khong_dat && @kq['chua_xong'] ? 'KHÔNG ĐẠT (CHƯA HOÀN THÀNH)' : NHAN_TT[@tt]
    end

    # Câu cho hộp thoại: trạng thái là điều vừa đọc được từ đĩa
    def cau
      return "LỆNH 2: ĐẠT. #{@kq['tom_tat']}.\nĐã đọc lại và xác minh #{KQ}." if @tt == :dat
      them = { chua_chot: "\nTrên đĩa KHÔNG có kết luận nào. Không được coi là đạt.", khong_ro: "\nCó lỗi đọc nên chưa biết kết luận. Không được coi là đạt cho tới khi đọc lại hợp lệ." }[@tt]
      "LỆNH 2: #{trang_thai}. #{@kq['tom_tat']}.#{them}\n#{(@kq['ly_do'] + @ly).uniq.map { |x| "- #{CuaRa.chu(x)}" }.join("\n")}"
    end
  end
end
