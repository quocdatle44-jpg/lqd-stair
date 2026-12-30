# encoding: UTF-8
# Trả lời thay các hộp thoại của plugin và chuyển thư viện mẫu sang thư mục riêng.
# Chỉ thay trong bộ nhớ, chỉ trong lúc một trường hợp đang chạy, luôn trả lại như cũ.
# Không sửa file plugin, không ghi registry.
module LqdBase
  module GiaoDien
    NHAN = {
      height: 'Cao độ hoàn thiện sàn-sàn', riser: 'Cao bậc (0 = chia theo tổng cao)', steps: 'Tổng số bậc (cổ bậc)',
      thick: 'Dày bản / tấm bậc', stone: 'Đá ốp (0 = không ốp)', mortar: 'Vữa lót', nose: 'Mũi bậc nhô', rail: 'Lan can',
      preset: 'Mẫu lan can', rail_height: 'Cao tay vịn', per_step: 'Số song mỗi bậc',
      spacing: 'Khoảng cách song (khi không chia theo bậc)', inset: 'Cách mép thang',
      song: 'Song / tấm chắn', song2: 'Song xen kẽ', profile: 'Tay vịn', post_first: 'Trụ đầu', post: 'Trụ giữa',
      post_last: 'Trụ cuối', first_post: 'Trụ đầu tiên đặt', last_post: 'Trụ cuối đặt', corner_style: 'Tay vịn góc xẻ bậc'
    }.freeze

    # Thay cho HtmlDialog của bảng lan can: giữ lại dữ liệu mà plugin gửi ra bảng
    class Bang
      attr_reader :lenh

      def initialize
        @lenh = []
      end

      def execute_script(js)
        @lenh << js
      end

      def render
        js = @lenh.reverse.find { |s| s.start_with?('render(') }
        js && JSON.parse(js[7..-2])
      end

      # Giá trị các ô như trình duyệt sẽ gửi về: mục không có trong danh sách thì ô nhận mục đầu
      def o_nhap
        d = render
        d['values'].map do |k, v|
          ds = d['choices'][k]
          [k, ds ? (ds.include?(v) ? v : ds.first) : v.to_s]
        end.to_h
      end
    end

    class LoiGiaoDien < LoiBangChung; end
    KHOA = Mutex.new

    class << self
      attr_reader :nhat_ky
      attr_accessor :tra_loi

      BA_HAM = [[UI, :messagebox], [UI, :inputbox], [Sketchup, :read_default]].freeze

      # Ba hàm gốc lúc bắt đầu phiên, để sau mỗi ca biết chắc đã trả lại
      def nho_goc!
        @goc = BA_HAM.map { |m, t| m.method(t).source_location }
      end

      def da_tra_lai?
        !KHOA.locked? && BA_HAM.map { |m, t| m.method(t).source_location } == @goc
      end

      # Chỉ lời gọi từ file của plugin LQD_Stair mới được trả lời thay.
      # Lời gọi từ plugin khác đi thẳng tới hàm gốc
      def chay(thu_vien, nhat_ky)
        raise LoiGiaoDien, 'Phần trả lời hộp thoại đang được dùng, không chạy chồng' unless KHOA.try_lock
        begin
          @nhat_ky = nhat_ky
          @tra_loi = {}
          @goc_plugin = chuan(File.join(MoiTruong.thu_muc_plugin, 'LQD_Stair')) + '/'
          da_thay = []
          begin
            thay_the(thu_vien).each do |m, ten, khoi|
              da_thay << [m, ten, m.method(ten)] # ghi nhớ trước, thay sau
              dat(m, ten, khoi)
            end
            yield
          ensure
            loi = tra_lai(da_thay)
            raise LoiGiaoDien, "Không trả lại được: #{loi.join(', ')}. Hãy khởi động lại SketchUp" unless loi.empty?
          end
        ensure
          KHOA.unlock
        end
      end

      def thay_the(thu_vien)
        me = self
        bao, nhap, doc = UI.method(:messagebox), UI.method(:inputbox), Sketchup.method(:read_default)
        [
          [UI, :messagebox, ->(noi, a) { me.cua_plugin?(noi) ? me.hop_bao(*a) : me.cho_qua('messagebox', noi, bao, a) }],
          [UI, :inputbox, ->(noi, a) { me.cua_plugin?(noi) ? me.hop_nhap(*a) : me.cho_qua('inputbox', noi, nhap, a) }],
          [Sketchup, :read_default, ->(noi, a) { me.cua_plugin?(noi) && a[0, 2] == %w[LQD_Stair library_dir] ? thu_vien : doc.call(*a) }]
        ]
      end

      def dat(mod, ten, khoi)
        im_lang { mod.define_singleton_method(ten) { |*a| khoi.call(caller_locations(1, 1)[0], a) } }
      end

      # Trả lại từng hàm, một hàm lỗi không cản các hàm sau. Trả về tên các hàm chưa trả được
      def tra_lai(da_thay)
        da_thay.reverse.reject do |m, ten, goc|
          begin
            im_lang { m.define_singleton_method(ten, goc) }
            m.method(ten).source_location == goc.source_location
          rescue StandardError
            false
          end
        end.map { |m, ten, _| "#{m}.#{ten}" }
      end

      def im_lang
        cu = $VERBOSE
        $VERBOSE = nil
        yield
      ensure
        $VERBOSE = cu
      end

      def chuan(path)
        File.expand_path(path.dup.force_encoding('UTF-8').tr('\\', '/')).downcase
      end

      def cua_plugin?(noi)
        noi && noi.path && chuan(noi.path).start_with?(@goc_plugin)
      end

      def cho_qua(ten, noi, goc, a)
        @nhat_ky << ['PLUGIN KHÁC', "#{ten} gọi từ #{noi && noi.path}, chuyển tới hàm gốc"]
        goc.call(*a)
      end

      def hop_bao(text, kieu = 0, *_)
        @nhat_ky << ['THÔNG BÁO', text.to_s]
        kieu == MB_YESNO ? IDYES : IDOK
      end

      def hop_nhap(nhan, mac_dinh, *con)
        ds = con.find { |x| x.is_a?(Array) } || []
        ten = con.find { |x| x.is_a?(String) }
        nhan.each_with_index.map do |n, i|
          khoa = NHAN.key(n)
          raise "Hộp thoại có ô lạ: #{n}" unless khoa
          dung = @tra_loi.key?(khoa)
          v = dung ? @tra_loi.delete(khoa) : mac_dinh[i]
          v = v.to_f.mm if dung && mac_dinh[i].is_a?(Length)
          muc = ds[i].to_s
          raise "Ô #{n} không có mục #{v}" if !muc.empty? && !muc.split('|').include?(v.to_s)
          @nhat_ky << ['NHẬP', "#{ten} | #{n} = #{v.is_a?(Length) ? "#{(v.to_f * 25.4).round(4)} mm" : v}#{' (mặc định)' unless dung}"]
          v
        end
      end
    end
  end
end
