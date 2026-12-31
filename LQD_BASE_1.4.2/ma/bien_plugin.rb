# encoding: UTF-8
# Biến nội bộ của plugin còn sống giữa hai lần dựng (thiết kế 1.4.0, mục 4.5).
# Không bao giờ gán lại một tham chiếu tới đối tượng trong model: trước phiên đã bảo đảm không biến nào giữ đối tượng,
# nên giá trị trả lại chỉ là số, chữ, hoặc "chưa có biến". Trả lại xong thì đọc lại để xác nhận.
module LqdBase
  module BienPlugin
    CUA_SO = { 'LQD_Stair.@rail_dialog' => [-> { ::LQD_Stair }, :@rail_dialog], 'LQD_Stair.@song_dialog' => [-> { ::LQD_Stair }, :@song_dialog],
               'TypeDialog.@dialog' => [-> { ::LQD_Stair::TypeDialog }, :@dialog] }.freeze
    CHUA_CO = :chua_co

    class << self
      # Gọi khi bắt đầu phiên. Không chụp được an toàn thì từ chối, không tự gán gì
      def chup!
        l = []
        cua_so_mo.each { |t| l << "#{t} đang giữ một cửa sổ" }
        l << 'LQD_Stair.@rail_stair đang giữ một đối tượng' unless [CHUA_CO, nil].include?(doc_rail)
        last = doc_last
        la = last == CHUA_CO ? [] : phan_tu_la(last)
        l << "PickTool.@@last chứa kiểu #{la.uniq.join(', ')}" unless la.empty?
        unless l.empty?
          raise LoiBienPlugin, "Plugin đã được dùng trong lần mở SketchUp này (#{l.join('; ')}). Hãy khởi động lại SketchUp rồi chạy lại. Công cụ không tự sửa biến của plugin"
        end
        @chup = { last: last == CHUA_CO ? CHUA_CO : chep(last), rail: doc_rail }
      end

      def da_chup?
        !@chup.nil?
      end

      def bo
        @chup = nil
      end

      # Trả lại rồi xác nhận. Trả về danh sách chỗ chưa đạt, rỗng là đạt
      def tra
        return [] unless @chup
        begin
          pt = ::LQD_Stair::PickTool
          if @chup[:last] == CHUA_CO
            pt.send(:remove_class_variable, :@@last) if pt.class_variable_defined?(:@@last)
          else
            pt.class_variable_set(:@@last, chep(@chup[:last]))
          end
          m = ::LQD_Stair
          if @chup[:rail] == CHUA_CO
            m.send(:remove_instance_variable, :@rail_stair) if m.instance_variable_defined?(:@rail_stair)
          else
            m.instance_variable_set(:@rail_stair, nil)
          end
        rescue StandardError => e
          return ["không trả lại được biến của plugin (#{e.class})"]
        end
        lech
      end

      # So hiện tại với lúc chụp: có hay chưa có biến, kiểu và giá trị từng phần tử. Không tin rằng đã gán là xong
      def lech
        return ['chưa chụp biến của plugin'] unless @chup
        l = []
        l << "PickTool.@@last không trở lại như trước phiên (kiểu #{doc_last.class})" unless giong?(doc_last, @chup[:last])
        l << "LQD_Stair.@rail_stair không trở lại như trước phiên (kiểu #{doc_rail.class})" unless giong?(doc_rail, @chup[:rail])
        cua_so_mo.each { |t| l << "#{t} đang giữ một cửa sổ" }
        l
      rescue StandardError => e
        ["không đọc lại được biến của plugin (#{e.class})"]
      end

      def doc_last
        pt = ::LQD_Stair::PickTool
        pt.class_variable_defined?(:@@last) ? pt.class_variable_get(:@@last) : CHUA_CO
      end

      def doc_rail
        ::LQD_Stair.instance_variable_defined?(:@rail_stair) ? ::LQD_Stair.instance_variable_get(:@rail_stair) : CHUA_CO
      end

      def cua_so_mo
        CUA_SO.reject { |_, (o, b)| (x = o.call).instance_variable_defined?(b) ? x.instance_variable_get(b).nil? : true }.keys
      end

      DON = [NilClass, TrueClass, FalseClass, Integer, Float, String, Symbol, Length].freeze

      # Tên các kiểu không phải dữ liệu đơn thuần, tức là có thể trỏ tới model
      def phan_tu_la(v)
        case v
        when Hash then v.flat_map { |a, b| phan_tu_la(a) + phan_tu_la(b) }
        when Array then v.flat_map { |x| phan_tu_la(x) }
        else DON.any? { |k| v.instance_of?(k) } ? [] : [v.class.name]
        end
      end

      def chep(v)
        case v
        when Hash then v.map { |a, b| [chep(a), chep(b)] }.to_h
        when Array then v.map { |x| chep(x) }
        when String then v.dup
        else v
        end
      end

      def giong?(a, b)
        return false unless a.class == b.class
        case a
        when Hash then a.keys == b.keys && a.all? { |k, v| giong?(v, b[k]) }
        when Array then a.size == b.size && a.each_index.all? { |i| giong?(a[i], b[i]) }
        else a.is_a?(Length) || a.is_a?(Float) ? a.to_f == b.to_f : a == b
        end
      end
    end
  end
end
