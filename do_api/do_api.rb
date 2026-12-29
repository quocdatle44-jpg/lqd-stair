# encoding: UTF-8
# DÒ API SketchUp 2022: save, save_copy, close, open_file. CHƯA ĐƯỢC PHÉP CHẠY cho tới khi có phê duyệt riêng.
# Không thuộc bộ BASE, không chụp BASE, không sửa file nào của LQD BASE hay LQD_Stair.
# Đọc 5 file trong LQD_BASE_1.3.1/ma để dùng đúng phép kiểm model trống và phép đọc trạng thái của BASE.
#
# An toàn:
#   - Chỉ bắt đầu trên model mới, trống, đã được người dùng gõ DONG.
#   - Chỉ save, mở, đóng những file do chính script tạo trong thư mục riêng, không ghi đè file nào.
#   - Trước mỗi thao tác so lại model. Khác nội dung, khác đường dẫn hoặc không đọc được: dừng, để nguyên model.
#   - Không bao giờ đóng một model chưa có file. Bước nào lỗi thì ghi lỗi rồi dừng, không thử cách khác.
# Mỗi bước chỉ làm một lần. Kết quả nói về lần đo đó, không chứng minh API luôn như vậy.
require 'json'
require 'digest'
require 'fileutils'

module LqdDoApi
  class Dung < StandardError; end

  BASE = 'C:/Temp/LQD_BASE_1.3.1'.freeze unless defined?(BASE)
  NOI_GHI = 'C:/Temp/LQD_KETQUA'.freeze unless defined?(NOI_GHI)
  CHO = 1.0 # giây giữa hai bước, để lộ thay đổi và sự kiện đến trễ
  CHU = 'DONG'.freeze
  NHAN = "Gõ #{CHU}: KHÔNG LƯU".freeze
  SHA_BASE = {
    'ghi' => 'eafaf9c64ec36fac7ee567bc998aaad63891d4c91667aa58002eb7c317005d09',
    'chu_ky' => '76d695485b6ebe2395871bc26e3244def753f674640d6b5e63b3f85e85137250',
    'trang_thai' => 'd7e82fa53174764b88c73fe383dbffb78a6d0f6e2133dbaeb64b477453937eca',
    'model_dau' => '2b6ff7c03b5ea09b3a925bcf35a505cbc2cd319eb4a9409a451bc3ccb2c3baa5',
    'so_huu' => 'e09495b820cb69f5c193ce206476a82d733f03fc4412352ab6633b8b6927fb92'
  }.freeze

  # Mục khác đi mà vẫn được làm tiếp: SketchUp có thể tự đổi, và model là file tạm của script.
  # Mọi mục còn lại (đường dẫn, hình, definition, scene, tag, chữ, tên...) khác là dừng
  NHE = %w[modified camera style hien_thi bong truc don_vi].freeze

  class QuanSat < Sketchup::AppObserver
    def onNewModel(m) LqdDoApi.su_kien('onNewModel', m) end
    def onOpenModel(m) LqdDoApi.su_kien('onOpenModel', m) end
    def onActivateModel(m) LqdDoApi.su_kien('onActivateModel', m) end
  end

  class << self
    attr_reader :dir, :dang_chay

    # ---------- Bắt đầu ----------
    def chay
      return bao('Đang chạy, không mở lần thứ hai.') if @dang_chay
      dieu_kien!
      m = Sketchup.active_model
      kiem_trong!(m)
      dau = LqdBase::ModelDau.dau(m)
      kd = LqdBase::TrangThai.khong_doc_duoc(dau[:tt])
      raise Dung, "Không đọc được trạng thái model: #{kd.join('; ')}" unless kd.empty?
      return bao('Đã hủy. Model được để nguyên, chưa tạo file nào.') unless xac_nhan(m, dau)
      LqdBase::ModelDau.doi_khop!(dau, 'đã đổi trong lúc hỏi xác nhận')
      mo_thu_muc
      @dang_chay = true
      @buoc = 'bat_dau'
      @xong = []
      @ds_file = {}
      @chu_ky = {}
      @quan_sat = QuanSat.new
      Sketchup.add_observer(@quan_sat)
      @cuoi = chup
      ghi('moi_truong', moi_truong)
      ghi('model_dau', mo_ta(@cuoi))
      @viec = viec
      hen
      nil
    rescue StandardError, NotImplementedError => e
      ket_thuc(e)
    end

    def dieu_kien!
      raise Dung, 'Chỉ chạy trên SketchUp 2022' unless Sketchup.version.to_i == 22
      sai = SHA_BASE.reject { |f, s| File.file?("#{BASE}/ma/#{f}.rb") && Digest::SHA256.file("#{BASE}/ma/#{f}.rb").hexdigest == s }.keys
      raise Dung, "File BASE không đúng bản đã rà soát: #{sai.join(', ')}" unless sai.empty?
      la = Sketchup.extensions.select(&:loaded?).map { |x| x.name.to_s } - ['LQD_Stair']
      raise Dung, "Còn #{la.size} extension khác đang được nạp. Tắt hết trừ LQD_Stair rồi khởi động lại SketchUp" unless la.empty?
      SHA_BASE.each_key { |f| require "#{BASE}/ma/#{f}.rb" }
      raise Dung, 'Công cụ BASE đang chạy' if LqdBase.respond_to?(:dang_chay) && LqdBase.dang_chay
    end

    def kiem_trong!(m)
      raise Dung, 'Không có model đang mở' unless m
      l = LqdBase::ModelDau.ly_do(m)
      raise Dung, "Model đang mở không phải model trống:\n#{l.join("\n")}" unless l.empty?
    end

    def xac_nhan(m, dau)
      md = LqdBase::ModelDau
      noi = "DÒ API: SCRIPT SẼ LƯU MODEL TRỐNG NÀY THÀNH FILE TẠM, VẼ THỬ, RỒI ĐÓNG.\n\n" \
            "Mọi file nằm trong một thư mục mới ở #{NOI_GHI}. Không file nào có sẵn bị ghi đè.\n" \
            "Danh sách file gần đây (Recent files) của SketchUp sẽ có thêm vài file của script.\n\n" \
            "Các mục sau không biết là của template hay do bạn đặt, và sẽ mất:\n#{md.khong_phan_biet(m).map { |t| "- #{t}" }.join("\n")}\n- Camera, đơn vị, kiểu hiển thị, bóng đổ\n\n" \
            "#{md.canh_bao_geo(dau[:thuoc_tinh])}" \
            "KHÔNG KIỂM TRA ĐƯỢC: hệ phân loại (classification) đã nạp, hình watermark trong style. Nếu có thì sẽ mất.\n\n" \
            'OK để sang bước gõ xác nhận. Cancel để giữ nguyên model.'
      return false unless UI.messagebox(noi, MB_OKCANCEL) == IDOK
      r = UI.inputbox([NHAN], [''], 'DÒ API: xác nhận')
      r.is_a?(Array) && r[0].to_s.strip.upcase == CHU
    end

    # mkdir báo lỗi nếu đã có, nên không bao giờ dùng lại thư mục cũ
    def mo_thu_muc
      raise Dung, "Không có thư mục #{NOI_GHI}" unless File.directory?(NOI_GHI)
      d = "#{NOI_GHI}/do_api_#{Time.now.strftime('%Y%m%d_%H%M%S')}"
      Dir.mkdir(d)
      @dir = d
    end

    # ---------- Các bước ----------
    def viec
      [
        ['01_save_model_trong', -> { luu('p1.skp', trong: true) }],
        ['02_save_copy_ngay_sau_save', -> { sao('c0.skp') }],
        ['03_ve_group', -> { ve([[0, 0, 0], [40, 0, 0], [40, 30, 0], [0, 30, 0]]) }],
        ['04_save_copy_khi_dang_sua', -> { sao('c1.skp') }],
        ['05_ve_them_group', -> { ve([[60, 0, 0], [80, 0, 0], [80, 20, 0]]) }],
        ['06_save_copy_lan_hai', -> { sao('c2.skp') }],
        ['07_chep_c2_thanh_c3', -> { chep('c2.skp', 'c3.skp') }], # chép lúc c2 chưa mở
        ['08_dong_khi_dang_sua', -> { dong }],
        ['09_mo_c1_tu_model_trong', -> { mo('c1.skp', tu_trong: true) }],
        ['10_mo_c2_khi_c1_dang_mo', -> { mo('c2.skp') }],
        ['11_dong_c2', -> { dong }],
        ['12_mo_lai_dung_file_c2', -> { mo('c2.skp', tu_trong: true) }],
        ['13_mo_ban_sao_cung_noi_dung', -> { mo('c3.skp') }],
        ['14_dong_c3', -> { dong }],
        ['15_save_model_moi_sau_khi_dong', -> { luu('p2.skp', trong: true) }],
        ['16_dong_p2', -> { dong }],
        ['17_kiem_cuoi', -> { kiem_trong!(Sketchup.active_model); 'không làm gì, chỉ xem thay đổi đến trễ' }]
      ]
    end

    def luu(ten, trong: false)
      kiem_trong!(Sketchup.active_model) if trong
      p = file_moi(ten)
      kq = Sketchup.active_model.save(p)
      nhan_file(ten)
      @cho_path = p
      raise Dung, "save trả về #{kq.inspect}" unless kq == true && File.size?(p)
      kq
    end

    def sao(ten)
      p = file_moi(ten)
      kq = Sketchup.active_model.save_copy(p)
      nhan_file(ten)
      raise Dung, "save_copy trả về #{kq.inspect}" unless kq == true && File.size?(p)
      @chu_ky[ten] = chu_ky(Sketchup.active_model)
      kq
    end

    def ve(diem)
      m = Sketchup.active_model
      raise Dung, 'Chỉ vẽ vào file tạm của script' unless cua_script?(m)
      m.start_operation('Dò API', true)
      m.entities.add_group.entities.add_face(diem.map { |d| Geom::Point3d.new(*d) })
      kq = m.commit_operation
      raise Dung, "commit_operation trả về #{kq.inspect}" unless kq == true
      kq
    end

    def dong
      m = Sketchup.active_model
      raise Dung, 'Model đang mở không phải file tạm của script, không đóng' unless cua_script?(m)
      @cho_path = ''
      m.close(true)
    end

    # Mở file thay model đang mở. Model đang mở phải trống thật, hoặc là file tạm chưa sửa: sửa rồi thì SketchUp sẽ hỏi lưu
    def mo(ten, tu_trong: false)
      m = Sketchup.active_model
      if tu_trong
        kiem_trong!(m)
      else
        raise Dung, 'Model đang mở không phải file tạm của script' unless cua_script?(m)
        raise Dung, 'File tạm vừa mở đã có cờ modified, mở đè sẽ làm SketchUp hỏi lưu' if m.modified?
      end
      p = duong(ten)
      raise Dung, "Không phải file của script: #{ten}" unless @ds_file.key?(ten)
      @cho_path = p
      kq = Sketchup.open_file(p, with_status: true)
      nay = Sketchup.active_model
      raise Dung, "open_file trả về #{kq.inspect}, model đang mở: #{nay ? File.basename(nay.path.to_s) : 'không có'}" unless kq && nay && chuan(nay.path) == chuan(p)
      goc = @chu_ky[ten]
      @them = { 'chu_ky_so_voi_luc_save_copy' => so_sau(goc, chu_ky(nay)) } if goc
      kq
    end

    def chep(tu, den)
      p = file_moi(den)
      FileUtils.cp(duong(tu), p)
      nhan_file(den)
      @chu_ky[den] = @chu_ky[tu]
      true
    end

    # ---------- File ----------
    def duong(ten) "#{@dir}/#{ten}" end

    def file_moi(ten)
      p = duong(ten)
      raise Dung, "Đã có #{ten}, không ghi đè" if File.exist?(p)
      p
    end

    def nhan_file(ten)
      return unless File.file?(duong(ten))
      @ds_file[ten] = nil # ghi tên trước: SketchUp có thể đang khóa file, không tính được SHA256 thì vẫn là file của script
      @ds_file[ten] = begin
        Digest::SHA256.file(duong(ten)).hexdigest
      rescue SystemCallError
        nil
      end
    end

    def chuan(p) File.expand_path(p.to_s.dup.force_encoding('UTF-8').tr('\\', '/')).downcase end

    # Đúng đường dẫn đang chờ, và là file script đã tạo
    def cua_script?(m)
      p = m && m.path.to_s
      return false if p.nil? || p.empty? || @cho_path.to_s.empty?
      chuan(p) == chuan(@cho_path) && @ds_file.keys.any? { |t| chuan(duong(t)) == chuan(p) }
    end

    # Mọi file trong thư mục: cỡ, SHA256, có mở để ghi được không (chỉ mở rồi đóng, không ghi)
    def cac_file
      Dir.children(@dir).sort.reject { |t| t.end_with?('.jsonl', '.json') }.map do |t|
        p = duong(t)
        r = { 'co' => thu { File.size(p) }, 'sha256' => thu { Digest::SHA256.file(p).hexdigest }, 'mo_ghi_duoc' => thu { File.open(p, 'rb+') { true } } }
        r['noi_dung_doi_ngoai_y_muon'] = true if @ds_file[t] && r['sha256'] != @ds_file[t]
        [t, r]
      end.to_h
    end

    # ---------- Chụp và so ----------
    def chup
      m = Sketchup.active_model
      return { model: nil } unless m
      { model: m, moc: LqdBase::Moc.new(m), tt: LqdBase::TrangThai.doc(m, true), td: thu { tu_dien(m) }, ck: thu { chu_ky(m) } }
    end

    def chu_ky(m)
      LqdBase::ChuKy.doc(m).reject { |k, _| k == 'thuoc_tinh_model' }
    end

    def tu_dien(m)
      LqdBase::ModelDau.thuoc_tinh_model(m).map { |t, h| [t, h.map { |k, v| [k, [v.class.name, che(k, v)]] }.to_h] }.to_h
    end

    # Khóa này có thể nhận ra tài khoản. Chỉ ghi độ dài và một phần SHA256, vẫn so được bằng nhau hay không
    def che(k, v)
      return v.is_a?(Float) && !v.finite? ? v.to_s : v unless k == 'LastModifiedByKey'
      "(đã che, dài #{v.to_s.size}, sha #{Digest::SHA256.hexdigest(v.to_s)[0, 12]})"
    end

    def mo_ta(c)
      m = c[:model]
      return 'không có model đang mở' unless m
      { 'object_id' => m.object_id, 'path' => m.path.to_s, 'modified' => thu { m.modified? }, 'so_doi_tuong' => thu { m.entities.size },
        'nhom_tuy_chon' => thu { m.options.map { |p| [p.name, p.size] } }, 'tu_dien' => c[:td], 'khong_doc' => LqdBase::TrangThai.khong_doc_duoc(c[:tt]),
        'xet_model_trong' => LqdBase::ModelDau.ly_do(m) }
    end

    # Chỉ ghi nguyên văn giá trị đơn giản. inspect của đối tượng lớn có thể lộ dữ liệu trong model
    def gon(v)
      [nil, true, false].include?(v) || v.is_a?(Integer) || v.is_a?(String) ? v.inspect : "(#{v.class})"
    end

    # cu, moi: hai lần chụp. Model cũ có thể đã đóng, nên chỉ hỏi nó những gì an toàn
    def so(cu, moi)
      return { 'cung_doi_tuong_model' => false, 'ghi_chu' => 'có lần chụp không có model' } unless cu[:model] && moi[:model]
      { 'cung_doi_tuong_model' => cu[:model].equal?(moi[:model]),
        'model_cu_con_valid' => thu { cu[:model].valid? },
        'moc_cu_van_khop' => LqdBase::Moc::LOAI.keys.map { |k| [k, thu { cu[:moc].cung?(k, moi[:model]) }] }.to_h,
        'moc_cu_con_song' => thu { cu[:moc].con_song? },
        'trang_thai_doi' => so_sau(cu[:tt], moi[:tt]), 'tu_dien_doi' => so_sau(cu[:td], moi[:td]), 'chu_ky_doi' => so_sau(cu[:ck], moi[:ck]) }
    end

    # Từng chỗ khác nhau giữa hai cấu trúc. Rỗng là giống hệt
    def so_sau(a, b, cho = '', kq = [])
      return kq if a == b || kq.size >= 200
      if a.is_a?(Hash) && b.is_a?(Hash)
        (a.keys | b.keys).each { |k| so_sau(a.fetch(k, '(không có)'), b.fetch(k, '(không có)'), "#{cho}/#{k}", kq) }
      elsif a.is_a?(Array) && b.is_a?(Array) && a.size == b.size
        a.each_index { |i| so_sau(a[i], b[i], "#{cho}/#{i}", kq) }
      else
        kq << [cho, a, b]
      end
      kq
    end

    # Trước mỗi bước: từ bước trước tới giờ có gì đổi không. Đổi nhẹ thì ghi, đổi nội dung thì dừng
    def kiem_yen!
      nay = chup
      d = so(@cuoi, nay)
      ghi('giua_hai_buoc', 'doi' => d, 'su_kien' => lay_su_kien, 'file' => cac_file)
      raise Dung, 'Không còn model đang mở' unless nay[:model]
      kd = LqdBase::TrangThai.khong_doc_duoc(nay[:tt])
      kd += [nay[:td], nay[:ck]].grep(String)
      raise Dung, "Có mục không đọc được: #{kd.join('; ')}" unless kd.empty?
      nang = d['trang_thai_doi'].map { |x| x[0].split('/')[1] }.uniq - NHE
      nang << 'hình' unless d['chu_ky_doi'].empty?
      nang << 'đối tượng model' unless d['cung_doi_tuong_model']
      nang.concat(d['moc_cu_van_khop'].reject { |_, v| v == true }.keys.map { |k| "mốc #{k}" })
      raise Dung, "Model đã đổi ngoài các bước của script: #{nang.uniq.join(', ')}" unless nang.empty?
      @cuoi = nay
    end

    # ---------- Hàng đợi ----------
    def hen
      da = false
      UI.start_timer(CHO, false) do
        next if da || !@dang_chay # SketchUp trước 2023.1 có thể gọi lại timer khi có hộp thoại
        da = true
        begin
          @viec.empty? ? ket_thuc(nil) : (mot_buoc; hen)
        rescue Exception => e # rubocop:disable Lint/RescueException
          ket_thuc(e)
        end
      end
    end

    def mot_buoc
      ten, lam = @viec.first
      @buoc = "truoc_#{ten}"
      kiem_yen!
      @buoc = ten
      @them = nil
      ghi('bat_dau', nil) # ghi trước khi làm, để biết đang ở đâu nếu SketchUp treo
      t = gio
      kq = begin
        [lam.call, nil]
      rescue StandardError, NotImplementedError => e
        [nil, e]
      end
      ms = ((gio - t) * 1000).round(1)
      sau = chup
      ghi(kq[1] ? 'loi' : 'xong', 'tra_ve' => gon(kq[0]), 'loi' => kq[1] && "#{kq[1].class}: #{kq[1].message}", 'ms' => ms, 'su_kien' => lay_su_kien,
                                  'model' => mo_ta(sau), 'so_voi_truoc_buoc' => so(@cuoi, sau), 'them' => @them, 'file' => cac_file)
      raise kq[1] if kq[1]
      path = sau[:model] && sau[:model].path.to_s
      raise Dung, "Sau bước này model đang mở là #{path.inspect}, không như dự kiến" unless path && (@cho_path.empty? ? path.empty? : chuan(path) == chuan(@cho_path))
      @cuoi = sau
      @xong << ten
      @viec.shift
    end

    def su_kien(ten, m)
      return unless @dang_chay
      (@ds_su_kien ||= []) << { 'ten' => ten, 'buoc' => @buoc, 'luc' => gio.round(4), 'path' => thu { File.basename(m.path.to_s) }, 'la_model_dang_mo' => thu { m.equal?(Sketchup.active_model) } }
    end

    def lay_su_kien
      ds = @ds_su_kien || []
      @ds_su_kien = []
      ds
    end

    # ---------- Ghi và kết thúc ----------
    def gio() Process.clock_gettime(Process::CLOCK_MONOTONIC) end

    def thu
      yield
    rescue StandardError, NotImplementedError => e
      "LỖI #{e.class}: #{e.message}"
    end

    def ghi(loai, data)
      dong = JSON.generate('luc' => Time.now.strftime('%F %T.%L'), 'mono' => gio.round(4), 'buoc' => @buoc, 'loai' => loai, 'du_lieu' => data)
      File.open("#{@dir}/nhat_ky.jsonl", 'ab') do |f|
        f.write("#{dong}\n".dup.force_encoding('BINARY'))
        f.flush
        f.fsync
      end
    end

    def moi_truong
      { 'sketchup' => Sketchup.version, 'ruby' => RUBY_VERSION, 'platform' => thu { Sketchup.platform.to_s }, 'sha_script' => Digest::SHA256.file(__FILE__).hexdigest,
        'sha_base' => SHA_BASE, 'template' => thu { File.basename(Sketchup.template.to_s) }, 'extension_khac_da_nap' => 0 }
    end

    # Đường ra duy nhất. Không đóng, không xóa gì: lỗi ở đâu thì để model và file nguyên ở đó
    def ket_thuc(e)
      chua_bat_dau = !@dang_chay
      @dang_chay = false
      begin
        Sketchup.remove_observer(@quan_sat) if @quan_sat
      rescue StandardError => x
        puts "Không gỡ được phần quan sát: #{x.message}"
      end
      @quan_sat = nil
      if chua_bat_dau
        return bao("DÒ API không chạy.\n#{e.message}\n\nModel được để nguyên.")
      end
      loi = e && "#{e.class}: #{e.message}"
      begin
        ghi('ket_thuc', 'loi' => loi, 'noi_loi' => e && (e.backtrace || []).first(5), 'buoc_da_xong' => @xong, 'so_buoc' => viec.size)
        tong = Dir.children(@dir).sort.map { |t| "#{Digest::SHA256.file(duong(t)).hexdigest}  #{t}\n" }.join
        File.open("#{@dir}/SHA256SUMS.txt", File::WRONLY | File::CREAT | File::EXCL | File::BINARY) { |f| f.write(tong) }
      rescue StandardError => x
        loi = "#{loi} | Không ghi được phần kết: #{x.message}"
      end
      bao(loi ? "DÒ API DỪNG ở bước #{@buoc}, xong #{@xong.size}/#{viec.size}.\n#{loi}\n\nModel đang mở được để nguyên.\nKết quả: #{@dir}" : "DÒ API xong #{@xong.size}/#{viec.size} bước.\nKết quả: #{@dir}")
    ensure
      @cuoi = @chu_ky = nil
    end

    def bao(t)
      UI.messagebox(t)
      nil
    end
  end
end

LqdDoApi.chay unless defined?(LQD_DO_API_THU)
