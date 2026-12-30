# encoding: UTF-8
# Bài thử mới của bản 1.3.1. TẤT CẢ LÀ GIẢ LẬP, không phải SketchUp thật.
# kiem5.rb <thư mục plugin gốc> <thư mục làm việc> <LQD_BASE> [nhóm, ví dụ T,S1,E]
require_relative 'gia_lap'
P0, RA, CC, NHOM = ARGV
PL = File.join(RA, 'plugins'); FileUtils.rm_rf(RA); FileUtils.mkdir_p(PL); FileUtils.cp_r(Dir[File.join(P0, '{LQD_Stair.rb,LQD_Stair}')], PL); $thu_muc_plugins = PL
load File.join(PL, 'LQD_Stair.rb'); require File.join(PL, 'LQD_Stair', 'main.rb'); load File.join(CC, 'chay.rb'); require_relative 'chung'

# Sửa sau rà soát 1.3.1: model đang mở phải được người dùng cho phép. Bài cũ không thử bước hỏi này nên trả lời sẵn
# "có"; phần kiểm model trống vẫn chạy thật. Bước hỏi thật được thử ở nhóm M của kiem5.rb
class << LqdBase; alias hoi_that hoi_xac_nhan; def hoi_xac_nhan(*a) $hoi_that ? hoi_that(*a) : true end; end
$hop = []; module UI; def self.messagebox(t, *) $hop << t; 1 end; end
L = LqdBase; G = L::Ghi; SC = L.singleton_class; TT = L::TrangThai; MT = L::MoiTruong
CHON = NHOM && NHOM.split(',')
$tong = Hash.new(0)
def ok(t, d, them = nil) $tong[d ? 'ĐẠT' : 'HỎNG'] += 1; puts "#{d ? 'ĐẠT ' : 'HỎNG'} #{t}#{" | #{them}" if !d && them}"; $stdout.flush end
def nhom(n)
  return if CHON && CHON.none? { |c| n.start_with?(c) }
  yield
rescue Exception => e # một nhóm hỏng không được che nhóm khác
  ok "#{n} chạy hết nhóm", false, "#{e.class}: #{e.message} #{(e.backtrace || []).first(3).join(' < ')}"
end
Dir.mkdir(A = File.join(RA, 'a'))
TAM = -> { Dir.glob(File.join(Dir.tmpdir, "LQD_BASE_#{Process.pid}_*")) }
CHE_DO = { 'đối tượng model mới' => [false, false], 'dùng lại đối tượng model' => [true, false], 'nhiều cửa sổ' => [false, true] }.freeze
def che_do(t) $dung_lai_doi_tuong, $nhieu_cua_so = CHE_DO[t] end
def don
  UI::Q.clear; $su_kien = $dung_lai_moc = $moc_sai = $layer_cu_con_song = $khong_bat_co = $loi_khi_dong = $cam_xoa = $ghi_rac = $save_copy_hong = nil
  $dang_sua_group = $nhieu_cua_so = false; $dung_lai_doi_tuong = true # [1.4.0] mặc định theo số đo: một đối tượng Model cho mọi model
  $loi_save = $gsu_moi = $khi_luu = $khi_mo = $ma_mo = $tra_ve_close = $gsu_save_as = $khong_them_gsu = $cong_cu = nil; L.giu_tep = []; L.instance_variable_set(:@dang_do, false); L::NhatKyApi.bat_dau; L::CuaRa.quen_het
  L.instance_variable_set(:@dang_chay, false); L.instance_variable_set(:@trong_nhip, false); L.ket_phien
  (Sketchup.instance_variable_get(:@mo) || []).each { |m| m.huy unless m.equal?(Sketchup.that) }
  Sketchup.quan_sat.clear; Sketchup.moi; Sketchup.instance_variable_set(:@uy_moc, nil); L.instance_variable_set(:@model_tam, []); L.don_tam; TAM.call.each { |d| FileUtils.rm_rf(d) }; L.instance_variable_set(:@tam, nil); $hop.clear; $da_dong = []
end
def quen; L.instance_variable_set(:@moi_truong_do, nil); L.moc_tin = nil end
def chup_(chi) L.chup(A, chi: chi); UI::Q.shift.call until L.luot || UI::Q.empty?; L.luot end
def nhip(n) n.times { UI::Q.shift.call unless UI::Q.empty? } end
def do_mt; quen; dat = false; L.xin_model_dau!; L.dam_bao_moi_truong(A) { dat = true }; yield if block_given?; UI.chay_het; [dat, L.moi_truong_do] end
def thay(lop, ham, khoi) lop.send(:alias_method, :"g5_#{ham}", ham); lop.send(:define_method, ham, &khoi); yield ensure lop.send(:alias_method, ham, :"g5_#{ham}") end
def khoa_nha?(dir) k = L::Khoa.giu(dir); L::Khoa.nha(k); true rescue false end
def nha_het?(dir = nil) !L.dang_chay && Sketchup.quan_sat.empty? && !L.dang_giu? && L.buoc == :ngoai && (dir.nil? || khoa_nha?(dir)) end
# phép xóa nào nhắm vào file đang mở đều bị đếm
$xoa_mo = []
File.singleton_class.prepend(Module.new { def delete(*ds) ds.each { |f| $xoa_mo << f if Sketchup.dang_mo.include?(gach(f)) }; super end })
# dấu mốc báo sai có chủ ý
L::Moc.class_eval { alias_method :cung_that?, :cung?; define_method(:cung?) { |k, m| r = cung_that?(k, m); $moc_sai ? $moc_sai.call(k, m, r) : r } }
def nguoi(path = 'C:/nha/khach.skp') Sketchup.moi(path); m = Sketchup.that; g = m.entities.add_group; g.name = 'việc của tôi'; g.entities.add_line([0, 0, 0], [9, 0, 0]); $nd = [m, L::ChuKy.van_tay(m), TT.doc(m)]; m end
def nguyen?; $nd[0].valid? && !$da_dong.any? { |x| x.equal?($nd[0]) } && L::ChuKy.van_tay($nd[0]) == $nd[1] && TT.doc($nd[0]) == $nd[2] end
P3 = ->(x, y, z) { Geom::Point3d.new(x, y, z) }; V3 = ->(x, y, z) { Geom::Vector3d.new(x, y, z) }
CHI = %w[BASE-001 BASE-002].freeze

# ================= T: dấu hiệu nhận biết model =================
nhom('T1') { don; d, k = do_mt; ok 'T1 Model mới, layer cũ hết hiệu lực: cho phép', d && k['dat'] && k['doi_chung_duong'].all? { |_, x| x['moc_doi_dung'] == { 'layer' => 20, 'style' => 20, 'entities' => 20 } } && L.moc_tin == %w[layer style entities] && nha_het? }
nhom('T2') { don; che_do('dùng lại đối tượng model'); d, k = do_mt; ok 'T2 Đối tượng Model dùng lại, layer cũ hết hiệu lực: cho phép', d && k['doi_chung_duong'].all? { |_, x| x['object_id_doi'].zero? && x['moc_doi_dung']['layer'] == 20 } }
nhom('T3') do
  don; $layer_cu_con_song = true; l0 = Sketchup.that.layers[0]; mc = L::Moc.new(Sketchup.that); Sketchup.moi; l1 = Sketchup.that.layers[0]
  ok 'T3 Layer cũ còn valid?, == trả true, equal? trả false: vẫn phát hiện model đã thay', l0.valid? && l0 == l1 && !l0.equal?(l1) && !mc.cung?('layer', Sketchup.that)
  d, k = do_mt; ok 'T3 Kiểm môi trường trong tình huống đó: đạt nhờ equal?', d && k['doi_chung_duong'].all? { |_, x| x['moc_doi_dung']['layer'] == 20 }
end
CA_MOC = %w[layer style entities].map(&:to_sym)
nhom('T4') do
  [false, true].each do |dl|
    don; $dung_lai_doi_tuong = dl; $dung_lai_moc = CA_MOC; $su_kien = :khong; quen; n = so_luot(A); l = chup_(CHI); UI.chay_het
    ok "T4 Model#{dl ? '' : ' (đối tượng mới)'} và mọi mốc cùng dùng lại, không có sự kiện: từ chối, không tạo thư mục", l.nil? && so_luot(A) == n && $hop.last.include?('KHÔNG ĐẠT') && !L.moi_truong_do['dat'] && nha_het?
  end
end
nhom('T5') do
  don; $dung_lai_doi_tuong = true; $dung_lai_moc = CA_MOC; quen; n = so_luot(A); l = chup_(CHI); UI.chay_het; k = L.moi_truong_do
  # [1.4.0] Sai một lần là dừng ngay, nên không còn đo đủ 20 lần rồi mới kết luận
  ok 'T5 Như T4 nhưng sự kiện vẫn đến đúng: vẫn từ chối', l.nil? && so_luot(A) == n && !k['dat'] && k['ly_do'].any? { |x| x.include?('vẫn còn hiệu lực') }
  don; $dung_lai_doi_tuong = true; $dung_lai_moc = [:layer]; d, k = do_mt; # [1.4.0] Bắt buộc cả ba mốc (P-4), không còn được bỏ bớt mốc
  ok 'T5 Chỉ layer dùng lại, style và entities độc lập: từ chối, không bỏ bớt mốc', !d && !k['dat'] && k['ly_do'].any? { |x| x.include?('vẫn còn hiệu lực (layer)') } && L.moc_tin.nil?
  l = nil; quen; l = chup_(CHI); UI.chay_het; ok 'T5 Không chụp được trong tình huống đó', l.nil? && nha_het?
end
nhom('T5b') do
  [0, 1, 2].each do |n|
    don; $dung_lai_doi_tuong = true; do_mt; $hop.clear; l = chup_(CHI); nhip(n); $moc_sai = ->(*) { true }; Sketchup.moi; m = Sketchup.that; $da_dong = []; UI.chay_het; $moc_sai = nil
    ok "T5 Giữa lượt, khoảng #{n}: mọi mốc báo vẫn là model cũ, chỉ sự kiện cho biết có model mới: dấu hiệu mâu thuẫn, dừng, không đóng", m.valid? && $da_dong.empty? && $hop.size == 1 && $hop[0].include?('mâu thuẫn') && l.ho_so.size == n && nha_het?(l.dir)
  end
end
nhom('T6') do
  { 'không đến' => :khong, 'đến trễ một nhịp' => 1 }.each { |t, v| don; $su_kien = v; d, k = do_mt; ok "T6 Sự kiện #{t}: từ chối", !d && !k['dat'] && $hop.last.include?('KHÔNG ĐẠT') && nha_het? }
  don; $su_kien = :doi; d, k = do_mt; # [1.4.0] Phải đúng một sự kiện (thiết kế 3.5)
  ok 'T6 Sự kiện đến hai lần: từ chối, nêu số sự kiện', !d && !k['dat'] && k['ly_do'][0].include?('nhận được 2')
end
nhom('T7') do
  [1, 5, 10].each do |thu|
    don; n = 0; bat = false
    d, k = nil; thay(L::ThuMoiTruong, :dung_yen, -> { n += 1; bat = n == thu; g5_dung_yen }) { $moc_sai = ->(_, _, r) { bat ? (bat = false) : r }; d, k = do_mt }
    ok "T7 Để yên mà mốc báo sai một lần, ở nhịp #{thu}/10: từ chối", !d && !k['dat'] && k['doi_chung_am']['bao_sai'] == 1 && n == thu && nha_het?
  end
  don; $moc_sai = ->(l, _, r) { l == 'style' ? false : r }; e = begin; do_mt; nil; rescue L::LoiSoHuu => x; x; end; ok 'T7 Một loại mốc mỗi lần đọc ra đối tượng khác: từ chối ngay từ đầu', e && e.message.include?('cần cả ba mốc') && !L.moi_truong_da_dat? && L.moc_tin.nil? && nha_het?
end
nhom('T8') do
  L::ThuMoiTruong::CACH.each_key do |cach|
    [CA_MOC.map(&:to_s), ['layer']].each do |loai|
      don; n = 0; trong = false; d = k = nil
      thay(L::ThuMoiTruong, :mot_lan, ->(c) { n += 1 if c == cach; trong = c == cach && n == 7; begin; g5_mot_lan(c); ensure; trong = false; end }) do
        $moc_sai = ->(l, _, r) { trong && loai.include?(l) && !r && caller.any? { |x| x.include?('mot_lan') } ? true : r }; d, k = do_mt
      end
      dem = k['doi_chung_duong'][cach]
      # [1.4.0] Sai ở lần thứ 7 là dừng tại đó, kể cả khi chỉ một mốc sai
      ok "T8 #{L::ThuMoiTruong::CACH[cach]}: #{loai.size == 3 ? 'mọi mốc' : 'riêng layer'} sai ở lần 7: từ chối, không làm lần 8", !d && dem.values_at('so_lan', 'dat') == [7, 6], k['ly_do'].inspect
    end
  end
  L::ThuMoiTruong::CACH.each do |cach, ten|
    don; n = 0; d = k = nil
    thay(L::ThuMoiTruong, :mot_lan, ->(c) { n += 1 if c == cach; $su_kien = c == cach && n == 3 ? :khong : nil; g5_mot_lan(c) }) { d, k = do_mt }
    ok "T8 #{ten}: sự kiện thiếu ở lần 3: từ chối, không làm lần 4", !d && k['doi_chung_duong'][cach].values_at('so_lan', 'dat') == [3, 2], k['ly_do'].inspect
  end
