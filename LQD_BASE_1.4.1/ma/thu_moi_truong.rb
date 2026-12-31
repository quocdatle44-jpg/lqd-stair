# encoding: UTF-8
# Lệnh 1: đo cách gọi API liền nhau trên chính SketchUp đang chạy, theo BANG_80_LAN_LENH_1.md.
# Mọi lệnh trong một nhịp gọi liền nhau, không trả quyền cho SketchUp. Sai một cột ở một lần là DỪNG, không làm lần sau.
# Kết quả QUYẾT ĐỊNH có được chụp hay không, và chỉ có giá trị trong lần mở SketchUp này.
module LqdBase
  class ThuMoiTruong
    LAN = 20
    MOI_NHIP = 5
    DY_DAU = 10
    TONG_API = 252
    CACH = { 'tao_moi' => 'Tạo model mới', 'mo_khac' => 'Mở file khác', 'mo_lai' => 'Mở lại đúng file cũ', 'mo_ban_sao' => 'Mở bản sao cùng nội dung' }.freeze
    MA = { 'tao_moi' => 'TM', 'mo_khac' => 'MK', 'mo_lai' => 'ML', 'mo_ban_sao' => 'BS' }.freeze

    attr_reader :kq, :dir

    def initialize(dir)
      @dir = dir
      @am = []
      @do = CACH.keys.map { |k| [k, []] }.to_h
      @ck = {}
      @sha = {}
      @chu_trinh = nil
      @kq = nil
    end

    # Mỗi phần tử là một nhịp kín
    def viec
      v = [-> { chuan_bi }]
      DY_DAU.times { v << -> { dung_yen } }
      CACH.each_key do |k|
        (LAN / MOI_NHIP).times { v << -> { MOI_NHIP.times { mot_lan(k) } } }
        2.times { v << -> { dung_yen } } # nhịp nghỉ để lộ sự kiện đến trễ
      end
      v << -> { chu_trinh_day_du }
      v
    end

    def ghi(id, data)
      Ghi.json(File.join(@dir, "#{id}.json"), { 'id' => id, 'nguon' => BaoCao.nhan_nguon, 'luc' => Time.now.strftime('%F %T %z') }.merge(data))
    end

    # Một nhịp để yên: kiểm ở đầu và cuối
    def dung_yen
      id = format('MT-DY-%02d', @am.size / 2 + 1)
      l = 2.times.map { LqdBase.lech_nghi }
      l.each { |x| @am << x.empty? }
      ghi(id, 'dat' => l.all?(&:empty?), 'so_lan_kiem' => 2, 'lech' => l)
      raise LoiSoHuu, "#{id}: để yên mà báo model nghỉ đã đổi (#{l.flatten.uniq.join('; ')})" unless l.all?(&:empty?)
      nil
    end

    # CB-1 đến CB-6
    def chuan_bi
      b = LqdBase
      @p, @q, @x = %w[thu_p thu_q thu_khac].map { |t| File.join(b.tam, "#{t}.skp") }
      b.giu_tep = [@p, @q, @x]
      b.nhan_tu_trong!
      b.don_template
      buoc = []
      b.luu_ban_sao(Sketchup.active_model, @p)
      buoc << ['CB-2', b.lan_luu[:delta]]
      nhan(@p, b.lan_luu)
      b.ve_nhap!(b.lan_luu[:b])
      b.trong_luc_sua { Sketchup.active_model.entities.add_line(Geom::Point3d.new(0, 0, 0), Geom::Point3d.new(10, 0, 0)) }
      es = Sketchup.active_model.entities.to_a
      raise LoiBangChung, 'CB-3: phải có đúng một cạnh' unless es.size == 1 && es[0].is_a?(Sketchup::Edge)
      b.luu_ban_sao(Sketchup.active_model, @x)
      buoc << ['CB-4', b.lan_luu[:delta]]
      nhan(@x, b.lan_luu)
      b.dong_model
      b.dang_ky(@q)
      FileUtils.cp(@p, @q)
      @sha[@q] = Ghi.sha(@q)
      @ck[@q] = @ck[@p]
      raise LoiBangChung, 'CB-6: Q khác P' unless @sha[@q] == @sha[@p]
      kiem_tep!
      con = (b.tep_trong_tam - [@p, @q, @x]).map { |f| File.basename(f) }
      raise LoiBangChung, "CB-6: còn tệp nháp: #{con.join(', ')}" unless con.empty?
      ghi('MT-CB', 'dat' => true, 'delta' => buoc.to_h, 'q_trung_p' => true)
    end

    def nhan(path, luu)
      @sha[path] = luu[:sha]
      @ck[path] = luu[:chu_ky]
    end

    # nil: tệp còn nguyên. Mất, đổi nội dung, không đọc được, không xác minh được là bốn lỗi khác nhau
    def loi_tep(f, sha)
      ten = File.basename(f)
      tt, l = LqdBase.trang_thai_tep(f)
      return "#{ten} không tồn tại" if tt == :khong
      return "#{ten} không xác minh được còn hay mất (#{l})" unless tt == :co
      Ghi.sha(f) == sha ? nil : "#{ten} còn nhưng SHA256 đã đổi"
    rescue SystemCallError, IOError => e
      # mất đúng lúc đang đọc thì vẫn là mất
      e.is_a?(Errno::ENOENT) ? "#{ten} không tồn tại" : "#{ten} không đọc được để tính SHA256 (#{e.class})"
    end

    # P, Q, X còn nguyên, không sinh .skb, không có tệp lạ
    def kiem_tep!
      l = @sha.map { |f, h| loi_tep(f, h) }.compact
      begin
        la = LqdBase.tep_la
        l << "tệp lạ trong thư mục tạm: #{la.map { |f| File.basename(f) }.join(', ')}" unless la.empty?
      rescue LoiBangChung => e
        l << CuaRa.chu_loi(e) # vẫn phải nêu đủ các tệp ở trên
      end
      raise LoiBangChung, l.join('; ') unless l.empty?
    end

    # Mở một file thử rồi nhận làm model của công cụ. Trả về kết quả API
    def mo(path, de: false)
      b = LqdBase
      m = b.mo_tho(path, de: de)
      k = b.api_cuoi
      b.nhan_thu(m, path)
      r1, r2 = ChuKy.doc(m), ChuKy.doc(m)
      raise LoiKhongOnDinh, "KHÔNG ỔN ĐỊNH: hai lần đọc #{File.basename(path)} khác nhau" unless ChupTrangThai.so(r1, r2).empty?
      raise LoiBangChung, "#{File.basename(path)}: modified? là true ngay khi mở" if m.modified?
      lech = ChuKy.so(@ck[path], r2)
      raise LoiBangChung, "#{File.basename(path)}: nội dung khác lúc tạo ở #{lech.size} chỗ" unless lech.empty?
      k
    end

    # Một dòng của bảng 80 lần. Lỗi ở đâu cũng ghi được dòng này, rồi dừng
    def mot_lan(cach)
      b = LqdBase
      r = { 'cach' => CACH[cach], 'dat' => false }
      @do[cach] << r
      id = format('MT-%s-%02d', MA[cach], @do[cach].size)
      r['id'] = id
      so0 = NhatKyApi.so
      begin
        mo(@p)
        truoc = Moc.new(Sketchup.active_model)
        oid = Sketchup.active_model.object_id # chỉ để chẩn đoán
        k = nil
        cho = ['tạo mới', '']
        case cach
        when 'tao_moi'
          b.dong_model
          k = b.api_cuoi
        when 'mo_khac', 'mo_ban_sao'
          cho = ['mở file', cach == 'mo_khac' ? @x : @q]
          k = mo(cho[1], de: true)
        when 'mo_lai'
          cho = ['mở file', @p]
          b.dong_model
          k = mo(@p)
        end
        m = Sketchup.active_model
        r['object_id_doi'] = m.object_id != oid
        r['moc_doi'] = Moc::LOAI.keys.map { |x| [x, !truoc.cung?(x, m)] }.to_h
        r['path_dung'] = b.chuan_path(m.path) == b.chuan_path(cho[1])
        b.dong_model if b.dang_giu?
        r['sau_cung_trong'] = ModelDau.ly_do(Sketchup.active_model).empty?
        kiem_tep!
        r['dat'] = r['moc_doi'].values == [true, true, true] && r['path_dung'] && r['sau_cung_trong']
        raise LoiBangChung, "#{id}: không đạt đủ các cột" unless r['dat']
      rescue StandardError, NotImplementedError => e
        r['loi'] = CuaRa.loi(e)
        raise
      ensure
        k ||= b.api_cuoi
        if k
          t = (k.su_kien || [])
          r.merge!('tra_ve' => b.gon_tra_ve(k.tra_ve), 'lenh_do' => k.lenh, 'moc_cu_con_khop' => k.moc_con, 'su_kien' => t.map { |s| { 'loai' => s[:loai], 'path' => b.duong_ngan(s[:goc]) } })
          r['su_kien_dung'] = b.loi_su_kien(k, *cho).empty? if cho
          r['giay'] = k.giay
        end
        r['so_nhat_ky'] = [so0 + 1, NhatKyApi.so]
        r['sha256_file_thu'] = @sha.map { |f, h| [File.basename(f), h] }.to_h
        ghi(id, r) unless NhatKyApi.hong && File.exist?(File.join(@dir, "#{id}.json"))
      end
      r
    end

    # CT-1 đến CT-9: trọn chu trình của một ca có _truoc, trên một hình thử nhỏ
    def chu_trinh_day_du
      b = LqdBase
      tt = { ca: { id: 'MT-CT', truoc: true }, dir: @dir, luu: {}, sha: {}, file: {}, mo_lai: {} }
      @chu_trinh = { 'dat' => false }
      b.lay_ban_chep
      b.nhan_tu_trong!
      b.don_template
      m = Sketchup.active_model
      b.trong_luc_sua do
        g = m.entities.add_group
        g.name = 'LQD_Stair'
        2.times { |i| c = g.entities.add_group; c.name = "Bậc #{i + 1}"; c.entities.add_line(Geom::Point3d.new(0, i, 0), Geom::Point3d.new(5, i, 0)) }
      end
      { 'skp_truoc' => 'ct_truoc', 'skp' => 'ct_cuoi' }.each do |k, ten|
        if k == 'skp'
          b.ve_nhap!(tt[:luu]['skp_truoc'][:b])
          b.trong_luc_sua { m.entities.grep(Sketchup::Group)[0].entities.add_line(Geom::Point3d.new(0, 9, 0), Geom::Point3d.new(5, 9, 0)) }
          b.kiem_sau_sua!(tt[:luu]['skp_truoc'][:b], true)
        end
        b.luu_ca(tt, m, k, b.ten_tam(ten))
        tt[:file][k.sub('skp', 'chu_ky')] = Ghi.chu_ky(File.join(@dir, "MT-CT_#{ten}_chu_ky.json"), tt[:luu][k][:chu_ky])
      end
      b.dong_model
      b.doc_lai(nil, tt)
      b.giu_tep = []
      con = b.xoa_tam(b.tep_trong_tam, 'CT-9')
      raise LoiBangChung, "CT-9: chưa dọn sạch thư mục tạm: #{con.map { |f| File.basename(f) }.join(', ')}" unless con.empty?
      @chu_trinh['dat'] = true
    ensure
      if tt && @chu_trinh
        s = tt[:luu]
        @chu_trinh.merge!('delta' => s.map { |k, x| [k, x[:delta]] }.to_h, 'mo_lai' => tt[:mo_lai], 'ban_chep' => LqdBase.lay_ban_chep)
        @chu_trinh['gsu_giua_hai_lan_luu'] = Gsu.giong?(s['skp_truoc'][:gsu], s['skp'][:gsu]) ? 'giống' : 'khác' if s['skp'] && s['skp_truoc']
        ghi('MT-CT', @chu_trinh)
      end
    end

    DUNG = 'Người dùng dừng giữa chừng'.freeze

    # loi: lỗi làm đứt hàng đợi, nếu có. dung: lý do dừng, nếu người dùng dừng
    def ket_luan(loi = nil, dung = nil)
      ngat = loi && LqdBase.loai_loi(loi) == 'L5'
      tong = @do.values.map(&:size).sum
      dat = @do.values.flatten.count { |r| r['dat'] }
      am = @am.count(true)
      ly = []
      ly << (ngat ? "Bị ngắt: #{CuaRa.loi(loi)}" : "Bị đứt: #{CuaRa.chu_loi(loi)}") if loi
      ly << dung if dung
      ly << "Thay model đạt #{dat}/#{LAN * CACH.size}" unless dat == LAN * CACH.size && tong == dat
      ly << "Để yên đạt #{am}/36" unless am == 36 && @am.size == 36
      ly << 'Chu trình đầy đủ chưa đạt' unless @chu_trinh && @chu_trinh['dat']
      nk = File.exist?(NhatKyApi.file.to_s) ? NhatKyApi.kiem([NhatKyApi.file], ly.empty? ? TONG_API : nil) : ['không có nhật ký API']
      ly.concat(nk.map { |x| "Nhật ký API: #{x}" })
      @kq = { 'dat' => ly.empty?, 'ly_do' => ly, 'chua_xong' => ngat || dung ? true : false, 'loai_loi' => loi && LqdBase.loai_loi(loi),
              'da_lam' => { 'thay_model' => tong, 'de_yen' => @am.size, 'lenh_api' => NhatKyApi.so }, 'nguon' => BaoCao.nhan_nguon, 'luc' => Time.now.strftime('%F %T %z'),
              'luu_y' => 'Chỉ phản ánh các lần vừa đo, không chứng minh API luôn đúng. Chỉ có giá trị trong lần mở SketchUp này, với LQD_Stair là extension duy nhất',
              'thu_muc' => File.basename(@dir), 'so_lenh_api' => NhatKyApi.so, 'so_file_rb_roi_o_plugins' => MoiTruong.so_file_roi,
              'doi_chung_am' => { 'so_lan_kiem' => @am.size, 'bao_sai' => @am.count(false) },
              'doi_chung_duong' => @do.map do |k, ds|
                [k, { 'ten' => CACH[k], 'so_lan' => ds.size, 'dat' => ds.count { |r| r['dat'] }, 'su_kien_dung' => ds.count { |r| r['su_kien_dung'] },
                      'moc_doi_dung' => Moc::LOAI.keys.map { |x| [x, ds.count { |r| (r['moc_doi'] || {})[x] }] }.to_h, 'object_id_doi' => ds.count { |r| r['object_id_doi'] } }]
              end.to_h,
              'chu_trinh_day_du' => @chu_trinh && @chu_trinh['dat'], 'chi_tiet' => @do.values.flatten.map { |r| r.reject { |k, _| k == 'sha256_file_thu' } } }
      @kq['tom_tat'] = "#{dat}/80 lần thay model, #{am}/36 lần để yên, chu trình đầy đủ #{BaoCao.giai_doan(@kq['chu_trinh_day_du'])}, #{NhatKyApi.so} lệnh API"
      @kq
    end

    # Bằng chứng dọn dẹp, mỗi lần chạy một file. Không ghi được thì không đạt
    def ghi_don(sot)
      d = LqdBase.ket_qua_don(sot)
      Ghi.json(File.join(@dir, 'DON_DEP.json'), d)
      d.merge('bang_chung' => 'DON_DEP.json')
    rescue StandardError, NotImplementedError => e
      (d || { 'trang_thai' => LqdBase::DON_KHONG_RO, 'file_con_lai' => [], 'loi' => [CuaRa.loi(e)] })
        .merge('dat' => false, 'bang_chung' => nil, 'loi_ghi' => "KHÔNG GHI ĐƯỢC bằng chứng dọn dẹp DON_DEP.json (#{e.class})")
    end

    def cau_don(d)
      [LqdBase.cau_don(d), d['loi_ghi']].compact.join("\n")
    end

    # Sau khi đã dọn dẹp: ghi DON_DEP.json, gộp vào kết luận, rồi chốt. File, kết luận và hộp thoại
    # lấy từ cùng một dữ liệu. Không ném lỗi: hộp thoại phải luôn hiện được
    def ket_thuc(loi, sot, dung = nil)
      begin
        ket_luan(loi, dung)
      rescue StandardError, NotImplementedError => e
        @kq = { 'dat' => false, 'ly_do' => [loi && "Bị đứt: #{CuaRa.chu_loi(loi)}", dung, "Không lập được kết luận: #{CuaRa.loi(e)}"].compact, 'nguon' => BaoCao.nhan_nguon, 'thu_muc' => File.basename(@dir) }
      end
      d = ghi_don(sot)
      @kq['don_dep'] = d.reject { |k, _| %w[ket_qua_xoa nguon ghi_chu thoi_diem].include?(k) }
      @kq['cau_don'] = cau_don(d)
      khong_dat(d['bang_chung'] ? 'Chưa dọn sạch' : 'Thiếu bằng chứng dọn dẹp') unless d['dat']
      @kq['loi_console'] = CuaRa.bao_loi_console
      chot
      @kq
    end

    def khong_dat(ly)
      @kq['dat'] = false
      @kq['ly_do'] << ly
    end

    KQ = 'KET_QUA.json'.freeze
    MF = 'SHA256SUMS.txt'.freeze
    KHONG_DUNG = "không dùng #{KQ} trong thư mục này, nếu có".freeze

    # Trình tự ghi (thiết kế 1.4.1, mục 7). KET_QUA.json là kết luận có thẩm quyền và là file ghi SAU CÙNG: có đủ file này
    # mới là đã chốt. Nội dung của nó tạo xong trong bộ nhớ để tính SHA256, đưa vào manifest, rồi mới ghi manifest và file.
    # Manifest lỗi thì lúc đó chưa có KET_QUA.json nào trên đĩa, nên không thể có file báo đạt
    def chot
      @kq['manifest'] = { 'ten' => MF, 'trang_thai' => 'HỢP LỆ' }
      nd = noi_dung
      begin
        ghi_manifest(nd)
      rescue StandardError, NotImplementedError => e
        khong_dat("KHÔNG GHI ĐƯỢC #{MF} (#{e.class})")
        @kq['manifest']['trang_thai'] = 'KHÔNG GHI ĐƯỢC. Nếu có file này thì không dùng'
        nd = noi_dung
      end
      begin
        ghi_dung(KQ, nd)
      rescue StandardError, NotImplementedError => e
        return if dung_tren_dia?(KQ, nd) # báo lỗi nhưng file đã đủ và đúng từng byte: đã chốt
        khong_dat("KHÔNG GHI ĐƯỢC #{KQ} (#{e.class})")
        @kq['manifest']['trang_thai'] = "KHÔNG KHỚP #{KQ}, vì lần ghi đầu bị lỗi"
        # EEXIST: file đó không phải do lần chốt này tạo, nên để nguyên
        e.is_a?(Errno::EEXIST) ? @kq['ly_do'] << KHONG_DUNG : ghi_lai_khong_dat
      end
    end

    # trang_thai và dat ở cuối: file ghi dở không bao giờ có dat true ở cấp ngoài cùng
    def noi_dung
      tt = @kq['dat'] ? 'ĐẠT' : @kq['chua_xong'] ? 'CHƯA HOÀN THÀNH' : 'KHÔNG ĐẠT'
      @kq['trang_thai'] = tt
      CuaRa.chu_json(@kq.reject { |k, _| %w[trang_thai dat].include?(k) }.merge('trang_thai' => tt, 'dat' => @kq['dat'] ? true : false))
    end

    # Không ghi đè. Ghi xong đọc lại, so từng byte
    def ghi_dung(ten, nd)
      CuaRa.file_moi(File.join(@dir, ten), nd, da_che: true)
      raise IOError, "Đọc lại #{ten} khác nội dung đã ghi" unless dung_tren_dia?(ten, nd)
    end

    def dung_tren_dia?(ten, nd)
      File.binread(File.join(@dir, ten)) == nd.b
    rescue StandardError
      false
    end

    # nd: nội dung KET_QUA.json sắp ghi
    def ghi_manifest(nd)
      ds = Ghi.liet_ke(@dir)
      raise LoiBangChung, "Đã có #{KQ} trước khi chốt" if ds.include?(KQ)
      dong = ds.map { |f| [f, Ghi.sha(File.join(@dir, f))] } << [KQ, Digest::SHA256.hexdigest(nd)]
      ghi_dung(MF, dong.sort.map { |f, h| "#{h}  #{f}\n" }.join)
    end

    # KET_QUA.json ghi dở được đổi tên, giữ nguyên nội dung, để không ai đọc nhầm. Rồi thử ghi một lần nữa với dat false
    def ghi_lai_khong_dat
      cu = File.join(@dir, KQ)
      do_dang = File.join(@dir, 'KET_QUA_DO_DANG.txt')
      unless LqdBase.trang_thai_tep(cu)[0] == :khong
        raise LoiBangChung, 'Đã có KET_QUA_DO_DANG.txt' unless LqdBase.trang_thai_tep(do_dang)[0] == :khong
        File.rename(cu, do_dang)
      end
      ghi_dung(KQ, noi_dung)
    rescue StandardError, NotImplementedError
      @kq['ly_do'] << KHONG_DUNG
    end

    def tom_tat
      @kq['dat'] ? @kq['tom_tat'] : "TỪ CHỐI. #{@kq['ly_do'].join('; ')}"
    end

    # Số việc đã làm, cho lượt chưa chạy hết
    def da_lam
      d = @kq['da_lam'] || {}
      "Đã làm #{d['thay_model'].to_i}/#{LAN * CACH.size} lần thay model, #{d['de_yen'].to_i}/36 lần để yên, #{d['lenh_api'].to_i}/#{TONG_API} lệnh API."
    end
  end

  class << self
    attr_accessor :giu_tep # tệp thử của lệnh 1: đóng model thì chưa xóa
    attr_reader :moi_truong_do

    # Nhận một file thử. File thử đang mở trước đó, nếu có, vừa bị chính công cụ mở đè
    def nhan_thu(m, path)
      (@model_tam || []).each { |t| t.trang_thai = :dong if t.trang_thai == :mo }
      so = ModelTam.new(path)
      @model_tam << so
      ghi_so(so, m)
      nhan_model(m, :mo)
    end

    # Kết quả chỉ dùng trong lần chạy SketchUp này
    def moi_truong_da_dat?
      @moi_truong_do && @moi_truong_do['dat'] && @moi_truong_pid == Process.pid ? true : false
    end

    # Đo nếu chưa đo, đạt thì gọi khối lệnh. Không đạt thì từ chối. noi: nơi ghi bằng chứng
    def dam_bao_moi_truong(noi, &sau)
      return sau.call if moi_truong_da_dat?
      do_moi_truong(noi, &sau)
    end

    def do_moi_truong(noi, &sau)
      @moi_truong_do = nil
      self.moc_tin = nil
      bat_dau_phien!
      dir = File.join(noi, "KIEM_MOI_TRUONG_#{Time.now.strftime('%Y%m%d_%H%M%S')}_#{rand(16**6).to_s(16).rjust(6, '0')}")
      Dir.mkdir(dir)
      self.thu_muc_ra = dir
      NhatKyApi.bat_dau
      NhatKyApi.vao(File.join(dir, 'lenh_1_su_kien.jsonl'))
      t = ThuMoiTruong.new(dir)
      @dang_do = true
      xong_do = lambda do
        @dang_do = false
        self.giu_tep = []
        self.moc_tin = t.kq['dat'] ? Moc::LOAI.keys : nil
      end
      # Chỉ gọi sau khi đã chốt bằng chứng: trước lúc đó không ở đâu được coi là đã đạt
      dat_kq = lambda do
        xong_do.call
        @moi_truong_do = t.kq
        @moi_truong_pid = Process.pid
      end
      cau_hong = lambda do
        dau = t.kq['chua_xong'] ? "CHƯA HOÀN THÀNH, KHÔNG ĐẠT, chưa chụp gì.\n#{t.da_lam}" : 'KHÔNG ĐẠT, chưa chụp gì.'
        "Kiểm môi trường #{dau}\n#{t.tom_tat}\n#{t.kq['cau_don']}\nBằng chứng: #{dir}"
      end
      # Được gọi sau khi đã dọn dẹp. sot: những gì chưa dọn được
      hong = lambda do |loi, sot|
        t.ket_thuc(loi, sot)
        t.khong_dat('Lượt đo bị đứt') if t.kq['dat']
        dat_kq.call
        bao_an_toan(cau_hong.call) # cả khi bị ngắt; Interrupt được bao_dut ném lại sau đó
      end
      chay_hang(t.viec, nil, ten: 'kiểm môi trường', khi_loi: hong, tu_bao: true, sau: lambda do |bi_dung, sot|
        @dang_do = false
        self.giu_tep = []
        if bi_dung
          t.ket_thuc(nil, sot, ThuMoiTruong::DUNG)
          dat_kq.call # dat luôn là false
          next bao("Đã dừng kiểm môi trường theo yêu cầu.\n#{cau_hong.call}")
        end
        t.ket_thuc(nil, sot) # chỉ chốt sau khi đã biết kết quả dọn dẹp
        dat_kq.call
        next bao(cau_hong.call) unless t.kq['dat']
        sau.call
      ensure
        bo_quyen
      end) do |bi_dung|
        unless bi_dung
          t.ket_luan(nil)
          xong_do.call
          chuyen_quyen! if t.kq['dat'] # phiên chụp nối ngay sau, trên model nghỉ công cụ vừa để lại
        end
      end
    rescue LoiCongCu, SystemCallError => e
      @dang_do = false
      self.giu_tep = []
      ket_phien
      bo_quyen
      self.moc_tin = nil
      @moi_truong_do = { 'dat' => false, 'ly_do' => [CuaRa.chu_loi(e)], 'nguon' => BaoCao.nhan_nguon }
      bao("Kiểm môi trường KHÔNG ĐẠT, chưa chụp gì.\nTỪ CHỐI. #{CuaRa.chu_loi(e)}")
    end
  end
end
