# encoding: UTF-8
# Tạo bản công khai của một lượt (thiết kế 1.4.0, mục 7.3, 7.4). Chỉ đọc lượt gốc. Sau khi ghi thì quét lại toàn bộ;
# còn bất cứ thứ gì bị cấm thì xóa bản vừa tạo và báo lỗi, không để lại bản nào.
module LqdBase
  module CongKhai
    GEO = 'GeoReference'.freeze
    # Khóa JSON bị bỏ hẳn giá trị, ở mọi cấp
    KHOA_BO = %w[extension_dang_bat file_o_thu_muc_plugins thu_muc_plugins he_dieu_hanh noi ban_sao vet template].freeze
    MA_SHA = /(?<![0-9a-f])[0-9a-f]{64}(?![0-9a-f])/.freeze
    DUONG = %r{(?<![A-Za-z])[A-Za-z]:[\\/]+[^"'\n;|<>]*|(?<![\w.<>/])/(?:home|Users|tmp|var|mnt|root)/[^"'\n;|<>\s]*}.freeze
    CAM = { 'đường dẫn trên máy' => DUONG, 'thư mục người dùng' => %r{(?i)[\\/]users[\\/]|appdata}, 'mã SHA256' => MA_SHA, 'email' => /[\w.+-]+@[\w-]+\.\w{2,}/ }.freeze

    class << self
      # Trả về thư mục đã tạo
      def tao(dir, noi)
        luot = Luot.new(dir)
        raise LoiBangChung, 'Nơi ghi bản công khai phải nằm ngoài thư mục kết quả' if "#{File.expand_path(noi)}/".start_with?("#{File.expand_path(dir)}/")
        ra = File.join(noi, "CONG_KHAI_#{luot.id}")
        raise LoiBangChung, "Đã có #{File.basename(ra)}, không ghi đè" if File.exist?(ra)
        @cam = gia_tri_cam(dir)
        @bo = Hash.new(0)
        Dir.mkdir(ra)
        begin
          chep_het(luot, ra)
          ghi_phu(luot, ra)
          sot = quet(ra)
          raise LoiBangChung, "KHÔNG TẠO BẢN CÔNG KHAI, còn sót: #{sot.uniq.join('; ')}" unless sot.empty?
        rescue Exception # rubocop:disable Lint/RescueException
          FileUtils.rm_rf(ra) # thư mục do chính lệnh này vừa tạo
          raise
        end
        ra
      end

      # Giá trị thật có trong bản đầy đủ mà không được xuất hiện ở bản công khai
      def gia_tri_cam(dir)
        cam = { 'SHA256 hoặc cỡ của SKP' => [], 'tọa độ' => [], 'extension hoặc file Plugins' => [], 'thư mục trên máy' => [File.expand_path(dir), File.dirname(File.expand_path(dir))] }
        Ghi.liet_ke(dir).each do |f|
          p = File.join(dir, f)
          cam['SHA256 hoặc cỡ của SKP'] << Ghi.sha(p) if f =~ /\.sk[pb]\z/i
          next unless f.end_with?('_chu_ky.json')
          geo = (Ghi.doc_json(p)['thuoc_tinh_model'] || {})[GEO] || {}
          geo.each_value { |v| (v.is_a?(Hash) ? v['gia_tri'] : v).tap { |x| cam['tọa độ'] << x.to_s if x.is_a?(Numeric) && x.to_s.size >= 5 } }
        end
        mt = Ghi.doc_json(File.join(dir, 'moi_truong.json'))
        cam['extension hoặc file Plugins'] += (mt['extension_dang_bat'] || []).reject { |x| x.start_with?('LQD_Stair') } +
                                             (mt['file_o_thu_muc_plugins'] || []).reject { |x| x =~ /\ALQD_Stair(\.rb)?\z/ || x.size < 6 }
        cam.transform_values { |v| v.uniq.reject(&:empty?) }
      end

      def chep_het(luot, ra)
        Ghi.liet_ke(luot.dir).each do |f|
          p = File.join(luot.dir, f)
          case f
          when /\.png\z/i then Ghi.chep(p, File.join(ra, f))
          when /\.jsonl\z/ then viet(ra, f, Ghi.doc_jsonl(p).map { |d| "#{JSON.generate(sach(d))}\n" }.join)
          when /_chu_ky\.json\z/ then viet(ra, f, JSON.generate(sach(Ghi.doc_json(p))))
          when /\.json\z/ then viet(ra, f, JSON.pretty_generate(sach(Ghi.doc_json(p))) + "\n")
          when /\.(log|txt|md|csv)\z/
            f =~ /SHA256SUMS|MANIFEST/ ? @bo['bảng SHA256 riêng'] += 1 : viet(ra, f, chu(File.read(p, mode: 'rb').force_encoding('UTF-8')))
          else @bo["file #{File.extname(f)} (không công khai)"] += 1
          end
        end
      end

      def viet(ra, f, text)
        FileUtils.mkdir_p(File.dirname(File.join(ra, f)))
        CuaRa.file_moi(File.join(ra, f), text, da_che: f =~ /\.jsonl?\z/ ? true : false) # bản gốc đã che; quet kiểm lại lần cuối
      end

      def bo(loai)
        @bo[loai] += 1
        "(đã bỏ: #{loai})"
      end

      def chu(s)
        t = s.gsub(DUONG) { bo('đường dẫn trên máy') }.gsub(MA_SHA) { bo('mã SHA256') }
        @cam['extension hoặc file Plugins'].each { |x| t = t.gsub(x) { bo('extension hoặc file Plugins') } }
        t
      end

      def sach(v)
        case v
        when Hash
          return v.merge('a' => bo('tọa độ'), 'b' => bo('tọa độ')) if v['khoa'].to_s.start_with?("#{GEO}.") || v['cho'].to_s.include?(GEO)
          v.map { |k, x| [chu(k), gia_tri(k, x)] }.to_h
        when Array then v.map { |x| sach(x) }
        when String then chu(v)
        else v
        end
      end

      def gia_tri(k, x)
        return bo(k) if KHOA_BO.include?(k)
        return x.is_a?(Hash) ? x.map { |a, _| [a, bo('tọa độ')] }.to_h : bo('tọa độ') if k == GEO
        return bo('mã SHA256') if k.start_with?('sha256')
        sach(x)
      end

      def ghi_phu(luot, ra)
        ds = Dir.entries(luot.dir, encoding: 'UTF-8').select { |x| x =~ /\ASHA256SUMS_\d+\.txt\z/ }.max
        ma = ds ? Ghi.sha(File.join(luot.dir, ds)) : nil
        # Mã duy nhất được công khai, chốt ở trao_doi/032 câu 3. Viết tách nhóm 8 ký tự để không lẫn với mã bị cấm
        Ghi.moi(File.join(ra, 'CAM_KET_TOAN_VEN.md'), "# Cam kết toàn vẹn\n\nSHA256 của file `#{ds || '(chưa có)'}` riêng tư, viết tách nhóm, bỏ khoảng trắng khi đối chiếu:\n\n`#{ma ? ma.scan(/.{8}/).join(' ') : 'chưa có'}`\n\n" \
          "**Giới hạn:** mã này chỉ cam kết tính toàn vẹn của chính file SHA256SUMS đó. Nó KHÔNG chứng minh nội dung các file đúng, đủ hay đã được kiểm thử. Người kiểm tra cần có bản SHA256SUMS đáng tin cậy để đối chiếu.\n")
        Ghi.moi(File.join(ra, 'DA_LOAI_BO.md'), "# Nội dung đã loại bỏ khỏi bản công khai\n\nNguồn: **#{BaoCao.nhan_nguon}**\n\n| Loại | Số chỗ |\n|---|---:|\n#{@bo.sort.map { |k, n| "| #{k} | #{n} |\n" }.join}\nFile SKP, bảng SHA256, RBZ và trang HTML không có trong bản công khai.\n")
      end

      # Mọi thứ còn sót, gồm tên file. Không nêu giá trị bị sót
      def quet(ra)
        Ghi.liet_ke(ra).flat_map do |f|
          s = File.binread(File.join(ra, f))
          l = @cam.flat_map { |loai, ds| ds.any? { |x| s.include?(x.dup.force_encoding('BINARY')) || f.include?(x) } ? ["#{loai} ở #{f}"] : [] }
          l += CuaRa.mat.keys.any? { |x| s.include?(x.dup.force_encoding('BINARY')) } ? ["giá trị GSU ở #{f}"] : []
          l << "file không được công khai: #{f}" if f =~ /\.(sk[pb]|rbz)\z/i
          unless f =~ /\.png\z/i
            t = s.dup.force_encoding('UTF-8').scrub('?')
            CAM.each { |loai, mau| l << "#{loai} ở #{f}" if t =~ mau }
          end
          l
        end
      end
    end
  end
end
