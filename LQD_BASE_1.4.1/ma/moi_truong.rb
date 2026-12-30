# encoding: UTF-8
# Kiểm môi trường và kiểm plugin đang cài đúng bản gốc 1.30.1
module LqdBase
  PHIEN_BAN = '1.4.1'.freeze
  GOC = File.dirname(File.dirname(__FILE__.dup.force_encoding('UTF-8'))).freeze
  RBZ = 'LQD_Stair_v1_30_1.rbz'.freeze

  module MoiTruong
    # SHA256 của bản gốc, chép từ SHA256_MANIFEST.txt
    def self.manifest
      File.read(File.join(GOC, 'goc', 'SHA256_MANIFEST.txt'), mode: 'rb').force_encoding('UTF-8')
          .lines.map(&:strip).reject { |l| l.empty? || l.start_with?('#') }
          .map { |l| l.split(/\s+/, 2).reverse }.to_h
    end

    def self.thu_muc_plugin
      file = LQD_Stair.method(:build_stair).source_location[0].dup.force_encoding('UTF-8').tr('\\', '/')
      File.dirname(File.dirname(file))
    end

    # [[tên, đạt?, chi tiết], ...]
    def self.kiem(khac = false)
      kq = []
      v = Sketchup.version.to_s
      kq << ['SketchUp 2022', khac || v.start_with?('22.'), v]
      kq << ['Ruby 2.7.2', khac || RUBY_VERSION == '2.7.2', RUBY_VERSION]
      rbz = File.join(GOC, 'goc', RBZ)
      dung = manifest
      kq << ['File RBZ gốc trong bộ công cụ', File.exist?(rbz) && Ghi.sha(rbz) == dung[RBZ], RBZ]
      unless defined?(LQD_Stair) && LQD_Stair.respond_to?(:build_stair)
        kq << ['Plugin LQD_Stair đã nạp', false, 'Chưa thấy plugin. Cài bản 1.30.1 gốc rồi khởi động lại SketchUp.']
        return kq
      end
      dir = thu_muc_plugin
      sai = dung.reject { |f, _| f == RBZ }.reject do |f, h|
        p = File.join(dir, f)
        File.exist?(p) && Ghi.sha(p) == h
      end.keys
      kq << ['23 file plugin đã cài trùng SHA256 bản gốc', sai.empty?, sai.empty? ? dir : "Khác hoặc thiếu: #{sai.join(', ')}"]
      la = Ghi.liet_ke(File.join(dir, 'LQD_Stair')).map { |f| "LQD_Stair/#{f}" } - dung.keys
      kq << ['Không có file lạ trong thư mục LQD_Stair', la.empty?, la.empty? ? 'Không có' : la.join(', ')]
      goc = goc_plugins
      dung_cho = goc.any? { |g| chuan(g) == chuan(dir) }
      kq << ['Plugin nằm đúng thư mục Plugins của SketchUp', dung_cho, dung_cho ? dir : "#{dir} không thuộc: #{goc.join(', ')}"]
      la = file_la_o_goc(dir, goc)
      kq << ['Không có file lạ liên quan LQD_Stair ở thư mục Plugins', la.empty?, la.empty? ? 'Không có' : la.join('; ')]
      la = ma_la(dir)
      kq << ['Mọi hàm LQD_Stair đang chạy đều từ file đã kiểm', la.empty?, la.empty? ? 'Đúng' : la.join('; ')]
      la = extension_la
      kq << ['LQD_Stair là extension duy nhất được nạp', la == 0, la == 0 ? 'Đúng' : (la ? "Có #{la} extension khác đang nạp. Hãy tắt chúng rồi khởi động lại SketchUp" : 'Không đọc được danh sách extension')]
      kq << ['Có đủ hai mã thành công của open_file', LqdBase.ma_mo.size == 2, "#{LqdBase.ma_mo.size}/2"]
      kq
    end

    # Số extension khác LQD_Stair đang nạp; nil là không đọc được, tức là không đạt. Chỉ nêu số lượng, không nêu tên
    def self.extension_la
      ds = Sketchup.extensions.select(&:loaded?)
      ds.count { |e| e.name.to_s == 'LQD_Stair' } == 1 ? ds.size - 1 : nil
    rescue StandardError, NotImplementedError
      nil
    end

    # File .rb rời ở thư mục Plugins vẫn được SketchUp nạp dù mọi extension đã tắt. Chỉ đếm để ghi vào báo cáo
    def self.so_file_roi
      goc_plugins.select { |g| File.directory?(g) }.sum { |g| Dir.entries(g).count { |f| f =~ /\.rb[es]?\z/i && f != 'LQD_Stair.rb' } }
    end

    def self.chuan(path)
      File.expand_path(path.dup.force_encoding('UTF-8').tr('\\', '/')).downcase
    end

    # Các thư mục mà SketchUp nạp plugin
    def self.goc_plugins
      ds = [Sketchup.find_support_file('Plugins')] + $LOAD_PATH.select { |p| File.basename(p.to_s.tr('\\', '/')).casecmp('plugins').zero? }
      ds.compact.map { |p| p.to_s.dup.force_encoding('UTF-8').tr('\\', '/') }.uniq { |p| chuan(p) }
    end

    # Thư mục Plugins chứa cả plugin khác của bạn, nên chỉ báo file có liên quan tới LQD_Stair:
    # tên giống LQD_Stair, bản cài thứ hai, hoặc file .rb có nhắc tới module LQD_Stair
    def self.file_la_o_goc(dir, goc)
      (goc + [dir]).uniq { |g| chuan(g) }.select { |g| File.directory?(g) }.flat_map do |g|
        chinh = chuan(g) == chuan(dir)
        Dir.entries(g, encoding: 'UTF-8').sort.map do |f|
          next if f.start_with?('.') || (chinh && %w[LQD_Stair LQD_Stair.rb].include?(f))
          p = File.join(g, f)
          next "#{p}: tên giống LQD_Stair" if f =~ /lqd[\s_.-]*stair/i
          next unless File.file?(p) && f =~ /\.rb\z/i
          "#{p}: có nhắc tới LQD_Stair" if File.binread(p) =~ /\bLQD_Stair\b/n
        end.compact
      end
    end

    # Plugin khác có thể sửa hàm LQD_Stair trong bộ nhớ, kể cả khi file của nó đã mã hóa.
    # Vì vậy kiểm cả nơi định nghĩa của từng hàm đang chạy
    def self.ma_la(dir)
      trong = chuan(File.join(dir, 'LQD_Stair')) + '/'
      sai = []
      xet = lambda do |mod, da|
        next if da.include?(mod)
        da << mod
        ham = mod.singleton_methods(false).map { |t| [t, mod.method(t)] } +
              (mod.instance_methods(false) + mod.private_instance_methods(false)).map { |t| [t, mod.instance_method(t)] }
        ham.each do |t, h|
          f = h.source_location && h.source_location[0]
          sai << "#{mod}##{t} từ #{f}" if f && !chuan(f).start_with?(trong)
        end
        mod.constants(false).each do |c|
          next if mod.autoload?(c)
          v = mod.const_get(c)
          xet.call(v, da) if v.is_a?(Module) && v.name.to_s.start_with?('LQD_Stair')
        end
      end
      xet.call(LQD_Stair, [])
      sai
    end

    # Chuỗi lấy từ hệ thống có thể không phải UTF-8
    def self.sach(s)
      s.to_s.encode('UTF-8', invalid: :replace, undef: :replace).scrub('?')
    end

    def self.windows
      require 'win32/registry'
      Win32::Registry::HKEY_LOCAL_MACHINE.open('SOFTWARE\Microsoft\Windows NT\CurrentVersion') do |r|
        return sach("#{r['ProductName']} (build #{r['CurrentBuild']})")
      end
    rescue LoadError, StandardError
      RUBY_PLATFORM
    end

    def self.thong_tin
      { cong_cu: PHIEN_BAN, sketchup: Sketchup.version.to_s, ruby: RUBY_VERSION, he_dieu_hanh: windows,
        plugin: Sketchup.extensions.select { |e| e.name == 'LQD_Stair' }.map { |e| e.version.to_s }.first,
        extension_dang_bat: Sketchup.extensions.select(&:loaded?).map { |e| sach("#{e.name} #{e.version}") }.sort,
        so_file_roi_o_plugins: so_file_roi, thu_muc_plugins: goc_plugins,
        file_o_thu_muc_plugins: Dir.entries(thu_muc_plugin, encoding: 'UTF-8').reject { |f| f.start_with?('.') }.sort.map { |f| sach(f) },
        nen_tang: RUBY_PLATFORM, thoi_diem: Time.now.strftime('%Y-%m-%d %H:%M:%S %z') }
    end
  end
end
