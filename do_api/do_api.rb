# encoding: UTF-8
# DÒ API SketchUp 2022: save, save_copy, close, open_file. Mỗi lần chạy cần phê duyệt riêng của chủ dự án; xem README.md.
# Không thuộc bộ BASE, không chụp BASE, không sửa file nào của LQD BASE hay LQD_Stair.
# Đọc 5 file trong LQD_BASE_1.3.1/ma để dùng đúng phép kiểm model trống và phép đọc trạng thái của BASE.
#
# An toàn:
#   - Chỉ bắt đầu trên model mới, trống, đã được người dùng gõ DONG.
#   - Chỉ save, mở, đóng những file do chính script tạo trong thư mục riêng, không ghi đè file nào.
#   - Fail-closed: thay đổi nào không nằm trong danh sách dự kiến của đúng bước đó, file thử nào không khớp
#     SHA256 và cỡ đã ghi, hoặc bất cứ thứ gì không đọc được: dừng, để nguyên model và file.
#   - Không bao giờ đóng một model chưa có file. Bước nào lỗi thì ghi lỗi rồi dừng, không thử cách khác.
# Đây là MỘT lần đo có giới hạn, mỗi bước làm một lần. Không phải 80 lần đo của lệnh 1, không chứng minh API luôn
# như vậy, và không cấp quyền chạy lệnh nào của BASE.
require 'json'
require 'digest'
require 'fileutils'