end
nhom('T9') do
  [1, 2, 3].each do |thu|
    don; do_mt; $hop.clear; l = chup_(CHI); n = 0; bat = false
    thay(Sketchup::Model, :close, ->(x) { n += 1; r = g5_close(x); bat = true if n == thu; r }) { $moc_sai = ->(_, _, r) { bat ? true : r }; UI.chay_het }
    $moc_sai = nil; xong = l.ho_so.size
    ok "T9 Mốc cũ vẫn hiệu lực sau lần đóng thứ #{thu} giữa lượt: dừng, không chuyển ca, không báo xong", $hop.size == 1 && $hop[0].include?('vẫn còn hiệu lực') && $hop[0].include?('CHƯA hoàn thành') && n == thu && xong == (thu - 1) / 2 && nha_het?(l.dir)
  end
end
nhom('T10') do
  CHE_DO.keys.first(2).product([true, false], [true, false]).each do |cd, nghe, song|
    don; che_do(cd); do_mt; L.xin_model_dau!; L.bat_dau_phien!; e = nil; pid = nil
    L.nhip_kin do
      $layer_cu_con_song = song; L.nhan_tu_trong!; L.trong_luc_sua { Sketchup.active_model.entities.add_group }; f = File.join(L.tam, 'x.skp'); L.luu_ban_sao(Sketchup.active_model, f); L.dong_model; L.mo_ban_sao(f); L.dong_cua_so_su_kien
      p = gach(Sketchup.that.path); vt = L::ChuKy.van_tay(Sketchup.that); id = Sketchup.that.entities.to_a[0].persistent_id; Sketchup.quan_sat.clear unless nghe
      Sketchup.open_file(p); $da_dong = []; pid = gach(Sketchup.that.path) == p && L::ChuKy.van_tay(Sketchup.that) == vt && Sketchup.that.entities.to_a[0].persistent_id == id
      L.dong_model
    rescue L::LoiSoHuu => x then e = x; raise
    end rescue nil
    ok "T10 Mở lại cùng đường dẫn, nội dung và ID (#{cd}, #{nghe ? 'có' : 'không'} sự kiện#{', layer cũ còn valid?' if song}): không nhận lại, không đóng", pid && e && e.message.include?('mở lại') && $da_dong.empty? && Sketchup.that.valid?
  end
end

# ================= D: kiểm môi trường =================
nhom('D') do
  don; d, k = do_mt
  ok 'D Bốn tình huống, mỗi tình huống 20 lần, đối chứng âm riêng, đủ 252 lệnh API', d && k['doi_chung_duong'].keys == %w[tao_moi mo_khac mo_lai mo_ban_sao] && k['doi_chung_duong'].all? { |_, x| x['so_lan'] == 20 } && k['doi_chung_am'].values_at('so_lan_kiem', 'bao_sai') == [36, 0] && k['so_lenh_api'] == 252 && k['chi_tiet'].size == 80 && k['chi_tiet'].all? { |r| r['dat'] }
  ok 'D Ghi rõ là giả lập, và không nhận là chứng minh API', k['nguon'].include?('GIẢ LẬP') && k['luu_y'].include?('không chứng minh')
  [0, 5, 12, 15, 25].each do |n|
    don; n0 = so_luot(A); quen; L.chup(A, chi: CHI); nhip(n); nguoi; UI.chay_het
    ok "D Người dùng mở model khác khi đang kiểm môi trường, nhịp #{n}: từ chối, model còn nguyên, không tạo thư mục", nguyen? && L.luot.nil? && so_luot(A) == n0 && !L.moi_truong_do['dat'] && L.moc_tin.nil? && nha_het? && TAM.call.empty?
  end
  don; quen; L.chup(A, chi: CHI); nhip(3); L.dung; UI.chay_het; ok 'D Dừng giữa lúc kiểm môi trường: không chụp, lần sau đo lại', L.luot.nil? && $hop.last.include?('chưa chụp gì') && !L.moi_truong_da_dat? && L.moc_tin.nil? && nha_het?
  don; quen; $cam_xoa = ->(f) { f.include?('thu_p') }; n0 = so_luot(A); L.chup(A, chi: CHI); UI.chay_het; ok 'D Đo đạt nhưng không xóa được file thử: từ chối, nêu tên file', L.luot.nil? && so_luot(A) == n0 && $hop.last.include?('thu_p.skp') && $hop.last.include?('KHÔNG ĐẠT')
  don; do_mt; L.instance_variable_set(:@moi_truong_pid, 1); ok 'D Kết quả của lần chạy SketchUp khác không được dùng lại', !L.moi_truong_da_dat?
  [IOError, Interrupt].each do |loai|
    don; quen; n = 0; n0 = so_luot(A); L.chup(A, chi: CHI)
    e = thay(L::ThuMoiTruong, :mot_lan, ->(c) { (n += 1) == 33 ? raise(loai, 'cố ý') : g5_mot_lan(c) }) { begin; UI.chay_het; nil; rescue Interrupt => x; x; end }
    ok "D #{loai} giữa lúc đo: từ chối, nhả hết, dọn sạch", L.luot.nil? && so_luot(A) == n0 && !L.moi_truong_do['dat'] && nha_het? && TAM.call.empty? && (loai == IOError || e)
  end
end

# ================= S: trạng thái model nghỉ =================
def cam(m, eye: nil, tgt: nil, pc: nil, fov: nil, cao: nil)
  c = m.active_view.camera; n = Sketchup::Camera.new(eye || c.eye, tgt || c.target, c.up, pc.nil? ? c.perspective : pc); n.fov = fov if fov; n.height = cao || 100.0; m.active_view.camera = n
end
M_PHU = lambda { |m| m.entities }
DOI = {
  'S1 xoay camera' => ['camera', ->(m) { cam(m, eye: P3[5, 5, 5]) }], 'S1 dời camera' => ['camera', ->(m) { cam(m, eye: P3[-8, -9, 9], tgt: P3[1, 0, 0]) }], 'S1 thu phóng (góc nhìn)' => ['camera', ->(m) { cam(m, fov: 50.0) }],
  'S1 phối cảnh sang song song' => ['camera', ->(m) { cam(m, pc: false) }],
  'S2 thêm scene' => ['scene', ->(m) { m.pages.add('A') }], # style đang chọn cũng là một dấu mốc, nên bị báo là mâu thuẫn danh tính, trước cả phần so trạng thái
  'S3 chọn style khác' => ['mâu thuẫn', ->(m) { m.styles.them('Khác'); m.styles.selected_style = m.styles.to_a[1] }], 'S3 thêm style' => ['style', ->(m) { m.styles.them('Mới') }],
  'S3 sửa style chưa lưu' => ['style', ->(m) { m.styles.active_style_changed = true; m.doi }], 'S4 kiểu mặt' => ['kiểu hiển thị', ->(m) { m.rendering_options['RenderMode'] = 1 }],
  'S4 sương mù' => ['kiểu hiển thị', ->(m) { m.rendering_options['DisplayFog'] = true }], 'S4 bật bóng' => ['bóng đổ', ->(m) { m.shadow_info['DisplayShadows'] = true }], 'S4 giờ đổ bóng' => ['bóng đổ', ->(m) { m.shadow_info['ShadowTime'] = Time.at(2_000_000) }],
  'S4 ẩn tag' => ['tag', ->(m) { m.layers[0].visible = false }], 'S4 thêm tag' => ['tag', ->(m) { m.layers.add('T'); m.doi }], 'S4 màu tag' => ['tag', ->(m) { m.layers[0].color = Sketchup::Color.new(1, 2, 3) }],
  'S4 dời trục' => ['trục', ->(m) { m.axes.to_a[0] = P3[7, 0, 0]; m.doi }], 'S4 thêm mặt cắt' => ['mặt cắt', ->(m) { m.entities.add_section_plane([0, 0, 1.0, -5.0]) }],
  'S4 đơn vị' => ['đơn vị', ->(m) { m.options[0]['LengthUnit'] = 4 }], 'S4 tên model' => ['tên hoặc mô tả', ->(m) { m.name = 'x' }], 'S4 mô tả model' => ['tên hoặc mô tả', ->(m) { m.description = 'x' }],
  'S5 đường gióng' => ['chữ, kích thước', ->(m) { m.entities.add_cline(P3[0, 0, 0], P3[5, 0, 0]) }], 'S5 điểm gióng' => ['chữ, kích thước', ->(m) { m.entities.add_cpoint(P3[1, 2, 3]) }],
  'S5 chữ' => ['chữ, kích thước', ->(m) { m.entities.add_text('ghi chú', P3[0, 0, 0]) }], 'S5 kích thước' => ['chữ, kích thước', ->(m) { m.entities.add_dimension_linear(P3[0, 0, 0], P3[9, 0, 0], V3[0, 1, 0]) }],
  'S5 vẽ một cạnh' => ['nội dung hình học', ->(m) { m.entities.add_line([0, 0, 0], [1, 0, 0]) }], 'S5 component chưa đặt' => ['component trong model', ->(m) { m.definitions.add('X').entities.add_line([0, 0, 0], [1, 0, 0]) }]
}.freeze
nhom('S1') {} # các nhóm S1 đến S6 chạy chung bảng DOI
DOI.each do |ten, (muc, doi)|
  nhom(ten) do
    [false, true].each do |im|
      dat = 0; vi = []
      4.times do |n|
        don; do_mt unless L.moi_truong_da_dat?; $hop.clear; l = chup_(CHI); nhip(n); m = Sketchup.that; $khong_bat_co = im; mod = m.modified?; doi.call(m); m.instance_variable_set(:@mod, mod) if im
        truoc = TT.doc(m, true); $da_dong = []; UI.chay_het; $khong_bat_co = nil
        x = [m.valid?, Sketchup.that.equal?(m), $da_dong.empty?, TT.doc(m, true) == truoc, $hop.size == 1, $hop[0].to_s.include?('Model nghỉ đã bị thay đổi'), $hop[0].to_s.include?(muc), l.ho_so.size == [n, 2].min, !im || truoc['modified'] == false, nha_het?(l.dir), TAM.call.empty?]
        x.all? ? dat += 1 : vi << [n, x.each_index.reject { |i| x[i] }]
      end
      ok "#{ten}#{im ? ' (S6: modified? vẫn false)' : ''}, ở cả 4 khoảng giữa nhịp: dừng, không đóng, thay đổi còn nguyên", dat == 4, vi.inspect
    end
  end
end
# Các thay đổi cần có sẵn đối tượng thì so trực tiếp hai lần đọc
nhom('S2') do
  dung = lambda do |t, muc, chuan, doi|
    don; $khong_bat_co = true; m = Sketchup.that; chuan.call(m); m.instance_variable_set(:@mod, false); a = TT.doc(m, true); doi.call(m); so = TT.so(a, TT.doc(m, true))
    ok "#{t}: phép đọc trạng thái thấy, modified? vẫn false", so[:doi].include?(muc) && so[:khong_doc].empty? && !m.modified?, so.inspect
  end
  hai = ->(m) { m.pages.add('A'); m.pages.add('B') }
  dung.call('S2 xóa scene', 'scene', hai, ->(m) { m.pages.erase(m.pages.to_a[1]) }); dung.call('S2 đổi tên scene', 'scene', hai, ->(m) { m.pages.to_a[0].name = 'Z' })
  dung.call('S2 chọn scene khác', 'scene', hai, ->(m) { m.pages.selected_page = m.pages.to_a[1] }); dung.call('S2 cập nhật camera của scene', 'scene', hai, ->(m) { m.pages.to_a[0].camera.eye = P3[1, 1, 1] })
  dung.call('S2 ẩn thêm đối tượng trong scene', 'scene', ->(m) { hai.call(m); m.entities.add_group }, ->(m) { m.pages.to_a[0].hidden_entities = [m.entities.to_a[0]] })
  dung.call('S4 bật tắt mặt cắt', 'mat_cat', ->(m) { m.entities.add_section_plane([0, 0, 1.0, 0.0]) }, ->(m) { m.entities.active_section_plane = m.entities.grep(Sketchup::SectionPlane)[0] })
  dung.call('S5 dời đường gióng', 'doi_tuong_phu', ->(m) { m.entities.add_cline(P3[0, 0, 0], P3[1, 0, 0]) }, ->(m) { m.entities.to_a[0].start = P3[0, 0, 1] })
  dung.call('S5 sửa chữ', 'doi_tuong_phu', ->(m) { m.entities.add_text('a', P3[0, 0, 0]) }, ->(m) { m.entities.to_a[0].text = 'b' })
  dung.call('S5 sửa kích thước', 'doi_tuong_phu', ->(m) { m.entities.add_dimension_linear(P3[0, 0, 0], P3[1, 0, 0], V3[0, 1, 0]) }, ->(m) { m.entities.to_a[0].offset_vector = V3[0, 2, 0] })
  dung.call('S5 chữ nằm trong component', 'doi_tuong_phu', ->(m) { m.definitions.add('X').entities.add_text('a', P3[0, 0, 0]) }, ->(m) { m.definitions.to_a[0].entities.to_a[0].text = 'b' })
  don; a = TT.doc(Sketchup.that, true); ok 'S2 Đối chứng: đọc hai lần khi không ai đụng thì giống nhau, không bật modified?', TT.so(a, TT.doc(Sketchup.that, true)) == { doi: [], khong_doc: [] } && !Sketchup.that.modified?
