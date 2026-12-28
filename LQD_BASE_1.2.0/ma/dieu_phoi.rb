# encoding: UTF-8
# Điều phối: mỗi trường hợp chạy trên một model mới, lưu bản sao, đọc lại từ bản sao tạm
module LqdBase
  # Lỗi lưu model: dừng cả lượt, không bỏ qua để chạy ca kế tiếp
  class LoiLuu < StandardError; end
  # Model đang mở không phải của công cụ: dừng cả lượt, không đóng, không sửa
  class LoiSoHuu < StandardError; end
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

    def self.tao(cha, khac)
      id = "BASE_#{Time.now.strftime('%Y%m%d_%H%M%S')}_#{Digest::SHA256.hexdigest("#{Time.now.to_f}#{rand}")[0, 6]}"
      dir = File.join(cha, id)
      Dir.mkdir(dir) # đã có thì báo lỗi
      %w[truong_hop goc kiem_cong_cu thu_vien_rieng].each { |d| Dir.mkdir(File.join(dir, d)) }
      Ghi.json(File.join(dir, 'moi_truong.json'), MoiTruong.thong_tin.merge(luot: id, cho_phep_khac: khac, kiem: MoiTruong.kiem(khac)))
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
    def chay_hang(viec, dir, &xong)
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
          begin
            if @dung || viec.empty?
              begin
                xong.call(@dung)
              ensure
                @dang_chay = false
                Khoa.nha(khoa)
              end
            else
              Sketchup.status_text = "LQD BASE: #{tong - viec.size + 1}/#{tong}. Đừng thao tác trong SketchUp."
              kiem_so_huu! # người dùng có thể đã mở model khác giữa hai nhịp
              viec.shift.call
              cap_nhat_so_huu!
              nhip.call
            end
          rescue StandardError => e
            @dang_chay = false
            Khoa.nha(khoa)
            begin
              dong_model if cua_minh?
            rescue StandardError
              nil
            end
            don_tam
            puts "#{e.class}: #{e.message}\n#{e.backtrace.first(8).join("\n")}"
            bao("Dừng vì lỗi: #{e.message}\nCác trường hợp đã xong vẫn còn. Dùng mục Tiếp tục để chạy nốt.")
          end
        end
      end
      nhip.call
    end

    def dung
      @dung = true
    end

    def bao(text)
      UI.messagebox(text)
    end

    # ---------- Quyền sở hữu model ----------
    # Công cụ chỉ đóng hoặc sửa model do chính nó mở. Dấu nhận biết gồm đường dẫn và
    # persistent_id của mọi đối tượng ngoài cùng, giữ trong bộ nhớ, không ghi gì vào model.
    def dau_model(m)
      m && { path: chuan_path(m.path), ids: m.entities.map(&:persistent_id).sort }
    end

    def chuan_path(path)
      path.to_s.empty? ? '' : MoiTruong.chuan(path.to_s)
    end

    def nhan_model(m)
      @cua_minh = dau_model(m)
      m
    end

    def cua_minh?
      !@cua_minh.nil? && dau_model(Sketchup.active_model) == @cua_minh
    end

    def kiem_so_huu!
      return if cua_minh?
      m = Sketchup.active_model
      ten = m && !m.path.to_s.empty? ? File.basename(m.path.to_s.tr('\\', '/')) : 'model chưa đặt tên'
      raise LoiSoHuu, "Model đang mở (#{ten}) không còn là model của công cụ. Công cụ đã dừng, không đóng và không sửa model này"
    end

    # Sau một bước, công cụ vừa sửa model của mình: cập nhật dấu.
    # Đường dẫn đổi nghĩa là đã sang model khác
    def cap_nhat_so_huu!
      m = Sketchup.active_model
      kiem_so_huu! unless m && @cua_minh && chuan_path(m.path) == @cua_minh[:path]
      nhan_model(m)
    end

    # Chỉ dùng cho bài gài lỗi: model phải là của công cụ VÀ nằm trong thư mục tạm
    def chi_model_tam!(m)
      kiem_so_huu!
      ok = @tam && chuan_path(m.path).start_with?(MoiTruong.chuan(@tam) + '/') && m == Sketchup.active_model
      raise LoiSoHuu, 'Từ chối sửa: model không nằm trong thư mục tạm của công cụ' unless ok
    end

    # ---------- Model ----------
    # Nơi duy nhất gọi Model#close. Bản sao tạm vừa đóng được xóa ngay
    def dong_model
      kiem_so_huu!
      cu = Sketchup.active_model.path.to_s
      Sketchup.active_model.close(true)
      @cua_minh = nil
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

    def tam
      @tam ||= File.join(Sketchup.temp_dir.dup.force_encoding('UTF-8').tr('\\', '/'), "LQD_BASE_#{Process.pid}_#{Time.now.to_i}_#{rand(16**4)}")
      FileUtils.mkdir_p(@tam)
      @tam
    end

    def don_tam
      FileUtils.rm_rf(@tam) if @tam
      @tam = nil
    rescue StandardError
      nil
    end

    # Xóa file tạm, thử lại vì Windows có thể nhả file chậm. Trả về các file chưa xóa được
    def xoa_tam(files)
      con = files.compact.uniq
      5.times do |i|
        sleep(0.1 * i) if i > 0
        con = con.reject do |f|
          begin
            File.delete(f) if File.exist?(f)
            true
          rescue SystemCallError
            false
          end
        end
        break if con.empty?
      end
      con
    end

    # Chỉ mở bản sao tạm, không bao giờ mở file trong thư mục kết quả
    def mo_ban_sao(path)
      dong_model
      @so_tam = (@so_tam || 0) + 1
      ban = File.join(tam, "tam_#{@so_tam}_#{File.basename(path)}")
      xong = false
      begin
        FileUtils.cp(path, ban)
        File.chmod(0o644, ban)
        Sketchup.version.to_i >= 21 ? Sketchup.open_file(ban, with_status: true) : Sketchup.open_file(ban)
        m = Sketchup.active_model
        raise LoiMoFile, "Không mở lại được #{File.basename(path)}" unless m && chuan_path(m.path) == chuan_path(ban)
        nhan_model(m)
        xong = true
        m
      rescue LoiMoFile
        raise
      rescue StandardError => e
        raise LoiMoFile, "Không mở lại được #{File.basename(path)}: #{e.message}"
      ensure
        xoa_tam([ban]) unless xong
      end
    end

    # Đọc lại một SKP đã lưu: mở được, đúng chữ ký, không bị đánh dấu sửa, file gốc không đổi
    def kiem_mo_lai(path, chu_ky, id)
      sha = Ghi.sha(path)
      m = mo_ban_sao(path)
      da_sua = m.modified?
      so = ChuKy.so(chu_ky, ChuKy.doc(m), id)
      { 'mo_duoc' => true, 'khac_biet' => so, 'sua_sau_doc' => !da_sua && m.modified?,
        'sha256' => sha, 'file_khong_doi' => Ghi.sha(path) == sha }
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

    # Thử trước khi chụp: lưu bản sao từ model chưa lưu, rồi mở lại được bản sao đó.
    # Chỉ gọi khi model đang mở là model mới, chưa sửa
    def thu_luu_ban_sao
      nhan_model(Sketchup.active_model)
      f = File.join(tam, 'thu_save_copy.skp')
      luu_ban_sao(Sketchup.active_model, f)
      mo_ban_sao(f)
      dong_model
      ['Lưu bản sao bằng save_copy và mở lại được', true, 'Model đang mở không bị gắn với file']
    rescue StandardError => e
      dong_model if cua_minh? && !Sketchup.active_model.path.to_s.empty?
      ['Lưu bản sao bằng save_copy và mở lại được', false, e.message]
    ensure
      don_tam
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
        -> { tt = { ca: ca, dir: luot.mo_ca(ca[:id]), log: [], file: {}, bat_dau: Time.now }; model_moi },
        -> { an_toan(luot, tt) { dung_ca(luot, tt) } },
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

    # SIG-01, phần sau khi lưu, đóng, mở lại: MỌI SKP của trường hợp, kể cả _truoc.skp.
    # Không mở lại được một file thì trường hợp là LỖI
    def doc_lai(_luot, tt)
      tt[:mo_lai] = {}
      { 'skp_truoc' => :chu_ky_truoc, 'skp' => :chu_ky }.each do |k, ck|
        tt[:mo_lai][k] = kiem_mo_lai(tt[:file][k], tt[ck], tt[:ca][:id]) if tt[:file][k]
      end
    end

    def ghi_ho_so(luot, tt)
      ca = tt[:ca]
      id = ca[:id]
      dau = "Lượt: #{luot.id}\nTrường hợp: #{id} #{ca[:ma]}\n#{ca[:mo_ta]}\nNguồn: #{BaoCao.nhan_nguon}\nBắt đầu: #{tt[:bat_dau].strftime('%F %T')}\n\n"
      tt[:file]['log'] = Ghi.moi(File.join(tt[:dir], "#{id}_log.txt"), dau + tt[:log].map { |k, v| "[#{k}] #{v}\n" }.join)
      mo_lai = tt[:mo_lai] || {}
      can = tt[:ca][:truoc] ? %w[skp skp_truoc] : %w[skp]
      kb = (tt[:hai_lan] || []) + mo_lai.flat_map { |k, r| r['khac_biet'].map { |d| d.merge('file' => k) } }
      du = can.all? { |k| mo_lai[k] && mo_lai[k]['file_khong_doi'] }
      h = { 'luot' => luot.id, 'id' => id, 'nhom' => ca[:nhom], 'ma' => ca[:ma], 'mo_ta' => ca[:mo_ta],
            'trang_thai' => tt[:loi] ? 'LỖI' : 'ĐÃ CHỤP', 'loi' => tt[:loi], 'nguon' => BaoCao.nhan_nguon,
            'sig01' => { 'dat' => !tt[:loi] && du && kb.empty?, 'khac_biet' => kb.first(50),
                         'mo_lai' => mo_lai.map { |k, r| [k, r.merge('khac_biet' => r['khac_biet'].size)] }.to_h },
            'bi_danh_dau_sua_sau_khi_doc' => mo_lai.values.any? { |r| r['sua_sau_doc'] }, 'bang_chung' => tt[:bang_chung] || {},
            'giay' => (Time.now - tt[:bat_dau]).round(1),
            'file' => tt[:file].select { |_, p| File.exist?(p) }.map { |k, p| [k, { 'ten' => File.basename(p), 'sha256' => Ghi.sha(p) }] }.to_h }
      Ghi.json(File.join(tt[:dir], "#{id}_ho_so.json"), h)
      luot.log("#{id} #{ca[:ma]} #{h['trang_thai']} SIG-01=#{h['sig01']['dat'] ? 'đạt' : 'không đạt'} #{h['giay']}s")
    end

    # Bắt đầu lượt mới
    def chup(cha, chi: nil, khac: false)
      loi = MoiTruong.kiem(khac).reject { |x| x[1] }
      return bao("Chưa chụp được:\n" + loi.map { |n, _, c| "- #{n}: #{c}" }.join("\n")) unless loi.empty?
      return bao('Hãy lưu và đóng model đang mở, tạo model mới rồi chạy lại. Công cụ sẽ đóng model hiện tại mà không lưu.') unless MoiTruong.mo_hinh_an_toan?
      ten, dat, vi = thu_luu_ban_sao
      return bao("Chưa chụp được:\n- #{ten}: #{vi}") unless dat
      chay_tiep(Luot.tao(cha, khac), chi)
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
      nhan_model(Sketchup.active_model) # nơi gọi đã kiểm: model mới, chưa sửa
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
        luot.log(e.message) # để nguyên model của người dùng, vẫn viết báo cáo
      end
      don_tam
      BaoCao.viet(luot)
      luot.ky_sha
    end

    # Plugin phải còn nguyên sau khi chụp, không chỉ trước khi chụp
    def kiem_lai_plugin(luot)
      kq = MoiTruong.kiem(luot.moi_truong['cho_phep_khac'])
      luot.kiem('PLUGIN_SAU_KHI_CHUP', 'dat' => kq.all? { |x| x[1] }, 'kiem' => kq)
    end

    # Thang sắt có lan can: có đủ group lồng nhau, Component, tag và vật liệu
    def chay_sig02(luot)
      ca = DanhSach.tat_ca.find { |c| c[:ma] == 'DOILC-SATGO' }
      f = File.join(luot.thu_muc(ca[:id]), "#{ca[:id]}.skp")
      return luot.log('SIG-02 bỏ qua: chưa có model BASE cần dùng') unless File.exist?(f)
      truoc = Ghi.sha(f)
      m = mo_ban_sao(f)
      sig = Sig02.new(m)
      kq = sig.chay
      kq.concat(sig.qua_dia(f)) # mỗi bài tự mở, đóng và xóa bản sao tạm của nó
      nguyen = Ghi.sha(f) == truoc
      luot.kiem('SIG-02', 'model' => ca[:id], 'file_base_khong_doi' => nguyen, 'dat' => nguyen && kq.reject { |r| r['tham_khao'] }.all? { |r| r['dat'] }, 'ket_qua' => kq)
    rescue LoiLuu, LoiSoHuu => e
      luot.kiem('SIG-02', 'dat' => false, 'loi' => "#{e.class}: #{e.message}", 'ket_qua' => sig ? sig.ket_qua : [])
      raise
    rescue StandardError => e
      luot.log("SIG-02 LỖI #{e.message}")
      luot.kiem('SIG-02', 'dat' => false, 'loi' => "#{e.class}: #{e.message}", 'vet' => e.backtrace.first(6), 'ket_qua' => [])
    end

    # ---------- Sao lưu ----------
    CAN = { 'SKP' => %w[skp], 'Hình ảnh' => %w[anh_iso anh_tren], 'Thông số' => %w[thong_so du_lieu chu_ky], 'Nhật ký' => %w[log] }.freeze

    def bak01(luot)
      thieu = []
      hs = luot.ho_so
      DanhSach.tat_ca.each do |c|
        h = hs.find { |x| x['id'] == c[:id] }
        next thieu << "#{c[:id]}: chưa chụp" unless h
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
      nhan_model(Sketchup.active_model)
      kq = []
      viec = luot.ho_so.select { |h| h['file']['skp'] && h['file']['chu_ky'] }.map do |h|
        lambda do
          id = h['id']
          begin
            r = %w[skp skp_truoc].select { |k| h['file'][k] }.map do |k|
              ck = Ghi.doc_json(File.join(luot.thu_muc(id), h['file'][k.sub('skp', 'chu_ky')]['ten']))
              [k, kiem_mo_lai(File.join(ban_sao, 'truong_hop', id, h['file'][k]['ten']), ck, id)]
            end.to_h
            so = r.flat_map { |k, x| x['khac_biet'].map { |d| d.merge('file' => k) } }
            kq << { 'id' => id, 'dat' => so.empty? && r.values.all? { |x| x['file_khong_doi'] }, 'file' => r.keys, 'khac_biet' => so.first(20) }
          rescue LoiSoHuu
            raise
          rescue StandardError => e
            kq << { 'id' => id, 'dat' => false, 'loi' => e.message }
          end
        end
      end
      chay_hang(viec, luot.dir) do |bi_dung|
        ok = !bi_dung && kq.size == 96 && kq.all? { |r| r['dat'] }
        luot.kiem('BAK-03', 'dat' => ok, 'ban_sao' => ban_sao, 'tom_tat' => "#{kq.count { |r| r['dat'] }}/96 trùng chữ ký", 'ket_qua' => kq)
        ket_thuc(luot)
        bao("BAK-03: #{BaoCao.giai_doan(ok)}")
      end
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
