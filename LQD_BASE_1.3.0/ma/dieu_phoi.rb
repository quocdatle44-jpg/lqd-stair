# encoding: UTF-8
# Điều phối: mỗi trường hợp chạy trên một model mới, lưu bản sao, đọc lại từ bản sao tạm
module LqdBase
  # Lỗi lưu model: dừng cả lượt, không bỏ qua để chạy ca kế tiếp
  class LoiLuu < StandardError; end
  # Một SKP đã lưu mà không mở lại được
  class LoiMoFile < StandardError; end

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

    def self.tao(cha, khac, dac_tinh = nil)
      id = "BASE_#{Time.now.strftime('%Y%m%d_%H%M%S')}_#{Digest::SHA256.hexdigest("#{Time.now.to_f}#{rand}")[0, 6]}"
      dir = File.join(cha, id)
      Dir.mkdir(dir) # đã có thì báo lỗi
      %w[truong_hop goc kiem_cong_cu thu_vien_rieng].each { |d| Dir.mkdir(File.join(dir, d)) }
      Ghi.json(File.join(dir, 'moi_truong.json'), MoiTruong.thong_tin.merge(luot: id, cho_phep_khac: khac, dac_tinh_model: dac_tinh, kiem: MoiTruong.kiem(khac)))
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

    def thu_vien
      d = File.join(@dir, 'thu_vien_rieng')
      %w[Song TayVin Tru].each { |c| FileUtils.mkdir_p(File.join(d, c)) }
      d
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
      if File.exist?(d)
        n = 1
        n += 1 while File.exist?("#{d}.loi_#{n}")
        File.rename(d, "#{d}.loi_#{n}")
      end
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
      File.open(File.join(@dir, 'nhat_ky.log'), 'ab') { |f| f.write("#{Time.now.strftime('%F %T')}  #{text}\n".dup.force_encoding('BINARY')) }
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

    # ---------- Hàng đợi: mỗi việc một nhịp để SketchUp kịp vẽ ----------
    # Mọi đường thoát (xong, dừng, StandardError, Interrupt) đều qua ensure: đóng model của
    # công cụ nếu chắc chắn, dọn file tạm, nhả khóa, bỏ @dang_chay.
    # khi_loi: ghi kết quả không đạt cho lượt bị đứt
    def chay_hang(viec, dir, khi_loi: nil, &xong)
      raise 'Đang có một lượt chạy.' if @dang_chay
      khoa = Khoa.giu(dir)
      @dang_chay = true
      @dung = false
      tong = viec.size
      nhip = lambda do
        da = false
        UI.start_timer(0.05, false) do
          next if da # SketchUp có thể gọi lại timer khi đang mở hộp thoại
          da = true
          tiep = false
          loi = nil
          sot = []
          begin
            dong_cua_so_su_kien
            if @dung || viec.empty?
              xong.call(@dung)
            else
              Sketchup.status_text = "LQD BASE: #{tong - viec.size + 1}/#{tong}. Đừng thao tác trong SketchUp."
              kiem_so_huu! # người dùng có thể đã mở hoặc sửa model giữa hai nhịp
              viec.shift.call
              nhip.call
              tiep = true
            end
          rescue Exception => e # rubocop:disable Lint/RescueException
            loi = e
          ensure
            sot = giai_phong(khoa) unless tiep
          end
          bao_dut(loi, dir, sot, khi_loi) if loi
          bao("Lượt đã kết thúc nhưng chưa dọn sạch:\n#{sot.join("\n")}") if loi.nil? && !sot.empty?
        end
      end
      begin
        nhip.call
      rescue Exception # rubocop:disable Lint/RescueException
        giai_phong(khoa)
        raise
      end
    end

    # Từng bước nằm trong ensure của bước trước, nên bước này lỗi thì bước sau vẫn chạy.
    # Trả về những thứ chưa dọn được
    def giai_phong(khoa)
      sot = []
      begin
        lech = @cua_minh ? lech_so_huu : ['chưa nhận model']
        lech.empty? ? dong_model : sot.concat(model_con_mo)
      rescue StandardError => e
        sot << "Không đóng được model: #{e.message}"
      ensure
        begin
          sot.concat(don_tam.map { |f| "Còn file tạm: #{f}" })
        ensure
          begin
            Khoa.nha(khoa)
          ensure
            @dang_chay = false
            ket_phien
          end
        end
      end
      sot
    end

    def model_con_mo
      (@model_tam || []).select(&:con_mo?).map { |t| "Model tạm còn mở: #{t.path}" }
    end

    # Lỗi không bị nuốt: ghi nhật ký, ghi kết quả không đạt, báo người dùng.
    # Interrupt và lỗi hệ thống được ném tiếp sau khi đã giải phóng
    def bao_dut(loi, dir, sot, khi_loi)
      ten = "#{loi.class}: #{loi.message}"
      begin
        Luot.new(dir).log("LƯỢT BỊ ĐỨT. #{ten}#{sot.map { |x| ". #{x}" }.join}")
        khi_loi.call(loi) if khi_loi
      rescue StandardError => e
        puts "Không ghi được nhật ký: #{e.message}"
      end
      puts "#{ten}\n#{(loi.backtrace || []).first(8).join("\n")}", sot
      raise loi unless loi.is_a?(StandardError)
      bao("Dừng vì lỗi: #{loi.message}\n#{sot.map { |x| "#{x}\n" }.join}Lượt này CHƯA hoàn thành. Các trường hợp đã xong vẫn còn, dùng lệnh 4 để chạy nốt.")
    end

    def dung
      @dung = true
    end

    def bao(text)
      UI.messagebox(text)
    end

    # Đọc lại một SKP đã lưu qua bản sao tạm. sha_luu: SHA256 ngay sau khi lưu
    def kiem_mo_lai(path, chu_ky, id, sha_luu)
      m = mo_ban_sao(path)
      truoc = m.modified? ? true : false
      so = ChuKy.so(chu_ky, ChuKy.doc(m), id)
      sau = m.modified? ? true : false
      sha = Ghi.sha(path)
      { 'mo_duoc' => true, 'khac_biet' => so, 'modified_truoc_doc' => truoc, 'modified_sau_doc' => sau,
        'sha256' => sha, 'file_khong_doi' => sha == sha_luu }
    end

    # Các SKP bắt buộc phải có và phải đọc lại
    def skp_can(ca)
      ca[:truoc] ? %w[skp skp_truoc] : %w[skp]
    end

    # Lý do bằng chứng đọc lại của một SKP không đạt. Rỗng là đạt.
    # khac_biet là danh sách, hoặc số lượng khi đọc từ hồ sơ
    def loi_doc_lai(r)
      return ['không có kết quả đọc lại'] unless r
      so = r['khac_biet'].is_a?(Array) ? r['khac_biet'].size : r['khac_biet']
      l = []
      l << 'không mở được' unless r['mo_duoc'] == true
      l << "sai chữ ký (#{so.inspect} khác biệt)" unless so == 0
      l << 'SHA256 đã đổi' unless r['file_khong_doi'] == true
      l << 'model đã bị đánh dấu sửa ngay khi mở, không chứng minh được phép đọc vô hại' unless r['modified_truoc_doc'] == false
      l << 'phép đọc làm model bị đánh dấu sửa' if r['modified_truoc_doc'] == false && r['modified_sau_doc'] != false
      l
    end

    # Không tạo được bản sao thì dừng cả lượt, không chuyển sang lưu model đang mở
    def luu(model, path)
      Ghi.khoa(luu_ban_sao(model, path))
    end

    def luu_ban_sao(model, path)
      raise LoiLuu, "Đã có #{File.basename(path)}, không ghi đè" if File.exist?(path)
      cu = model.path.to_s
      begin
        ok = model.save_copy(path)
      rescue StandardError => e
        raise LoiLuu, "save_copy báo lỗi với #{File.basename(path)}: #{e.message}"
      end
      raise LoiLuu, "save_copy không tạo được #{File.basename(path)}" unless ok && File.size?(path)
      raise LoiLuu, "save_copy làm đổi đường dẫn của model đang mở: #{model.path}" unless model.path.to_s == cu
      path
    end

    # Thử trước khi chụp: lưu bản sao từ model chưa lưu, mở lại được, đóng được.
    # Đồng thời ghi lại cách SketchUp thật xử lý danh tính model, để có bằng chứng thay cho suy đoán
    def thu_luu_ban_sao
      bat_dau_phien!
      @nhat_ky_su_kien = []
      m0 = Sketchup.active_model
      l0 = m0.layers[0]
      f = File.join(tam, 'thu_save_copy.skp')
      luu_ban_sao(m0, f)
      m1 = mo_ban_sao(f)
      l1 = m1.layers[0]
      on_dinh = 3.times.map { ChuKy.van_tay(m1) }.uniq.size == 1
      lech = lech_so_huu
      m2 = dong_model
      @dac_tinh = { 'dung_lai_doi_tuong_model' => m0.equal?(m1) || m1.equal?(m2), 'moc_cu_het_hieu_luc' => !l0.valid? && !l1.valid?,
                    'van_tay_on_dinh' => on_dinh, 'lech_khi_khong_ai_dong_vao' => lech, 'su_kien' => @nhat_ky_su_kien.first(20) }
      raise "Dấu nhận biết model không ổn định: #{lech.join('; ')}" unless on_dinh && lech.empty?
      ['Lưu bản sao bằng save_copy, mở lại, đóng được', true, "Đặc tính model: #{JSON.generate(@dac_tinh)}"]
    rescue StandardError => e
      begin
        dong_model if @cua_minh && cua_minh? && !Sketchup.active_model.path.to_s.empty?
      rescue StandardError => e2
        ghi_su_co("Không đóng được model thử: #{e2.message}")
      end
      ['Lưu bản sao bằng save_copy, mở lại, đóng được', false, e.message]
    ensure
      con = don_tam
      ghi_su_co("Còn file tạm: #{con.join(', ')}") unless con.empty?
      ket_phien
    end

    def dac_tinh
      @dac_tinh
    end

    HUONG = { 'iso' => [[-1.0, -1.4, 0.9], [0, 0, 1]], 'tren' => [[0, 0, 1.0], [0, 1, 0]] }.freeze

    # Ảnh song song, khung tính từ hộp bao nên không phụ thuộc cỡ cửa sổ
    def chup_anh(model, dir, id)
      HUONG.map do |ten, (h, len)|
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
    def viec_ca(luot, ca)
      tt = nil
      [
        -> { tt = { ca: ca, dir: luot.mo_ca(ca[:id]), log: [], file: {}, sha: {}, bat_dau: Time.now }; model_moi },
        -> { an_toan(luot, tt) { trong_luc_sua { dung_ca(luot, tt) } } },
        -> { an_toan(luot, tt) { doc_lai(luot, tt) } unless tt[:loi] },
        -> { ghi_ho_so(luot, tt) }
      ]
    end

    def an_toan(luot, tt)
      yield
    rescue LoiLuu, LoiSoHuu, GiaoDien::LoiGiaoDien => e
      luot.log("#{tt[:ca][:id]} DỪNG CẢ LƯỢT: #{e.message}")
      raise
    rescue StandardError, NotImplementedError => e
      tt[:loi] = "#{e.class}: #{e.message}"
      tt[:log] << ['LỖI', "#{tt[:loi]}\n  #{e.backtrace.first(6).join("\n  ")}"]
      luot.log("#{tt[:ca][:id]} LỖI #{tt[:loi]}")
    end

    def dung_ca(luot, tt)
      id = tt[:ca][:id]
      m = Sketchup.active_model
      f = ->(duoi) { File.join(tt[:dir], "#{id}#{duoi}") }
      truoc = lambda do
        tt[:chu_ky_truoc] = ChuKy.doc(m)
        luu(m, f['_truoc.skp'])
        tt[:sha]['skp_truoc'] = Ghi.sha(f['_truoc.skp'])
        tt[:file]['skp_truoc'] = f['_truoc.skp']
        tt[:file]['chu_ky_truoc'] = Ghi.moi(f['_truoc_chu_ky.json'], JSON.generate(tt[:chu_ky_truoc]))
      end
      th = ThucHien.new(tt[:ca], tt[:log], luot.thu_vien, truoc)
      GiaoDien.chay(luot.thu_vien, tt[:log]) { th.chay }
      raise "Bản trước khi sửa #{tt[:ca][:truoc] ? 'chưa được lưu' : 'không có trong danh sách'}" if tt[:ca][:truoc] != tt[:file].key?('skp_truoc')
      tt[:bang_chung] = th.bang_chung
      a = ChuKy.doc(m)
      tt[:hai_lan] = ChuKy.so(a, ChuKy.doc(m), id)
      tt[:chu_ky] = a
      tt[:file].merge!(chup_anh(m, tt[:dir], id))
      luu(m, f['.skp'])
      tt[:sha]['skp'] = Ghi.sha(f['.skp'])
      tt[:file]['skp'] = f['.skp']
      du = m.entities.select { |e| e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance) }.map do |e|
        { 'ten' => e.name.to_s, 'persistent_id' => e.persistent_id }.merge(%w[data rail free].map { |k| [k, e.get_attribute('LQD_Stair', k)] }.to_h)
      end
      tt[:file]['chu_ky'] = Ghi.moi(f['_chu_ky.json'], JSON.generate(a))
      tt[:file]['du_lieu'] = Ghi.json(f['_du_lieu.json'], 'id' => id, 'ghi_chu' => 'Nguyên văn các khóa trong từ điển LQD_Stair, null là không có khóa', 'doi_tuong' => du)
      kt = tt[:ca].reject { |k, _| [:cach].include?(k) }
      kt = kt.merge(mat_bang_mm: MatBang.lay(kt[:mat_bang], **kt[:kich_thuoc])[0]) if kt[:mat_bang]
      tt[:file]['thong_so'] = Ghi.json(f['_thong_so.json'], kt.merge(o_da_nhap: tt[:log].select { |k, _| k == 'NHẬP' }.map(&:last)))
    end

    # SIG-01, phần sau khi lưu, đóng, mở lại: MỌI SKP bắt buộc, kể cả _truoc.skp.
    # So với chữ ký đã ghi ra file, không so với bản trong bộ nhớ
    def doc_lai(_luot, tt)
      tt[:mo_lai] = {}
      skp_can(tt[:ca]).reverse_each do |k|
        ck = tt[:file][k.sub('skp', 'chu_ky')]
        raise "Thiếu file bắt buộc: #{k}" unless tt[:file][k] && File.exist?(tt[:file][k])
        raise "Thiếu chữ ký bắt buộc của #{k}" unless ck && File.exist?(ck)
        tt[:mo_lai][k] = kiem_mo_lai(tt[:file][k], Ghi.doc_json(ck), tt[:ca][:id], tt[:sha][k])
      end
    end

    # Lý do SIG-01 không đạt. Rỗng là đạt
    def ly_do_sig01(tt)
      l = []
      l << 'trường hợp bị lỗi' if tt[:loi]
      l << 'đọc hai lần liên tiếp cho kết quả khác nhau' unless tt[:hai_lan] && tt[:hai_lan].empty?
      skp_can(tt[:ca]).each { |k| loi_doc_lai((tt[:mo_lai] || {})[k]).each { |x| l << "#{k}: #{x}" } }
      l
    end

    def ghi_ho_so(luot, tt)
      ca = tt[:ca]
      id = ca[:id]
      dau = "Lượt: #{luot.id}\nTrường hợp: #{id} #{ca[:ma]}\n#{ca[:mo_ta]}\nNguồn: #{BaoCao.nhan_nguon}\nBắt đầu: #{tt[:bat_dau].strftime('%F %T')}\n\n"
      tt[:file]['log'] = Ghi.moi(File.join(tt[:dir], "#{id}_log.txt"), dau + tt[:log].map { |k, v| "[#{k}] #{v}\n" }.join)
      thieu = tt[:file].reject { |_, p| File.exist?(p) }.keys
      tt[:loi] ||= "Mất file sau khi ghi: #{thieu.join(', ')}" unless thieu.empty?
      mo_lai = tt[:mo_lai] || {}
      kb = (tt[:hai_lan] || []) + mo_lai.flat_map { |k, r| r['khac_biet'].map { |d| d.merge('file' => k) } }
      ly_do = ly_do_sig01(tt)
      h = { 'luot' => luot.id, 'id' => id, 'nhom' => ca[:nhom], 'ma' => ca[:ma], 'mo_ta' => ca[:mo_ta],
            'trang_thai' => tt[:loi] ? 'LỖI' : 'ĐÃ CHỤP', 'loi' => tt[:loi], 'nguon' => BaoCao.nhan_nguon,
            'sig01' => { 'dat' => ly_do.empty?, 'ly_do' => ly_do, 'can_doc_lai' => skp_can(ca), 'khac_biet' => kb.first(50),
                         'mo_lai' => mo_lai.map { |k, r| [k, r.merge('khac_biet' => r['khac_biet'].size)] }.to_h },
            'bang_chung' => tt[:bang_chung] || {},
            'giay' => (Time.now - tt[:bat_dau]).round(1),
            'file' => tt[:file].select { |_, p| File.exist?(p) }.map { |k, p| [k, { 'ten' => File.basename(p), 'sha256' => Ghi.sha(p) }] }.to_h }
      Ghi.json(File.join(tt[:dir], "#{id}_ho_so.json"), h)
      luot.log("#{id} #{ca[:ma]} #{h['trang_thai']} SIG-01=#{ly_do.empty? ? 'đạt' : "không đạt (#{ly_do.join('; ')})"} #{h['giay']}s")
    end

    # Bắt đầu lượt mới
    def chup(cha, chi: nil, khac: false)
      loi = MoiTruong.kiem(khac).reject { |x| x[1] }
      return bao("Chưa chụp được:\n" + loi.map { |n, _, c| "- #{n}: #{c}" }.join("\n")) unless loi.empty?
      return bao('Hãy lưu và đóng model đang mở, tạo model mới rồi chạy lại. Công cụ sẽ đóng model hiện tại mà không lưu.') unless MoiTruong.mo_hinh_an_toan?
      ten, dat, vi = thu_luu_ban_sao
      return bao("Chưa chụp được:\n- #{ten}: #{vi}") unless dat
      chay_tiep(Luot.tao(cha, khac, dac_tinh), chi)
    end

    # Chạy nốt các trường hợp còn thiếu hoặc bị lỗi của một lượt
    def tiep_tuc(dir)
      return bao('Hãy tạo model mới, chưa sửa gì, rồi chạy lại.') unless MoiTruong.mo_hinh_an_toan?
      luot = Luot.new(dir)
      loi = MoiTruong.kiem(luot.moi_truong['cho_phep_khac']).reject { |x| x[1] }
      return bao("Chưa chụp được:\n" + loi.map { |n, _, c| "- #{n}: #{c}" }.join("\n")) unless loi.empty?
      chay_tiep(luot, nil)
    end

    def chay_tiep(luot, chi)
      bat_dau_phien!
      xong = luot.ho_so.select { |h| h['trang_thai'] == 'ĐÃ CHỤP' }.map { |h| h['id'] }
      ds = DanhSach.tat_ca.reject { |c| xong.include?(c[:id]) || (chi && !chi.include?(c[:id])) }
      viec = ds.flat_map { |c| viec_ca(luot, c) }
      viec << -> { chay_sig02(luot) }
      viec << -> { kiem_lai_plugin(luot) }
      chay_hang(viec, luot.dir) do |bi_dung|
        ket_thuc(luot)
        t = BaoCao.tong(luot)
        bao("#{bi_dung ? 'Đã dừng theo yêu cầu.' : 'Xong.'} Đã chụp #{t[:xong].size}/96.\nKết quả: #{luot.dir}\nBước tiếp theo: Sao lưu (BAK-01, BAK-02).")
      end
      luot
    end

    def ket_thuc(luot)
      begin
        dong_model
      rescue LoiSoHuu => e
        luot.log(e.message) # để nguyên model đang mở, vẫn viết báo cáo
      end
      don_tam.each { |f| luot.log("Còn file tạm: #{f}") }
      lay_su_co.each { |x| luot.log(x) }
      BaoCao.viet(luot)
      luot.ky_sha
    end

    # Plugin phải còn nguyên sau khi chụp, không chỉ trước khi chụp
    def kiem_lai_plugin(luot)
      kq = MoiTruong.kiem(luot.moi_truong['cho_phep_khac'])
      luot.kiem('PLUGIN_SAU_KHI_CHUP', 'dat' => kq.all? { |x| x[1] }, 'kiem' => kq)
    end

    # Thang sắt có lan can: có đủ group lồng nhau, Component, tag và vật liệu.
    # Đứt ở đâu, kể cả Interrupt, cũng ghi kết quả KHÔNG ĐẠT rồi ném tiếp lỗi gốc
    def chay_sig02(luot)
      ca = DanhSach.tat_ca.find { |c| c[:ma] == 'DOILC-SATGO' }
      f = File.join(luot.thu_muc(ca[:id]), "#{ca[:id]}.skp")
      return luot.log('SIG-02 bỏ qua: chưa có model BASE cần dùng') unless File.exist?(f)
      truoc = Ghi.sha(f)
      sig = nil
      da_ghi = false
      begin
        sig = Sig02.new(mo_ban_sao(f))
        kq = sig.chay + sig.qua_dia(f) # mỗi bài tự mở, đóng và xóa bản sao tạm của nó
        nguyen = Ghi.sha(f) == truoc
        luot.kiem('SIG-02', 'model' => ca[:id], 'file_base_khong_doi' => nguyen, 'dat' => nguyen && kq.reject { |r| r['tham_khao'] }.all? { |r| r['dat'] }, 'ket_qua' => kq)
        da_ghi = true
      rescue LoiLuu, LoiSoHuu
        raise
      rescue StandardError => e
        luot.log("SIG-02 LỖI #{e.message}")
        ghi_sig02_hong(luot, ca, f, truoc, sig, e)
        da_ghi = true
      ensure
        ghi_sig02_hong(luot, ca, f, truoc, sig, $!) unless da_ghi
      end
    end

    def ghi_sig02_hong(luot, ca, file, sha, sig, loi)
      luot.kiem('SIG-02', 'model' => ca[:id], 'dat' => false, 'loi' => "#{loi.class}: #{loi && loi.message}",
                          'file_base_khong_doi' => Ghi.sha(file) == sha, 'ket_qua' => sig ? sig.ket_qua : [])
    rescue StandardError => e
      puts "Không ghi được kết quả SIG-02: #{e.message}"
    end

    # ---------- Sao lưu ----------
    CAN = { 'SKP' => %w[skp], 'Hình ảnh' => %w[anh_iso anh_tren], 'Thông số' => %w[thong_so du_lieu chu_ky], 'Nhật ký' => %w[log] }.freeze

    # Bằng chứng SIG-01 phải có cho từng SKP bắt buộc, tính lại từ số liệu, không chỉ tin cờ "dat"
    def thieu_sig01(ca, h)
      s = h['sig01'] || {}
      l = []
      l << 'SIG-01 không đạt' unless s['dat'] == true
      skp_can(ca).each do |k|
        r = (s['mo_lai'] || {})[k]
        loi_doc_lai(r).each { |x| l << "bằng chứng SIG-01 của #{k}: #{x}" }
        f = h['file'][k]
        l << "bằng chứng SIG-01 của #{k} không thuộc file đang có" if r && f && r['sha256'] != f['sha256']
      end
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
        thieu.concat(thieu_sig01(c, h).map { |x| "#{c[:id]}: #{x}" })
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

    # Mở từng SKP từ bản sao lưu, so với chữ ký đã lưu ở thư mục gốc
    def bak03(dir, ban_sao)
      return bao('Hãy tạo model mới, chưa sửa gì, rồi chạy lại.') unless MoiTruong.mo_hinh_an_toan?
      luot = Luot.new(dir)
      return bao('Hai thư mục không cùng một lượt chụp, hoặc bạn đã chọn trùng một thư mục.') if File.basename(ban_sao) != luot.id || File.expand_path(ban_sao) == File.expand_path(dir)
      bat_dau_phien!
      hs = luot.ho_so.map { |h| [h['id'], h] }.to_h
      kq = []
      # Đi theo danh sách 96 trường hợp, không đi theo hồ sơ: thiếu gì cũng phải lộ ra
      viec = DanhSach.tat_ca.map { |ca| -> { kq << bak03_mot_ca(luot, ban_sao, ca, hs[ca[:id]]) } }
      hong = lambda do |e|
        luot.kiem('BAK-03', 'dat' => false, 'ban_sao' => ban_sao, 'loi' => "#{e.class}: #{e.message}", 'tom_tat' => "Bị đứt sau #{kq.size}/96", 'ket_qua' => kq)
      end
      chay_hang(viec, luot.dir, khi_loi: hong) do |bi_dung|
        ok = !bi_dung && kq.size == 96 && kq.all? { |r| r['dat'] }
        luot.kiem('BAK-03', 'dat' => ok, 'ban_sao' => ban_sao, 'tom_tat' => "#{kq.count { |r| r['dat'] }}/96 trùng chữ ký#{', bị dừng giữa chừng' if bi_dung}", 'ket_qua' => kq)
        ket_thuc(luot)
        bao("BAK-03: #{BaoCao.giai_doan(ok)}")
      end
    end

    def bak03_mot_ca(luot, ban_sao, ca, h)
      id = ca[:id]
      ly_do = []
      so = []
      da = []
      return { 'id' => id, 'dat' => false, 'ly_do' => ['không có hồ sơ'] } unless h
      skp_can(ca).each do |k|
        f = h['file'][k]
        c = h['file'][k.sub('skp', 'chu_ky')]
        next ly_do << "hồ sơ không có #{k}" unless f
        next ly_do << "hồ sơ không có chữ ký của #{k}" unless c
        p = File.join(ban_sao, 'truong_hop', id, f['ten'])
        next ly_do << "bản sao lưu thiếu #{f['ten']}" unless File.exist?(p)
        next ly_do << "bản sao lưu thiếu #{c['ten']}" unless File.exist?(File.join(ban_sao, 'truong_hop', id, c['ten']))
        begin
          r = kiem_mo_lai(p, Ghi.doc_json(File.join(luot.thu_muc(id), c['ten'])), id, f['sha256'])
          da << k
          loi_doc_lai(r).each { |x| ly_do << "#{k}: #{x}" }
          so.concat(r['khac_biet'].map { |d| d.merge('file' => k) })
        rescue LoiSoHuu
          raise
        rescue StandardError => e
          ly_do << "#{k}: #{e.message}"
        end
      end
      { 'id' => id, 'dat' => ly_do.empty? && da == skp_can(ca), 'can' => skp_can(ca), 'da_doc' => da, 'ly_do' => ly_do, 'khac_biet' => so.first(20) }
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
        r['khac_biet'].first(30).each { |d| l << "- **#{d['nhan']}** #{d['cho']}: #{d['loai']} #{d['khoa']}. A: `#{rut(d['a'])}`. B: `#{rut(d['b'])}`" }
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
    LENH = ['1. Kiểm môi trường', '2. Chụp thử 3 trường hợp', '3. Chụp đủ 96 trường hợp', '4. Tiếp tục lượt bị dừng',
            '5. Sao lưu, chạy BAK-01 và BAK-02', '6. Chạy BAK-03', '7. Đối chiếu hai lượt', '8. Dừng lượt đang chạy'].freeze

    def bang_lenh
      r = UI.inputbox(['Việc cần làm'], [LENH[0]], [LENH.join('|')], 'LQD BASE')
      return unless r
      return bao('Đang có một lượt chạy. Chỉ dùng được lệnh 8 để dừng.') if @dang_chay && !r[0].start_with?('8')
      chon = ->(t) { d = UI.select_directory(title: t); d && d.dup.force_encoding('UTF-8').tr('\\', '/') }
      case r[0][0].to_i
      when 1
        kq = MoiTruong.kiem
        kq << ['Model đang mở là model mới, chưa sửa', MoiTruong.mo_hinh_an_toan?, '']
        kq << thu_luu_ban_sao if kq.last[1] && kq.all? { |x| x[1] }
        bao(kq.map { |n, d, c| "#{d ? 'ĐẠT' : 'KHÔNG ĐẠT'}  #{n}  #{c}" }.join("\n"))
      when 2 then (d = chon['Chọn nơi lưu kết quả']) && chup(d, chi: %w[BASE-001 BASE-064 BASE-085])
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
      end
    rescue StandardError => e
      puts e.backtrace.first(6)
      bao("Lỗi: #{e.message}")
    end
  end
end
