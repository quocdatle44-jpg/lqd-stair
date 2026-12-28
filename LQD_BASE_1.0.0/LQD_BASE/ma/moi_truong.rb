# encoding: UTF-8
# Kiểm môi trường và kiểm plugin đang cài đúng bản gốc 1.30.1
module LqdBase
  PHIEN_BAN = '1.0.0'.freeze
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
      kq << ['Không có file lạ trong thư mục plugin', la.empty?, la.empty? ? 'Không có' : la.join(', ')]
      kq
    end

    # Mô hình đang mở phải trống việc: công cụ sẽ đóng nó mà không lưu
    def self.mo_hinh_an_toan?
      m = Sketchup.active_model
      m.path.to_s.empty? && !m.modified?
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
        thoi_diem: Time.now.strftime('%Y-%m-%d %H:%M:%S %z') }
    end
  end
end