end
nhom('S7') do
  sm = Sketchup::Model
  # [mục, lớp, hàm, cách hỏng]
  hong = [['đường dẫn', sm, :path], ['cờ sửa', sm, :modified?], ['tên', sm, :name], ['camera', sm, :active_view], ['scene', sm, :pages], ['style', sm, :styles], ['kiểu hiển thị', sm, :rendering_options], ['bóng', sm, :shadow_info],
          ['đơn vị', sm, :options], ['trục', sm, :axes], ['tag', Sketchup::Layer, :visible?], ['mặt cắt', Sketchup::Entities, :active_section_plane], ['group đang sửa', sm, :active_path], ['component', sm, :definitions]]
  cach = { 'báo lỗi' => ->(*) { raise 'API hỏng' }, 'không có hàm (NotImplementedError)' => ->(*) { raise NotImplementedError, 'chưa có' } }
  hong.product(cach.to_a).each do |(ten, lop, ham), (c, k)|
    don; do_mt unless L.moi_truong_da_dat?; $hop.clear; l = chup_(CHI); nhip(1); m = Sketchup.that; $da_dong = []
    thay(lop, ham, k) { UI.chay_het }
    ok "S7 Đọc #{ten} #{c}: dừng, không đóng, không báo xong", m.valid? && $da_dong.empty? && l.ho_so.size == 1 && $hop.size == 1 && $hop[0].include?('CHƯA hoàn thành') && nha_het?(l.dir), $hop.inspect
  end
  [[nil, 'nil'], [Float::NAN, 'NaN'], [Object.new, 'kiểu lạ']].each do |v, t|
    don; $hop.clear; l = chup_(CHI); nhip(1); m = Sketchup.that; $da_dong = []; m.shadow_info.h['Latitude'] = v; UI.chay_het
    ok "S7 Dữ liệu trả về là #{t}: không coi là không đổi, dừng", m.valid? && $da_dong.empty? && $hop[0].include?('CHƯA hoàn thành')
  end
  don; a = TT.doc(Sketchup.that, true); b = thay(sm, :axes, ->(*) { raise 'x' }) { TT.doc(Sketchup.that, true) }; so = TT.so(a, b); so2 = TT.so(b, b)
  ok 'S7 Phân biệt "không đọc được" với "đã đổi" và "không đổi", kể cả khi hai lần cùng không đọc được', so[:doi].empty? && so[:khong_doc].size == 1 && so2[:khong_doc].size == 1
  don; n = so_luot(A); e = thay(sm, :axes, ->(*) { raise 'x' }) { begin; L.chup(A, chi: CHI); rescue StandardError => x; x; end }
  ok 'S7 Không đọc được ngay từ đầu: không chụp, không tạo thư mục, không sót phiên', e.is_a?(L::LoiSoHuu) && so_luot(A) == n && nha_het?
end
nhom('S89') do
  don; quen; L.chup(A); sai = []; nhip_so = 0; tt0 = nil
  # [1.4.0] Sau khi đã lưu thì không ai được sửa model nữa, nên thay đổi này được chen vào lúc chụp ảnh, trước khi lưu
  thay(SC, :chup_anh, lambda { |mm, dd, id| r = g5_chup_anh(mm, dd, id); m = Sketchup.active_model; m.styles.them("S#{id}"); m.pages.add('Trong nhịp'); r }) do
    until UI::Q.empty?
      UI::Q.shift.call; nhip_so += 1; m = Sketchup.that; tt = TT.doc(m, true); tt0 ||= tt
      x = [m.path == '', !m.modified?, m.entities.to_a.empty?, tt == tt0, Sketchup.dang_mo == [''], L.model_con_mo.empty?, !L.dang_giu?, L.instance_variable_get(:@tam).nil? || L.luot.nil? || Dir.glob("#{L.instance_variable_get(:@tam)}/*").empty?]
      sai << [nhip_so, x] unless x.all?
    end
  end
  hs = L.luot.ho_so
  ok 'S8 Chụp ảnh, đổi camera, thêm style và scene trong nhịp kín: không dừng, đủ 96 ca', hs.count { |h| h['sig01']['dat'] } == 96 && $hop.last.include?('Xong. Đã chụp 96/96')
  ok "S9 Sau mỗi nhịp (#{nhip_so} nhịp, gồm kiểm môi trường): model mới, trống, chưa sửa, không model tạm nào mở", sai.empty? && nhip_so > 120, sai.first(2).inspect
  mau = %w[kiem trong nhap da_luu dong trong mo dong trong] # [1.4.0] tên bước theo sơ đồ mới
  ok 'F Mỗi ca nằm trọn trong một nhịp, mở và đóng cân nhau, kết thúc ở model trống', hs.all? { |h| h['vong_doi'].first == 'kiem' && h['vong_doi'].last == 'trong' && h['vong_doi'].count('mo') + 1 == h['vong_doi'].count('dong') && h['vong_doi'].count('dong') == (h['file'].key?('skp_truoc') ? 3 : 2) } && hs[0]['vong_doi'] == mau
  ok 'F Chưa lần nào thử xóa file của model đang mở', $xoa_mo.empty?
  ok 'F Tổng số thư viện file SKP còn lại ngoài thư mục kết quả: 0', TAM.call.empty?
end
nhom('S10') do
  # bước, đối tượng, chen trước hay sau
  buoc = { 'dọn template' => [SC, :don_template], 'dựng' => [SC, :dung_ca], 'chụp ảnh' => [SC, :chup_anh], 'lưu SKP' => [SC, :luu], 'đóng model dựng' => [SC, :dong_model], 'mở bản sao' => [SC, :mo_ban_sao], 'chép xong, sắp mở' => [SC, :mo_tho], 'đọc lại' => [SC, :kiem_mo_lai], 'ghi hồ sơ' => [SC, :ghi_ho_so], 'xác nhận model nghỉ' => [SC, :xac_nhan_nghi!] }
  buoc.each do |ten, (lop, ham)|
    kq = CHE_DO.keys.product(%w[trước sau]).map do |cd, khi|
      next true if khi == 'sau' && ham == :xac_nhan_nghi! # đã sang khoảng giữa hai nhịp, thuộc bài C của kiem4
      don; che_do(cd); do_mt; $hop.clear; l = chup_(CHI); xong = false
      thay(lop, ham, lambda { |*a, **k, &b|
        chen = -> { unless xong then xong = true; Object.send(:nguoi) end }
        chen.call if khi == 'trước'; r = k.empty? ? send(:"g5_#{ham}", *a, &b) : send(:"g5_#{ham}", *a, **k, &b); chen.call if khi == 'sau'; r }) { UI.chay_het }
      r = xong && nguyen? && $hop.size == 1 && $hop[0].include?('CHƯA hoàn thành') && nha_het?(l.dir) && l.ho_so.size <= 1
      # nhiều cửa sổ: model tạm bị bỏ lại thì file của nó không bị xóa và phải được nêu tên
      r &&= TAM.call.empty? || $hop[0].include?('Model tạm còn mở') || $hop[0].include?('Còn file tạm')
      r ? true : [cd, khi, xong, $hop]
    end
    ok "S10 Model bị thay ngay trong nhịp, trước và sau bước #{ten}, cả ba chế độ: không đóng, dừng", kq.all?(true), kq.reject { |x| x == true }.inspect[0, 600]
  end
  ok 'S10 Không lần nào xóa file đang mở', $xoa_mo.empty?, $xoa_mo.inspect
end

# ================= E, S11: lỗi ở từng bước =================
nhom('E1') do
  buoc = { 'kiểm model nghỉ' => :kiem_nghi!, 'nhận model trống' => :nhan_tu_trong!, 'dọn template' => :don_template, 'dựng' => :dung_ca, 'chụp ảnh' => :chup_anh, 'lưu SKP' => :luu_ban_sao, 'gọi đóng' => :dong_tho, 'đóng model' => :dong_model,
           'ghi nhận đã đóng' => :da_dong, 'nhận model trống sau khi đóng' => :dat_trong, 'mở bản sao' => :mo_ban_sao, 'mở file' => :mo_tho, 'ghi sổ model tạm' => :ghi_so, 'đọc lại' => :kiem_mo_lai, 'ghi hồ sơ' => :ghi_ho_so,
           'xác nhận model nghỉ kế tiếp' => :xac_nhan_nghi!, 'chụp dấu model nghỉ' => :chup_nghi!, 'xóa file tạm' => :xoa_tam }
  buoc.each do |ten, ham|
    [IOError, Interrupt].each do |loai|
      %w[trước sau].each do |khi|
        don; do_mt unless L.moi_truong_da_dat?; $hop.clear; $xoa_mo.clear; l = chup_(CHI); roi = false
        e = thay(SC, ham, lambda { |*a, **k, &b|
          nem = -> { unless roi then roi = true; raise loai, 'cố ý' end }
          nem.call if khi == 'trước'; r = k.empty? ? send(:"g5_#{ham}", *a, &b) : send(:"g5_#{ham}", *a, **k, &b); nem.call if khi == 'sau'; r }) { begin; UI.chay_het; nil; rescue Interrupt => x; x; end }
        hs = l.ho_so; nk = File.exist?(x = File.join(l.dir, 'nhat_ky.log')) ? File.read(x) : ''; dut = nk.include?('LƯỢT BỊ ĐỨT'); tam = TAM.call
        mo = Sketchup.dang_mo.reject(&:empty?)
        tot = roi && nha_het?(l.dir) && $xoa_mo.empty?
        tot &&= loai == Interrupt ? (e && dut && $hop.empty?) : true
        tot &&= dut ? !$hop.any? { |h| h.include?('Xong.') } : $hop.size == 1 && (hs.find { |h| h['id'] == 'BASE-001' } || {})['trang_thai'] == 'LỖI' && hs.size == 2
        tot &&= hs.none? { |h| h['id'] == 'BASE-001' && h['sig01']['dat'] } unless %i[ghi_ho_so xac_nhan_nghi! chup_nghi!].include?(ham)
        # còn model tạm hoặc file tạm thì phải nêu trong nhật ký, không được báo sạch
        tot &&= (mo.empty? && tam.empty?) || nk.include?('LỖI DỌN DẸP')
        d = Dir.glob("#{l.dir}/kiem_cong_cu/*DUT*").map { |f| G.doc_json(f) }.last
        tot &&= !dut || (d && d['loi_don_dep'].is_a?(Array) && [d['loi_goc'], d['nguyen_nhan']].compact.any? { |x| x.include?('cố ý') })
        ok "S11 #{loai} #{khi} khi #{ten}: nhả hết, giữ lỗi gốc, không báo xong giả#{mo.empty? ? '' : ', nêu model tạm còn mở'}", tot, [dut, mo, tam, hs.map { |h| [h['id'], h['trang_thai']] }, $hop, nk].inspect[0, 900]
      end
    end
  end
end
nhom('E2') do
  # lỗi chồng lỗi: lượt đứt, rồi chính phần dọn dẹp cũng lỗi
  { 'lech_so_huu' => :lech_so_huu, 'don_tam' => :don_tam, 'lay_su_co' => :lay_su_co, 'model_con_mo' => :model_con_mo }.each do |ten, ham|
    [IOError, Interrupt].each do |loai|
      don; do_mt unless L.moi_truong_da_dat?; $hop.clear; l = chup_(CHI); bat = false; roi = false; e = nil
      thay(SC, :chup_anh, ->(*) { bat = true; raise Interrupt, 'lỗi gốc' }) { thay(SC, ham, ->(*a) { if bat && !roi && caller.any? { |x| x.include?('giai_phong') } then roi = true; raise loai, 'lỗi dọn' end; send(:"g5_#{ham}", *a) }) { begin; UI.chay_het; rescue Interrupt, IOError => x; e = x; end } }
      ok "E #{loai} trong lúc dọn dẹp (#{ten}) sau một Interrupt: vẫn nhả khóa và trạng thái chạy, lỗi không bị nuốt", roi && e && nha_het?(l.dir) && $hop.none? { |h| h.include?('Xong') }, [roi, e, L.buoc].inspect
    end
  end
  don; $hop.clear; l = chup_(CHI); $loi_khi_dong = IOError.new('kẹt'); UI.chay_het; $loi_khi_dong = nil; m = Sketchup.that; d = G.doc_json(Dir.glob("#{l.dir}/kiem_cong_cu/*DUT*").last)
  # [1.4.0] close đã lỗi một lần thì không gọi lại
  ok 'E Không đóng được model tạm: dừng cả lượt, không sang ca sau, lỗi gốc và lỗi dọn ghi riêng', m.valid? && l.ho_so.empty? && Dir.children(File.join(l.dir, 'truong_hop')) == ['BASE-001'] && d['loi_goc'].include?('Không đóng được') && d['loi_don_dep'].any? && File.read(File.join(l.dir, 'nhat_ky.log')).include?('LỖI DỌN DẸP. Không đóng model đang mở') && nha_het?(l.dir)
  don; $hop.clear; l = chup_(CHI); thay(SC, :mo_tho, ->(p) { m0 = g5_mo_tho(p); $loi_khi_dong = IOError.new('kẹt'); m0 }) { UI.chay_het }; $loi_khi_dong = nil; f = gach(Sketchup.that.path)
  ok 'E Không đóng được bản sao SKP: file của nó còn nguyên để kiểm tra, nêu đường dẫn, không thử xóa', File.exist?(f) && f.include?('tam_') && $hop[0].include?(f) && $xoa_mo.empty? && l.ho_so.empty? && nha_het?(l.dir)
  don; $hop.clear; l = chup_(CHI); $cam_xoa = ->(x) { x.include?('_BASE-001_') }; UI.chay_het; $cam_xoa = nil; h = l.ho_so[0]
  # [1.4.0] Chưa dọn sạch sau một ca thì dừng cả lượt (mục 4.3), không chờ tới cuối lượt
  ok 'E File tạm bị Windows giữ: hồ sơ ghi tên file, dừng lượt, báo còn tệp tạm', h['file_tam_chua_xoa'].size == 1 && l.ho_so.size == 1 && $hop.last.include?('còn tệp tạm chưa xóa') && $hop.last.include?('CHƯA hoàn thành')
  don; $hop.clear; l = chup_(CHI); thay(L::BaoCao.singleton_class, :viet, ->(*) { raise IOError, 'đĩa đầy' }) { UI.chay_het }
  ok 'E Lỗi khi viết báo cáo cuối: báo lỗi, không báo xong', $hop.size == 1 && $hop[0].include?('đĩa đầy') && $hop[0].include?('CHƯA hoàn thành') && nha_het?(l.dir)
  don; e = thay(L::Luot.singleton_class, :tao, ->(*) { raise IOError, 'không tạo được' }) { begin; L.chup(A, chi: CHI); rescue IOError => x; x; end }; ok 'E Không tạo được thư mục lượt: không sót phiên', e && nha_het?
  don; quen; thay(L::Luot.singleton_class, :tao, ->(*) { raise IOError, 'không tạo được' }) { L.chup(A, chi: CHI); UI.chay_het }; ok 'E Như trên nhưng xảy ra sau khi kiểm môi trường: người dùng được báo', $hop.last.include?('không tạo được') && nha_het?
  don; l = chup_(CHI); UI.chay_het; k = L::Khoa.giu(l.dir); $hop.clear; e = begin; L.tiep_tuc(l.dir); rescue StandardError => x; x; end; L::Khoa.nha(k); ok 'E Cửa sổ SketchUp khác đang giữ lượt: từ chối, không sót phiên', e.message.include?('cửa sổ SketchUp khác') && nha_het?
