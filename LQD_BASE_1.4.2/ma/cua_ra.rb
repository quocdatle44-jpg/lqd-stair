# encoding: UTF-8
# CỬA RA DUY NHẤT: mọi thứ ghi ra file, Console, hộp thoại, thanh trạng thái đều qua đây và được che TRƯỚC khi ghi.
# Không file nào khác trong ma/ được mở file để ghi, gọi puts, UI.messagebox hay đổi status_text (bài thử N5 quét mã nguồn).
require 'json'
require 'digest'
require 'fileutils'

module LqdBase
  # Lỗi do chính công cụ viết ra, nội dung đã trung tính. Lỗi khác phải qua CuaRa.loi
  class LoiCongCu < StandardError
    attr_accessor :du_lieu # số liệu chẩn đoán kèm theo, được che khi ghi
  end

  # ---- L3: không chắc model đang mở là của ai. Dừng cả lượt, KHÔNG đóng model
  class LoiSoHuu < LoiCongCu; end
  class LoiVongDoi < LoiSoHuu; end     # sai trình tự của vòng đời nhịp
  class LoiKhongOnDinh < LoiSoHuu; end # hai lần đọc liền nhau khác nhau
  # ---- L4: API trả về sai hoặc báo lỗi. Dừng cả lượt
  class LoiDongModel < LoiSoHuu; end   # không đóng được, nên cũng không chắc như L3
  class LoiLuu < LoiCongCu; end
  class LoiMoFile < LoiCongCu; end
  # ---- L2: bằng chứng không tin được. Dừng cả lượt, đóng model nếu còn chắc chắn
  class LoiBangChung < LoiCongCu; end
  class LoiNhatKy < LoiBangChung; end  # không ghi được nhật ký API: từ đó không gọi thêm API nào, kể cả close
  class LoiBienPlugin < LoiBangChung; end
  # L1: mọi StandardError khác khi dựng ca. L5: Interrupt và lỗi hệ thống

  def self.loai_loi(e)
    case e
    when LoiDongModel, LoiLuu, LoiMoFile then 'L4'
    when LoiSoHuu then 'L3'
    when LoiBangChung then 'L2'
    when StandardError, NotImplementedError then 'L1'
    else 'L5'
    end
  end

  # Lỗi lên tới hàng đợi mà không có loại riêng: không xác định được thì coi là L3, để nguyên model (mục 6.2)
  def self.loai_dut(e)
    l = loai_loi(e)
    l == 'L1' ? 'L3' : l
  end

  module CuaRa
    GSU = 'GSU_ContributorsInfo'.freeze
    NGUOI = 'LastModifiedByKey'.freeze
    CAU_AN = 'nội dung có nhắc từ điển GSU hoặc khóa của nó nên đã được ẩn'.freeze
    DAU = '(đã che)'.freeze
    KHONG_CO = '(không có)'.freeze

    class << self
      # ---------- Giá trị mật, chỉ nằm trong bộ nhớ ----------
      def mat
        @mat ||= {}
      end

      # Giá trị ngắn hơn 4 ký tự không thay trong chuỗi vì sẽ làm hỏng chữ thường; chúng vẫn được che theo cấu trúc
      def nho(v)
        return v.each { |x| nho(x) } if v.is_a?(Array)
        return unless v.is_a?(String) # số và kiểu khác chỉ che theo cấu trúc
        s = v.dup.force_encoding('UTF-8').scrub('?')
        return if s.size < 4 || [GSU, NGUOI, 'VersionKey'].include?(s) || mat.key?(s)
        [s, JSON.generate([s])[2..-3], s.inspect[1..-2]].uniq.each { |x| mat[x] = true }
        @mau = Regexp.union(mat.keys.sort_by { |x| -x.size })
      end

      def quen_het
        @mat = {}
        @mau = nil
      end

      # Lớp phòng cuối: thay mọi giá trị mật còn sót trong chuỗi
      def chu(s)
        t = s.to_s.dup
        t = t.encode('UTF-8', invalid: :replace, undef: :replace) unless [Encoding::UTF_8, Encoding::BINARY, Encoding::US_ASCII].include?(t.encoding)
        t = t.force_encoding('UTF-8').scrub('?')
        @mau ? t.gsub(@mau, DAU) : t
      end

      # Loại và thông báo của một ngoại lệ, không bao giờ kèm nội dung GSU
      def loi(e)
        return '' unless e
        m = e.message.to_s.dup.force_encoding('UTF-8').scrub('?')
        "#{e.class}: #{e.is_a?(LoiCongCu) ? chu(m) : chu_la(m)}"
      end

      def chu_loi(e)
        loi(e).sub(/\A#{Regexp.escape(e.class.to_s)}: /, '')
      end

      # Chữ không do công cụ viết: có nhắc GSU thì ẩn cả câu
      def chu_la(m)
        m = m.to_s.dup.force_encoding('UTF-8').scrub('?')
        m =~ /#{GSU}|#{NGUOI}/i ? CAU_AN : chu(m)
      end

      # ---------- Che theo cấu trúc ----------
      def kieu(v)
        case v
        when Hash then v['kieu'] ? "(đã che, #{v['kieu']})" : '(đã che, từ điển)'
        when nil then nil
        when KHONG_CO then v
        when ChupTrangThai::GiaTri then "(đã che, #{v.kieu})"
        else "(đã che, #{v.class})"
        end
      end

      # Nội dung một từ điển GSU: giữ tên hai khóa chuẩn và VersionKey đúng 1000, còn lại chỉ nêu kiểu
      def che_gsu(h)
        return kieu(h) unless h.is_a?(Hash)
        n = 0
        h.map do |k, v|
          case k
          when NGUOI then [k, kieu(v) || '(đã che, NilClass)']
          when 'VersionKey' then [k, v == 1000 && v.is_a?(Integer) ? v : (kieu(v) || '(đã che, NilClass)')]
          else ["(khóa thừa #{n += 1})", kieu(v) || '(đã che, NilClass)']
          end
        end.to_h
      end

      # Một khóa đầy đủ kiểu "Từ điển.khóa" trong danh sách khác biệt
      def khoa_mat?(k)
        k.is_a?(String) && (k.start_with?("#{GSU}.") || k.split('.').last == NGUOI)
      end

      def sach(v)
        case v
        when Hash
          return che_khac_biet(v) if v.key?('khoa') && khoa_mat?(v['khoa'])
          v.map do |k, x|
            t = k.is_a?(String) ? chu(k) : k
            [t, if k.to_s == GSU then x.is_a?(Hash) ? che_gsu(x) : kieu(x) elsif k.to_s == NGUOI then kieu(x) else sach(x) end]
          end.to_h
        when Array
          return [GSU, che_gsu(v[1])] if v.size == 2 && v[0] == GSU && v[1].is_a?(Hash)
          return [NGUOI, kieu(v[1])] if v.size == 2 && v[0] == NGUOI
          v.map { |x| sach(x) }
        when String then chu(v)
        when ChupTrangThai::GiaTri then { 'kieu' => v.kieu, 'gia_tri' => sach(v.gia_tri) }
        else v
        end
      end

      def che_khac_biet(d)
        k = d['khoa']
        ban = k == "#{GSU}.VersionKey"
        che = ->(v) { ban && v.is_a?(Integer) && v == 1000 || ban && v.is_a?(ChupTrangThai::GiaTri) && v.gia_tri == 1000 ? 1000 : kieu(v) }
        ten = k.start_with?("#{GSU}.") && !ban && k != "#{GSU}.#{NGUOI}" ? "#{GSU}.(khóa thừa)" : k
        sach(d.reject { |x, _| %w[khoa a b].include?(x) }).merge('khoa' => ten, 'a' => che.call(d['a']), 'b' => che.call(d['b']), 'ket_luan' => 'khác nhau')
      end

      # Chữ ký để ghi ra file: che trước, rồi mã hình tính lại bằng SHA256 của nội dung ĐÃ CHE.
      # Không dùng nhãn số thứ tự, vì bộ so coi mã bằng nhau là hình giống nhau
      def che_ck(ck)
        c = sach(ck)
        doi = {}
        hinh = {}
        c['hinh'].each do |ma, h|
          m = Digest::SHA256.hexdigest(JSON.generate(h))[0, 20]
          doi[ma] = m
          hinh[m] ||= h
        end
        di = ->(n) { n.merge('hinh' => doi.fetch(n['hinh']), 'con' => n['con'].map(&di)) }
        c.merge('hinh' => hinh, 'doi_tuong' => c['doi_tuong'].map(&di))
      rescue KeyError
        raise LoiCongCu, 'Chữ ký có nút trỏ tới một hình không có trong bảng'
      end

      # ---------- Ghi ----------
      MO = File::WRONLY | File::CREAT | File::EXCL | File::BINARY

      # File mới. Đã có thì báo Errno::EEXIST, không ghi đè. Đọc lại cỡ để chắc đã ghi đủ.
      # da_che: chỉ dành cho JSON đã đi qua sach hoặc che_ck. Che thêm trên chuỗi JSON có thể làm hỏng cú pháp
      def file_moi(path, text, da_che: false)
        s = (da_che ? text.dup : chu(text)).force_encoding('BINARY')
        File.open(path, MO) do |f|
          f.write(s)
          f.flush
        end
        raise IOError, "Ghi thiếu #{File.basename(path)}" unless File.size(path) == s.bytesize
        path
      end

      def json(path, data)
        file_moi(path, chu_json(data), da_che: true)
      end

      # Đúng các byte mà json sẽ ghi, để tính SHA256 trước khi ghi
      def chu_json(data)
        JSON.pretty_generate(sach(data)) + "\n"
      end

      # Chữ ký: che và tính lại mã hình, ghi gọn một dòng
      def file_chu_ky(path, ck)
        file_moi(path, JSON.generate(che_ck(ck)), da_che: true)
      end

      # Thêm vào cuối file, ghi xuống đĩa thật, kiểm cỡ tăng đúng
      def them(path, text)
        ghi_them(path, chu(text), false)
      end

      # Một dòng JSON: che ở mức dữ liệu rồi mới viết thành chuỗi
      def them_json(path, data)
        ghi_them(path, "#{JSON.generate(sach(data))}\n", true)
      end

      def ghi_them(path, text, that)
        s = text.dup.force_encoding('BINARY')
        truoc = File.exist?(path) ? File.size(path) : 0
        File.open(path, 'ab') do |f|
          f.write(s)
          f.flush
          f.fsync if that
        end
        sau = File.size(path)
        raise IOError, "Ghi thiếu một phần: cỡ tăng #{sau - truoc}, cần #{s.bytesize}" unless sau - truoc == s.bytesize
        path
      end

      # Lớp lỗi của lần ghi Console hỏng gần nhất trong phiên, và số lần hỏng. Chỉ loại lỗi, không giữ nội dung
      attr_accessor :loi_console, :so_loi_console

      # Đầu phiên mới: lỗi của phiên trước không được tính cho phiên này
      def quen_loi_console
        @loi_console = nil
        @so_loi_console = 0
      end

      # Để ghi vào bằng chứng. nil: Console không hỏng lần nào
      def bao_loi_console
        @loi_console && { 'loai' => @loi_console, 'so_lan' => @so_loi_console }
      end

      # Trong SketchUp thật, $stdout là Sketchup::Console: puts là hàm riêng, chỉ write gọi được (đo ở lệnh 1, 30/12/2026).
      # Console hỏng thì ghi nhận rồi đi tiếp, không ném lỗi, để không che lỗi gốc. Dòng này hỏng thì vẫn thử dòng sau
      def console(*ds)
        ds.flatten.each do |x|
          begin
            t = chu(x)
            $stdout.write(t.end_with?("\n") ? t : "#{t}\n")
          rescue StandardError, NotImplementedError => e
            @loi_console = e.class.to_s
            @so_loi_console = @so_loi_console.to_i + 1
          end
        end
        nil
      end

      def hop(text, *kieu)
        UI.messagebox(chu(text), *kieu)
      end

      def hop_nhap(nhan, mac_dinh, *con)
        UI.inputbox(nhan.map { |x| chu(x) }, mac_dinh, *con)
      end

      def thanh(text)
        Sketchup.status_text = chu(text)
      end
    end
  end
end
