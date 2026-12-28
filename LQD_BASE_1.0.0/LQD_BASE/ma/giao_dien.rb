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

    class << self
      attr_reader :nhat_ky
      attr_accessor :tra_loi

      def chay(thu_vien, nhat_ky)
        @nhat_ky = nhat_ky
        @tra_loi = {}
        cu = [[UI, :messagebox], [UI, :inputbox], [Sketchup, :read_default]].map { |m, t| [m, t, m.method(t)] }
        co_canh_bao = $VERBOSE
        $VERBOSE = nil
        me = self
        UI.define_singleton_method(:messagebox) { |*a| me.hop_bao(*a) }
        UI.define_singleton_method(:inputbox) { |*a| me.hop_nhap(*a) }
        doc = cu[2][2]
        Sketchup.define_singleton_method(:read_default) do |sec, key, *rest|
          sec == 'LQD_Stair' && key == 'library_dir' ? thu_vien : doc.call(sec, key, *rest)
        end
        yield
      ensure
        (cu || []).each { |m, t, goc| m.define_singleton_method(t, goc) }
        $VERBOSE = co_canh_bao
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
