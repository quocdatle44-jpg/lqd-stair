# encoding: UTF-8
# Sáu mặt bằng chuẩn, đơn vị mm. Mỗi mặt là một đa giác [[x, y], ...]
module LqdBase
  module MatBang
    TEN = { 'THANG' => 'Thẳng', 'L' => 'Chữ L', 'U' => 'Chữ U', 'XEQUAT' => 'Xẻ quạt',
            'CONG' => 'Cong', 'XOAY30' => 'Thẳng xoay 30°' }.freeze
    CAO_BAC = 165.0

    def self.o(x0, y0, x1, y1)
      [[x0, y0], [x1, y0], [x1, y1], [x0, y1]]
    end

    # Trả về [các mặt, tổng số bậc]
    def self.lay(ma, rong: 1000.0, bac: 270.0, so_bac: 17)
      case ma
      when 'THANG' then [[o(0, 0, rong, bac * so_bac)], so_bac]
      when 'XOAY30' then [lay('THANG', rong: rong, bac: bac, so_bac: so_bac)[0].map { |f| xoay(f, 30) }, so_bac]
      when 'CHIASAN' # vế thẳng đã chia sẵn từng bậc
        [(0...so_bac).map { |i| o(0, bac * i, rong, bac * (i + 1)) }, so_bac]
      when 'L' # 8 bậc, chiếu nghỉ, 8 bậc
        d = bac * 8
        [[o(0, 0, rong, d), o(0, d, rong, d + rong), o(rong, d, rong + d, d + rong)], 17]
      when 'U' # hai vế cách nhau 100 mm
        d = bac * 8
        [[o(0, 0, rong, d), o(0, d, rong * 2 + 100, d + rong), o(rong + 100, 0, rong * 2 + 100, d)], 17]
      when 'XEQUAT' then [xe_quat(rong, bac), 15]
      when 'CONG' then [cong, 12]
      else raise "Không có mặt bằng #{ma}"
      end
    end

    # 6 bậc thẳng, 3 bậc xẻ quanh góc trong, 6 bậc thẳng
    def self.xe_quat(r, b)
      d = b * 6
      t = r * Math.tan(Math::PI / 6)
      len = (0...6).map { |i| o(0, b * i, r, b * (i + 1)) }
      tam = [r, d]
      xe = [[tam, [0, d + t], [0, d]],
            [tam, [r - t, d + r], [0, d + r], [0, d + t]],
            [tam, [r, d + r], [r - t, d + r]]]
      len + xe + (0...6).map { |i| o(r + b * i, d, r + b * (i + 1), d + r) }
    end

    # 12 bậc, bán kính trong 1000, ngoài 2000, mỗi bậc 10 độ
    def self.cong
      diem = ->(r, k) { a = k * Math::PI / 18; [2000 - r * Math.cos(a), r * Math.sin(a)] }
      (0...12).map { |k| [diem.call(1000, k), diem.call(2000, k), diem.call(2000, k + 1), diem.call(1000, k + 1)] }
    end

    def self.xoay(pts, do_)
      a = do_ * Math::PI / 180
      pts.map { |x, y| [x * Math.cos(a) - y * Math.sin(a), x * Math.sin(a) + y * Math.cos(a)] }
    end

    def self.doi(faces, dx, dy)
      faces.map { |f| f.map { |x, y| [x + dx, y + dy] } }
    end
  end
end