end
nhom('E3') do
  don; $hop.clear; khoi = nil; goi = 0; l = nil
  thay(UI.singleton_class, :start_timer, ->(*a, &b) { khoi = b; g5_start_timer(*a, &b) }) do
    l = chup_(CHI); hien = khoi
    thay(SC, :chup_anh, ->(*a) { r = g5_chup_anh(*a); 3.times { hien.call; goi += 1 }; r }) { UI::Q.shift.call }
  end
  ok 'E Timer gọi lại chính nhịp đang chạy (hộp thoại mở): không chạy lồng', goi == 3 && l.ho_so.size == 1 && UI::Q.size == 1; UI.chay_het; ok 'E Lượt vẫn hoàn tất bình thường sau đó', $hop == [$hop[0]] && $hop[0].include?('Xong.')
  don; $hop.clear; loi = []; l = chup_(CHI)
  thay(SC, :chup_anh, ->(*a) { r = g5_chup_anh(*a); L.chup(A, chi: CHI); L.tiep_tuc(L.instance_variable_get(:@luot).dir) if L.luot; [-> { L.nhip_kin { loi << :lot } }, -> { L.bat_dau_phien! }, -> { L.chay_hang([], nil, sau: nil) }].each_with_index { |k, i| next if i == 1; begin; k.call; loi << :lot; rescue StandardError => x; loi << x.class; end }; r }) { UI::Q.shift.call }
  ok 'E Gọi chụp, chạy tiếp, nhịp lồng nhau từ trong một nhịp: đều bị từ chối, nhịp ngoài không hỏng', !loi.include?(:lot) && loi.size == 2 && $hop.count { |h| h.include?('Đang có một lượt chạy') } >= 1 && l.ho_so[0]['sig01']['dat'] && l.ho_so[0]['vong_doi'].first(4) == %w[kiem trong nhap da_luu], [loi, $hop].inspect
  don; $hop.clear; l = chup_(CHI); thay(SC, :dung_ca, ->(*a) { L.dung; g5_dung_ca(*a) }) { UI.chay_het }
  ok 'E Lệnh dừng giữa ca: ca đang chạy chạy hết rồi mới dừng, không sang ca sau', l.ho_so.map { |h| [h['id'], h['sig01']['dat']] } == [['BASE-001', true]] && $hop[0].include?('Đã dừng theo yêu cầu') && nha_het?(l.dir)
  don; L.xin_model_dau!; L.bat_dau_phien!; e = begin; L.nhip_kin { L.nhan_tu_trong! }; rescue L::LoiVongDoi => x; x; end; ok 'E Nhịp kết thúc mà còn giữ model: bị chặn', e.is_a?(L::LoiVongDoi)
  don; L.xin_model_dau!; L.bat_dau_phien!; e = begin; L.nhip_kin { L.nhan_tu_trong!; L.luu_ban_sao(Sketchup.active_model, f = File.join(L.tam, 'y.skp')); L.dong_model; L.mo_ban_sao(f); L.instance_variable_set(:@cua_minh, nil) }; rescue L::LoiVongDoi => x; x; end
  ok 'E Nhịp kết thúc mà sổ còn model tạm mở: bị chặn', e.is_a?(L::LoiVongDoi) && e.message.include?('chưa đóng')