module LqdDoApi
  # ma: chọn câu cố định trong LY_DO_TRUOC cho hộp thoại khi script chưa bắt đầu
  class Dung < StandardError
    attr_reader :ma

    def initialize(cau = nil, ma = nil)
      super(cau)
      @ma = ma
    end
  end

  BASE = 'C:/Temp/LQD_BASE_1.3.1'.freeze unless defined?(BASE)
  NOI_GHI = 'C:/Temp/LQD_KETQUA'.freeze unless defined?(NOI_GHI)
  CHO = 1.0 # giây giữa hai nhịp, để lộ thay đổi và sự kiện đến trễ
  CHO_TOI_DA = 10 # số nhịp chờ model mới sau close(true)
  GIOI_HAN = 'Một lần đo có giới hạn, mỗi bước làm một lần. Không phải 80 lần đo của lệnh 1. ' \
             'Không cấp quyền chạy lệnh nào của BASE, không nghiệm thu GĐ1.'.freeze
  HANG_SO_MA = %i[LOAD_STATUS_SUCCESS LOAD_STATUS_SUCCESS_MORE_RECENT].freeze # hai mã thành công của open_file theo tài liệu
  CHU = 'DONG'.freeze
  NHAN = "Gõ #{CHU}: KHÔNG LƯU".freeze
  SHA_BASE = {
    'ghi' => 'eafaf9c64ec36fac7ee567bc998aaad63891d4c91667aa58002eb7c317005d09',
    'chu_ky' => '76d695485b6ebe2395871bc26e3244def753f674640d6b5e63b3f85e85137250',
    'trang_thai' => 'd7e82fa53174764b88c73fe383dbffb78a6d0f6e2133dbaeb64b477453937eca',
    'model_dau' => '2b6ff7c03b5ea09b3a925bcf35a505cbc2cd319eb4a9409a451bc3ccb2c3baa5',
    'so_huu' => 'e09495b820cb69f5c193ce206476a82d733f03fc4412352ab6633b8b6927fb92'
  }.freeze

  # Trước khi bắt đầu, hộp thoại chỉ nêu loại ngoại lệ và một câu cố định dưới đây. Không bao giờ nêu nội dung ngoại lệ
  LY_DO_TRUOC = {
    phien_ban: 'Script chỉ chạy trên SketchUp 2022.',
    ma_mo_file: 'Không đọc được đủ hai mã thành công riêng biệt, dạng số nguyên, của open_file.',
    file_base: 'File BASE không đúng bản đã rà soát.',
    extension: 'Còn extension khác đang được nạp. Tắt hết trừ LQD_Stair rồi khởi động lại SketchUp.',
    base_dang_chay: 'Công cụ BASE đang chạy.',
    khong_thu_muc: 'Không có thư mục kết quả.',
    khong_ghi_duoc: 'Không ghi được vào thư mục kết quả.',
    trung_thu_muc: 'Thư mục của lần chạy đã có, không dùng lại.',
    khong_model: 'Không có model đang mở.',
    khong_trong: 'Model đang mở không phải model trống, hoặc có mục không đọc được.',
    khong_doc: 'Không đọc được trạng thái model.',
    da_doi: 'Model đã thay đổi hoặc không đọc được trong lúc hỏi xác nhận.'
  }.freeze
  LY_DO_KHAC = 'Lỗi trước khi bắt đầu; chi tiết đã được ẩn.'.freeze

  # Thay đổi được chờ đợi của TỪNG loại bước, so từ ngay trước bước tới khi model đã yên. Ngoài danh sách là dừng.
  #   tt: mục trạng thái. td: từ điển cấp model. danh_tinh: đối tượng Ruby và ba mốc được phép thành cái khác.
  # Giữa hai bước thì KHÔNG mục nào được đổi. dong và mo thay hẳn model nên không so với model cũ, mà kiểm hậu điều kiện.
  GSU = 'GSU_ContributorsInfo'.freeze
  NGUOI_SUA = 'LastModifiedByKey'.freeze
  # Khuôn riêng của script cho từ điển này, vì save_copy trên máy thật tạo nó với LastModifiedByKey rỗng, VersionKey 1000.
  # VersionKey khác số đã đo thì dừng để xem xét. Khuôn của BASE không đổi, và vẫn được dùng để kiểm model trống
  CAU_LOI_GSU = "nội dung có nhắc từ điển #{GSU} hoặc khóa của nó nên đã được ẩn, xem mục tu_dien trong nhật ký".freeze
  # Lỗi này không được mang theo mã hình bị thiếu, vì mã đó là SHA256 của dữ liệu chưa che
  CAU_MA_HINH = 'chữ ký có node trỏ tới một hình không có trong bảng, hoặc sai cấu trúc; chi tiết đã được ẩn'.freeze
  KHUON_GSU = { NGUOI_SUA => ->(v) { v.is_a?(String) }, 'VersionKey' => ->(v) { v.is_a?(Integer) && v == 1000 } }.freeze
  DU_KIEN = {
    'save' => { tt: %w[duong_dan modified], td: [GSU], danh_tinh: true }, # danh tính sau save là điều cần đo
    'save_copy' => { tt: %w[modified], td: [GSU], danh_tinh: false },     # tài liệu không nói cờ modified? có đổi không
    've' => { tt: %w[modified definition], td: [], danh_tinh: false },
    'chep' => { tt: [], td: [], danh_tinh: false },
    'xem' => { tt: [], td: [], danh_tinh: false },
    'mo' => { tt: %w[camera], td: [], danh_tinh: false } # so từ ngay sau open_file tới khi yên: khung nhìn có thể dựng xong trễ
  }.freeze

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
      chon_thu_muc!
      m = Sketchup.active_model
      kiem_trong!(m)
      dau = LqdBase::ModelDau.dau(m)
      kd = LqdBase::TrangThai.khong_doc_duoc(dau[:tt])
      raise Dung.new("Không đọc được trạng thái model: #{kd.join('; ')}", :khong_doc) unless kd.empty?
      return bao('Đã hủy. Model được để nguyên, chưa tạo file nào.') unless xac_nhan(m, dau)
      LqdBase::ModelDau.doi_khop!(dau, 'đã đổi trong lúc hỏi xác nhận')
      mo_thu_muc
      @dang_chay = true
      @buoc = 'bat_dau'
      @xong = []
      @ds_file = {}
      @luc_sao = {}
      @pha = :truoc
      @cho_path = nil
      @ma_che = {}
      @ma_khoa = {}
      @ma_hinh = {}
      @ma_nd = {}
      @quan_sat = QuanSat.new
      Sketchup.add_observer(@quan_sat)
      @cuoi = chup
      ghi('moi_truong', moi_truong) # cũng là phép thử ghi được vào thư mục, trước mọi lệnh API
      doc_duoc!(@cuoi)
      ghi('model_dau', mo_ta(@cuoi))
      @td_dau = @cuoi[:td]
      @viec = viec
      hen
      nil
    rescue StandardError, NotImplementedError => e
      ket_thuc(e)
    end

    def dieu_kien!
      raise Dung.new('Chỉ chạy trên SketchUp 2022', :phien_ban) unless Sketchup.version.to_i == 22
      raise Dung.new("Cần đủ hai mã thành công riêng biệt, dạng số nguyên, của open_file (#{HANG_SO_MA.join(', ')}). Đọc được: #{doc_ma.map { |h, v| "#{h} = #{v}" }.join(', ')}", :ma_mo_file) unless ma_thanh_cong.size == HANG_SO_MA.size
      sai = SHA_BASE.reject { |f, s| File.file?("#{BASE}/ma/#{f}.rb") && Digest::SHA256.file("#{BASE}/ma/#{f}.rb").hexdigest == s }.keys
      raise Dung.new("File BASE không đúng bản đã rà soát: #{sai.join(', ')}", :file_base) unless sai.empty?
      la = Sketchup.extensions.select(&:loaded?).map { |x| x.name.to_s } - ['LQD_Stair']
      raise Dung.new("Còn #{la.size} extension khác đang được nạp. Tắt hết trừ LQD_Stair rồi khởi động lại SketchUp", :extension) unless la.empty?
      SHA_BASE.each_key { |f| require "#{BASE}/ma/#{f}.rb" }
      raise Dung.new('Công cụ BASE đang chạy', :base_dang_chay) if LqdBase.respond_to?(:dang_chay) && LqdBase.dang_chay
    end

    def kiem_trong!(m)
      raise Dung.new('Không có model đang mở', :khong_model) unless m
      l = ly_do(m)
      raise Dung.new("Model đang mở không phải model trống:\n#{l.join("\n")}", :khong_trong) unless l.empty?
    end

    def xac_nhan(m, dau)
      md = LqdBase::ModelDau
      noi = "DÒ API: SCRIPT SẼ LƯU MODEL TRỐNG NÀY THÀNH FILE TẠM, VẼ THỬ, RỒI ĐÓNG.\n\n" \
            "Mọi file nằm trong thư mục mới #{@dich}. Không file nào có sẵn bị ghi đè.\n" \
            "#{GIOI_HAN}\n" \
            "Danh sách file gần đây (Recent files) của SketchUp sẽ có thêm vài file của script.\n\n" \
            "Các mục sau không biết là của template hay do bạn đặt, và sẽ mất:\n#{md.khong_phan_biet(m).map { |t| "- #{t}" }.join("\n")}\n- Camera, đơn vị, kiểu hiển thị, bóng đổ\n\n" \
            "#{md.canh_bao_geo(dau[:thuoc_tinh])}" \
            "KHÔNG KIỂM TRA ĐƯỢC: hệ phân loại (classification) đã nạp, hình watermark trong style. Nếu có thì sẽ mất.\n\n" \
            'OK để sang bước gõ xác nhận. Cancel để giữ nguyên model.'
      return false unless UI.messagebox(noi, MB_OKCANCEL) == IDOK
      r = UI.inputbox([NHAN], [''], 'DÒ API: xác nhận')
      r.is_a?(Array) && r[0].to_s.strip.upcase == CHU
    end

    # Chọn và kiểm nơi ghi trước khi hỏi, để hộp cảnh báo nêu đúng đường dẫn. Chưa tạo gì
    def chon_thu_muc!
      raise Dung.new("Không có thư mục #{NOI_GHI}", :khong_thu_muc) unless File.directory?(NOI_GHI)
      raise Dung.new("Không ghi được vào thư mục #{NOI_GHI}", :khong_ghi_duoc) unless File.writable?(NOI_GHI)
      @dich = "#{NOI_GHI}/do_api_#{Time.now.strftime('%Y%m%d_%H%M%S')}"
      raise Dung.new("Đã có thư mục #{@dich}, không dùng lại", :trung_thu_muc) if File.exist?(@dich)
    end

    # mkdir báo lỗi nếu đã có, nên không bao giờ dùng lại thư mục cũ
    def mo_thu_muc
      Dir.mkdir(@dich)
      @dir = @dich
    end

    # ---------- Các bước ----------
    # [tên, loại, việc]
    def viec
      [
        ['01_save_model_trong', 'save', -> { luu('p1.skp') }],
        ['02_save_copy_ngay_sau_save', 'save_copy', -> { sao('c0.skp') }],
        ['03_ve_group', 've', -> { ve([[0, 0, 0], [40, 0, 0], [40, 30, 0], [0, 30, 0]]) }],
        ['04_save_copy_khi_dang_sua', 'save_copy', -> { sao('c1.skp') }],
        ['05_ve_them_group', 've', -> { ve([[60, 0, 0], [80, 0, 0], [80, 20, 0]]) }],
        ['06_save_copy_lan_hai', 'save_copy', -> { sao('c2.skp') }],
        ['07_chep_c2_thanh_c3', 'chep', -> { chep('c2.skp', 'c3.skp') }], # chép lúc c2 chưa mở
        ['08_dong_khi_dang_sua', 'dong', -> { dong }],
        ['09_mo_c1_tu_model_trong', 'mo', -> { mo('c1.skp', tu_trong: true) }],
        ['10_mo_c2_khi_c1_dang_mo', 'mo', -> { mo('c2.skp') }],
        ['11_dong_c2', 'dong', -> { dong }],
        ['12_mo_lai_dung_file_c2', 'mo', -> { mo('c2.skp', tu_trong: true) }],
        ['13_mo_ban_sao_cung_noi_dung', 'mo', -> { mo('c3.skp') }],
        ['14_dong_c3', 'dong', -> { dong }],
        ['15_save_model_moi_sau_khi_dong', 'save', -> { luu('p2.skp') }],
        ['16_dong_p2', 'dong', -> { dong }],
        ['17_kiem_cuoi', 'xem', -> { kiem_trong!(Sketchup.active_model) }]
      ]
    end

    # @tra_ve được ghi ngay khi API trả về, nên giá trị gốc có trong nhật ký kể cả khi sau đó dừng
    def luu(ten)
      kiem_trong!(Sketchup.active_model)
      p = file_moi(ten)
      @cho_path = p
      @tra_ve = Sketchup.active_model.save(p)
      raise Dung, "save trả về #{gon(@tra_ve)}" unless @tra_ve == true
      nhan_file!(ten)
    end

    def sao(ten)
      p = file_moi(ten)
      @tra_ve = Sketchup.active_model.save_copy(p)
      raise Dung, "save_copy trả về #{gon(@tra_ve)}" unless @tra_ve == true
      nhan_file!(ten)
      @luc_sao[ten] = chup
      raise Dung, "Không đọc được chữ ký lúc save_copy: #{@luc_sao[ten][:ck]}" if @luc_sao[ten][:ck].is_a?(String) # dùng để so ở bước mở file
    end

    def ve(diem)
      m = Sketchup.active_model
      raise Dung, 'Chỉ vẽ vào file tạm của script' unless cua_script?(m)
      m.start_operation('Dò API', true)
      m.entities.add_group.entities.add_face(diem.map { |d| Geom::Point3d.new(*d) })
      @tra_ve = m.commit_operation
      raise Dung, "commit_operation trả về #{gon(@tra_ve)}" unless @tra_ve == true
    end

    # Trên Windows, close làm việc của File > New và luôn trả về nil. Vì vậy nil không phải lỗi, và gọi xong
    # cũng chưa có nghĩa là đã có model mới. Hậu điều kiện được chờ và kiểm ở san_sang và hau_kiem!
    def dong
      m = Sketchup.active_model
      raise Dung, 'Model đang mở không phải file tạm của script, không đóng' unless cua_script?(m)
      khong_doi!(chup, 'ngay trước khi đóng')
      @cho_path = ''
      @tra_ve = m.close(true)
    end

    # Mở file thay model đang mở. Model đang mở phải trống thật, hoặc là file tạm chưa sửa: sửa rồi thì SketchUp sẽ hỏi lưu
    def mo(ten, tu_trong: false)
      m = Sketchup.active_model
      if tu_trong
        kiem_trong!(m)
      else
        raise Dung, 'Model đang mở không phải file tạm của script' unless cua_script?(m)
        raise Dung, 'File tạm đang mở có cờ modified, mở đè sẽ làm SketchUp hỏi lưu' if m.modified?
      end
      khong_doi!(chup, 'ngay trước khi mở file')
      kiem_file!(ten)
      p = duong(ten)
      @cho_path = p
      @tra_ve = Sketchup.open_file(p, with_status: true)
      raise Dung, "open_file trả về #{gon(@tra_ve)}, chỉ chấp nhận #{ma_thanh_cong.inspect}" unless @tra_ve.is_a?(Integer) && ma_thanh_cong.include?(@tra_ve)
    end

    # Đọc từ chính SketchUp đang chạy. Bỏ hằng số không có hoặc không phải số nguyên, và bỏ mã trùng, nên chỉ đủ
    # hai phần tử khi cả hai hằng số đều dùng được. dieu_kien! đòi đủ hai trước khi bắt đầu
    def ma_thanh_cong
      HANG_SO_MA.map { |h| Sketchup::Model.const_defined?(h) ? Sketchup::Model.const_get(h) : nil }.grep(Integer).uniq
    end

    # Để báo lỗi cho rõ thiếu hằng số nào
    def doc_ma
      HANG_SO_MA.map { |h| [h, Sketchup::Model.const_defined?(h) ? gon(Sketchup::Model.const_get(h)) : 'không có'] }
    end

    def chep(tu, den)
      kiem_file!(tu)
      p = file_moi(den)
      FileUtils.cp(duong(tu), p)
      nhan_file!(den)
      raise Dung, "Bản chép #{den} khác file nguồn #{tu}" unless @ds_file[den] == @ds_file[tu]
      @luc_sao[den] = @luc_sao[tu]
    end

    # ---------- File ----------
    def duong(ten) "#{@dir}/#{ten}" end

    def file_moi(ten)
      p = duong(ten)
      raise Dung, "Đã có #{ten}, không ghi đè" if File.exist?(p)
      p
    end

    # Cỡ và SHA256. Thử vài lần vì SketchUp có thể nhả file hơi chậm; vẫn không được thì báo lỗi
    def van_tay_file(ten)
      lan = 0
      begin
        co = File.size(duong(ten))
        raise Dung, "#{ten} rỗng" unless co.positive?
        { 'co' => co, 'sha256' => Digest::SHA256.file(duong(ten)).hexdigest }
      rescue SystemCallError, IOError => e
        lan += 1
        raise Dung, "Không đọc được cỡ hoặc SHA256 của #{ten}: #{chu_loi(e)}" if lan >= 5
        sleep(0.1)
        retry
      end
    end

    # Chỉ sau khi có đủ cỡ và SHA256 thì file mới được coi là của script
    def nhan_file!(ten)
      raise Dung, "Không thấy #{ten} sau khi tạo" unless File.file?(duong(ten))
      @ds_file[ten] = van_tay_file(ten)
    end

    def kiem_file!(ten)
      goc = @ds_file[ten]
      raise Dung, "Không phải file của script: #{ten}" unless goc
      raise Dung, "Mất file #{ten}" unless File.file?(duong(ten))
      nay = van_tay_file(ten)
      raise Dung, "File thử #{ten} đã bị thay đổi: cỡ #{goc['co']} thành #{nay['co']}, SHA256 #{goc['sha256'][0, 12]} thành #{nay['sha256'][0, 12]}" unless nay == goc
    end

    def chuan(p) File.expand_path(p.to_s.dup.force_encoding('UTF-8').tr('\\', '/')).downcase end

    # Đúng đường dẫn đang chờ, và là file script đã tạo, đã có cỡ và SHA256
    def cua_script?(m)
      p = m && m.path.to_s
      return false if p.nil? || p.empty? || @cho_path.to_s.empty?
      chuan(p) == chuan(@cho_path) && @ds_file.keys.any? { |t| chuan(duong(t)) == chuan(p) }
    end

    # Để ghi nhật ký: mọi file trong thư mục, có khớp số đã ghi không, có mở để ghi được không (mở rồi đóng, không ghi gì)
    def cac_file
      Dir.children(@dir).sort.reject { |t| t.end_with?('.jsonl', '.json') }.map do |t|
        p = duong(t)
        r = { 'co' => thu { File.size(p) }, 'sha256' => thu { Digest::SHA256.file(p).hexdigest }, 'mo_ghi_duoc' => thu { File.open(p, 'rb+') { true } } }
        r['khop_luc_tao'] = @ds_file[t] ? @ds_file[t] == { 'co' => r['co'], 'sha256' => r['sha256'] } : 'không phải file script đã nhận'
        [t, r]
      end.to_h
    end

    # ---------- Chụp và so ----------
    def chup
      m = Sketchup.active_model
      return { model: nil } unless m
      return { model: m, ngoai: true } if file_ngoai?(m.path.to_s)
      { model: m, model_path: thu { m.path.to_s }, moc: thu { LqdBase::Moc.new(m) }, tt: nhan_trang_thai(che_loi_doc(LqdBase::TrangThai.doc(m, true))), td: thu { tu_dien(m) }, ck: thu { chu_ky(m) }, vl: thu { m.materials.map { |x| x.name.to_s }.sort }, la: thu { tu_dien_la(m) } }
    end

    def chu_ky(m)
      nhan_hinh(che_ck(LqdBase::ChuKy.doc(m).reject { |k, _| k == 'thuoc_tinh_model' }))
    end

    # BASE đặt tên mỗi hình bằng SHA256 của nội dung CHƯA che, gồm cả từ điển ở mặt và cạnh. Thay bằng nhãn trung tính ở
    # bảng hinh và ở mọi node, để không mã nào như vậy ra ngoài (023, API-13). Nhãn theo nội dung đã che và giữ suốt lần
    # chạy: hình giống nhau thì cùng nhãn, khác bất cứ thứ gì thì khác nhãn. Node trỏ tới mã không có trong bảng, hay cấu trúc sai, thì báo lỗi
    # bằng câu cố định: ngoại lệ gốc mang nguyên mã trong message và key nên bị bỏ hẳn, kể cả ở cause (025, API-14)
    def nhan_hinh(ck)
      @ma_hinh ||= {}
      nhan = ck['hinh'].map { |ma, h| [ma, "hình_#{@ma_hinh[h] ||= @ma_hinh.size + 1}"] }.to_h
      doi = ->(n) { n.merge('hinh' => nhan.fetch(n['hinh']), 'con' => n['con'].map(&doi)) }
      ck.merge('hinh' => ck['hinh'].map { |ma, h| [nhan.fetch(ma), h] }.to_h, 'doi_tuong' => ck['doi_tuong'].map(&doi))
    rescue StandardError
      raise KeyError, CAU_MA_HINH, cause: nil
    end

    # Trạng thái của BASE cũng mang hai mã SHA256 tính từ dữ liệu chưa che: hình của từng definition, và nội dung cả model.
    # Mỗi mã một số riêng trong cả lần chạy, nên vẫn so được
    def nhan_trang_thai(tt)
      so = ->(ma) { "nội_dung_#{(@ma_nd ||= {})[ma] ||= @ma_nd.size + 1}" }
      tt.map do |k, v|
        [k, k == 'definition' && v.is_a?(Array) ? v.map { |ten, mo_ta, ma| [ten, mo_ta, so.(ma)] } : k == 'noi_dung' && v.is_a?(String) ? so.(v) : v]
      end.to_h
    end

    # Từ điển này nếu nằm ở group, mặt hay definition thì cũng che như ở model
    def che_ck(x)
      case x
      when Array then x.map { |y| che_ck(y) }
      when Hash then x.map { |k, v| [k, k == GSU && v.is_a?(Hash) ? v.map { |a, b| [nhan_khoa(k, a), che(k, a, b)] }.to_h : k == NGUOI_SUA ? che(nil, k, v) : che_ck(v)] }.to_h
      else x
      end
    end

    # Mục không đọc được mang theo nguyên văn lỗi của SketchUp, nên theo cùng quy tắc với chu_loi
    def che_loi_doc(tt)
      kd = LqdBase::TrangThai::KHONG_DOC
      tt.map { |k, v| [k, v.is_a?(Hash) && v.key?(kd) ? v.merge(kd => che_chu(v[kd], CAU_LOI_GSU)) : v] }.to_h
    end

    def tu_dien(m)
      LqdBase::ModelDau.thuoc_tinh_model(m).map { |t, h| [t, h.map { |k, v| [nhan_khoa(t, k), [v.class.name, che(t, k, v)]] }.to_h] }.to_h
    end

    # Tên khóa thừa của GSU_ContributorsInfo có thể mang thông tin cá nhân, nên thay bằng nhãn trung tính.
    # Mỗi tên một số riêng trong cả lần chạy, nên thêm, xóa hay đổi tên khóa vẫn thấy là khác
    def nhan_khoa(t, k)
      return k unless t == GSU && !KHUON_GSU.key?(k)
      @ma_khoa ||= {}
      "khóa_thừa_#{@ma_khoa[k] ||= @ma_khoa.size + 1}"
    end

    # Bản vẽ không nằm trong thư mục của script: chỉ biết là có, không đọc và không ghi tên hay nội dung
    def file_ngoai?(p)
      !p.empty? && !(@dir && chuan(p).start_with?("#{chuan(@dir)}/"))
    end

    # Từ điển lạ hoặc sai khuôn. Riêng GSU_ContributorsInfo theo khuôn của script, mọi từ điển khác theo phép kiểm của BASE
    def tu_dien_la(m)
      d = LqdBase::TrangThai::Doc.new(m)
      (d.g(m, :attribute_dictionaries) || []).map { |t| d.can(t, :name) == GSU ? sai_gsu(d, t) : che_chu(LqdBase::ModelDau.xet_tu_dien(d, m, t, 'model')) }.compact
    end

    # nil là đúng khuôn. Chỉ nêu tên hai khóa chuẩn, kiểu dữ liệu và số khóa thừa; riêng VersionKey là số nguyên thì nêu số
    def sai_gsu(d, t)
      nd = LqdBase::ModelDau.doc_tu_dien(d, t)
      sai = []
      sai << "thừa #{(nd.keys - KHUON_GSU.keys).size} khóa" unless (nd.keys - KHUON_GSU.keys).empty?
      sai << "thiếu khóa #{(KHUON_GSU.keys - nd.keys).join(', ')}" unless (KHUON_GSU.keys - nd.keys).empty?
      KHUON_GSU.each { |k, dung| sai << (k != NGUOI_SUA && nd[k].is_a?(Integer) ? "#{k} = #{nd[k]}" : "#{k} có kiểu #{nd[k].class}") if nd.key?(k) && !dung.call(nd[k]) }
      sai << 'có từ điển con' unless (d.g(t, :attribute_dictionaries) || []).to_a.empty?
      sai.empty? ? nil : "từ điển #{GSU} khác khuôn (#{sai.join('; ')})"
    end

    # Câu báo của BASE có thể nêu nguyên giá trị khi sai khuôn. Câu nào nhắc tới từ điển này hoặc khóa này thì bỏ TOÀN BỘ,
    # thay bằng câu cố định. Không cắt, không tìm chỗ bắt đầu hay kết thúc của giá trị: giá trị có thể chứa mọi ký tự
    def che_chu(s, cau = "từ điển #{GSU} không đúng khuôn, không nêu giá trị")
      s && (s.include?(GSU) || s.include?(NGUOI_SUA)) ? cau : s
    end

    # Lý do BASE không coi là model trống, đã che. Mọi chỗ của script dùng hàm này, không gọi thẳng hàm của BASE.
    # Số dòng giữ nguyên, nên che không làm mất việc dừng
    def ly_do(m)
      LqdBase::ModelDau.ly_do(m).map { |x| (y = che_chu(x)).equal?(x) ? x : "#{y} (#{kieu_gsu(m)})" }
    end

    # Chỉ tên hai khóa chuẩn, nhãn của khóa thừa, kiểu dữ liệu, có từ điển con hay không
    def kieu_gsu(m)
      d = LqdBase::TrangThai::Doc.new(m)
      t = (d.g(m, :attribute_dictionaries) || []).find { |x| d.can(x, :name) == GSU }
      return 'không nằm ở model' unless t
      l = LqdBase::ModelDau.doc_tu_dien(d, t).map { |k, v| "#{nhan_khoa(GSU, k)}: #{v.class}#{' rỗng' if v == ''}" }
      l << 'có từ điển con' unless (d.g(t, :attribute_dictionaries) || []).to_a.empty?
      l.join(', ')
    rescue StandardError, NotImplementedError
      'không đọc được kiểu'
    end

    # Không đọc được mục nào, hoặc có từ điển lạ, thì không dùng lần chụp này để làm gì tiếp
    def doc_duoc!(c)
      raise Dung, 'Không còn model đang mở' unless c[:model]
      raise Dung, 'Đang mở một file không phải của script' if c[:ngoai]
      kd = LqdBase::TrangThai.khong_doc_duoc(c[:tt]) + [c[:td], c[:ck], c[:vl], c[:la], c[:moc]].grep(String)
      raise Dung, "Có mục không đọc được: #{kd.join('; ')}" unless kd.empty?
      raise Dung, "Có dữ liệu lạ trong model: #{c[:la].join('; ')}" unless c[:la].empty?
    end

    # Khóa này có thể nhận ra tài khoản. Chỉ ghi rỗng hay không và số thứ tự trong lần chạy: đủ để biết có đổi không,
    # không suy ngược được giá trị
    # Trong GSU_ContributorsInfo thì che mọi giá trị trừ VersionKey là số nguyên: khóa thừa cũng có thể mang tên người sửa
    def che(t, k, v)
      return v.is_a?(Float) && !v.finite? ? v.to_s : v unless k == NGUOI_SUA || (t == GSU && !(k == 'VersionKey' && v.is_a?(Integer)))
      v == '' ? '(đã che, rỗng)' : "(đã che, giá trị thứ #{@ma_che[v] ||= @ma_che.size + 1})"
    end

    def mo_ta(c)
      m = c[:model]
      return 'không có model đang mở' unless m
      return 'một file không phải của script, không đọc nội dung' if c[:ngoai]
      { 'object_id' => m.object_id, 'path' => m.path.to_s, 'modified' => thu { m.modified? }, 'so_doi_tuong' => thu { m.entities.size },
        'nhom_tuy_chon' => thu { m.options.map { |p| [p.name, p.size] } }, 'tu_dien' => c[:td], 'khong_doc' => LqdBase::TrangThai.khong_doc_duoc(c[:tt]),
        'xet_model_trong' => ly_do(m) }
    end

    # Chỉ ghi nguyên văn giá trị đơn giản. inspect của đối tượng lớn có thể lộ dữ liệu trong model
    def gon(v)
      return che_chu(v.inspect, CAU_LOI_GSU) if v.is_a?(String)
      [nil, true, false].include?(v) || v.is_a?(Integer) ? v.inspect : "(#{v.class})"
    end

    # cu, moi: hai lần chụp. Model cũ có thể đã đóng, nên chỉ hỏi nó những gì an toàn
    def so(cu, moi)
      return { 'cung_doi_tuong_model' => false, 'ghi_chu' => 'có lần chụp không có model' } unless cu[:model] && moi[:model]
      return { 'ghi_chu' => 'một file không phải của script, không so' } if cu[:ngoai] || moi[:ngoai]
      { 'cung_doi_tuong_model' => cu[:model].equal?(moi[:model]),
        'model_cu_con_valid' => thu { cu[:model].valid? },
        'moc_cu_van_khop' => LqdBase::Moc::LOAI.keys.map { |k| [k, thu { cu[:moc].cung?(k, moi[:model]) ? true : false }] }.to_h,
        'moc_cu_con_song' => thu { cu[:moc].con_song? },
        'trang_thai_doi' => so_sau(bo_noi_dung(cu[:tt]), bo_noi_dung(moi[:tt])), 'vat_lieu_doi' => so_sau(cu[:vl], moi[:vl]), 'tu_dien_doi' => so_sau(cu[:td], moi[:td]), 'chu_ky_doi' => so_sau(cu[:ck], moi[:ck]) }
    end

    # noi_dung của BASE gộp cả hình lẫn từ điển thành một mã, nên không biết đổi vì cái nào. Hình, vật liệu và
    # từ điển đã được so riêng, chi tiết hơn; tag và definition có mục riêng trong trạng thái
    def bo_noi_dung(tt)
      tt.reject { |k, _| k == 'noi_dung' }
    end

    # Từng chỗ khác nhau giữa hai cấu trúc, luôn đủ, không giới hạn số lượng: kết quả này vừa là số đo vừa dùng để
    # quyết định dừng. Rỗng là giống hệt
    def so_sau(a, b, cho = '', kq = [])
      return kq if a == b
      if a.is_a?(Hash) && b.is_a?(Hash)
        (a.keys | b.keys).each { |k| so_sau(a.fetch(k, '(không có)'), b.fetch(k, '(không có)'), "#{cho}/#{k}", kq) }
      elsif a.is_a?(Array) && b.is_a?(Array) && a.size == b.size
        a.each_index { |i| so_sau(a[i], b[i], "#{cho}/#{i}", kq) }
      else
        kq << [cho, a, b]
      end
      kq
    end

    # Tên các mục khác nhau giữa hai lần chụp, trừ những mục được phép
    def ngoai_du_kien(d, phep)
      l = d['trang_thai_doi'].map { |x| x[0].split('/')[1] }.uniq - phep[:tt]
      l += d['tu_dien_doi'].map { |x| x[0].split('/')[1] }.uniq.reject { |t| phep[:td].include?(t) }.map { |t| "từ điển #{t}" }
      l << 'vật liệu' unless d['vat_lieu_doi'].empty?
      unless phep[:danh_tinh]
        l << 'đối tượng model' unless d['cung_doi_tuong_model'] == true
        l.concat(d['moc_cu_van_khop'].reject { |_, v| v == true }.keys.map { |k| "mốc #{k}" })
      end
      l
    end

    # Giữa hai bước, và ngay trước khi đóng hay mở: không mục nào được khác lần chụp cuối
    def khong_doi!(nay, luc)
      doc_duoc!(nay)
      d = so(@cuoi, nay)
      l = ngoai_du_kien(d, DU_KIEN['xem'])
      l << 'hình' unless d['chu_ky_doi'].empty?
      raise Dung, "Model đã đổi ngoài các bước của script (#{luc}): #{l.join(', ')}" unless l.empty?
    end

    def kiem_yen!
      nay = chup
      ghi('giua_hai_buoc', 'doi' => so(@cuoi, nay), 'su_kien' => lay_su_kien, 'file' => cac_file) # ghi trước/sau rồi mới quyết định
      khong_doi!(nay, 'giữa hai bước')
      @ds_file.each_key { |t| kiem_file!(t) }
      @cuoi = nay
    end

    # Sau close(true): model mới đã xuất hiện và trống theo đủ 12 mục chưa. Trả về lý do phải chờ thêm.
    # Hiện ra một model có đường dẫn khác thì không chờ: đó không phải model của script
    def chua_san_sang(c)
      return ['chưa có model nào'] unless c[:model]
      p = c[:model].path.to_s
      raise Dung, 'Sau khi đóng lại hiện ra một file khác, không phải model mới' if c[:ngoai] || !(p.empty? || chuan(p) == chuan(@cuoi[:model_path]))
      return ['model cũ vẫn đang mở'] unless p.empty?
      ly_do(c[:model])
    end

    # Khi model đã yên: chỉ những thay đổi dự kiến của đúng loại bước này, và đúng giá trị dự kiến
    def hau_kiem!(loai, sau)
      doc_duoc!(sau)
      path = sau[:tt]['duong_dan']
      dung = @cho_path.to_s.empty? ? path.empty? : chuan(path) == chuan(@cho_path)
      raise Dung, "Sau bước này model đang mở là #{path.inspect}, không như dự kiến" unless dung
      return kiem_model_moi!(sau) if loai == 'dong'
      doc_duoc!(@ngay)
      sua = sau[:tt]['modified']
      raise Dung, "modified? là #{sua} sau bước #{loai}, không như dự kiến" if %w[save mo].include?(loai) && sua != false || loai == 've' && sua != true
      goc = loai == 'mo' ? @ngay : @cuoi
      d = so(goc, sau)
      l = ngoai_du_kien(d, DU_KIEN.fetch(loai))
      l << 'hình' unless loai == 've' ? them_dung_mot_group?(@cuoi, sau) : d['chu_ky_doi'].empty?
      raise Dung, "Bước #{loai} làm đổi thứ không dự kiến: #{l.join(', ')}" unless l.empty?
    end

    # Model mới sau close(true): trống theo khuôn của BASE, và mang đúng các từ điển như model trống lúc đầu
    # (cùng một template). Ngoại lệ của save và save_copy không áp dụng ở đây
    def kiem_model_moi!(sau)
      kiem_trong!(sau[:model])
      l = so_sau(@td_dau, sau[:td]).map { |x| x[0].split('/')[1] }.uniq
      raise Dung, "Bước dong: model mới có từ điển khác model trống lúc đầu: #{l.join(', ')}" unless l.empty?
    end

    # Quy tắc riêng của bước mở file: chỉ đo và ghi, không coi là ngoại lệ của save. Khuôn vẫn được kiểm ở doc_duoc!,
    # và từ lúc open_file trả về tới khi model yên thì không từ điển nào được đổi
    def do_gsu(c)
      g = @luc_sao[File.basename(@cho_path)]
      return 'không có lần chụp nguồn' unless g && c[:td].is_a?(Hash)
      { 'luc_save_copy' => g[:td][GSU], 'sau_khi_mo' => c[:td][GSU], 'giong_nhau' => g[:td][GSU] == c[:td][GSU] }
    end

    # Mọi thứ cũ còn nguyên, và thêm đúng một group, một definition
    def them_dung_mot_group?(cu, moi)
      a = cu[:ck]
      b = moi[:ck]
      a['mat_roi'] == b['mat_roi'] && a['vat_lieu'] == b['vat_lieu'] && (a['doi_tuong'] - b['doi_tuong']).empty? &&
        b['doi_tuong'].size == a['doi_tuong'].size + 1 && moi[:tt]['definition'].size == cu[:tt]['definition'].size + 1
    end

    # ---------- Hàng đợi ----------
    def hen
      da = false
      UI.start_timer(CHO, false) do
        next if da || !@dang_chay # SketchUp trước 2023.1 có thể gọi lại timer khi có hộp thoại
        da = true
        begin
          @viec.empty? ? ket_thuc(nil) : (@pha == :truoc ? lam_buoc : cho_yen; hen)
        rescue Exception => e # rubocop:disable Lint/RescueException
          ket_thuc(e)
        end
      end
    end

    # Nhịp thứ nhất của một bước: kiểm yên, gọi API, chụp ngay
    def lam_buoc
      ten, loai, lam = @viec.first
      @buoc = "truoc_#{ten}"
      kiem_yen!
      @buoc = ten
      @tra_ve = '(chưa gọi hoặc API không trả về)'
      ghi('bat_dau', nil) # ghi trước khi làm, để biết đang ở đâu nếu SketchUp treo
      t = gio
      loi = begin
        lam.call
        nil
      rescue StandardError, NotImplementedError => e
        e
      end
      ms = ((gio - t) * 1000).round(1)
      @ngay = chup
      ghi(loi ? 'loi' : 'ngay_sau_khi_goi', 'loai' => loai, 'tra_ve' => gon(@tra_ve), 'loi' => loi && chu_loi(loi), 'ms' => ms, 'su_kien' => lay_su_kien,
                                            'model' => mo_ta(@ngay), 'so_voi_truoc_buoc' => so(@cuoi, @ngay), 'file' => cac_file)
      raise loi if loi
      @pha = :cho
      @lan_cho = 0
    end

    # Nhịp thứ hai: chờ model yên, kiểm hậu điều kiện, rồi mới tính là xong
    def cho_yen
      ten, loai, = @viec.first
      @lan_cho += 1
      sau = chup
      if loai == 'dong'
        cho = chua_san_sang(sau)
        unless cho.empty?
          ghi('cho_model_moi', 'lan' => @lan_cho, 'ly_do' => cho, 'model' => mo_ta(sau), 'su_kien' => lay_su_kien)
          raise Dung, "Đã chờ #{@lan_cho} nhịp sau close(true) mà chưa có model mới, trống: #{cho.join('; ')}" if @lan_cho >= CHO_TOI_DA
          return
        end
      end
      ghi('da_yen', 'loai' => loai, 'so_nhip_cho' => @lan_cho, 'su_kien' => lay_su_kien, 'model' => mo_ta(sau), 'so_voi_truoc_buoc' => so(@cuoi, sau),
                    'so_voi_ngay_sau_khi_goi' => so(@ngay, sau), 'so_voi_luc_save_copy' => (so_luc_sao(sau) if loai == 'mo'),
                    'gsu_khi_mo' => (do_gsu(sau) if loai == 'mo'), 'file' => cac_file)
      hau_kiem!(loai, sau)
      @cuoi = sau
      @xong << ten
      @viec.shift
      @pha = :truoc
      ghi('xong', nil)
    end

    # Model mở từ file so với model nguồn lúc save_copy ra file đó. Chỉ ghi: khác nhau ở đây là kết quả đo,
    # còn file thì đã khớp SHA256 trước khi mở
    def so_luc_sao(c)
      g = @luc_sao[File.basename(@cho_path)]
      return 'không có lần chụp nguồn' unless g && c[:tt]
      { 'trang_thai' => so_sau(bo_noi_dung(g[:tt]), bo_noi_dung(c[:tt])), 'tu_dien' => so_sau(g[:td], c[:td]), 'chu_ky' => so_sau(g[:ck], c[:ck]) }
    end

    def su_kien(ten, m)
      return unless @dang_chay
      (@ds_su_kien ||= []) << { 'ten' => ten, 'buoc' => @buoc, 'luc' => gio.round(4), 'path' => thu { file_ngoai?(m.path.to_s) ? '(file không phải của script)' : File.basename(m.path.to_s) }, 'la_model_dang_mo' => thu { m.equal?(Sketchup.active_model) } }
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
      "LỖI #{chu_loi(e)}"
    end

    # Thông báo lỗi của Windows có thể không phải UTF-8; để nguyên thì JSON không ghi được, mất nhật ký đúng lúc cần
    # Nội dung có nhắc GSU_ContributorsInfo hoặc LastModifiedByKey thì ẩn toàn bộ, chỉ giữ loại ngoại lệ (021, API-10).
    # Mọi kênh đều lấy lỗi qua hàm này: nhật ký, báo cáo, hộp kết thúc
    def chu_loi(e)
      "#{e.class}: #{che_chu(e.message.to_s.dup.force_encoding('UTF-8').scrub('?'), CAU_LOI_GSU)}"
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
        'encoding_default_internal' => Encoding.default_internal&.name, 'encoding_default_external' => Encoding.default_external.name, # chỉ để chẩn đoán
        'sha_base' => SHA_BASE, 'template' => thu { File.basename(Sketchup.template.to_s) }, 'extension_khac_da_nap' => 0,
        'thu_muc' => @dir, 'ma_open_file_thanh_cong' => ma_thanh_cong, 'du_kien_tung_buoc' => DU_KIEN, 'gioi_han' => GIOI_HAN }
    end

    # Đường ra duy nhất. Không đóng, không xóa gì: lỗi ở đâu thì để model và file nguyên ở đó
    def ket_thuc(e)
      chua_bat_dau = !@dang_chay
      @dang_chay = false
      begin
        Sketchup.remove_observer(@quan_sat) if @quan_sat
      rescue StandardError => x
        puts "Không gỡ được phần quan sát (#{x.class}); chi tiết đã được ẩn." # không đưa nội dung lỗi ra Console
      end
      @quan_sat = nil
      if chua_bat_dau
        return bao("DÒ API không chạy.\n#{e.class}: #{ly_do_truoc(e)}\n\nModel được để nguyên.")
      end
      loi = e && chu_loi(e)
      bc = thu { bao_cao(loi, e) }
      begin
        ghi('ket_thuc', bc)
        moi("#{@dir}/bao_cao.json", JSON.pretty_generate(bc))
        moi("#{@dir}/SHA256SUMS.txt", Dir.children(@dir).sort.map { |t| "#{thu { Digest::SHA256.file(duong(t)).hexdigest }}  #{t}\n" }.join)
      rescue StandardError => x
        loi = "#{loi} | Không ghi được phần kết: #{chu_loi(x)}"
      end
      bao("#{loi ? "DÒ API DỪNG ở bước #{@buoc}, xong #{@xong.size}/#{viec.size}.\n#{loi}\n\nModel đang mở được để nguyên." : "DÒ API xong #{@xong.size}/#{viec.size} bước."}\n" \
          "Kết quả: #{@dir}\n\n#{GIOI_HAN}")
    ensure
      @cuoi = @ngay = @luc_sao = @ma_che = @ma_khoa = @ma_hinh = @ma_nd = @td_dau = nil
    end

    # 'wbx' chứ không phải File::BINARY: cờ số không đổi bảng mã, nên nếu Encoding.default_internal là UTF-8 thì ghi chữ
    # tiếng Việt sẽ báo lỗi và để lại báo cáo rỗng. x: báo lỗi nếu file đã có
    def moi(p, text)
      File.open(p, 'wbx') { |f| f.write(text.dup.force_encoding('BINARY')) }
    end

    # Dừng ở đâu, model nào đang mở, file nào đã tạo và còn khớp không
    def bao_cao(loi, e)
      m = thu { Sketchup.active_model }
      { 'gioi_han' => GIOI_HAN, 'ket_qua' => loi ? 'DUNG' : 'XONG', 'loi' => loi, 'noi_loi' => e && (e.backtrace || []).first(5).map { |d| d.sub(__FILE__, 'do_api.rb') },
        'buoc_cuoi' => @buoc, 'giai_doan' => @pha.to_s, 'buoc_da_xong' => @xong, 'so_buoc' => viec.size, 'thu_muc' => @dir,
        'model_dang_mo' => m.is_a?(String) || m.nil? ? (m || 'không có model') : { 'path' => thu { cua_script?(m) || m.path.to_s.empty? ? m.path.to_s : '(file không phải của script, không ghi tên)' },
                                                                                   'la_file_cua_script' => thu { cua_script?(m) }, 'modified' => thu { m.modified? }, 'so_doi_tuong' => thu { m.entities.size } },
        'file_da_tao' => @ds_file.map { |t, g| [t, { 'luc_tao' => g, 'hien_tai' => thu { kiem_file!(t); 'khớp' } }] }.to_h,
        'file_khac_trong_thu_muc' => thu { Dir.children(@dir).sort - @ds_file.keys } }
    end

    # Câu cố định theo mã. Không đọc nội dung của ngoại lệ
    def ly_do_truoc(e)
      ma = e.ma if e.is_a?(Dung)
      ma = :da_doi if defined?(LqdBase::LoiSoHuu) && e.is_a?(LqdBase::LoiSoHuu) # doi_khop! sau khi hỏi xác nhận
      LY_DO_TRUOC.fetch(ma, LY_DO_KHAC)
    end

    def bao(t)
      UI.messagebox(t)
      nil
    end
  end
end

LqdDoApi.chay unless defined?(LQD_DO_API_THU)
