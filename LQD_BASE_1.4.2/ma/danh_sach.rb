# encoding: UTF-8
# 96 trường hợp BASE theo REGRESSION_TEST_PLAN.md mục 3.1. ID cố định, không đổi giữa các lượt.
module LqdBase
  module DanhSach
    KIEU = { 'BANDAN' => 'Bản đan', 'KHOIDAC' => 'Khối đặc', 'GAPKHUC' => 'Bản gấp khúc', 'BACROI' => 'Bậc rời',
             'SATGO' => 'Sắt hộp bậc gỗ', 'SATLA' => 'Sắt hộp bậc thép lá', 'THEPHINH' => 'Thép hình' }.freeze
    # kiểu => [dày hợp lệ, đúng mức giới hạn, vượt mức] (mm), theo OLD-05
    DAY = { 'SATGO' => [60, 80, 81], 'SATLA' => [8, 12, 13], 'THEPHINH' => [60, 80, 81] }.freeze
    MAU = ['Sắt vuông + vòng oval', 'Sắt mỹ thuật + gỗ', 'Con tiện gỗ cổ điển', 'Gỗ vuông hiện đại',
           'Sắt + tay vịn gỗ tròn', 'Kính + tay vịn gỗ', 'Kính + tay vịn inox', 'Inox thanh ngang'].freeze
    LOI = {
      1 => 'Xóa nhầm group của người dùng có tên bắt đầu bằng "Lan can"',
      2 => 'Bảng lan can của thang A ghi đè lên thang B',
      3 => 'Thiếu mẫu trong thư viện thì tự đổi sang mẫu đầu danh sách',
      4 => 'Thang không có khóa rail bị ghi kiểu và chiều cao của thang khác',
      5 => 'Sửa lan can tự do xóa sạch mọi vật trong group',
      6 => 'Báo "Đã cập nhật lan can" khi thao tác đã bị hủy',
      7 => 'Chiếu nghỉ thang sắt không có khung đỡ',
      8 => 'Lưu số bậc và chiều dày khác với hình đã dựng',
      9 => 'Ghi đè mẫu nhưng SketchUp trước 2023 vẫn dùng mẫu cũ',
      10 => 'Tên kiểu lạ âm thầm thành thang "Bậc rời"',
      11 => 'Bấm Áp dụng làm tròn số đo và mất vị trí trụ chỉnh tay',
      12 => 'Công cụ trụ ghi lại thông số cũ'
    }.freeze

    # Các ca có thao tác sửa nên phải lưu thêm _truoc.skp (16 trường hợp)
    CO_TRUOC = %i[doi_lan_can bug01 bug02 bug03 bug04 bug05 bug06 bug09 bug11 bug12].freeze

    def self.tat_ca
      @tat_ca ||= tao.each_with_index.map do |c, i|
        c.merge(truoc: CO_TRUOC.include?(c[:cach]), id: format('BASE-%03d', i + 1), ma: "#{c[:nhom]}-#{c[:ma]}").freeze
      end.freeze
    end

    def self.thang(ma_kieu, mb, them = {})
      o = { rong: 1000.0, bac: 270.0, so_bac: 17 }.merge(them.select { |k, _| [:rong, :bac, :so_bac].include?(k) })
      n = MatBang.lay(mb, **o)[1]
      { kieu: KIEU[ma_kieu], mat_bang: mb, kich_thuoc: o,
        nhap: { height: them[:height] || n * MatBang::CAO_BAC, steps: n, thick: them[:thick] || 120.0,
                rail: 'Không' }.merge(them[:nhap] || {}) }
    end

    def self.tao
      list = []
      KIEU.each_key do |k|
        MatBang::TEN.each { |m, ten| list << { nhom: 'THANG', ma: "#{k}-#{m}", mo_ta: "#{KIEU[k]}, #{ten}", cach: :dung }.merge(thang(k, m)) }
      end
      DAY.each do |k, (hop, muc, vuot)|
        { 'CAO' => ['chiều cao 3060 mm', { height: 3060.0 }], 'SOBAC' => ['19 bậc', { so_bac: 19, bac: 270.0 * 17 / 19, height: 2805.0 }],
          'RONG' => ['rộng 1200 mm', { rong: 1200.0 }], 'MATBAC' => ['mặt bậc 300 mm', { bac: 300.0 }],
          'DAYHOPLE' => ["dày #{hop} mm, hợp lệ", { thick: hop.to_f }], 'DAYMUC' => ["dày #{muc} mm, đúng mức", { thick: muc.to_f }],
          'DAYVUOT' => ["dày #{vuot} mm, vượt mức", { thick: vuot.to_f }] }.each do |m, (ten, them)|
          list << { nhom: 'THONGSO', ma: "#{k}-#{m}", mo_ta: "#{KIEU[k]}, #{ten}", cach: :dung }.merge(thang(k, 'THANG', them))
        end
      end
      lc = ->(them) { { nhap: { rail: 'Hai bên' }.merge(them) } }
      MAU.each_with_index do |mau, i|
        list << { nhom: 'LANCAN', ma: "MAU#{i + 1}", mo_ta: "Mẫu #{mau}, thang chữ L", cach: :dung }.merge(thang('BANDAN', 'L', lc.call(preset: mau)))
      end
      # tay vịn hộp để kiểu "Uốn mềm" có tác dụng (tiết diện tạo dáng luôn gấp đứng)
      { 'GAPDUNG' => 'Gấp đứng', 'UONMEM' => 'Uốn mềm' }.each do |m, v|
        list << { nhom: 'LANCAN', ma: "GOC-#{m}", mo_ta: "Góc xẻ: #{v}", cach: :dung }
                .merge(thang('BANDAN', 'XEQUAT', lc.call(preset: 'Gỗ vuông hiện đại', corner_style: v)))
      end
      { 'MATBAC' => 'Trên mặt bậc', 'TRENSAN' => 'Trên sàn' }.each do |m, v|
        list << { nhom: 'LANCAN', ma: "TRUCUOI-#{m}", mo_ta: "Trụ cuối: #{v}", cach: :dung }
                .merge(thang('BANDAN', 'THANG', lc.call(preset: 'Sắt mỹ thuật + gỗ', last_post: v)))
      end
      { 'PHANG' => ['Đường phẳng', [[0, 0, 0], [2000, 0, 0], [2000, 1500, 0]]],
        'DOC' => ['Đường dốc', [[0, 0, 0], [1000, 0, 0], [3500, 0, 1500], [4500, 0, 1500]]] }.each do |m, (ten, diem)|
        list << { nhom: 'TUDO', ma: m, mo_ta: "Lan can tự do, #{ten}", cach: :tu_do, diem: diem }
      end
      KIEU.each do |k, ten|
        list << { nhom: 'DOILC', ma: k, mo_ta: "#{ten}: dựng rồi đổi mẫu và chiều cao lan can", cach: :doi_lan_can }
                .merge(thang(k, 'THANG', lc.call(preset: 'Sắt mỹ thuật + gỗ')))
      end
      LOI.each { |n, ten| list << { nhom: 'LOI', ma: format('BUG%02d', n), mo_ta: ten, cach: format('bug%02d', n).to_sym } }
      list
    end
  end
end
