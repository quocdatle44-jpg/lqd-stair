# encoding: UTF-8
# Điều phối: mỗi trường hợp chạy trên một model mới, lưu bản sao, đọc lại từ bản sao tạm
module LqdBase
  # Khóa giữa các cửa sổ SketchUp. Hệ điều hành tự nhả khóa khi SketchUp tắt.
  # File khóa nằm ở thư mục tạm, không nằm trong kết quả
  module Khoa
    def self.giu(dir)
      ten = Digest::SHA256.hexdigest(File.expand_path(dir).downcase)[0, 16]
      f = File.open(File.join(Sketchup.temp_dir.dup.force_encoding('UTF-8').tr('\\', '/'), "lqd_base_#{ten}.lock"), 'w')
      return f if f.flock(File::LOCK_EX | File::LOCK_NB)
      f.close
      raise 'Lượt này đang được một cửa sổ SketchUp khác xử lý.'
    end

    def self.nha(f)
      f.flock(File::LOCK_UN)
      f.close
    rescue IOError
      nil
    end
  end

  # Một lượt chụp = một thư mục riêng, không bao giờ dùng lại tên
  class Luot
    attr_reader :dir, :id

    def self.tao(cha, khac, do_moi_truong = nil)
      id = "BASE_#{Time.now.strftime('%Y%m%d_%H%M%S')}_#{Digest::SHA256.hexdigest("#{Time.now.to_f}#{rand}")[0, 6]}"
      dir = File.join(cha, id)
      Dir.mkdir(dir) # đã có thì báo lỗi
      %w[truong_hop goc kiem_cong_cu thu_vien_rieng].each { |d| Dir.mkdir(File.join(dir, d)) }
      Ghi.json(File.join(dir, 'moi_truong.json'), MoiTruong.thong_tin.merge(luot: id, cho_phep_khac: khac, kiem_moi_truong: do_moi_truong, kiem: MoiTruong.kiem(khac)))
      [RBZ, 'SHA256_MANIFEST.txt'].each { |f| Ghi.khoa(Ghi.chep(File.join(GOC, 'goc', f), File.join(dir, 'goc', f))) }
      new(dir)
    end

    def initialize(dir)
      @dir = dir
      @id = File.basename(dir)
      raise 'Thư mục này không phải một lượt chụp BASE.' unless File.exist?(File.join(dir, 'moi_truong.json'))
    end

    def moi_truong
      Ghi.doc_json(File.join(@dir, 'moi_truong.json'))
    end

    # Mỗi ca một thư mục mẫu riêng, trống. Của lần chạy trước thì đổi tên giữ lại
    def thu_vien(id)
      d = File.join(@dir, 'thu_vien_rieng', id)
      doi_ten_cu(d)
      %w[Song TayVin Tru].each { |c| FileUtils.mkdir_p(File.join(d, c)) }
      d
    end

    def doi_ten_cu(d)
      return unless File.exist?(d)
      n = 1
      n += 1 while File.exist?("#{d}.loi_#{n}")
      File.rename(d, "#{d}.loi_#{n}")
    end

    def thu_muc(id)
      File.join(@dir, 'truong_hop', id)
    end

    def ho_so
      DanhSach.tat_ca.map { |c| File.join(thu_muc(c[:id]), "#{c[:id]}_ho_so.json") }
              .select { |f| File.exist?(f) }.map { |f| Ghi.doc_json(f) }
    end

    # Trường hợp dở hoặc lỗi được đổi tên giữ lại, không xóa
    def mo_ca(id)
      d = thu_muc(id)
      doi_ten_cu(d)
      Dir.mkdir(d)
      d
    end

    def ten_moi(con, goc, duoi)
      n = 1
      n += 1 while File.exist?(File.join(@dir, con, format('%s_%02d%s', goc, n, duoi)))
      format('%s_%02d%s', goc, n, duoi)
    end

    def kiem(ten, data)
      Ghi.json(File.join(@dir, 'kiem_cong_cu', ten_moi('kiem_cong_cu', ten, '.json')), data.merge('nguon' => BaoCao.nhan_nguon, 'luc' => Time.now.strftime('%F %T %z')))
    end

    def log(text)
      CuaRa.them(File.join(@dir, 'nhat_ky.log'), "#{Time.now.strftime('%F %T')}  #{text}\n")
    end

    def ky_sha
      ds = Ghi.liet_ke(@dir).reject { |f| f.start_with?('SHA256SUMS') || f == 'nhat_ky.log' }
      Ghi.moi(File.join(@dir, ten_moi('', 'SHA256SUMS', '.txt')), ds.map { |f| "#{Ghi.sha(File.join(@dir, f))}  #{f}\n" }.join)
    end

    def sha_moi_nhat
      f = Dir.entries(@dir, encoding: 'UTF-8').select { |x| x.start_with?('SHA256SUMS_') }.max
      return nil unless f
      File.read(File.join(@dir, f), mode: 'rb').force_encoding('UTF-8').lines.map { |l| l.chomp.split('  ', 2).reverse }.to_h
    end
  end

  class << self
    attr_reader :dang_chay

    # ---------- Hàng đợi: mỗi việc là một nhịp kín ----------
    # Giữa hai nhịp chỉ có model nghỉ. Mọi đường thoát (xong, dừng, StandardError, Interrupt)
    # đều qua ensure: đóng model của công cụ nếu chắc chắn, dọn file tạm, nhả khóa.
    # dir: thư mục lượt, nil khi kiểm môi trường. sau: gọi khi đã giải phóng xong và không có lỗi
    # Khối &xong chạy trong nhịp cuối, trước khi giải phóng
    # Lệnh dừng chỉ có tác dụng giữa hai nhịp
    def chay_hang(viec, dir, ten: 'lượt', khi_loi: nil, tu_bao: false, sau:, &xong)
      raise 'Đang có một lượt chạy.' if @dang_chay
      khoa = dir && Khoa.giu(dir)
      @dang_chay = true
      @dung = false
      tong = viec.size
      nhip = lambda do
        da = false
        UI.start_timer(0.05, false) do
          next if da # SketchUp trước 2023.1 có thể gọi lại timer khi đang mở hộp thoại
          da = true
          tiep = false
          loi = nil
          sot = []
          bi_dung = false
          begin
            if @dung || viec.empty?
              bi_dung = @dung && !viec.empty?
              xong.call(bi_dung)
            else
              CuaRa.thanh("LQD BASE, #{ten}: #{tong - viec.size + 1}/#{tong}. Đừng thao tác trong SketchUp.")
              nhip_kin { viec.first.call }
              viec.shift
              nhip.call
              tiep = true
            end
          rescue Exception => e # rubocop:disable Lint/RescueException
            loi = e
          ensure
            sot = giai_phong(khoa, loi) unless tiep
          end
          next if tiep
          loi ? bao_dut(loi, dir, sot, khi_loi, tu_bao) : ket_hang(dir, sau, bi_dung, sot)
        end
      end
      begin
        nhip.call
      rescue Exception # rubocop:disable Lint/RescueException
        giai_phong(khoa)
        raise
      end
    end

    # Phần viết báo cáo mà lỗi thì cũng là lượt bị đứt, không được im lặng
    def ket_hang(dir, sau, bi_dung, sot)
      sau.call(bi_dung, sot)
    rescue Exception => e # rubocop:disable Lint/RescueException
      dir = nil if dir && ChotLenh2.phai_giu_nguyen?(dir) # lệnh 2 đã chốt ĐẠT: ghi thêm DUT sẽ làm kết luận mất hiệu lực
      ket_phien unless @dang_chay
      bao_dut(e, dir, sot, nil, false)
    end

    # Mở phiên rồi đưa việc vào hàng đợi. Lỗi trước khi hàng đợi chạy thì bỏ phiên
    def mo_phien
      raise 'Đang có một lượt chạy.' if @dang_chay
      bat_dau_phien!
      yield
    rescue Exception # rubocop:disable Lint/RescueException
      ket_phien unless @dang_chay
      raise
    end

    # Từng bước nằm trong ensure của bước trước, nên bước này lỗi thì bước sau vẫn chạy.
    # Model nghỉ không bao giờ bị đóng ở đây. L3: để nguyên model. Nhật ký API đã hỏng: không gọi close.
    # Trả về lỗi dọn dẹp và những thứ chưa dọn được
    def giai_phong(khoa, loi = nil)
      sot = []
      begin
        @buoc = :dut
        BienPlugin.tra.each { |x| sot << "Biến plugin chưa trả lại: #{x}. Hãy khởi động lại SketchUp" } if @phien
        if dang_giu?
          lech = lech_so_huu
          ly = if loi.is_a?(LoiSoHuu) || (loi && LqdBase.loai_dut(loi) == 'L3') then 'không chắc quyền sở hữu, để nguyên'
               elsif NhatKyApi.hong then "#{NhatKyApi.hong}, nên không gọi close. Hãy tự đóng model tạm này, không lưu"
               elsif !lech.empty? then lech.join('; ')
               end
          ly ? sot << "Không đóng model đang mở: #{ly}" : dong_model
        end
      rescue StandardError, NotImplementedError => e
        sot << "Không đóng được model: #{CuaRa.chu_loi(e)}"
      ensure
        begin
          self.giu_tep = [] # tệp thử của lệnh 1 không cần giữ nữa
          sot.concat(model_con_mo)
          sot.concat(don_tam.map { |f| "Còn file tạm: #{f}" })
          sot.concat(lay_su_co)
        ensure
          begin
            Khoa.nha(khoa) if khoa
          ensure
            @dang_chay = false
            ket_phien
          end
        end
      end
      sot.uniq
    end

    # Lỗi gốc và lỗi dọn dẹp ghi riêng. Interrupt và lỗi hệ thống được ném tiếp sau khi đã giải phóng
    def bao_dut(loi, dir, sot, khi_loi, tu_bao)
      ten = CuaRa.loi(loi)
      # In ra trước khi ghi bằng chứng: Console hỏng thì lỗi đó còn kịp vào bằng chứng
      CuaRa.console "#{ten}\n#{(loi.backtrace || []).first(8).join("\n")}", sot
      begin
        if dir
          l = Luot.new(dir)
          l.log("LƯỢT BỊ ĐỨT. #{ten} (#{LqdBase.loai_dut(loi)}). Lượt CHƯA HOÀN THÀNH")
          sot.each { |x| l.log("LỖI DỌN DẸP. #{x}") }
          l.kiem('DUT', 'luot' => 'CHƯA HOÀN THÀNH', 'loai' => LqdBase.loai_dut(loi), 'loi_goc' => ten, 'nguyen_nhan' => loi.cause && CuaRa.loi(loi.cause), 'vet' => (loi.backtrace || []).first(8), 'loi_don_dep' => sot, 'loi_console' => CuaRa.bao_loi_console)
          l.log("Console không ghi được: #{CuaRa.loi_console}, #{CuaRa.so_loi_console} lần") if CuaRa.loi_console
        end
        them = khi_loi.call(loi, sot) if khi_loi # kèm kết quả dọn dẹp, để nơi báo lỗi không bỏ sót
      rescue StandardError, NotImplementedError => e
        CuaRa.console("Không ghi được nhật ký: #{CuaRa.loi(e)}")
      end
      raise loi unless loi.is_a?(StandardError) || loi.is_a?(NotImplementedError)
      return if tu_bao
      bao_an_toan("#{"#{them}\n" if them.is_a?(String)}Dừng vì lỗi: #{CuaRa.chu_loi(loi)}\n#{sot.map { |x| "#{x}\n" }.join}#{dir ? 'Lượt này CHƯA hoàn thành. Các trường hợp đã xong vẫn còn, dùng lệnh 4 để chạy nốt.' : 'Chưa chụp gì.'}")
    end

    # Chỉ có tác dụng giữa hai trường hợp. Trường hợp đang chạy sẽ chạy hết
    def dung
      @dung = true
    end

    def bao(text)
      CuaRa.hop(text)
    end

    # Hộp thoại sau một lỗi: hộp thoại hỏng thì ghi ra Console, không được thay chỗ lỗi gốc
    def bao_an_toan(text)
      bao(text)
      true
    rescue StandardError, NotImplementedError => e
      CuaRa.console("Không hiện được hộp thoại: #{CuaRa.loi(e)}", text)
    end

    # ---------- Đọc lại một SKP (S3 đến S8) ----------
    # ck_file: chữ ký ĐÃ CHE đọc từ file. goc: dữ liệu gốc trong bộ nhớ { chu_ky:, gsu:, bo_sung: }, nil nếu không có.
    # Dữ liệu gốc của lần đọc này nằm ở doc_cuoi, không nằm trong kết quả trả về
    def kiem_mo_lai(path, ck_file, id, sha_luu, goc: nil)
      @doc_cuoi = nil
      m = mo_ban_sao(path, sha_luu)
      begin
        truoc = m.modified? ? true : false
        r1 = ChuKy.doc(m)
        r2 = ChuKy.doc(m)
        gsu = Gsu.doc(m)
        bs = bo_sung(TrangThai.doc(m), ChuKy.dinh_nghia(m))
        sau = m.modified? ? true : false
      rescue StandardError
        dong_model # không đóng được thì LoiSoHuu, lỗi đọc nằm ở cause
        raise
      end
      lech = ChupTrangThai.so(r1, r2)
      unless lech.empty?
        e = LoiKhongOnDinh.new("KHÔNG ỔN ĐỊNH: hai lần đọc #{File.basename(path)} liền nhau khác nhau ở #{lech.size} chỗ. Dừng, để nguyên model này")
        e.du_lieu = { 'luc' => 'đọc file mở lại', 'khac_biet' => lech }
        raise e
      end
      chi_doi_co_sua!(sau) if sau != truoc
      dong_model
      sha = Ghi.sha(path)
      @doc_cuoi = { chu_ky: r2, gsu: gsu['model'], bo_sung: bs }
      { 'mo_duoc' => true, 'doc_hai_lan_giong_nhau' => true, 'modified_truoc_doc' => truoc, 'modified_sau_doc' => sau,
        'khac_biet' => ChuKy.so(ck_file, CuaRa.che_ck(r2), id), 'khac_biet_bo_nho' => goc && ChuKy.so(goc[:chu_ky], r2, id),
        'gsu' => { 'loi' => gsu['loi'], 'giong' => goc && Gsu.giong?(goc[:gsu], gsu['model']) },
        'khac_biet_bo_sung' => goc && so_bo_sung(goc[:bo_sung], bs), 'sha256' => sha, 'file_khong_doi' => sha == sha_luu }
    end

    # Dữ liệu bổ sung khi mở lại: mọi trạng thái trừ đường dẫn và cờ sửa, mọi definition
    def bo_sung(tt, dn)
      { trang_thai: tt.reject { |k, _| %w[duong_dan modified].include?(k) || ChupTrangThai::BO_MA_BAM.include?(k) }, dinh_nghia: dn }
    end

    def so_bo_sung(a, b)
      kd = [a, b].flat_map { |x| ChupTrangThai.khong_doc('trang_thai' => x[:trang_thai]) }
      ChupTrangThai.so(a[:trang_thai], b[:trang_thai]).map { |d| d.merge('cho' => "trạng thái / #{d['cho']}") } + kd +
        ChuKy.so(a[:dinh_nghia], b[:dinh_nghia]).map { |d| d.merge('cho' => "definition / #{d['cho']}") }
    end

    # Các SKP bắt buộc phải có và phải đọc lại
    def skp_can(ca)
      ca[:truoc] ? %w[skp skp_truoc] : %w[skp]
    end

    # Lý do bằng chứng đọc lại của một SKP không đạt. Rỗng là đạt. Danh sách khác biệt là mảng, hoặc số lượng khi đọc
    # từ hồ sơ. bo_nho: có đòi phần so trong bộ nhớ (S4, S5, S7) hay không
    def loi_doc_lai(r, bo_nho = true)
      return ['không có kết quả đọc lại'] unless r
      dem = ->(k) { r[k].is_a?(Array) ? r[k].size : r[k] }
      l = []
      l << 'không mở được' unless r['mo_duoc'] == true
      l << 'S3: chưa chứng minh hai lần đọc giống nhau' unless r['doc_hai_lan_giong_nhau'] == true
      l << 'S3: model đã bị đánh dấu sửa ngay khi mở, không chứng minh được phép đọc vô hại' unless r['modified_truoc_doc'] == false
      l << 'S3: phép đọc làm model bị đánh dấu sửa' if r['modified_truoc_doc'] == false && r['modified_sau_doc'] != false
      l << "S6: sai chữ ký (#{dem['khac_biet'].inspect} khác biệt so với file chữ ký)" unless dem['khac_biet'] == 0
      g = r['gsu'] || {}
      l << "S5: GSU sai quy tắc (#{g['loi'].is_a?(Array) ? g['loi'].join('; ') : 'thiếu kết quả'})" unless g['loi'] == []
      if bo_nho
        l << "S4: sai chữ ký trong bộ nhớ (#{dem['khac_biet_bo_nho'].inspect} khác biệt)" unless dem['khac_biet_bo_nho'] == 0
        l << 'S5: GSU khác lúc lưu' unless g['giong'] == true
        l << "S7: dữ liệu bổ sung khác lúc lưu (#{dem['khac_biet_bo_sung'].inspect} chỗ)" unless dem['khac_biet_bo_sung'] == 0
      end
      l << 'S8: SHA256 đã đổi' unless r['file_khong_doi'] == true
      l
    end

    # ---------- Lưu ----------
    # Không tạo được bản sao thì dừng cả lượt, không chuyển sang cách lưu khác
    def luu(model, path)
      Ghi.khoa(luu_ban_sao(model, path))
    end

    attr_reader :lan_luu

    # Mọi lần save_copy đều đi trọn chuỗi: A (đọc hai lần), save_copy, B (đọc hai lần), xét delta và GSU, đọc chữ ký S.
    # Kết quả ở lan_luu, có cả khi không đạt
    def luu_ban_sao(model, path)
      raise LoiLuu, "Đã có #{File.basename(path)}, không ghi đè" if File.exist?(path)
      raise LoiVongDoi, "Không được save_copy ở bước #{buoc}" unless %i[nhap mo].include?(buoc)
      kiem_danh_tinh!
      dang_ky(path) if trong_tam?(path)
      @lan_luu = nil
      a = ChupTrangThai.on_dinh!(model, 'trước save_copy')
      cu = model.path.to_s
      begin
        kq = api_save_copy(path)
      rescue LoiCongCu
        raise
      rescue StandardError => e
        raise LoiLuu, "save_copy báo lỗi với #{File.basename(path)}: #{CuaRa.loi(e)}"
      end
      raise LoiLuu, "save_copy không tạo được #{File.basename(path)} (trả về #{gon_tra_ve(kq.tra_ve).inspect})" unless kq.tra_ve == true && File.size?(path)
      m = Sketchup.active_model
      raise LoiLuu, 'save_copy làm đổi đường dẫn của model đang mở' unless m.path.to_s == cu
      raise LoiSoHuu, 'Mốc nhận dạng đổi sau save_copy' unless kq.moc_con.values == [true, true, true]
      l = loi_su_kien(kq)
      raise LoiSoHuu, l.join('; ') unless l.empty?
      sha = Ghi.sha(path)
      b = ChupTrangThai.on_dinh!(m, 'sau save_copy')
      nhan_noi_dung_moi!
      s = ChuKy.doc(m)
      s2 = ChupTrangThai.so(s, b['chu_ky'])
      delta = ChupTrangThai.xet_delta(a, b)
      @lan_luu = { path: path, sha: sha, delta: delta, s2: s2, chu_ky: s, gsu: b['gsu']['model'], b: b, bo_sung: bo_sung(b['trang_thai'], b['dinh_nghia']) }
      sang(:da_luu) if buoc == :nhap
      ly = loi_delta(@lan_luu)
      return path if ly.empty?
      e = LoiBangChung.new("#{File.basename(path)}: #{ly.join('; ')}")
      e.du_lieu = { 'delta' => delta, 's2' => s2 }
      raise e
    end

    # S1 và S2
    def loi_delta(x)
      return ['S1: chưa có delta'] unless x
      l = x[:delta]['ly_do'].map { |t| "S1: #{t}" }
      l << "S2: hai lần đọc chữ ký khác nhau ở #{x[:s2].size} chỗ" unless x[:s2].empty?
      l
    end

    # Chuyển DA_LUU về NHAP trên cùng model đang mở (mục 3.2.1, bước 1 đến 3). Không gọi API nào
    def ve_nhap!(b)
      raise LoiVongDoi, "Chỉ được về nháp từ bước đã lưu, đang ở #{buoc}" unless buoc == :da_luu
      kiem_danh_tinh!
      kb = ChupTrangThai.so(b, ChupTrangThai.on_dinh!(Sketchup.active_model, 'trước thao tác sửa'))
      unless kb.empty?
        e = LoiBangChung.new("Trước thao tác sửa, model khác lúc vừa lưu ở #{kb.size} chỗ: #{kb.map { |d| d['cho'] }.uniq.first(5).join('; ')}")
        e.du_lieu = { 'khac_biet' => kb }
        raise e
      end
      sang(:nhap)
    end

    KHONG_DUOC_DOI = %w[duong_dan truc don_vi scene mat_cat ten_mo_ta].freeze

    # Sau thao tác sửa (mục 3.2.1, bước 5 và 6)
    def kiem_sau_sua!(b, chi_lan_can)
      kiem_danh_tinh!
      m = Sketchup.active_model
      gsu = Gsu.doc(m)
      l = gsu['loi'].dup
      l << 'GSU đổi trong lúc sửa' unless Gsu.giong?(b['gsu']['model'], gsu['model'])
      nay = TrangThai.doc(m)
      KHONG_DUOC_DOI.each { |k| l << "#{TrangThai::TEN[k]} đổi trong lúc sửa" unless ChupTrangThai.so(b['trang_thai'][k], nay[k]).empty? }
      l << 'thân thang đổi trong khi chỉ được đổi lan can' if chi_lan_can && !ChupTrangThai.so(than_thang(b['chu_ky']), than_thang(ChuKy.doc(m))).empty?
      raise LoiBangChung, "Thao tác sửa làm đổi thứ ngoài phạm vi: #{l.join('; ')}" unless l.empty?
    end

    # Mọi group con của thang trừ lan can. Mã hình so trong bộ nhớ trên cùng một model nên dùng được
    def than_thang(ck)
      ck['doi_tuong'].select { |n| n['ten'] == 'LQD_Stair' }.map { |n| [n['phep'], n['con'].reject { |c| c['ten'].start_with?('Lan can') }] }
    end

    HUONG = { 'iso' => [[-1.0, -1.4, 0.9], [0, 0, 1]], 'tren' => [[0, 0, 1.0], [0, 1, 0]] }.freeze

    # Ảnh song song, khung tính từ hộp bao nên không phụ thuộc cỡ cửa sổ
    def chup_anh(model, dir, id)
      HUONG.map do |ten, (h, len)|
        kiem_danh_tinh!
        b = model.bounds
        r = b.diagonal.to_f
        eye = b.center.offset(Geom::Vector3d.new(*h), r * 3)
        cam = Sketchup::Camera.new(eye, b.center, Geom::Vector3d.new(*len), false)
        cam.height = r * 1.08
        model.active_view.camera = cam
        f = File.join(dir, "#{id}_#{ten}.png")
        raise Errno::EEXIST, f if File.exist?(f)
        ok = model.active_view.write_image(filename: f, width: 1600, height: 1100, antialias: true)
        raise "Không ghi được ảnh #{ten}" unless ok && File.size?(f)
        ["anh_#{ten}", f]
      end.to_h
    end

    # ---------- Chụp ----------
    # Một trường hợp là một nhịp kín: lưu nháp, dựng, chụp, lưu, đóng, đọc lại từng SKP, đóng, ghi hồ sơ
    def viec_ca(luot, ca)
      lambda do
        kiem_truoc_ca!
        id = ca[:id]
        tt = { ca: ca, dir: luot.mo_ca(id), log: [], file: {}, sha: {}, luu: {}, mo_lai: {}, ban_chep: [], co_lap: [], bat_dau: Time.now }
        begin
          tt[:file]['su_kien'] = File.join(tt[:dir], "#{id}_su_kien.jsonl")
          NhatKyApi.vao(tt[:file]['su_kien'])
          lay_ban_chep
          nhan_tu_trong!
          an_toan(luot, tt) do
            don_template
            dung_ca(luot, tt)
          end
          tt[:loi] ? ghi_loi_l1(tt) : nil
          tt[:bien] = BienPlugin.tra
          dong_model # không đóng được thì LoiSoHuu, dừng cả lượt
          doc_lai_ca(luot, tt) unless tt[:loi]
          tt[:co_lap] = kiem_sau_ca(tt)
          tt[:dieu_kien_l1] = dieu_kien_l1(tt) if tt[:loi]
          ghi_ho_so(luot, tt)
        rescue LoiBangChung, LoiMoFile => e
          ket_l2(luot, tt, e)
          raise
        rescue Exception => e # rubocop:disable Lint/RescueException
          ghi_dut(luot, tt, e)
          raise
        end
        sai = tt[:co_lap] + (tt[:dieu_kien_l1] || {}).reject { |_, v| v }.keys
        raise LoiBangChung, "Sau #{id} chưa đủ điều kiện để qua ca sau: #{sai.uniq.join('; ')}" unless sai.empty?
      end
    end

    # Trước mỗi ca: môi trường vẫn chỉ có LQD_Stair, biến plugin vẫn như đầu phiên
    def kiem_truoc_ca!
      n = MoiTruong.extension_la
      raise LoiBangChung, n ? "Có #{n} extension ngoài phạm vi đang nạp. Dừng trước khi chụp" : 'Không đọc được danh sách extension. Dừng trước khi chụp' unless n == 0
      l = BienPlugin.lech
      raise LoiBienPlugin, "Dừng trước khi chụp: #{l.join('; ')}" unless l.empty?
    end

    # Lỗi khi dựng ca là L1. Lỗi về quyền sở hữu, lưu, bằng chứng, hộp thoại thì dừng cả lượt
    def an_toan(luot, tt)
      yield
    rescue LoiCongCu => e
      luot.log("#{tt[:ca][:id]} DỪNG CẢ LƯỢT (#{LqdBase.loai_loi(e)}): #{CuaRa.loi(e)}")
      raise
    rescue StandardError, NotImplementedError => e
      tt[:loi] = CuaRa.loi(e)
      tt[:loai] = 'L1'
      tt[:vet] = e.backtrace.first(6)
      tt[:log] << ['LỖI', "#{tt[:loi]}\n  #{tt[:vet].join("\n  ")}"]
      luot.log("#{tt[:ca][:id]} LỖI #{tt[:loi]}")
    end

    def dung_ca(luot, tt)
      id = tt[:ca][:id]
      kiem_danh_tinh!
      m = Sketchup.active_model
      f = ->(duoi) { File.join(tt[:dir], "#{id}#{duoi}") }
      truoc = lambda do
        luu_ca(tt, m, 'skp_truoc', f['_truoc.skp'])
        tt[:file]['chu_ky_truoc'] = Ghi.chu_ky(f['_truoc_chu_ky.json'], tt[:luu]['skp_truoc'][:chu_ky])
        ve_nhap!(tt[:luu]['skp_truoc'][:b])
      end
      tv = luot.thu_vien(id)
      th = ThucHien.new(tt[:ca], tt[:log], tv, truoc)
      trong_luc_sua { GiaoDien.chay(tv, tt[:log]) { th.chay } }
      raise "Bản trước khi sửa #{tt[:ca][:truoc] ? 'chưa được lưu' : 'không có trong danh sách'}" if tt[:ca][:truoc] != tt[:file].key?('skp_truoc')
      tt[:bang_chung] = th.bang_chung
      kiem_sau_sua!(tt[:luu]['skp_truoc'][:b], tt[:ca][:nhom] == 'DOILC') if tt[:ca][:truoc]
      trong_luc_sua { tt[:file].merge!(chup_anh(m, tt[:dir], id)) } # chụp ảnh có đổi camera nên phải xong trước A
      luu_ca(tt, m, 'skp', f['.skp']) # từ đây không sửa gì nữa
      du = m.entities.select { |e| e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance) }.map do |e|
        { 'ten' => e.name.to_s, 'persistent_id' => e.persistent_id }.merge(%w[data rail free].map { |k| [k, e.get_attribute('LQD_Stair', k)] }.to_h)
      end
      tt[:file]['chu_ky'] = Ghi.chu_ky(f['_chu_ky.json'], tt[:luu]['skp'][:chu_ky])
      tt[:file]['du_lieu'] = Ghi.json(f['_du_lieu.json'], 'id' => id, 'ghi_chu' => 'Nguyên văn các khóa trong từ điển LQD_Stair, null là không có khóa', 'doi_tuong' => du)
      kt = tt[:ca].reject { |k, _| [:cach].include?(k) }
      kt = kt.merge(mat_bang_mm: MatBang.lay(kt[:mat_bang], **kt[:kich_thuoc])[0]) if kt[:mat_bang]
      tt[:file]['thong_so'] = Ghi.json(f['_thong_so.json'], kt.merge(o_da_nhap: tt[:log].select { |k, _| k == 'NHẬP' }.map(&:last)))
    end

    # Lưu một SKP của ca. Kết quả delta được giữ lại cả khi không đạt
    def luu_ca(tt, m, khoa, path)
      luu(m, path)
    ensure
      if lan_luu && lan_luu[:path] == path
        tt[:luu][khoa] = lan_luu
        tt[:sha][khoa] = lan_luu[:sha]
        tt[:file][khoa] = path
      end
    end

    # Lỗi khi đọc lại là lỗi bằng chứng (L2), trừ khi đã có loại riêng
    def doc_lai_ca(luot, tt)
      doc_lai(luot, tt)
    rescue LoiCongCu
      raise
    rescue StandardError, NotImplementedError => e
      raise LoiBangChung, "Không đọc lại được để đối chiếu: #{CuaRa.loi(e)}"
    end

    # SIG-01, phần sau khi lưu, đóng, mở lại: MỌI SKP bắt buộc, kể cả _truoc.skp. File nào không đạt thì dừng ngay
    def doc_lai(_luot, tt)
      skp_can(tt[:ca]).reverse_each do |k|
        ck = tt[:file][k.sub('skp', 'chu_ky')]
        raise LoiBangChung, "Thiếu file bắt buộc: #{k}" unless tt[:file][k] && File.exist?(tt[:file][k])
        raise LoiBangChung, "Thiếu chữ ký bắt buộc của #{k}" unless ck && File.exist?(ck)
        r = kiem_mo_lai(tt[:file][k], Ghi.doc_json(ck), tt[:ca][:id], tt[:sha][k], goc: tt[:luu][k])
        @doc_cuoi = nil
        tt[:mo_lai][k] = r
        l = loi_doc_lai(r)
        raise LoiBangChung, "SIG-01 của #{k} không đạt: #{l.join('; ')}" unless l.empty?
      end
    end

    # Lý do SIG-01 không đạt. Rỗng là đạt
    def ly_do_sig01(tt)
      l = []
      l << 'trường hợp bị lỗi' if tt[:loi]
      skp_can(tt[:ca]).each do |k|
        loi_delta(tt[:luu][k]).each { |x| l << "#{k}: #{x}" }
        loi_doc_lai(tt[:mo_lai][k]).each { |x| l << "#{k}: #{x}" }
      end
      l
    end

    # Những gì phải sạch trước khi qua ca sau (mục 4.3). Rỗng là đạt
    def kiem_sau_ca(tt)
      l = (tt[:bien] || BienPlugin.lech).map { |x| "biến plugin: #{x}" }
      l << 'hộp thoại của plugin chưa được trả lại' unless GiaoDien.da_tra_lai?
      l << 'còn công cụ Ruby đang bật' if cong_cu_ruby?
      l << 'vùng chọn không trống' unless Sketchup.active_model.selection.to_a.empty?
      la = tep_la
      l << "có tệp lạ trong thư mục tạm: #{la.map { |f| File.basename(f) }.join(', ')}" unless la.empty?
      con = tep_trong_tam - la
      l << "còn tệp tạm chưa xóa: #{con.map { |f| File.basename(f) }.join(', ')}" unless con.empty?
      l
    end

    # Công cụ do Ruby tạo có tên RubyTool. Không đọc được thì coi là còn bật
    def cong_cu_ruby?
      Sketchup.active_model.tools.active_tool_name.to_s =~ /ruby/i ? true : false
    rescue StandardError, NotImplementedError
      true
    end

    # Bằng chứng của ca lỗi L1, ghi trước khi đóng model và đọc lại để chắc đã ghi đủ
    def ghi_loi_l1(tt)
      f = File.join(tt[:dir], "#{tt[:ca][:id]}_loi.json")
      Ghi.json(f, 'id' => tt[:ca][:id], 'loai' => 'L1', 'loi' => tt[:loi], 'vet' => tt[:vet], 'buoc_vong_doi' => @nhat_ky_buoc, 'hop_thoai_va_o_nhap' => tt[:log],
                  'lenh_api_cuoi' => api_cuoi && api_cuoi.lenh, 'delta' => tt[:luu].map { |k, x| [k, x[:delta]] }.to_h)
      tt[:file]['loi'] = f
    end

    # Chín điều kiện để qua ca sau khi gặp L1 (mục 6.2.1). Điều 9 được nhịp kiểm khi chụp lại model nghỉ
    def dieu_kien_l1(tt)
      m = Sketchup.active_model
      tep = tep_trong_tam
      la = tep_la
      doc = begin
        Ghi.doc_json(tt[:file]['loi'])['loi'] == CuaRa.chu(tt[:loi]) && NhatKyApi.kiem([tt[:file]['su_kien']]).empty?
      rescue StandardError
        false
      end
      { '1. bằng chứng của ca lỗi đã ghi đủ' => doc, '2. đã đóng model tạm khi còn chắc chắn' => !dang_giu? && model_con_mo.empty?,
        '3. model mới trống đủ 12 mục' => ModelDau.ly_do(m).empty?, '4. ba mốc của model mới khớp' => @trong && loai_moc.all? { |k| @trong[:moc].cung?(k, m) } ? true : false,
        '5. không có tệp lạ' => la.empty?, '6. đã xóa mọi tệp tạm của ca' => (tep - la).empty?,
        '7. hộp thoại và công cụ của plugin đã trả lại' => GiaoDien.da_tra_lai? && !cong_cu_ruby?, '8. biến plugin đã trả lại' => (tt[:bien] || ['chưa trả']).empty? && BienPlugin.lech.empty? }
    end

    # L2, hoặc không mở lại được file: ghi đủ bằng chứng của ca rồi để lỗi đi tiếp lên hàng đợi
    def ket_l2(luot, tt, e)
      tt[:loi] ||= CuaRa.loi(e)
      tt[:loai] = LqdBase.loai_loi(e)
      tt[:khong_dat] = true
      tt[:chan_doan] = e.du_lieu
      tt[:bien] ||= BienPlugin.tra
      dong_model if dang_giu? && !NhatKyApi.hong && lech_so_huu.empty?
      ghi_ho_so(luot, tt)
    end

    # L3, L4, L5: không ghi hồ sơ, nên thư mục này không bị hiểu nhầm là ca đã xong
    def ghi_dut(luot, tt, e)
      f = File.join(tt[:dir], "#{tt[:ca][:id]}_dut.json")
      return if File.exist?(f)
      Ghi.json(f, 'id' => tt[:ca][:id], 'loai' => LqdBase.loai_dut(e), 'loi' => CuaRa.loi(e), 'nguyen_nhan' => CuaRa.loi(e.cause), 'vet' => (e.backtrace || []).first(8),
                  'buoc_vong_doi' => @nhat_ky_buoc, 'log' => tt[:log], 'chan_doan' => e.is_a?(LoiCongCu) ? e.du_lieu : nil,
                  'delta' => tt[:luu].map { |k, x| [k, x[:delta]] }.to_h, 'mo_lai' => tt[:mo_lai])
    rescue StandardError => x
      luot.log("Không ghi được chẩn đoán của #{tt[:ca][:id]}: #{CuaRa.loi(x)}") rescue CuaRa.console('Không ghi được chẩn đoán')
    end

    def ghi_ho_so(luot, tt)
      ca = tt[:ca]
      id = ca[:id]
      f = ->(duoi) { File.join(tt[:dir], "#{id}#{duoi}") }
      dau = "Lượt: #{luot.id}\nTrường hợp: #{id} #{ca[:ma]}\n#{ca[:mo_ta]}\nNguồn: #{BaoCao.nhan_nguon}\nBắt đầu: #{tt[:bat_dau].strftime('%F %T')}\n\n"
      tt[:file]['log'] = Ghi.moi(f['_log.txt'], dau + tt[:log].map { |k, v| "[#{k}] #{v}\n" }.join)
      tt[:ban_chep] += lay_ban_chep
      s = tt[:luu]
      tt[:file]['delta'] = Ghi.json(f['_delta.json'], 'id' => id, 'ghi_chu' => 'Mọi khác biệt quanh save_copy, đã che, không cắt. truoc_va_sau_sua: khác biệt do thao tác của ca',
                                                      'file' => s.map { |k, x| [k, x[:delta].merge('s2_khac_biet' => x[:s2], 'gsu_cap_model' => x[:gsu] && CuaRa.che_gsu(x[:gsu]))] }.to_h,
                                                      'truoc_va_sau_sua' => s['skp'] && s['skp_truoc'] ? ChuKy.so(s['skp_truoc'][:chu_ky], s['skp'][:chu_ky], id) : [], 'chan_doan' => tt[:chan_doan])
      tt[:file]['mo_lai'] = Ghi.json(f['_mo_lai.json'], 'id' => id, 'file' => tt[:mo_lai], 'ban_chep' => tt[:ban_chep])
      thieu = tt[:file].reject { |_, p| File.exist?(p) }.keys
      tt[:loi] ||= "Mất file sau khi ghi: #{thieu.join(', ')}" unless thieu.empty?
      nk = File.exist?(tt[:file]['su_kien']) ? NhatKyApi.kiem([tt[:file]['su_kien']]) : ['không có nhật ký API']
      tt[:loi] ||= "Nhật ký API không trọn vẹn: #{nk.join('; ')}" unless nk.empty?
      ly_do = ly_do_sig01(tt)
      dem = ->(r) { r.map { |k, v| [k, k.start_with?('khac_biet') && v ? v.size : v] }.to_h }
      h = { 'luot' => luot.id, 'id' => id, 'nhom' => ca[:nhom], 'ma' => ca[:ma], 'mo_ta' => ca[:mo_ta],
            'trang_thai' => tt[:khong_dat] ? 'KHÔNG ĐẠT' : (tt[:loi] ? 'LỖI' : 'ĐÃ CHỤP'), 'loai_loi' => tt[:loai], 'loi' => tt[:loi], 'nguon' => BaoCao.nhan_nguon,
            'sig01' => { 'dat' => ly_do.empty?, 'ly_do' => ly_do, 'can_doc_lai' => skp_can(ca),
                         'delta' => s.map { |k, x| [k, { 'dat' => x[:delta]['dat'], 'dong' => x[:delta]['dong'], 'so_khac_biet' => x[:delta]['khac_biet'].size, 'ngoai_du_kien' => x[:delta]['ngoai_du_kien'], 's2' => x[:s2].size }] }.to_h,
                         'mo_lai' => tt[:mo_lai].map { |k, r| [k, dem[r]] }.to_h },
            'bang_chung' => tt[:bang_chung] || {}, 'vong_doi' => lay_nhat_ky_buoc, 'nhat_ky_api' => { 'dat' => nk.empty?, 'ly_do' => nk }, 'co_lap' => tt[:co_lap], 'dieu_kien_l1' => tt[:dieu_kien_l1],
            'file_tam_chua_xoa' => tep_trong_tam.map { |p| File.basename(p) }, 'giay' => (Time.now - tt[:bat_dau]).round(1),
            'file' => tt[:file].select { |_, p| File.exist?(p) }.map { |k, p| [k, { 'ten' => File.basename(p), 'sha256' => Ghi.sha(p) }] }.to_h }
      Ghi.json(f['_ho_so.json'], h)
      luot.log("#{id} #{ca[:ma]} #{h['trang_thai']} SIG-01=#{ly_do.empty? ? 'đạt' : "không đạt (#{ly_do.join('; ')})"} #{h['giay']}s")
    end

    SIG02_CA = 'BASE-082'.freeze # DOILC-SATGO: thang sắt hộp bậc gỗ, đã đổi lan can

    attr_reader :luot # lượt gần nhất

    # Bắt đầu lượt mới. Kiểm môi trường chạy qua nhiều nhịp trước, đạt mới tạo thư mục lượt
    # thu: đây là lệnh 2, có kết luận riêng ĐẠT hoặc KHÔNG ĐẠT
    def chup(cha, chi: nil, khac: false, thu: false)
      @luot = nil
      return unless san_sang?(khac)
      do_moi = !moi_truong_da_dat?
      dam_bao_moi_truong(cha) do
        # Lỗi Console lúc lệnh 2 tự đo môi trường thuộc về lượt này; mở phiên chụp sẽ quên nó nên phải lấy trước.
        # Kết quả dùng lại của một phiên trước thì không
        loi_mt = thu && do_moi ? CuaRa.bao_loi_console : nil
        mo_phien do
          @luot = Luot.tao(cha, khac, moi_truong_do)
          vao_luot(@luot)
          chay_tiep(@luot, chi, thu, loi_mt)
        end
      end
    end

    # Lượt lệnh 2 đã chốt ĐẠT thì đóng lại: lệnh 4, 5, 6 ghi thêm file vào đó sẽ làm kết luận mất hiệu lực (048, FIX-01)
    def chan_lenh_2_da_dat?(dir)
      return false unless ChotLenh2.phai_giu_nguyen?(dir)
      bao("Đây là lượt chụp thử của lệnh 2, đã chốt kết luận. Ghi thêm vào thư mục này sẽ làm kết luận mất hiệu lực, nên không làm gì.\nMuốn có bản sao thì chép cả thư mục bằng tay.")
      true
    end

    # Chạy nốt các trường hợp còn thiếu hoặc bị lỗi của một lượt
    def tiep_tuc(dir)
      return if chan_lenh_2_da_dat?(dir)
      l = Luot.new(dir)
      return unless san_sang?(l.moi_truong['cho_phep_khac'])
      dam_bao_moi_truong(File.dirname(dir)) do
        mo_phien do
          @luot = l
          vao_luot(l)
          chay_tiep(l, nil)
        end
      end
    end

    # Nhật ký API của lượt đánh số tiếp từ số cuối cùng đã có
    def vao_luot(l)
      self.thu_muc_ra = l.dir
      NhatKyApi.bat_dau(NhatKyApi.so_cuoi(l.dir))
    end

    def san_sang?(khac)
      if @dang_chay || @trong_nhip
        bao('Đang có một lượt chạy.')
        return false
      end
      loi = MoiTruong.kiem(khac).reject { |x| x[1] }
      unless loi.empty?
        bao("Chưa chụp được:\n" + loi.map { |n, _, c| "- #{n}: #{c}" }.join("\n"))
        return false
      end
      xin_model_dau!
    end

    def chay_tiep(luot, chi, thu = false, loi_mt = nil)
      xong = luot.ho_so.select { |h| h['trang_thai'] == 'ĐÃ CHỤP' && h['sig01']['dat'] }.map { |h| h['id'] }
      ds = DanhSach.tat_ca.reject { |c| xong.include?(c[:id]) || (chi && !chi.include?(c[:id])) }
      ds = ds.sort_by { |c| chi.index(c[:id]) } if chi # đúng thứ tự danh sách được giao
      viec = ds.map { |c| viec_ca(luot, c) }
      viec << -> { chay_sig02(luot, thu) }
      viec << -> { kiem_lai_plugin(luot) }
      viec = kem_console(viec, loi_mt) if thu
      xong_het = lambda do |bi_dung, sot|
        sot.each { |x| luot.log("LỖI DỌN DẸP. #{x}") }
        next ket_lenh_2(luot, bi_dung, sot) if thu
        BaoCao.viet(luot)
        luot.ky_sha
        t = BaoCao.tong(luot)
        dau = sot.empty? ? (bi_dung ? 'Đã dừng theo yêu cầu.' : 'Xong.') : "Lượt đã kết thúc nhưng CHƯA dọn sạch:\n#{sot.join("\n")}\n"
        bao("#{dau} Đã chụp #{t[:xong].size}/96.\nBước tiếp theo: Sao lưu (BAK-01, BAK-02).\nKết quả: #{luot.dir}")
      end
      hong = thu ? ->(e, sot) { xet_chup_thu(luot, false, sot, e) } : nil
      chay_hang(viec, luot.dir, ten: 'chụp', khi_loi: hong, sau: xong_het) { |_| nil }
      luot
    end

    # Lệnh 2: Console phải ghi được trước ca đầu và sau từng nhịp. Không mốc nào được bỏ qua, vì một lượt bình thường không có gì
    # khác để ghi ra Console, nên không có lỗi chưa có nghĩa là Console còn tốt
    def kem_console(viec, loi_mt)
      viec.each_with_index.map do |v, i|
        lambda do
          if i.zero?
            raise LoiBangChung, "Dừng trước khi chụp: lúc kiểm môi trường, Console không ghi được (#{loi_mt['loai']}, #{loi_mt['so_lan']} lần)" if loi_mt
            thu_console!('bắt đầu')
          end
          v.call
          thu_console!("xong nhịp #{i + 1}/#{viec.size}")
        end
      end
    end

    # Ghi một dòng. Phiên này đã hỏng Console lần nào, kể cả lần không phải dòng này, thì dừng cả lượt
    def thu_console!(moc)
      CuaRa.console("LQD BASE, lệnh 2: #{moc}")
      l = CuaRa.bao_loi_console
      raise LoiBangChung, "Dừng ở mốc \"#{moc}\": Console không ghi được (#{l['loai']}, #{l['so_lan']} lần)" if l
    end

    CHIN_BAI = %w[a b c d e f g h i].freeze

    # Hộp thoại cuối của lệnh 2. Kết luận đã nằm trên đĩa, nên từ đây hộp thoại hỏng cũng không làm đổi kết luận
    def ket_lenh_2(luot, bi_dung, sot)
      kl = xet_chup_thu(luot, bi_dung, sot)
      dau = sot.empty? ? (bi_dung ? 'Đã dừng theo yêu cầu.' : 'Xong.') : "Lượt đã kết thúc nhưng CHƯA dọn sạch:\n#{sot.join("\n")}\n"
      bao_an_toan("#{dau} #{kl}\nKết quả: #{luot.dir}") ||
        ghi_nhat_ky(luot, "Sau khi lập kết luận: không hiện được hộp thoại#{', Console cũng không ghi được' if CuaRa.bao_loi_console}. Kết luận trên đĩa không đổi")
    rescue Exception => e # rubocop:disable Lint/RescueException
      ghi_nhat_ky(luot, "BỊ NGẮT ở bước kết thúc lệnh 2. #{CuaRa.loi(e)}")
      raise
    end

    # Lập và chốt kết luận của lệnh 2 (chot_lenh_2.rb). Thiếu, lỗi, bị dừng hay bị đứt đều là KHÔNG ĐẠT. Trả về câu để báo.
    # Lượt đứt thì không viết báo cáo, như trước
    def xet_chup_thu(luot, bi_dung, sot, loi = nil)
      so = begin
        so_lieu_lenh_2(luot, bi_dung, sot, loi)
      rescue StandardError, NotImplementedError => e
        { 'tom_tat' => 'Không lập được số liệu', 'can' => CHUP_THU, 'ly_do' => ["Không lập được kết luận: #{CuaRa.loi(e)}"] }
      end
      c = ChotLenh2.new(luot, so, bi_dung || (loi && LqdBase.loai_loi(loi) == 'L5')).chay(loi.nil?)
      # Từ đây là thao tác phụ, sau điểm chốt: hỏng thì nói rõ ở hộp thoại, không đụng vào kết luận trên đĩa
      so_loi = CuaRa.so_loi_console.to_i
      phu = []
      phu << 'không ghi được nhật ký chung' unless ghi_nhat_ky(luot, "LỆNH 2 #{c.trang_thai}. #{c.kq['ly_do'].join('; ')}")
      phu << "Console không ghi được (#{CuaRa.loi_console})" if CuaRa.so_loi_console.to_i > so_loi
      phu.empty? ? c.cau : "#{c.cau}\nLƯU Ý, sau khi đã lập kết luận: #{phu.join(', ')}. Kết luận trên đĩa không đổi."
    end

    # Dòng nhật ký chỉ để tra cứu, không ghi được cũng không làm đổi kết luận đã chốt
    def ghi_nhat_ky(luot, text)
      luot.log(text)
      true
    rescue StandardError, NotImplementedError => e
      CuaRa.console("Không ghi được nhật ký: #{CuaRa.loi(e)}")
    end

    # Số liệu của lệnh 2, tính lại từ file đã ghi: đủ các ca đã chốt, và đủ chín bài SIG-02 trên chính BASE-082 của lượt này
    def so_lieu_lenh_2(luot, bi_dung, sot, loi)
      hs = luot.ho_so.map { |h| [h['id'], h] }.to_h
      l = []
      l << "lượt bị đứt: #{CuaRa.chu_loi(loi)}" if loi
      l << 'bị dừng giữa chừng' if bi_dung
      l << 'chưa dọn sạch' unless sot.empty?
      CHUP_THU.each do |id|
        h = hs[id]
        l << "#{id}: #{h ? h['trang_thai'] : 'chưa chụp'}" unless h && h['trang_thai'] == 'ĐÃ CHỤP' && h['sig01']['dat']
      end
      s = BaoCao.moi_nhat(luot.dir, 'SIG-02')
      bai = s ? s['ket_qua'].reject { |r| r['tham_khao'] } : []
      dat = bai.count { |r| r['dat'] == true }
      if s
        l << 'SIG-02 không chạy trên BASE-082' unless s['model'] == SIG02_CA
        l << "SIG-02 phải có đủ chín bài a đến i, có: #{bai.map { |r| r['loi_gai'].to_s[0] }.join(', ')}" unless bai.map { |r| r['loi_gai'].to_s[0] } == CHIN_BAI
        l << "SIG-02 không đạt (#{dat}/9#{", #{s['loi']}" if s['loi']})" unless s['dat'] == true && dat == 9
      else
        l << 'SIG-02 chưa chạy'
      end
      pl = BaoCao.moi_nhat(luot.dir, 'PLUGIN_SAU_KHI_CHUP')
      l << 'chưa kiểm lại hoặc plugin không còn nguyên' unless pl && pl['dat'] == true
      tt = "#{CHUP_THU.count { |id| hs[id] && hs[id]['trang_thai'] == 'ĐÃ CHỤP' && hs[id]['sig01']['dat'] }}/#{CHUP_THU.size} ca, SIG-02 #{dat}/9 bài"
      mt = luot.moi_truong['kiem_moi_truong'] || {}
      l << 'không có kết quả kiểm môi trường đạt' unless mt['dat'] == true
      { 'tom_tat' => tt, 'can' => CHUP_THU, 'ly_do' => l, 'loai_loi' => loi && LqdBase.loai_loi(loi),
        'kiem_moi_truong' => { 'dat' => mt['dat'] == true, 'tom_tat' => mt['tom_tat'], 'thu_muc' => mt['thu_muc'] },
        'ca' => CHUP_THU.map { |id| h = hs[id]; { 'id' => id, 'trang_thai' => h ? h['trang_thai'] : 'CHƯA CHỤP', 'sig01' => h ? h['sig01']['dat'] == true : nil } },
        'sig02' => { 'model' => s && s['model'], 'bai' => bai.map { |r| [r['loi_gai'], r['dat'] == true] } },
        'plugin_con_nguyen' => pl ? pl['dat'] == true : nil, 'chua_don' => sot }
    end

    # Plugin phải còn nguyên sau khi chụp, không chỉ trước khi chụp
    def kiem_lai_plugin(luot)
      kq = MoiTruong.kiem(luot.moi_truong['cho_phep_khac'])
      lay_nhat_ky_buoc
      luot.kiem('PLUGIN_SAU_KHI_CHUP', 'dat' => kq.all? { |x| x[1] }, 'kiem' => kq)
    end

    # Thang sắt có lan can: có đủ group lồng nhau, Component, tag và vật liệu.
    # Đứt ở đâu, kể cả Interrupt, cũng ghi kết quả KHÔNG ĐẠT rồi ném tiếp lỗi gốc
    # bat_buoc: lệnh 2. Không có model đạt thì ghi KHÔNG ĐẠT, không được bỏ qua
    def chay_sig02(luot, bat_buoc = false)
      ca = DanhSach.tat_ca.find { |c| c[:id] == SIG02_CA }
      f = File.join(luot.thu_muc(ca[:id]), "#{ca[:id]}.skp")
      h = luot.ho_so.find { |x| x['id'] == ca[:id] }
      unless File.exist?(f) && h && h['trang_thai'] == 'ĐÃ CHỤP' && h['sig01']['dat']
        ly = "không có model #{SIG02_CA} đạt trong lượt này (#{h ? h['trang_thai'] : 'chưa chụp'}#{', mất file SKP' if h && !File.exist?(f)})"
        luot.kiem('SIG-02', 'model' => SIG02_CA, 'dat' => false, 'loi' => ly, 'ket_qua' => []) if bat_buoc
        return luot.log("SIG-02 #{bat_buoc ? 'KHÔNG ĐẠT' : 'CHƯA CHẠY'}: #{ly}")
      end
      truoc = h['file']['skp']['sha256']
      NhatKyApi.vao(File.join(luot.dir, 'kiem_cong_cu', luot.ten_moi('kiem_cong_cu', 'SIG-02', '_su_kien.jsonl')))
      sig = nil
      da_ghi = false
      begin
        sig = Sig02.new(mo_ban_sao(f, truoc))
        kq = sig.chay
        dong_model
        kq += sig.qua_dia(f, truoc) # mỗi bài tự mở, đóng và xóa bản sao tạm của nó
        nguyen = Ghi.sha(f) == truoc
        luot.kiem('SIG-02', 'model' => ca[:id], 'file_base_khong_doi' => nguyen, 'dat' => nguyen && kq.reject { |r| r['tham_khao'] }.all? { |r| r['dat'] }, 'ban_chep' => lay_ban_chep, 'ket_qua' => kq)
        da_ghi = true
      rescue LoiCongCu
        raise
      rescue StandardError => e
        luot.log("SIG-02 LỖI #{CuaRa.loi(e)}")
        ghi_sig02_hong(luot, ca, f, truoc, sig, e)
        da_ghi = true
        dong_model if dang_giu?
      ensure
        ghi_sig02_hong(luot, ca, f, truoc, sig, $!) unless da_ghi
      end
    end

    def ghi_sig02_hong(luot, ca, file, sha, sig, loi)
      luot.kiem('SIG-02', 'model' => ca[:id], 'dat' => false, 'loi' => CuaRa.loi(loi), 'loai' => loi && LqdBase.loai_loi(loi),
                          'chan_doan' => loi.is_a?(LoiCongCu) ? loi.du_lieu : nil, 'file_base_khong_doi' => Ghi.sha(file) == sha, 'ket_qua' => sig ? sig.ket_qua : [])
    rescue StandardError => e
      CuaRa.console("Không ghi được kết quả SIG-02: #{CuaRa.loi(e)}")
    end

    # ---------- Sao lưu ----------
    CAN = { 'SKP' => %w[skp], 'Hình ảnh' => %w[anh_iso anh_tren], 'Thông số' => %w[thong_so du_lieu chu_ky], 'Nhật ký' => %w[log su_kien], 'Đối chiếu' => %w[delta mo_lai] }.freeze

    # Bằng chứng SIG-01 của từng SKP bắt buộc, tính lại từ danh sách khác biệt trong _delta.json và _mo_lai.json.
    # Không tin cờ "dat"
    def thieu_sig01(ca, h, dir)
      s = h['sig01'] || {}
      l = []
      l << 'SIG-01 không đạt' unless s['dat'] == true
      doc = ->(k) { (f = h['file'][k]) && File.exist?(p = File.join(dir, f['ten'])) ? Ghi.doc_json(p)['file'] || {} : {} }
      delta, mo_lai = doc['delta'], doc['mo_lai']
      skp_can(ca).each do |k|
        f = h['file'][k]
        loi_doc_lai((s['mo_lai'] || {})[k]).each { |x| l << "bằng chứng SIG-01 của #{k}: #{x}" }
        loi_doc_lai(mo_lai[k]).each { |x| l << "_mo_lai.json của #{k}: #{x}" } if s['mo_lai'] && s['mo_lai'][k]
        l << "bằng chứng SIG-01 của #{k} không thuộc file đang có" if f && [(s['mo_lai'] || {})[k], mo_lai[k]].compact.any? { |r| r['sha256'] != f['sha256'] }
        tinh_lai_delta(delta[k]).each { |x| l << "_delta.json của #{k}: #{x}" }
      end
      l
    end

    def tinh_lai_delta(d)
      return ['không có kết quả delta'] unless d && d['khac_biet'].is_a?(Array) && d['s2_khac_biet'].is_a?(Array)
      l = []
      l << "dòng #{d['dong'].inspect} không được phép" unless [1, 2, 3].include?(d['dong'])
      ngoai = d['khac_biet'].reject { |x| d['dong'] == 2 && ChupTrangThai.cho_gsu?(x) }
      l << "#{ngoai.size} khác biệt ngoài dự kiến" unless ngoai.empty?
      l << "hai lần đọc chữ ký khác nhau ở #{d['s2_khac_biet'].size} chỗ" unless d['s2_khac_biet'].empty?
      l
    end

    def bak01(luot)
      thieu = []
      hs = luot.ho_so
      DanhSach.tat_ca.each do |c|
        h = hs.find { |x| x['id'] == c[:id] }
        next thieu << "#{c[:id]}: chưa chụp" unless h
        thieu << "#{c[:id]}: trạng thái #{h['trang_thai']}" unless h['trang_thai'] == 'ĐÃ CHỤP'
        CAN.each do |loai, ks|
          ks += %w[skp_truoc] if loai == 'SKP' && c[:truoc]
          ks += %w[chu_ky_truoc] if loai == 'Thông số' && c[:truoc]
          ks.each do |k|
            f = h['file'][k]
            p = f && File.join(luot.thu_muc(c[:id]), f['ten'])
            thieu << "#{c[:id]}: thiếu #{loai} (#{k})" unless p && File.exist?(p)
            thieu << "#{c[:id]}: #{f['ten']} sai SHA256" if p && File.exist?(p) && Ghi.sha(p) != f['sha256']
          end
        end
        thieu.concat(thieu_sig01(c, h, luot.thu_muc(c[:id])).map { |x| "#{c[:id]}: #{x}" })
        nk = File.join(luot.thu_muc(c[:id]), "#{c[:id]}_su_kien.jsonl")
        thieu.concat(NhatKyApi.kiem([nk], c[:truoc] ? 8 : 5).map { |x| "#{c[:id]}: nhật ký API: #{x}" }) if File.exist?(nk)
      end
      rbz = File.join(luot.dir, 'goc', RBZ)
      thieu << 'RBZ gốc thiếu hoặc sai SHA256' unless File.exist?(rbz) && Ghi.sha(rbz) == MoiTruong.manifest[RBZ]
      thieu << 'Thiếu nhật ký chung' unless File.exist?(File.join(luot.dir, 'nhat_ky.log'))
      thieu << 'Thiếu file SHA256SUMS' unless luot.sha_moi_nhat
      luot.kiem('BAK-01', 'dat' => thieu.empty?, 'tom_tat' => thieu.empty? ? 'Đủ sáu loại cho 96 trường hợp' : "#{thieu.size} chỗ thiếu", 'thieu' => thieu)
      thieu.empty?
    end

    def sao_luu(dir, noi_hai)
      raise 'Đang có một lượt chạy.' if @dang_chay
      return if chan_lenh_2_da_dat?(dir)
      khoa = Khoa.giu(dir)
      sao_luu_trong_khoa(dir, noi_hai)
    ensure
      Khoa.nha(khoa) if khoa
    end

    def sao_luu_trong_khoa(dir, noi_hai)
      luot = Luot.new(dir)
      a = bak01(luot)
      dich = File.join(noi_hai, luot.id)
      return bao("Đã có #{dich}. Không ghi đè, hãy chọn nơi khác.") if File.exist?(dich)
      return bao('Nơi sao lưu phải nằm ngoài thư mục kết quả.') if "#{File.expand_path(noi_hai)}/".start_with?("#{File.expand_path(dir)}/")
      ds = Ghi.liet_ke(dir)
      ds.each { |f| Ghi.chep(File.join(dir, f), File.join(dich, f)) }
      ky = luot.sha_moi_nhat || {}
      sai = ds.reject { |f| Ghi.sha(File.join(dich, f)) == Ghi.sha(File.join(dir, f)) }
      sai |= ky.reject { |f, h| File.exist?(File.join(dich, f)) && Ghi.sha(File.join(dich, f)) == h }.keys
      ok = sai.empty? && !ky.empty?
      luot.kiem('BAK-02', 'dat' => ok, 'noi' => dich, 'so_file' => ds.size, 'sai' => sai, 'tom_tat' => "#{ds.size - sai.size}/#{ds.size} file trùng SHA256")
      BaoCao.viet(luot)
      bao("BAK-01: #{BaoCao.giai_doan(a)}\nBAK-02: #{BaoCao.giai_doan(ok)}\nBản sao: #{dich}\nBước tiếp theo: BAK-03.")
    end

    # ---------- BAK-03 (mục 6.5) ----------
    def bak03(dir, ban_sao)
      return if chan_lenh_2_da_dat?(dir)
      luot = Luot.new(dir)
      return bao('Hai thư mục không cùng một lượt chụp, hoặc bạn đã chọn trùng một thư mục.') if File.basename(ban_sao) != luot.id || File.expand_path(ban_sao) == File.expand_path(dir)
      raise 'Đang có một lượt chạy.' if @dang_chay
      thieu = thieu_bak03(luot, ban_sao)
      unless thieu.empty?
        luot.kiem('BAK-03', 'dat' => false, 'ban_sao' => ban_sao, 'tom_tat' => "#{thieu.size} chỗ thiếu, chưa mở file nào", 'thieu' => thieu, 'ket_qua' => [])
        return bao("BAK-03: KHÔNG ĐẠT\n#{thieu.size} chỗ thiếu, chưa mở file nào. Danh sách đủ ở kiem_cong_cu.\n#{thieu.first(5).join("\n")}")
      end
      return unless san_sang?(luot.moi_truong['cho_phep_khac'])
      dam_bao_moi_truong(File.dirname(dir)) { mo_phien { vao_luot(luot); chay_bak03(luot, ban_sao) } }
    end

    # Mọi cặp SKP bắt buộc, theo danh sách 96 ca, không theo hồ sơ
    def cap_bak03
      DanhSach.tat_ca.flat_map { |c| skp_can(c).map { |k| [c, k] } }
    end

    # Vòng kiểm file: chưa mở gì. Liệt kê mọi chỗ thiếu trong một lần
    def thieu_bak03(luot, ban_sao)
      hs = luot.ho_so.map { |h| [h['id'], h] }.to_h
      cap_bak03.flat_map do |ca, k|
        id = ca[:id]
        h = hs[id]
        next ["#{id}: không có hồ sơ"] unless h
        f, c = h['file'][k], h['file'][k.sub('skp', 'chu_ky')]
        next ["#{id}: hồ sơ không có #{k}"] unless f
        next ["#{id}: hồ sơ không có chữ ký của #{k}"] unless c
        { 'bản gốc' => luot.dir, 'bản sao lưu' => ban_sao }.flat_map do |ten, goc|
          [f, c].map do |x|
            p = File.join(goc, 'truong_hop', id, x['ten'])
            next "#{id}: #{ten} thiếu #{x['ten']}" unless File.exist?(p)
            "#{id}: #{ten} sai SHA256 ở #{x['ten']}" unless Ghi.sha(p) == x['sha256']
          end
        end.compact
      end.uniq
    end

    def chay_bak03(luot, ban_sao)
      hs = luot.ho_so.map { |h| [h['id'], h] }.to_h
      kq = []
      NhatKyApi.vao(File.join(luot.dir, 'kiem_cong_cu', luot.ten_moi('kiem_cong_cu', 'BAK-03', '_su_kien.jsonl')))
      cap = cap_bak03
      viec = cap.map { |ca, k| -> { bak03_mot_cap(luot, ban_sao, ca, k, hs[ca[:id]], kq) } }
      ghi = lambda do |them|
        chua = cap.drop(kq.size).map { |ca, k| { 'id' => ca[:id], 'file' => k, 'dat' => nil, 'trang_thai' => 'CHƯA KIỂM' } }
        dat = kq.count { |r| r['dat'] }
        luot.kiem('BAK-03', { 'ban_sao' => ban_sao, 'tom_tat' => "#{dat}/#{cap.size} cặp SKP trùng chữ ký#{", #{chua.size} cặp chưa kiểm" unless chua.empty?}", 'ket_qua' => kq + chua }.merge(them))
      end
      hong = lambda do |e, sot|
        ghi.call('dat' => false, 'loi' => CuaRa.loi(e), 'loai' => LqdBase.loai_dut(e), 'loi_don_dep' => sot)
        next unless e.is_a?(StandardError) || e.is_a?(NotImplementedError)
        BaoCao.viet(luot)
        bao("BAK-03: KHÔNG ĐẠT\nĐã dừng: #{CuaRa.chu_loi(e)}\nCác cặp còn lại CHƯA KIỂM.#{"\nCHƯA dọn sạch:\n#{sot.join("\n")}" unless sot.empty?}")
      end
      het = lambda do |bi_dung, sot|
        ok = !bi_dung && sot.empty? && kq.size == cap.size && kq.all? { |r| r['dat'] }
        ghi.call('dat' => ok, 'loi_don_dep' => sot, 'bi_dung' => bi_dung)
        BaoCao.viet(luot)
        luot.ky_sha
        bao("BAK-03: #{BaoCao.giai_doan(ok)}")
      end
      chay_hang(viec, luot.dir, ten: 'BAK-03', khi_loi: hong, tu_bao: true, sau: het) { |_| nil }
    end

    # Một cặp, một nhịp: SHA256 cả hai, mở bản gốc, đọc, đóng, mở bản sao lưu, đọc, so trong bộ nhớ, đóng.
    # Mỗi lúc chỉ một model mở. Sai bước nào thì dừng BAK-03, không mở file còn lại
    def bak03_mot_cap(luot, ban_sao, ca, k, h, kq)
      id = ca[:id]
      r = { 'id' => id, 'file' => k, 'dat' => false, 'buoc' => 'kiểm SHA256' }
      kq << r
      lay_ban_chep
      f, c = h['file'][k], h['file'][k.sub('skp', 'chu_ky')]
      goc, sao = [luot.dir, ban_sao].map { |d| File.join(d, 'truong_hop', id, f['ten']) }
      sha = [goc, sao].map { |p| Ghi.sha(p) }
      raise LoiBangChung, "#{id}, #{k}: SHA256 bản gốc hoặc bản sao lưu không khớp hồ sơ" unless sha == [f['sha256']] * 2
      { 'bản gốc' => [goc, luot.dir, nil], 'bản sao lưu' => [sao, ban_sao, :goc] }.each do |ten, (p, dir, so)|
        r['buoc'] = "mở #{ten}"
        x = kiem_mo_lai(p, Ghi.doc_json(File.join(dir, 'truong_hop', id, c['ten'])), id, f['sha256'], goc: so && r.delete(:goc))
        r[:goc] = @doc_cuoi unless so
        r[ten] = x
        l = loi_doc_lai(x, !so.nil?)
        raise LoiBangChung, "#{id}, #{k}, #{ten}: #{l.join('; ')}" unless l.empty?
      end
      r['buoc'] = 'xong'
      r['dat'] = true
    ensure
      if r
        r.delete(:goc) # dữ liệu gốc chỉ sống trong nhịp này
        r['ban_chep'] = lay_ban_chep
      end
      @doc_cuoi = nil
    end

    # ---------- Đối chiếu hai lượt: chỉ đọc file, ghi ra thư mục mới ----------
    def doi_chieu(dir_a, dir_b, phep_file = nil)
      a, b = Luot.new(dir_a), Luot.new(dir_b)
      phep = phep_file ? Ghi.doc_json(phep_file) : []
      kq = DanhSach.tat_ca.map do |c|
        f = [a, b].map { |l| File.join(l.thu_muc(c[:id]), "#{c[:id]}_chu_ky.json") }
        next { 'id' => c[:id], 'dat' => false, 'thieu' => true, 'khac_biet' => [] } unless f.all? { |x| File.exist?(x) }
        so = ChuKy.so(Ghi.doc_json(f[0]), Ghi.doc_json(f[1]), c[:id], phep)
        { 'id' => c[:id], 'dat' => so.none? { |d| d['nhan'] != 'CHỦ ĐÍCH' }, 'khac_biet' => so }
      end
      dich = File.join(File.dirname(dir_b), "DOI_CHIEU_#{Time.now.strftime('%Y%m%d_%H%M%S')}_#{rand(16**4).to_s(16).rjust(4, '0')}")
      Dir.mkdir(dich)
      Ghi.json(File.join(dich, 'doi_chieu.json'), 'A' => a.id, 'B' => b.id, 'phep' => phep, 'nguon' => BaoCao.nhan_nguon, 'ket_qua' => kq)
      l = ["# Đối chiếu #{a.id} (A) và #{b.id} (B)", '', "Nguồn: **#{BaoCao.nhan_nguon}**", '', "Trùng: #{kq.count { |r| r['dat'] }}/96. Ảnh không dùng để so vì phụ thuộc card màn hình.", '']
      kq.reject { |r| r['dat'] && r['khac_biet'].empty? }.each do |r|
        l << "## #{r['id']}" << ''
        l << 'Thiếu chữ ký ở một trong hai lượt.' if r['thieu']
        r['khac_biet'].first(30).each { |d| d = CuaRa.sach(d); l << "- **#{d['nhan']}** #{d['cho']}: #{d['loai']} #{d['khoa']}. A: `#{rut(d['a'])}`. B: `#{rut(d['b'])}`" }
        l << "Còn #{r['khac_biet'].size - 30} dòng, đủ ở doi_chieu.json." if r['khac_biet'].size > 30
        l << ''
      end
      Ghi.moi(File.join(dich, 'DOI_CHIEU.md'), l.join("\n") + "\n")
      dich
    end

    def rut(v)
      s = JSON.generate([v])[1..-2]
      s.size > 160 ? "#{s[0, 160]}…" : s
    end

    # ---------- Bảng lệnh ----------
    CHUP_THU = %w[BASE-001 BASE-064 BASE-085 BASE-087 BASE-082].freeze # chốt ở trao_doi/036. BASE-082 cuối cùng, SIG-02 chạy ngay sau nó
    LENH = ['1. Kiểm môi trường', '2. Chụp thử 5 trường hợp', '3. Chụp đủ 96 trường hợp', '4. Tiếp tục lượt bị dừng',
            '5. Sao lưu, chạy BAK-01 và BAK-02', '6. Chạy BAK-03', '7. Đối chiếu hai lượt', '8. Dừng sau trường hợp đang chạy', '9. Tạo bản công khai của một lượt'].freeze

    def bang_lenh
      r = CuaRa.hop_nhap(['Việc cần làm'], [LENH[0]], [LENH.join('|')], 'LQD BASE')
      return unless r
      return bao('Đang có một lượt chạy. Chỉ dùng được lệnh 8 để dừng.') if @dang_chay && !r[0].start_with?('8')
      chon = ->(t) { d = UI.select_directory(title: t); d && d.dup.force_encoding('UTF-8').tr('\\', '/') }
      case r[0][0].to_i
      when 1
        kq = MoiTruong.kiem
        ly = ModelDau.ly_do(Sketchup.active_model)
        kq << ['Model đang mở là model trống', ly.empty?, ly.join('; ')]
        bang = kq.map { |n, d, c| "#{d ? 'ĐẠT' : 'KHÔNG ĐẠT'}  #{n}  #{c}" }.join("\n")
        return bao(bang) unless kq.all? { |x| x[1] }
        noi = chon['Chọn nơi lưu bằng chứng kiểm môi trường']
        return unless noi && xin_model_dau!
        @moi_truong_do = nil # lệnh 1 luôn đo lại
        dam_bao_moi_truong(noi) { bao("#{bang}\nĐẠT  Kiểm môi trường: #{moi_truong_do['tom_tat']}\n#{moi_truong_do['cau_don']}\nBằng chứng: #{moi_truong_do['thu_muc']}\nChỉ có giá trị cho lần mở SketchUp này.") }
      when 2 then (d = chon['Chọn nơi lưu kết quả']) && chup(d, chi: CHUP_THU, thu: true)
      when 3 then (d = chon['Chọn nơi lưu kết quả']) && chup(d)
      when 4 then (d = chon['Chọn thư mục BASE_... cần chạy tiếp']) && tiep_tuc(d)
      when 5
        d = chon['Chọn thư mục kết quả BASE_...']
        n = d && chon['Chọn nơi sao lưu thứ hai, nên là ổ khác']
        n && sao_luu(d, n)
      when 6
        d = chon['Chọn thư mục kết quả gốc BASE_...']
        n = d && chon['Chọn thư mục BASE_... ở nơi sao lưu']
        n && bak03(d, n)
      when 7
        d = chon['Chọn lượt A']
        n = d && chon['Chọn lượt B']
        n && bao("Đã ghi: #{doi_chieu(d, n)}")
      when 8 then dung
      when 9
        d = chon['Chọn thư mục kết quả BASE_...']
        n = d && chon['Chọn nơi ghi bản công khai']
        n && bao("Đã ghi bản công khai: #{CongKhai.tao(d, n)}")
      end
    rescue StandardError => e
      CuaRa.console(e.backtrace.first(6))
      bao("Lỗi: #{CuaRa.chu_loi(e)}")
    end
  end
end