end
nhom('E4') do
  ma = Dir[File.join(CC, 'ma', '*.rb')].map { |f| [File.basename(f), File.readlines(f, encoding: 'UTF-8').map { |x| x.sub(/(^|\s)#(?!\{).*/, '') }] }.to_h
  dem = ->(re) { ma.flat_map { |f, ds| ds.each_index.select { |i| ds[i] =~ re }.map { |i| "#{f}:#{i + 1}" } } }
  ok 'E Mã chỉ có một chỗ gọi Model#close, một chỗ open_file (hai nhánh tham số), một chỗ set_attribute', dem.call(/\.close\(/).size == 1 && dem.call(/Sketchup\.open_file/).size == 1 && dem.call(/\.set_attribute\(/).size == 1, [dem.call(/\.close\(/), dem.call(/Sketchup\.open_file/), dem.call(/\.set_attribute\(/)].inspect
  # [1.4.0] Hướng A cần Model#save, đúng một chỗ, trong api_model.rb
  ok 'E Mã không dùng onCloseModel, active_section_planes, file_new; Model#save và save_copy đúng một chỗ', dem.call(/onCloseModel|active_section_planes|file_new|send_action/).empty? && dem.call(/\.save\(/).size == 1 && dem.call(/\.save_copy\(/).size == 1 && (dem.call(/\.save\(/) + dem.call(/\.save_copy\(/) + dem.call(/\.close\(/) + dem.call(/Sketchup\.open_file/)).all? { |x| x.start_with?('api_model.rb') }
  ok 'E Ngưỡng khớp đỉnh vẫn 0,01 mm; 96 ID không đổi', L::ChuKy::So::NG_DINH == 0.01 && L::DanhSach.tat_ca.map { |c| c[:id] } == (1..96).map { |i| format('BASE-%03d', i) }
end
# ================= M: model đang mở của người dùng =================
# Đếm mọi lệnh làm thay đổi, đóng, thay hoặc lưu model, ở tầng SketchUp giả lập
$sua = []
[[Sketchup::Entities, %i[clear! erase_entities add_line add_face add_group transform_by_vectors]], [Sketchup::List, %i[purge_unused add]], [Sketchup::Model, %i[close save_copy start_operation]], [Sketchup.singleton_class, %i[open_file]], [Sketchup::Entity, %i[set_attribute]]].each do |lop, hs|
  lop.prepend(Module.new { hs.each { |h| next unless lop.method_defined?(h); define_method(h) { |*a, **k, &b| $sua << h; k.empty? ? super(*a, &b) : super(*a, **k, &b) } } })
end
# Trả lời hộp thoại thật của công cụ
$ok_hop = 1; $go = ['DONG']; $lenh = '1'; $hoi = []
module UI
  def self.messagebox(t, *a) $hop << t; $hoi << t if a[0] == MB_OKCANCEL; $trong_hop.call if a[0] == MB_OKCANCEL && $trong_hop; a[0] == MB_OKCANCEL ? $ok_hop : 1 end
  def self.inputbox(p, d, *r) return [L_LENH.find { |x| x.start_with?($lenh) }] if r[0].is_a?(Array); $hoi << p[0]; $go == :enter ? d : $go end
  def self.select_directory(*) $chon_thu_muc.shift end
end
L_LENH = SC::LENH
# Ảnh chụp toàn bộ model: byte của cả đồ thị đối tượng, chữ ký BASE, trạng thái, thuộc tính.
# Đọc trạng thái trước, vì phần giả lập chỉ cấp persistent_id khi được đọc lần đầu
def anh(m) TT.doc(m, true); [Marshal.dump(m), (begin; L::ChuKy.van_tay(m); rescue JSON::GeneratorError; 'có NaN hoặc Infinity'; end), JSON.generate(TT.doc(m, true)), m.modified?] end
def m_don; don; $hoi_that = true; $trong_hop = $template = nil; $ok_hop = 1; $go = ['DONG']; $hoi = []; $hop.clear; $da_dong = [] end
def con_nguyen?(m, truoc) m.valid? && Sketchup.that.equal?(m) && $da_dong.empty? && $sua.empty? && anh(m) == truoc end
# Các lối vào. Kiểm môi trường và ca BASE đầu tiên được thử riêng
LUOT_CU = lambda { |chi| don; $hoi_that = false; do_mt; l = chup_(chi); UI.chay_het; $hoi_that = true; l.dir }
LOI_VAO = {
  'Kiểm môi trường (lệnh 1)' => -> { quen; $lenh = '1'; $chon_thu_muc = [A]; L.bang_lenh },
  'ca BASE đầu tiên, đã kiểm môi trường (lệnh 3)' => -> { $lenh = '3'; $chon_thu_muc = [A]; L.bang_lenh },
  'chụp khi chưa kiểm môi trường (lệnh 2)' => -> { quen; $lenh = '2'; $chon_thu_muc = [A]; L.bang_lenh },
  'chạy tiếp lượt cũ (lệnh 4)' => -> { $lenh = '4'; $chon_thu_muc = [$luot_cu]; L.bang_lenh },
  'BAK-03 (lệnh 6)' => -> { $lenh = '6'; $chon_thu_muc = [$luot_96, $ban_sao]; L.bang_lenh }
}.freeze
def do_san; $hoi_that = false; don; do_mt unless L.moi_truong_da_dat?; $hoi_that = true end
LUU_Y_DOC = ->(d) { [G.liet_ke(d).map { |f| [f, G.sha(File.join(d, f))] }, G.liet_ke($luot_96).map { |f| x = File.stat(File.join($luot_96, f)); [f, x.size, x.mtime.to_r] }] }
def co_nhom?(n) CHON.nil? || CHON.any? { |c| c.start_with?(n) } end
if co_nhom?('M')
  $luot_cu = LUOT_CU.call(CHI)
  # [1.4.0] BAK-03 chỉ hỏi và mở file khi lượt đủ 96 ca, nên cần một lượt đủ. kiem_nguoc.py dựng sẵn một lượt để dùng chung
  if ENV['LQD_LUOT96'] then FileUtils.cp_r(ENV['LQD_LUOT96'], A, preserve: true); $luot_96 = File.join(A, File.basename(ENV['LQD_LUOT96'])) else $luot_96 = LUOT_CU.call(nil) end
  FileUtils.mkdir_p(File.join(RA, 'saoluu')); FileUtils.cp_r($luot_96, File.join(RA, 'saoluu')); $ban_sao = File.join(RA, 'saoluu', File.basename($luot_96))
end
pt = ->(*a) { P3[*a] }
DU_LIEU = {
  'M2 group của template' => ['1 Group', ->(m) { m.entities.add_group.entities.add_line([0, 0, 0], [1, 0, 0]) }],
  'M2 group lồng nhau, hình chỉ nằm ở group trong cùng' => ['1 Group', ->(m) { m.entities.add_group.entities.add_group.entities.add_line([0, 0, 0], [1, 0, 0]) }],
  'M3 một cạnh' => ['1 Edge', ->(m) { m.entities.add_line([0, 0, 0], [1, 0, 0]) }], 'M3 một mặt' => ['1 Face', ->(m) { m.entities.add_face([0, 0, 0], [1, 0, 0], [1, 1, 0]) }],
  'M4 component có definition và instance' => ['ComponentInstance', ->(m) { d = m.definitions.add('Người mẫu'); d.entities.add_line([0, 0, 0], [0, 0, 60]); m.entities.add_instance(d, Geom::Transformation.new) }],
  'M4 definition chưa đặt vào model' => ['1 definition (Cửa)', ->(m) { m.definitions.add('Cửa').entities.add_line([0, 0, 0], [1, 0, 0]) }], 'M4 definition rỗng' => ['1 definition', ->(m) { m.definitions.add('Rỗng') }],
  'M5 chữ' => ['1 Text', ->(m) { m.entities.add_text('ghi chú', pt[0, 0, 0]) }], 'M5 kích thước' => ['1 DimensionLinear', ->(m) { m.entities.add_dimension_linear(pt[0, 0, 0], pt[1, 0, 0], V3[0, 1, 0]) }],
  'M5 đường gióng' => ['1 ConstructionLine', ->(m) { m.entities.add_cline(pt[0, 0, 0], pt[1, 0, 0]) }], 'M5 điểm gióng' => ['1 ConstructionPoint', ->(m) { m.entities.add_cpoint(pt[0, 0, 0]) }],
  'M5 mặt cắt' => ['1 SectionPlane', ->(m) { m.entities.add_section_plane([0, 0, 1.0, 0.0]) }], 'M5 ảnh' => ['1 Image', ->(m) { i = Sketchup::Image.new; i.path = 'a.png'; i.width = i.height = 1.0; i.transformation = Geom::Transformation.new; m.entities.them_phu(i) }],
  'M6 thuộc tính ở model' => ['"DuAn" ở model', ->(m) { m.set_attribute('DuAn', 'ma', 7) }], 'M6 thuộc tính ở tag mặc định' => ['"DuAn" ở tag', ->(m) { m.layers[0].set_attribute('DuAn', 'ma', 7) }],
  'M6 thuộc tính ở style' => ['"DuAn" ở style', ->(m) { m.styles.selected_style.set_attribute('DuAn', 'ma', 7) }], 'M6 thuộc tính ở đối tượng' => ['"DuAn" ở đối tượng', ->(m) { m.entities.add_group.set_attribute('DuAn', 'ma', 7) }],
  'M7 scene' => ['1 scene (Mặt đứng)', ->(m) { m.pages.add('Mặt đứng') }], 'M7 vật liệu' => ['1 vật liệu (Gỗ)', ->(m) { m.materials.add('Gỗ') }], 'M7 tag' => ['1 tag (Tường)', ->(m) { m.layers.add('Tường') }],
  'M7 thêm style' => ['2 style', ->(m) { m.styles.them('Công ty') }], 'M7 style sửa chưa cập nhật' => ['style đã sửa', ->(m) { m.styles.active_style_changed = true }],
  'M7 trục đã dời' => ['trục tọa độ', ->(m) { m.axes.to_a[0] = pt[7, 0, 0] }], 'M7 vị trí địa lý' => ['vị trí địa lý', ->(m) { m.geo = true }]
}.freeze
nhom('M1') do
  LOI_VAO.each do |ten, vao|
    do_san; m_don; m = Sketchup.that; $sua.clear; luc_hoi = nil; t0 = anh(m); $trong_hop = -> { luc_hoi = $sua.empty? && $da_dong.empty? && anh(m) == t0 && m.valid? }
    vao.call; UI.chay_het
    ok "M1 Model trống, xác nhận, vào bằng #{ten}: hỏi đúng một lần, trước lúc hỏi chưa đụng gì, sau đó mới dùng và đóng", luc_hoi && $hoi.size == 2 && $hoi[0].include?('MÀ KHÔNG LƯU') && $da_dong.any? && !m.valid? && nha_het? && $hop.last !~ /KHÔNG ĐẠT  |lỗi/, [luc_hoi, $hoi.size, $da_dong.size, $hop.last].inspect[0, 500]
  end
end
DU_LIEU.each do |ten, (nhan, tao)|
  nhom(ten) do
    kq = LOI_VAO.map do |loi, vao|
      do_san; m_don; m = Sketchup.that; tao.call(m); m.instance_variable_set(:@mod, false); truoc = anh(m); so = so_luot(A); cu = LUU_Y_DOC[$luot_cu]; $sua.clear
      vao.call; UI.chay_het
      x = [con_nguyen?(m, truoc), $hop.last.to_s.include?(nhan), $hoi.empty?, so_luot(A) == so, LUU_Y_DOC[$luot_cu] == cu, TAM.call.empty?, nha_het?, m.path == '' && !m.modified?]
      x.all? ? true : [loi, x, $sua, $hop.last]
    end
    ok "#{ten}, modified? vẫn false, #{LOI_VAO.size} lối vào: từ chối, nêu tên dữ liệu, không hỏi, model nguyên từng byte, không có lệnh sửa hay đóng nào", kq.all?(true), kq.reject { |x| x == true }.inspect[0, 700]
  end
end
nhom('M7g') { do_san; m_don; m = Sketchup.that; $dang_sua_group = true; t = anh(m); $sua.clear; LOI_VAO.values[1].call; ok 'M7 Đang mở group để sửa: từ chối', con_nguyen?(m, t) && $hop.last.include?('đang mở một group'); $dang_sua_group = false }
nhom('M7k') do
  { 'thực thể' => [Sketchup::Model, :entities], 'definition' => [Sketchup::Model, :definitions], 'vật liệu' => [Sketchup::Model, :materials], 'tag' => [Sketchup::Model, :layers], 'scene' => [Sketchup::Model, :pages], 'thuộc tính' => [Sketchup::Entity, :attribute_dictionaries], 'vị trí địa lý' => [Sketchup::Model, :georeferenced?] }.each do |ten, (lop, ham)|
    [RuntimeError, NotImplementedError].each do |loai|
      kq = LOI_VAO.values.first(2).map do |vao|
        do_san; m_don; m = Sketchup.that; t = anh(m); $sua.clear; so = so_luot(A)
        thay(lop, ham, ->(*) { raise loai, 'hỏng' }) { vao.call }
        con_nguyen?(m, t) && $hoi.empty? && $hop.last.to_s =~ /không đọc được|Không xác định được/ && so_luot(A) == so && nha_het?
      end
      ok "M7 Không đọc được #{ten} (#{loai}), cả Kiểm môi trường và ca BASE đầu tiên: từ chối", kq.all?, $hop.inspect[0, 400]
    end
  end
end
nhom('M7k') do
  do_san; m_don; L.xin_model_dau!; L.bat_dau_phien!; m = Sketchup.that; t = anh(m); $sua.clear
  e = thay(Sketchup::Model, :rendering_options, ->(*) { raise 'hỏng' }) { begin; L.chup_nghi!; nil; rescue L::LoiSoHuu => x; x; end }
  ok 'M7 Ghi dấu model nghỉ mà có mục không đọc được: từ chối ngay tại bước đó', e && e.message.include?('Không đọc được') && con_nguyen?(m, t)
end
nhom('M8') do
  { 'bấm Cancel ở cảnh báo' => [2, ['DONG']], 'đóng hộp cảnh báo, trả về giá trị lạ' => [nil, ['DONG']], 'bấm Cancel ở ô gõ' => [1, false], 'nhấn Enter hai lần, không gõ gì' => [1, :enter], 'gõ sai chữ' => [1, ['có']], 'gõ thiếu' => [1, ['DON']] }.each do |ten, (o, g)|
    LOI_VAO.each do |loi, vao|
      do_san; m_don; m = Sketchup.that; m.name = 'Bản vẽ'; m.instance_variable_set(:@mod, false); $ok_hop = o; $go = g; t = anh(m); $sua.clear; so = so_luot(A); cu = LUU_Y_DOC[$luot_cu]
      vao.call; UI.chay_het
      ok "M8 Người dùng #{ten}, #{loi}: không thay đổi gì", con_nguyen?(m, t) && $hop.last.include?('Đã hủy') && $hoi[0].include?('Tên model: Bản vẽ') && so_luot(A) == so && LUU_Y_DOC[$luot_cu] == cu && TAM.call.empty? && nha_het?, [$hop, $sua].inspect[0, 400]
    end
  end
end
nhom('M9') do
  LOI_VAO.first(2).each do |loi, vao|
    do_san; m_don; m = Sketchup.that; t = nil; $trong_hop = -> { $khong_bat_co = true; m.entities.add_line([0, 0, 0], [5, 0, 0]); m.instance_variable_set(:@mod, false); t = anh(m); $sua.clear }; vao.call; UI.chay_het
    ok "M9 Model bị vẽ thêm trong lúc hộp hỏi đang mở, vẫn gõ DONG, #{loi}: từ chối, nét vẽ còn", con_nguyen?(m, t) && $hop.last.include?('đã đổi trong lúc hỏi')
    do_san; m_don; m = t = nil; $trong_hop = -> { Sketchup.moi; m = Sketchup.that; t = anh(m); $sua.clear; $da_dong = [] }; vao.call; UI.chay_het
    ok "M9 Model bị thay bằng model trống khác trong lúc hỏi, #{loi}: xác nhận cũ không có giá trị cho model mới", con_nguyen?(m, t) && $hop.last.include?('đã đổi trong lúc hỏi')
  end
  do_san; m_don; m = Sketchup.that; $trong_hop = -> { L.instance_variable_set(:@x, 1) }; $sua.clear; e = begin; L.bat_dau_phien!; rescue L::LoiSoHuu => x; x; end
  ok 'M9 Bắt đầu phiên mà không qua bước xác nhận: bị chặn trong mã', e.is_a?(L::LoiSoHuu) && e.message.include?('chưa được bạn cho phép') && m.valid? && $sua.empty? && nha_het?
  do_san; m_don; L.xin_model_dau!; L.bat_dau_phien!; L.ket_phien; e = begin; L.bat_dau_phien!; rescue L::LoiSoHuu => x; x; end; ok 'M9 Một lần xác nhận chỉ dùng được một lần', e.is_a?(L::LoiSoHuu) && $hoi.size == 2
  do_san; m_don; $lenh = '2'; $chon_thu_muc = [A]; L.bang_lenh; UI.chay_het; $hoi.clear; $sua.clear; $go = :enter; m = Sketchup.that; t = anh(m); $da_dong = []; $chon_thu_muc = [A]; L.bang_lenh; UI.chay_het
  ok 'M9 Lệnh sau hỏi lại từ đầu, không dùng lại xác nhận của lệnh trước', $hoi.size == 2 && con_nguyen?(m, t)
  # Người dùng mở model trống khác ngay trước nhịp cuối của phần kiểm môi trường
  do_san; m_don; quen; $chon_thu_muc = [A]; $lenh = '2'; so = so_luot(A); L.bang_lenh; tong = UI::Q.size; n = 0
  thay(SC, :chuyen_quyen!, -> { n += 1; Sketchup.moi; $nd2 = [Sketchup.that, anh(Sketchup.that)]; $da_dong = []; $sua.clear; g5_chuyen_quyen! }) { UI.chay_het }
  ok 'M9 Model bị thay ngay giữa kiểm môi trường và ca BASE đầu tiên: không chụp, không đóng', n == 1 && con_nguyen?(*$nd2) && so_luot(A) == so && nha_het?, $hop.last
end
nhom('M10') do
  { 'group' => ->(m) { m.entities.add_group.entities.add_line([0, 0, 0], [1, 0, 0]) }, 'vật liệu' => ->(m) { m.materials.add('Gỗ') }, 'scene' => ->(m) { m.pages.add('A') }, 'thuộc tính' => ->(m) { m.set_attribute('X', 'a', 1) } }.each do |ten, tp|
    LOI_VAO.first(2).each do |loi, vao|
      do_san; m_don; $template = tp; vao.call; UI.chay_het; m = Sketchup.that; x = TT.doc(m, true); y = begin; tp.call(z = Sketchup::Model.new); L::ModelDau.ly_do(m) == L::ModelDau.ly_do(z).reject { |s| s.include?('bị sửa') }; end
      ok "M10 Model đang mở trống nhưng template mặc định có #{ten}, #{loi}: dừng ở model mới đầu tiên, không xóa dữ liệu của template", $da_dong.size == 1 && m.valid? && y && !$sua.include?(:clear!) && !$sua.include?(:purge_unused) && $hop.last.include?('Model mới không trống') && nha_het? && TAM.call.empty?, [$da_dong.size, y, $hop.last].inspect[0, 500]
    end
  end
  ma = Dir[File.join(CC, 'ma', '*.rb')].flat_map { |f| File.readlines(f, encoding: 'UTF-8').map { |x| x.sub(/(^|\s)#(?!\{).*/, '') } }.join
  ok 'M10 Mã không còn gọi clear!, purge_unused; chỉ một nơi lấy quyền trên model đang mở', ma !~ /entities\.clear!|purge_unused/ && ma.scan(/@cho_dung = (?!nil)/).size == 2
end
nhom('M11') do
  canh = ['CÓ HAI LOẠI DỮ LIỆU CÔNG CỤ KHÔNG KIỂM TRA ĐƯỢC', 'Hệ phân loại (classification)', 'Hình watermark trong style', 'KHÔNG phát hiện ra', 'SẼ MẤT']
  LOI_VAO.each do |loi, vao|
    do_san; m_don; m = Sketchup.that; $go = :enter; t = anh(m); $sua.clear; luc = nil
    $trong_hop = -> { luc = [$hoi.size, canh.all? { |c| $hoi[0].include?(c) }, con_nguyen?(m, t)] }; vao.call; UI.chay_het
    ok "M11 Cảnh báo hệ phân loại và watermark, #{loi}: hiện đủ trong hộp đầu tiên, trước ô gõ DONG, model chưa bị đụng tới; không gõ thì hủy", luc == [1, true, true] && $hoi.size == 2 && $hoi[1].include?('DONG') && con_nguyen?(m, t) && $hop.last.include?('Đã hủy'), [luc, $hoi].inspect[0, 500]
  end
  do_san; m_don; $ok_hop = 2; m = Sketchup.that; t = anh(m); $sua.clear; LOI_VAO.values[0].call
  ok 'M11 Đọc cảnh báo rồi bấm Cancel: ô gõ DONG không hiện, model nguyên vẹn', $hoi.size == 1 && canh.all? { |c| $hoi[0].include?(c) } && con_nguyen?(m, t)
end
# ================= M12: ba từ điển SketchUp đặt sẵn, và cảnh báo GeoReference =================
if co_nhom?('M12')
  $m12 = []
  # Mỗi bài ghi đủ: input, mong đợi, thực tế, bằng chứng
  def m12(so, input, mong, dat, thuc, chung)
    return $m12_thu = [dat, thuc] if $m12_thu # chỉ dùng cho nhóm M12F: thử chính bộ kiểm fixture, không ghi thành bài
    $m12 << [so, input, mong, thuc, dat ? 'PASS' : 'FAIL', chung]
    ok "M12.#{so} #{input}: #{mong}", dat, "#{thuc} | #{chung}"
  end
  GEO0 = { 'GeoReferenceNorthAngle' => 0.1557307335588798, 'Latitude' => 40.018309, 'LocationSource' => 'Manual', 'Longitude' => -105.242139, 'ModelTranslationX' => -18871519.616960514, 'ModelTranslationY' => -174402260.58333763, 'UsesGeoReferencing' => false }.freeze
  GSU0 = { 'LastModifiedByKey' => '95561946-a27c-4be6-8d08-2d6cbb36ab23', 'VersionKey' => 1000 }.freeze
  T0 = { 'temp' => 0 }.freeze
  def gan(o, ten, h) h.each { |k, v| o.set_attribute(ten, k, v) }; o end
  def td(o) (o.attribute_dictionaries || []).map { |t| [t.name, t.h.dup, (t.con || []).size] } end
  def nd(m) { 'entities' => m.entities.to_a, 'definitions' => m.definitions.to_a, 'materials' => m.materials.to_a, 'tags' => m.layers.to_a, 'scenes' => m.pages.to_a } end
  HAI = LOI_VAO.first(2) # Kiểm môi trường và ca BASE đầu tiên
  # [1.4.0, FIX-01 của 036] Dựng fixture theo ĐÚNG nội dung bài cần, ở cả hai cấu hình. Trước đây gan chỉ ghi thêm khóa,
  # nên ở META từ điển có sẵn vẫn đủ khóa và bài "thiếu khóa" không còn thiếu.
  # NEN: từ điển mà model mới của cấu hình đang chạy phải có sẵn, viết độc lập với gia_lap.rb để kiểm chéo
  NEN = (ENV['LQD_META'] ? { 'temp' => T0, 'GeoReference' => GEO0, 'GSU_ContributorsInfo' => GSU0 } : {}).freeze
  # Sửa ngay trên từ điển đang có; chưa có mới tạo. Không bao giờ tạo từ điển trùng tên
  def dat_td(m, ten, h)
    ds = (m.attribute_dictionaries || []).select { |t| t.name == ten }
    raise "LỖI FIXTURE: có #{ds.size} từ điển #{ten}" if ds.size > 1
    ds.empty? ? gan(m, ten, h) : ds[0].h.replace(h.dup)
    m
  end
  # Model chỉ có đúng các từ điển hs. Chỉ dùng trên model giả lập riêng của bài
  def chi_td(m, hs) (m.instance_variable_get(:@d) || {}).delete_if { |_, t| !hs.key?(t.name) }; hs.each { |t, h| dat_td(m, t, h) }; m end
  # nil là đúng. mong: toàn bộ từ điển ở cấp model, so tên, khóa, kiểu, giá trị. them: phần riêng ngoài từ điển cấp model
  def loi_fix(m, mong, them = nil, moi = false)
    viet = ->(h) { h.map { |k, v| [k, v.class.name, v.inspect] }.sort }
    co = td(m); l = []
    l << 'có từ điển trùng tên' unless co.map(&:first).uniq.size == co.size
    l << "từ điển ở model là #{co.map(&:first).sort}, cần #{mong.keys.sort}" unless co.map(&:first).sort == mong.keys.sort
    co.each { |t, h, _| l << "nội dung #{t} không đúng như bài cần" if mong[t] && viet[h] != viet[mong[t]] }
    l << 'có từ điển con' if !them && co.any? { |x| x[2] > 0 }
    l << 'model không trống' if !them && (nd(m).reject { |k, _| k == 'tags' }.values.any?(&:any?) || m.layers.to_a.size != 1)
    l << 'model đã có đường dẫn hoặc đã bị đánh dấu sửa' if !moi && (m.path != '' || m.modified?)
    l << 'phần riêng của bài không đúng' if them && !them.call(m)
    l.empty? ? nil : l.join('; ')
  end
  FIX = {}.compare_by_identity # cách dựng => [từ điển mong đợi ở model, phép kiểm phần riêng]
  def fx(mong, them = nil, &f) FIX[f] = [mong, them]; f end
  def td_la?(o, ten, h) td(o) == [[ten, h, 0]] end
  # Dựng, trả lại cờ sửa, rồi kiểm. Bài không khai fixture thì cũng là lỗi fixture
  def dung_fix(m, tao) tao.call(m); m.instance_variable_set(:@mod, false); x = FIX[tao]; x ? loi_fix(m, *x) : 'bài chưa khai fixture' end

  # Được bỏ qua: chạy thật tới cùng, mọi model mới sau đó cũng mang các từ điển này
  nhan = lambda do |so, input, hs, them = nil|
    tao = fx(hs) { |m| chi_td(m, hs) }; fix = []
    # bài 4 chụp đủ 96 trong giả lập, các bài khác chụp 3 trường hợp cho nhanh
    kq = HAI.map(&:first).zip([HAI[0][1], so == '4' ? HAI[1][1] : -> { $lenh = '2'; $chon_thu_muc = [A]; L.bang_lenh }]).map do |loi, vao|
      do_san; m_don; m = Sketchup.that; fix << dung_fix(m, tao); $template = ->(x) { tao.call(x); fix << loi_fix(x, hs, nil, true) }; ly = L::ModelDau.ly_do(m); t = anh(m); $sua.clear; truoc = nil
      $trong_hop = -> { truoc = con_nguyen?(m, t) }; vao.call; hoi = $hoi.dup; UI.chay_het
      [loi, ly, truoc, hoi.size, $da_dong.size, !m.valid?, $hop.last.to_s !~ /KHÔNG ĐẠT  |KHÔNG ĐẠT,|lỗi|không trống/, nha_het?, them ? them.call(hoi[0].to_s) : true]
    end
    return m12(so, input, 'bỏ qua từ điển này, hỏi xác nhận, rồi chạy hết', false, "LỖI FIXTURE: #{fix.compact.uniq.join(' / ')}", "#{fix.compact.size}/#{fix.size} model sai") if fix.any?
    dat = kq.all? { |_, ly, tr, h, dg, bo, xong, nha, th| ly == [] && tr && h == 2 && dg > 0 && bo && xong && nha && th }
    m12(so, input, 'bỏ qua từ điển này, hỏi xác nhận, rồi chạy hết', dat, dat ? 'phép kiểm trống không báo gì, hỏi 1 lượt 2 hộp, chạy hết' : kq.inspect[0, 400], kq.map { |k| "#{k[0]}: #{k[4]} lần đóng model sau khi gõ DONG, trước đó model nguyên từng byte" }.join('; '))
  end
  # Bị từ chối: qua cả hai lối vào, model nguyên từng byte, không hỏi, không lệnh sửa nào
  chan = lambda do |so, input, tim, tao, mong = 'từ chối, nêu lý do'|
    fix = []
    kq = HAI.map do |loi, vao|
      do_san; m_don; m = Sketchup.that; fix << dung_fix(m, tao); t = anh(m); n = nd(m); tdt = td(m); sl = so_luot(A); $sua.clear
      vao.call; UI.chay_het
      [loi, con_nguyen?(m, t), nd(m) == n, td(m).to_s == tdt.to_s, $hoi.empty?, $hop.last.to_s =~ tim ? true : false, so_luot(A) == sl, nha_het?, $hop.last.to_s[/từ điển thuộc tính[^;\n]*|[^\n]*(?:không đọc được|Không xác định)[^\n]*/]]
    end
    return m12(so, input, mong, false, "LỖI FIXTURE: #{fix.compact.uniq.join(' / ')}", 'bài không được tính') if fix.any?
    dat = kq.all? { |x| x[1..7].all? }
    m12(so, input, mong, dat, dat ? 'từ chối' : kq.inspect[0, 500], "thông báo: #{kq.map(&:last).uniq.join(' / ').to_s[0, 200]}; model nguyên từng byte, 0 lệnh sửa hay đóng, không hỏi DONG")
  end
  md = ->(ten, h) { fx(NEN.merge(ten => h)) { |m| dat_td(m, ten, h) } }
  bo = ->(h, *k) { h.reject { |a, _| k.include?(a) } }

  nhom('M12A') do
    hien = ->(h) { ->(hop) { h.all? { |k, v| hop.include?("- #{k}: #{v}\n") } && ['MODEL CÓ DỮ LIỆU GeoReference', 'chưa bật georeferencing', 'KHÔNG xác định được tọa độ này do template tạo ra hay do bạn thiết lập', 'SẼ MẤT', 'tự kiểm tra trước khi đồng ý đóng model không lưu', 'Không chắc chắn thì bấm Cancel'].all? { |c| hop.include?(c) } } }
    nhan.call('1', 'Model chỉ có temp = 0', { 'temp' => T0 }, ->(h) { !h.include?('GeoReference:') && h.include?('đặt sẵn: temp') })
    nhan.call('2', 'Model chỉ có GeoReference đúng khuôn', { 'GeoReference' => GEO0 }, hien.call(GEO0))
    nhan.call('3', 'Model chỉ có GSU_ContributorsInfo đúng khuôn', { 'GSU_ContributorsInfo' => GSU0 }, ->(h) { h.include?('đặt sẵn: GSU_ContributorsInfo') })
    nhan.call('4', 'Model có cả ba từ điển, giá trị như template AEC thật', { 'temp' => T0, 'GeoReference' => GEO0, 'GSU_ContributorsInfo' => GSU0 }, hien.call(GEO0))
    g2 = { 'GeoReferenceNorthAngle' => -1.25, 'Latitude' => 10.7769, 'LocationSource' => 'Google', 'Longitude' => 106.7009, 'ModelTranslationX' => 0, 'ModelTranslationY' => 12345.678901, 'UsesGeoReferencing' => false }
    nhan.call('5', 'GeoReference có tọa độ khác giá trị mẫu (TP.HCM), một giá trị là số nguyên', { 'GeoReference' => g2 }, ->(h) { hien.call(g2).call(h) && !h.include?('40.018309') })
  end
  nhom('M12B') do
    chan.call('6', 'temp có thêm khóa', /"temp" ở model, khác khuôn.*thừa khóa x/, md['temp', T0.merge('x' => 1)])
    [1, -1].each { |v| chan.call("7 (#{v})", "temp = #{v}", /"temp" ở model, khác khuôn.*temp = #{v}/, md['temp', { 'temp' => v }]) }
    { 'chuỗi "0"' => '0', 'nil' => nil, 'false' => false, 'số thực 0.0' => 0.0, 'mảng' => [0] }.each { |t, v| chan.call("8 (#{t})", "temp sai kiểu: #{t}", /"temp" ở model, khác khuôn/, md['temp', { 'temp' => v }]) }
    chan.call('9', 'GeoReference có thêm khóa', /thừa khóa DiaChi/, md['GeoReference', GEO0.merge('DiaChi' => 'x')])
    GEO0.each_key { |k| chan.call("10 (#{k})", "GeoReference thiếu khóa #{k}", /thiếu khóa #{k}/, md['GeoReference', bo[GEO0, k]]) }
    [true, 'false', nil, 0].each { |v| chan.call("11 (#{v.inspect})", "UsesGeoReferencing = #{v.inspect}", /UsesGeoReferencing = /, md['GeoReference', GEO0.merge('UsesGeoReferencing' => v)]) }
    chan.call('12', 'georeferenced? = true, từ điển vẫn ghi false', /georeferenced\? không phải false/, fx(NEN.merge('GeoReference' => GEO0), ->(m) { m.georeferenced? == true }) { |m| dat_td(m, 'GeoReference', GEO0); m.geo = true })
    HONG = lambda do |so, input, lop, ham, khoi, hs|
      fix = []; dung = fx(NEN.merge(hs)) { |m| hs.each { |a, h| dat_td(m, a, h) } }
      kq = HAI.map do |loi, vao|
        do_san; m_don; m = Sketchup.that; fix << dung_fix(m, dung); t = anh(m); $sua.clear
        thay(lop, ham, khoi) { vao.call }; $khoa_hong = nil
        [loi, con_nguyen?(m, t), $hoi.empty?, $hop.last.to_s =~ /không đọc được|Không xác định được|không phải false/ ? true : false, nha_het?, $hop.last.to_s[/[^\n]*(?:không đọc được|Không xác định được|không phải false)[^\n]*/]]
      end
      return m12(so, input, 'từ chối', false, "LỖI FIXTURE: #{fix.compact.uniq.join(' / ')}", 'bài không được tính') if fix.any?
      dat = kq.all? { |x| x[1..4].all? }
      m12(so, input, 'từ chối', dat, dat ? 'từ chối' : kq.inspect[0, 500], "thông báo: #{kq[1].last.to_s[-160..-1] || kq[1].last}; model nguyên từng byte, không hỏi DONG")
    end
    HONG.call('12 (nil)', 'georeferenced? trả về nil', Sketchup::Model, :georeferenced?, ->(*) { nil }, { 'GeoReference' => GEO0 })
    HONG.call('12 (lỗi)', 'georeferenced? báo lỗi', Sketchup::Model, :georeferenced?, ->(*) { raise 'hỏng' }, { 'GeoReference' => GEO0 })
    Sketchup::Dict.class_eval { alias_method :doc_that, :[]; define_method(:[]) { |k| raise 'hỏng' if $khoa_hong == k; doc_that(k) } }
    { '13' => ['Latitude', { 'GeoReference' => GEO0 }], '13 (ModelTranslationY)' => ['ModelTranslationY', { 'GeoReference' => GEO0 }], '13 (temp)' => ['temp', { 'temp' => T0 }], '13 (VersionKey)' => ['VersionKey', { 'GSU_ContributorsInfo' => GSU0 }] }.each do |so, (k, hs)|
      HONG.call(so, "Giá trị #{k} không đọc được", Sketchup::Dict, :keys, -> { $khoa_hong = k; g5_keys }, hs); $khoa_hong = nil
    end
    %w[Latitude Longitude GeoReferenceNorthAngle ModelTranslationX ModelTranslationY].product([Float::NAN, Float::INFINITY, -Float::INFINITY]).each { |k, v| chan.call("14 (#{k}, #{v})", "#{k} = #{v}", /#{k} = -?(NaN|Infinity)/, md['GeoReference', GEO0.merge(k => v)]) }
    chan.call('14 (sai kiểu)', 'Longitude là chuỗi', /Longitude = "105"/, md['GeoReference', GEO0.merge('Longitude' => '105')])
    chan.call('14 (LocationSource)', 'LocationSource là số', /LocationSource = 1/, md['GeoReference', GEO0.merge('LocationSource' => 1)])
    chan.call('15', 'GSU_ContributorsInfo có thêm khóa', /thừa 1 khóa/, md['GSU_ContributorsInfo', GSU0.merge('NicknamesKey' => ['a'])])
    GSU0.each_key { |k| chan.call("16 (#{k})", "GSU_ContributorsInfo thiếu khóa #{k}", /thiếu khóa #{k}/, md['GSU_ContributorsInfo', bo[GSU0, k]]) }
    chan.call('16 (kiểu)', 'VersionKey là chuỗi', /VersionKey sai kiểu hoặc sai giá trị \(kiểu String\)/, md['GSU_ContributorsInfo', GSU0.merge('VersionKey' => '1000')])
    chan.call('17', 'GSU_ContributorsInfo đúng khuôn nhưng nằm ở definition', /"GSU_ContributorsInfo" ở definition/, fx(NEN, ->(m) { m.definitions.to_a.size == 1 && td_la?(m.definitions.to_a[0], 'GSU_ContributorsInfo', GSU0) }) { |m| gan(m.definitions.add('Niraj'), 'GSU_ContributorsInfo', GSU0) })
    chan.call('18 (group)', 'GSU_ContributorsInfo đúng khuôn nhưng nằm ở group', /"GSU_ContributorsInfo" ở đối tượng/, fx(NEN, ->(m) { m.entities.to_a.size == 1 && td_la?(m.entities.to_a[0], 'GSU_ContributorsInfo', GSU0) }) { |m| gan(m.entities.add_group, 'GSU_ContributorsInfo', GSU0) })
    chan.call('18 (component)', 'GSU_ContributorsInfo đúng khuôn nhưng nằm ở component', /"GSU_ContributorsInfo" ở đối tượng/, fx(NEN, ->(m) { m.entities.to_a.size == 1 && td_la?(m.entities.to_a[0], 'GSU_ContributorsInfo', GSU0) }) { |m| gan(m.entities.add_instance(m.definitions.add('C'), Geom::Transformation.new), 'GSU_ContributorsInfo', GSU0) })
    { 'temp' => T0, 'GeoReference' => GEO0 }.each { |ten, h| chan.call("18 (#{ten} ở tag)", "#{ten} đúng khuôn nhưng nằm ở tag mặc định", /"#{ten}" ở tag/, fx(NEN, ->(m) { td_la?(m.layers[0], ten, h) }) { |m| gan(m.layers[0], ten, h) }) }
    ba_td = { 'temp' => T0, 'GeoReference' => GEO0, 'GSU_ContributorsInfo' => GSU0 }; ba = ->(m) { ba_td.each { |a, h| dat_td(m, a, h) } }
    chan.call('19', 'VRayInfo, kèm ba từ điển hợp lệ', /"VRayInfo" ở model/, fx(ba_td.merge('VRayInfo' => { 'version' => 1 })) { |m| ba[m]; gan(m, 'VRayInfo', 'version' => 1) })
    chan.call('20', 'VRayPlugins, kèm ba từ điển hợp lệ', /"VRayPlugins" ở model/, fx(ba_td.merge('VRayPlugins' => { '/RenderView' => 'x' })) { |m| ba[m]; gan(m, 'VRayPlugins', '/RenderView' => 'x') })
    ['DuAn', 'Temp', 'temp ', 'temp2', 'georeference', 'GeoReference2', 'My_GeoReference', 'GSU_Contributors', 'TempShadowInfo'].each { |ten| chan.call("21 (#{ten})", "Từ điển lạ tên \"#{ten}\"", /"#{ten}" ở model/, md[ten, T0]) }
    chan.call('21 (từ điển con)', 'temp đúng khuôn nhưng chứa từ điển con', /có từ điển con/, fx(NEN.merge('temp' => T0), ->(m) { td(m).select { |x| x[2] == 1 }.map(&:first) == ['temp'] }) { |m| dat_td(m, 'temp', T0); m.attribute_dictionaries.find { |t| t.name == 'temp' }.con = [Sketchup::Dict.new('an')] })
    HONG.call('22', 'Danh sách từ điển không đọc được', Sketchup::Model, :attribute_dictionaries, ->(*) { raise 'hỏng' }, { 'temp' => T0 })
    HONG.call('22 (khóa)', 'Danh sách khóa không đọc được', Sketchup::Dict, :keys, ->(*) { raise 'hỏng' }, { 'temp' => T0 })
  end
  nhom('M12C') do
    ba_td = { 'temp' => T0, 'GeoReference' => GEO0, 'GSU_ContributorsInfo' => GSU0 }
    ba = ->(m) { chi_td(m, ba_td); m.instance_variable_set(:@mod, false); x = loi_fix(m, ba_td); raise "LỖI FIXTURE: #{x}" if x }
    do_san; m_don; m = Sketchup.that; ba[m]; t = anh(m); a = td(m); n = nd(m); mo = m.modified?; $sua.clear
    3.times { L::ModelDau.xet(m); L::ModelDau.dau(m); L::ModelDau.canh_bao_geo(L::ModelDau.thuoc_tinh_model(m)) }
    m12('23', 'Chạy phép kiểm 3 lần trên model có cả ba từ điển', 'không từ điển nào đổi', td(m) == a && $sua.empty?, "#{td(m).size} từ điển, #{td(m).sum { |x| x[1].size }} khóa, trùng trước và sau", 'so từng khóa và giá trị; bộ đếm set_attribute = 0')
    m12('24', 'Như bài 23', 'modified? không đổi', mo == false && m.modified? == false, "modified? trước #{mo}, sau #{m.modified?}", 'đọc trực tiếp')
    m12('25', 'Như bài 23', 'entities, definitions, materials, tags, scenes không đổi', nd(m) == n && anh(m) == t, nd(m).map { |k, v| "#{k} #{v.size}" }.join(', '), 'so từng đối tượng, và toàn bộ model trùng từng byte')
    kq = HAI.map { |_, vao| do_san; m_don; m = Sketchup.that; ba[m]; gan(m, 'VRayInfo', 'version' => 1); m.instance_variable_set(:@mod, false); t = anh(m); a = td(m); $sua.clear; vao.call; UI.chay_het; con_nguyen?(m, t) && td(m) == a && $hoi.empty? && L.instance_variable_get(:@cho_dung).nil? }
    m12('26', 'Model bị từ chối vì VRayInfo', 'giữ nguyên trạng thái, không cấp quyền', kq.all?, kq.all? ? 'giữ nguyên, không có quyền' : kq.inspect, 'từ điển và toàn bộ model trùng trước và sau, ở cả hai lối vào')
    kq = [[2, ['DONG']], [1, false], [1, :enter]].map do |o, g|
      do_san; m_don; m = Sketchup.that; ba[m]; t = anh(m); $ok_hop = o; $go = g; $sua.clear; r = L.xin_model_dau!; e = begin; L.bat_dau_phien!; nil; rescue L::LoiSoHuu => x; x; end
      r == false && L.instance_variable_get(:@cho_dung).nil? && e && con_nguyen?(m, t) && $hoi[0].include?('- Latitude: 40.018309')
    end
    m12('27', 'Xem tọa độ rồi Cancel, hủy ô gõ, hoặc Enter hai lần', 'không cấp quyền', kq.all?, kq.all? ? 'không có quyền; bắt đầu phiên bị chặn' : kq.inspect, 'thử gọi bat_dau_phien! ngay sau khi hủy, bị LoiSoHuu; model nguyên từng byte')
    doi = { 'đổi Latitude' => ->(m) { m.attribute_dictionaries.find { |x| x.name == 'GeoReference' }.h['Latitude'] = 1.5 }, 'đổi mã người sửa cuối' => ->(m) { m.attribute_dictionaries.find { |x| x.name == 'GSU_ContributorsInfo' }.h['LastModifiedByKey'] = 'khac' }, 'thêm từ điển lạ' => ->(m) { gan(m, 'DuAn', 'a' => 1) }, 'vẽ một cạnh' => ->(m) { m.entities.add_line([0, 0, 0], [1, 0, 0]) } }
    doi.each do |ten, f|
      do_san; m_don; m = Sketchup.that; ba[m]; t = nil; $trong_hop = -> { f.call(m); m.instance_variable_set(:@mod, false); t = anh(m); $sua.clear }; e1 = begin; L.xin_model_dau!; nil; rescue L::LoiSoHuu => x; x; end; a = e1 && con_nguyen?(m, t)
      do_san; m_don; m = Sketchup.that; ba[m]; r = L.xin_model_dau!; f.call(m); m.instance_variable_set(:@mod, false); t = anh(m); $sua.clear; e2 = begin; L.bat_dau_phien!; nil; rescue L::LoiSoHuu => x; x; end; b = r && e2 && con_nguyen?(m, t)
      m12("28 (#{ten})", "#{ten} trong lúc hỏi, và sau khi đã gõ DONG; modified? vẫn false", 'quyền không có giá trị', a && b, a && b ? 'cả hai thời điểm đều bị chặn' : [e1, e2].inspect, "lỗi: #{e1 && e1.message.to_s[0, 60]}; #{e2 && e2.message.to_s[0, 60]}")
    end
  end
  File.write(File.join(RA, 'M12.md'), "# Báo cáo nhóm M12\n\n**GIẢ LẬP, Ruby #{RUBY_VERSION} ngoài SketchUp. KHÔNG PHẢI KIỂM THỬ SKETCHUP THẬT.** Mỗi bài ở A và B chạy qua hai lối vào: Kiểm môi trường và ca BASE đầu tiên.\n\n#{$m12.count { |x| x[4] == 'PASS' }}/#{$m12.size} PASS\n\n| Bài | Input | Mong đợi | Thực tế | Kết quả | Bằng chứng |\n|---|---|---|---|---|---|\n" + $m12.map { |x| "| #{x.map { |c| c.to_s.gsub('|', '/').tr("\n", ' ') }.join(' | ')} |\n" }.join)
end
# ================= M13: nhóm tùy chọn, và thông báo phân biệt "đã đổi" với "không đọc được" =================
if co_nhom?('M13')
  tc = ->(m, ten) { m.options.find { |x| x.name == ten } }
  DEM = { 'UnitsOptions' => 14, 'PageOptions' => 2, 'SlideshowOptions' => 2, 'NamedOptions' => 0, 'PrintOptions' => 15 }.freeze
  dv = ->(m) { TT.doc(m, true)['don_vi'] }
  hong = ->(v) { v.is_a?(Hash) && v.key?(TT::KHONG_DOC) }
  # Làm hỏng một nhóm trước khi hỏi, rồi đi qua hai lối vào thật. Phải nói "Không đọc được đơn vị", không được nói "đã thay đổi"
  tu_choi = lambda do |ten, vi, &pha|
    kq = LOI_VAO.first(2).map do |loi, vao|
      do_san; m_don; m = Sketchup.that; pha.call(m); m.instance_variable_set(:@mod, false); d0 = $da_dong.size; so = so_luot(A); $sua.clear
      vao.call; UI.chay_het; h = $hop.last.to_s
      [loi, m.valid?, Sketchup.that.equal?(m), $da_dong.size == d0, $sua.empty?, hong[dv[m]], h.include?("Không đọc được đơn vị: nhóm #{ten[/\w+/]}: ") && h =~ vi ? true : false, !h.include?('đã thay đổi'), h.include?('để nguyên model'), so_luot(A) == so, nha_het?, h]
    end
    ok "M13 #{ten}: không đọc được, dừng, nêu đúng mục và nguyên nhân, không đóng", kq.all? { |x| x[1..10].all? }, kq.inspect[0, 700]
  end
  nhom('M13') do
    do_san; m_don; m = Sketchup.that
    ok 'M13 Giả lập có đủ 5 nhóm với số mục như SketchUp thật: 14, 2, 2, 0, 15', m.options.map { |x| [x.name, x.size] }.to_h == DEM
    v = dv[m]; ok 'M13 NamedOptions rỗng: đọc được, vẫn ghi tên nhóm kèm danh sách rỗng', !hong[v] && v.assoc('NamedOptions') == ['NamedOptions', []] && v.size == 5
    LOI_VAO.first(2).each { |loi, vao| do_san; m_don; vao.call; UI.chay_het; ok "M13 NamedOptions rỗng, #{loi}: gõ DONG xong thì chạy tiếp tới cùng", $da_dong.any? && $hoi.size == 2 && $hop.last !~ /KHÔNG ĐẠT  |KHÔNG ĐẠT,|[Ll]ỗi|Không đọc được|đã thay đổi/, $hop.last.to_s[0, 300] }
    do_san; m = Sketchup.that; a = TT.doc(m, true); tc[m, 'NamedOptions'].h['Moi'] = 5; b = TT.doc(m, true)
    ok 'M13 NamedOptions có phần tử: đọc được, ghi đúng phần tử, và bị thấy là đã đổi so với lúc rỗng', b['don_vi'].assoc('NamedOptions') == ['NamedOptions', [['Moi', 5]]] && TT.so(a, b) == { doi: ['don_vi'], khong_doc: [] }
    c = TT.doc(m, true); tc[m, 'NamedOptions'].h.clear; ok 'M13 NamedOptions đang có phần tử rồi thành rỗng: bị thấy là đã đổi', TT.so(c, TT.doc(m, true)) == { doi: ['don_vi'], khong_doc: [] }
    LOI_VAO.first(2).each do |loi, vao|
      do_san; m_don; m = Sketchup.that; tc[m, 'NamedOptions'].h['San'] = true; vao.call; UI.chay_het
      ok "M13 NamedOptions có sẵn phần tử hợp lệ từ đầu, #{loi}: không bị chặn vì lý do này", $da_dong.any? && $hoi.size == 2, $hop.last.to_s[0, 300]
    end
    (DEM.keys - ['NamedOptions']).each { |t| tu_choi.call("#{t} rỗng", /danh sách rỗng/) { |x| tc[x, t].h.clear } }
    [1, -1].each { |n| tu_choi.call("NamedOptions có size = #{n} nhưng duyệt được 0 mục", /size là #{n} nhưng duyệt được 0 mục/) { |x| tc[x, 'NamedOptions'].instance_variable_set(:@sz, n) } }
    tu_choi.call('NamedOptions có size = 0 nhưng duyệt được 1 mục', /size là 0 nhưng duyệt được 1 mục/) { |x| tc[x, 'NamedOptions'].h['A'] = 1; tc[x, 'NamedOptions'].instance_variable_set(:@sz, 0) }
    { 'nil' => :nil, 'số thực 0.0' => 0.0, 'chuỗi "0"' => '0', 'false' => false }.each { |t, n| tu_choi.call("NamedOptions có size trả về #{t}", /size trả về/) { |x| tc[x, 'NamedOptions'].instance_variable_set(:@sz, n) } }
    [RuntimeError, NotImplementedError].each do |loai|
      tu_choi.call("NamedOptions: size báo lỗi #{loai}", /size hỏng/) { |x| tc[x, 'NamedOptions'].instance_variable_set(:@loi_size, loai) }
      DEM.each_key { |t| tu_choi.call("#{t}: each_pair báo lỗi #{loai}", /each_pair hỏng/) { |x| tc[x, t].instance_variable_set(:@loi_duyet, loai) } }
    end
    tu_choi.call('NamedOptions có giá trị kiểu lạ', /kiểu dữ liệu lạ/) { |x| tc[x, 'NamedOptions'].h['A'] = 1..2 }
  end
  nhom('M13b') do
    DEM.each_key do |t|
      hai = LOI_VAO.first(2).map do |loi, vao|
        do_san; m_don; m = Sketchup.that; t0 = nil
        $trong_hop = -> { h = tc[m, t].h; k = h.keys.first || 'Moi'; h[k] = h[k].is_a?(Integer) ? h[k] + 1 : (h[k] == true ? false : 7); m.instance_variable_set(:@mod, false); t0 = anh(m); $sua.clear }
        vao.call; UI.chay_het; con_nguyen?(m, t0) && $hop.last.include?('Model đã thay đổi: đơn vị (đã đổi trong lúc hỏi xác nhận)') && !$hop.last.include?('Không đọc được')
      end
      ok "M13 Đổi một giá trị trong #{t} lúc đang hỏi, modified? vẫn false, cả hai lối vào: phát hiện, báo ĐÃ THAY ĐỔI và nêu đơn vị", hai.all?, $hop.last.to_s
      do_san; l = chup_(CHI); nhip(1); m = Sketchup.that; $hop.clear; $da_dong = []; h = tc[m, t].h; h[h.keys.first || 'Moi'] = 99; m.instance_variable_set(:@mod, false); UI.chay_het
      ok "M13 Đổi một giá trị trong #{t} giữa hai ca: dừng, không đóng, không sang ca sau", m.valid? && $da_dong.empty? && l.ho_so.size == 1 && $hop[0].include?('đơn vị')
    end
    # thông báo cho các mục khác
    doi = { 'camera' => ->(m) { cam(m, eye: P3[5, 5, 5]) }, 'bóng đổ' => ->(m) { m.shadow_info.h['DisplayShadows'] = true }, 'thuộc tính DuAn' => ->(m) { m.set_attribute('DuAn', 'a', 1) }, 'không còn là model đã hỏi' => ->(_) { Sketchup.moi } }
    doi.each { |ten, f| do_san; m_don; m = Sketchup.that; $trong_hop = -> { f.call(m); Sketchup.that.instance_variable_set(:@mod, false); $da_dong = [] }; LOI_VAO.values[0].call; ok "M13 Đổi #{ten} lúc đang hỏi: báo ĐÃ THAY ĐỔI, nêu đúng tên, không nói không đọc được", $hop.last.include?('Model đã thay đổi:') && $hop.last.include?(ten) && !$hop.last.include?('Không đọc được') && $da_dong.empty?, $hop.last }
    do_san; m_don; m = Sketchup.that; $trong_hop = -> { cam(m, eye: P3[5, 5, 5]); tc[m, 'UnitsOptions'].h.clear; m.instance_variable_set(:@mod, false) }; LOI_VAO.values[0].call
    ok 'M13 Vừa đổi camera vừa không đọc được đơn vị: báo cả hai, tách riêng', $hop.last =~ /Model đã thay đổi: camera .*Không đọc được đơn vị: nhóm UnitsOptions: danh sách rỗng/ && m.valid? && $da_dong.empty?, $hop.last
    do_san; m_don; m = Sketchup.that; L.xin_model_dau!; tc[m, 'PageOptions'].h.clear; e = begin; L.bat_dau_phien!; rescue L::LoiSoHuu => x; x; end
    ok 'M13 Không đọc được sau khi đã cho phép: phiên bị chặn, không nói là đã đổi', e.is_a?(L::LoiSoHuu) && e.message.include?('Không đọc được đơn vị') && !e.message.include?('đã thay đổi') && m.valid?
    # quy tắc cũ của RenderingOptions, ShadowInfo
    { 'kiểu hiển thị' => :rendering_options, 'bóng đổ' => :shadow_info }.each do |ten, ham|
      do_san; m_don; m = Sketchup.that; m.send(ham).h.clear; a = TT.doc(m, true); vao = LOI_VAO.values[0]; vao.call
      ok "M13 #{ham} rỗng: vẫn là không đọc được như trước, kể cả khi size = 0", hong[a[{ rendering_options: 'hien_thi', shadow_info: 'bong' }[ham]]] && $hop.last.include?("Không đọc được #{ten}: danh sách rỗng") && m.valid? && $da_dong.empty?, $hop.last
      do_san; m_don; m = Sketchup.that; m.send(ham).instance_variable_set(:@loi_duyet, RuntimeError); vao.call
      ok "M13 #{ham} báo lỗi khi duyệt: không đọc được, dừng", $hop.last.include?("Không đọc được #{ten}") && m.valid? && $da_dong.empty?, $hop.last
      do_san; m = Sketchup.that; a = TT.doc(m, true); h = m.send(ham).h; h[h.keys[1]] = h[h.keys[1]] == false; ok "M13 #{ham} đổi một giá trị: phát hiện", TT.so(a, TT.doc(m, true))[:doi].size == 1
    end
    do_san; m_don; nhan = nil; LOI_VAO.values[0].call; nhan = $hoi[1]; UI.chay_het
    ok 'M13 Nhãn ô gõ: ngắn hơn phần SketchUp thật hiện được (43 ký tự), có DONG, ĐÓNG và KHÔNG LƯU', nhan.size <= 34 && nhan.include?('DONG') && nhan.include?('ĐÓNG') && nhan.include?('KHÔNG LƯU'), nhan
    ['DON', 'DONGG', 'D ONG', 'ĐÓNG', '', 'có'].each { |g| do_san; m_don; m = Sketchup.that; t0 = anh(m); $go = [g]; $sua.clear; LOI_VAO.values[0].call; ok "M13 Gõ \"#{g}\" thay vì DONG: vẫn là hủy", $hop.last.include?('Đã hủy') && con_nguyen?(m, t0) }
  end
end
# ================= M12F: thử chính cách dựng fixture của M12 (036, FIX-01). Đặt cuối để không đổi ID bài cũ =================
if co_nhom?('M12')
  nhom('M12F') do
    moi = -> { do_san; m_don; Sketchup.that }; geo = 'GeoReference'; gsu = 'GSU_ContributorsInfo'
    ok 'M12F.1 Model mới của cấu hình đang chạy có đúng tập từ điển nền đã khai', loi_fix(moi.call, NEN).nil?, loi_fix(Sketchup.that, NEN)
    # Đúng 11 bài từng hỏng ở META: đủ khóa thì phép kiểm trống không báo gì, bỏ đúng một khóa thì có đúng một lý do nêu tên khóa đó
    { geo => GEO0, gsu => GSU0 }.each do |ten, h|
      h.each_key do |k|
        a = L::ModelDau.ly_do(dat_td(moi.call, ten, h).tap { |m| m.instance_variable_set(:@mod, false) }); m = moi.call; dat_td(m, ten, h.reject { |x, _| x == k }); m.instance_variable_set(:@mod, false); b = L::ModelDau.ly_do(m)
        ok "M12F.2 (#{ten}, #{k}) Cùng một cách dựng: đủ khóa thì được nhận, thiếu riêng khóa này thì bị từ chối vì đúng khóa này", a == [] && b.size == 1 && b[0].include?("thiếu khóa #{k}"), [a, b].inspect
      end
    end
    { 'temp' => T0, gsu => GSU0 }.each { |ten, h| m = chi_td(moi.call, ten => h); m.instance_variable_set(:@mod, false); ok "M12F.3 Model chỉ có #{ten}: đúng một từ điển, đúng nội dung, được nhận", td(m) == [[ten, h, 0]] && L::ModelDau.ly_do(m) == [], td(m).inspect }
    # Fixture sai thì phải bị bắt
    cu = ->(m, ten, h) { Sketchup.dat_san(m); gan(m, ten, h); m.instance_variable_set(:@mod, false) }
    m = moi.call; cu.call(m, geo, GEO0.reject { |k, _| k == 'Latitude' }); ok 'M12F.4 Cách dựng cũ (ghi thêm khóa vào từ điển có sẵn) bị phép kiểm fixture bắt', loi_fix(m, NEN.merge(geo => GEO0.reject { |k, _| k == 'Latitude' })).to_s.include?('nội dung GeoReference')
    m = moi.call; Sketchup.dat_san(m); ok 'M12F.5 Bài "chỉ có temp" mà model còn từ điển khác: bị bắt', loi_fix(m, 'temp' => T0).to_s.include?('từ điển ở model là')
    m = moi.call; dat_td(m, geo, GEO0); m.instance_variable_get(:@d)['x'] = Sketchup::Dict.new(geo).tap { |x| x.h.merge!(GEO0) }; m.instance_variable_set(:@mod, false); e = begin; dat_td(m, geo, GEO0); nil; rescue RuntimeError => x; x; end
    ok 'M12F.6 Hai từ điển trùng tên: bị bắt, và hàm dựng từ chối sửa', loi_fix(m, NEN.merge(geo => GEO0)).to_s.include?('trùng tên') && e && e.message.include?('LỖI FIXTURE')
    m = moi.call; dat_td(m, geo, GEO0.merge('Latitude' => 40)); m.instance_variable_set(:@mod, false); ok 'M12F.7 Sai kiểu dữ liệu, đúng tên khóa: bị bắt', loi_fix(m, NEN.merge(geo => GEO0)).to_s.include?('nội dung GeoReference')
    thu = ->(&b) { $m12_thu = true; b.call; x = $m12_thu; $m12_thu = nil; x }
    a = thu.call { chan.call('F', 'x', /thiếu khóa Latitude/, fx(NEN.merge(geo => GEO0)) { |x| dat_td(x, geo, GEO0.reject { |k, _| k == 'Latitude' }) }) }
    b = thu.call { chan.call('F', 'x', /thiếu khóa Latitude/, ->(x) { dat_td(x, geo, GEO0.reject { |k, _| k == 'Latitude' }) }) }
    ok 'M12F.8 Fixture sai hoặc chưa khai: bài bị tính là không đạt vì LỖI FIXTURE, dù công cụ có từ chối đúng', [a, b].all? { |x| x[0] == false && x[1].start_with?('LỖI FIXTURE') }, [a, b].inspect
    c = thu.call { chan.call('F', 'x', /thiếu khóa Latitude/, md[geo, GEO0]) }; ok 'M12F.9 Đối chứng: từ điển đủ khóa mà mong bị từ chối thì bài phải hỏng, không tự đạt', c[0] == false && !c[1].start_with?('LỖI FIXTURE'), c.inspect[0, 300]
  end
end
$hoi_that = false
puts "TỔNG: #{$tong}"
