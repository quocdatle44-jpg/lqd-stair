# encoding: UTF-8
# Bài thử mới của bản 1.3.1. TẤT CẢ LÀ GIẢ LẬP, không phải SketchUp thật.
# kiem5.rb <thư mục plugin gốc> <thư mục làm việc> <LQD_BASE> [nhóm, ví dụ T,S1,E]
require_relative 'gia_lap'
P0, RA, CC, NHOM = ARGV
PL = File.join(RA, 'plugins'); FileUtils.rm_rf(RA); FileUtils.mkdir_p(PL); FileUtils.cp_r(Dir[File.join(P0, '{LQD_Stair.rb,LQD_Stair}')], PL); $thu_muc_plugins = PL
load File.join(PL, 'LQD_Stair.rb'); require File.join(PL, 'LQD_Stair', 'main.rb'); load File.join(CC, 'chay.rb')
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
  $dang_sua_group = $dung_lai_doi_tuong = $nhieu_cua_so = false
  L.instance_variable_set(:@dang_chay, false); L.instance_variable_set(:@trong_nhip, false); L.ket_phien
  (Sketchup.instance_variable_get(:@mo) || []).each { |m| m.huy unless m.equal?(Sketchup.that) }
  Sketchup.quan_sat.clear; Sketchup.moi; Sketchup.instance_variable_set(:@uy_moc, nil); L.instance_variable_set(:@model_tam, []); L.don_tam; TAM.call.each { |d| FileUtils.rm_rf(d) }; L.instance_variable_set(:@tam, nil); $hop.clear; $da_dong = []
end
def quen; L.instance_variable_set(:@moi_truong_do, nil); L.moc_tin = nil end
def chup_(chi) L.chup(A, chi: chi); UI::Q.shift.call until L.luot || UI::Q.empty?; L.luot end
def nhip(n) n.times { UI::Q.shift.call unless UI::Q.empty? } end
def do_mt; quen; dat = false; L.dam_bao_moi_truong { dat = true }; yield if block_given?; UI.chay_het; [dat, L.moi_truong_do] end
def thay(lop, ham, khoi) lop.send(:alias_method, :"g5_#{ham}", ham); lop.send(:define_method, ham, &khoi); yield ensure lop.send(:alias_method, ham, :"g5_#{ham}") end
def khoa_nha?(dir) k = L::Khoa.giu(dir); L::Khoa.nha(k); true rescue false end
def nha_het?(dir = nil) !L.dang_chay && Sketchup.quan_sat.empty? && !L.dang_giu? && L.buoc == :ngoai && (dir.nil? || khoa_nha?(dir)) end
# phép xóa nào nhắm vào file đang mở đều bị đếm
$xoa_mo = []
File.singleton_class.prepend(Module.new { def delete(*ds) ds.each { |f| $xoa_mo << f if Sketchup.dang_mo.include?(f.to_s) }; super end })
# dấu mốc báo sai có chủ ý
L::Moc.class_eval { alias_method :cung_that?, :cung?; define_method(:cung?) { |k, m| r = cung_that?(k, m); $moc_sai ? $moc_sai.call(k, m, r) : r } }
def nguoi(path = 'C:/nha/khach.skp') Sketchup.moi(path); m = Sketchup.that; g = m.entities.add_group; g.name = 'việc của tôi'; g.entities.add_line([0, 0, 0], [9, 0, 0]); $nd = [m, L::ChuKy.van_tay(m), TT.doc(m)]; m end
def nguyen?; $nd[0].valid? && !$da_dong.any? { |x| x.equal?($nd[0]) } && L::ChuKy.van_tay($nd[0]) == $nd[1] && TT.doc($nd[0]) == $nd[2] end
P3 = ->(x, y, z) { Geom::Point3d.new(x, y, z) }; V3 = ->(x, y, z) { Geom::Vector3d.new(x, y, z) }
CHI = %w[BASE-001 BASE-002].freeze

# ================= T: dấu hiệu nhận biết model =================
nhom('T1') { don; d, k = do_mt; ok 'T1 Model mới, layer cũ hết hiệu lực: cho phép', d && k['dat'] && k['moc_duoc_dung'] == %w[layer style entities] && nha_het? }
nhom('T2') { don; che_do('dùng lại đối tượng model'); d, k = do_mt; ok 'T2 Đối tượng Model dùng lại, layer cũ hết hiệu lực: cho phép', d && k['doi_chung_duong'].all? { |_, x| x['doi_tuong_model_moi'].zero? && x['moc_bao_dung']['layer'] == 20 } }
nhom('T3') do
  don; $layer_cu_con_song = true; l0 = Sketchup.that.layers[0]; mc = L::Moc.new(Sketchup.that); Sketchup.moi; l1 = Sketchup.that.layers[0]
  ok 'T3 Layer cũ còn valid?, == trả true, equal? trả false: vẫn phát hiện model đã thay', l0.valid? && l0 == l1 && !l0.equal?(l1) && !mc.cung?('layer', Sketchup.that)
  d, k = do_mt; ok 'T3 Kiểm môi trường trong tình huống đó: đạt nhờ equal?', d && k['moc_duoc_dung'].include?('layer')
end
CA_MOC = %w[layer style entities].map(&:to_sym)
nhom('T4') do
  [false, true].each do |dl|
    don; $dung_lai_doi_tuong = dl; $dung_lai_moc = CA_MOC; $su_kien = :khong; quen; n = Dir.children(A).size; l = chup_(CHI); UI.chay_het
    ok "T4 Model#{dl ? '' : ' (đối tượng mới)'} và mọi mốc cùng dùng lại, không có sự kiện: từ chối, không tạo thư mục", l.nil? && Dir.children(A).size == n && $hop.last.include?('KHÔNG ĐẠT') && !L.moi_truong_do['dat'] && nha_het?
  end
end
nhom('T5') do
  don; $dung_lai_doi_tuong = true; $dung_lai_moc = CA_MOC; quen; n = Dir.children(A).size; l = chup_(CHI); UI.chay_het; k = L.moi_truong_do
  ok 'T5 Như T4 nhưng sự kiện đúng 20/20: vẫn từ chối', l.nil? && Dir.children(A).size == n && k['doi_chung_duong'].all? { |_, x| x['su_kien_dung'] == 20 } && k['moc_duoc_dung'].empty? && k['ly_do'].any? { |x| x.include?('sự kiện một mình không đủ') }
  don; $dung_lai_doi_tuong = true; $dung_lai_moc = [:layer]; d, k = do_mt; ok 'T5 Chỉ layer dùng lại, style và entities độc lập: cho phép, bỏ layer khỏi mốc', d && k['moc_duoc_dung'] == %w[style entities] && L.moc_tin == %w[style entities]
  l = nil; quen; l = chup_(CHI); UI.chay_het; ok 'T5 Chụp được trong tình huống đó bằng hai mốc còn lại', l && l.ho_so.count { |h| h['sig01']['dat'] } == 2 && nha_het?(l.dir)
end
nhom('T5b') do
  [0, 1, 2].each do |n|
    don; $dung_lai_doi_tuong = true; do_mt; $hop.clear; l = chup_(CHI); nhip(n); $moc_sai = ->(*) { true }; Sketchup.moi; m = Sketchup.that; $da_dong = []; UI.chay_het; $moc_sai = nil
    ok "T5 Giữa lượt, khoảng #{n}: mọi mốc báo vẫn là model cũ, chỉ sự kiện cho biết có model mới: dấu hiệu mâu thuẫn, dừng, không đóng", m.valid? && $da_dong.empty? && $hop.size == 1 && $hop[0].include?('mâu thuẫn') && l.ho_so.size == n && nha_het?(l.dir)
  end
end
nhom('T6') do
  { 'không đến' => :khong, 'đến trễ một nhịp' => 1 }.each { |t, v| don; $su_kien = v; d, k = do_mt; ok "T6 Sự kiện #{t}: từ chối", !d && !k['dat'] && $hop.last.include?('KHÔNG ĐẠT') && nha_het? }
  don; $su_kien = :doi; d, k = do_mt; ok 'T6 Sự kiện đến hai lần: không bị hiểu nhầm là model lạ', d && k['chi_tiet']['mo_khac'].all? { |r| r['su_kien'] == 2 && r['su_kien_sai'].zero? }
end
nhom('T7') do
  [1, 5, 10].each do |thu|
    don; n = 0; bat = false
    d, k = nil; thay(L::ThuMoiTruong, :dung_yen, -> { n += 1; bat = n == thu; g5_dung_yen }) { $moc_sai = ->(_, _, r) { bat ? (bat = false) : r }; d, k = do_mt }
    ok "T7 Để yên mà mốc báo sai một lần, ở nhịp #{thu}/10: từ chối", !d && !k['dat'] && k['doi_chung_am']['bao_sai'] == 1 && n == thu && nha_het?
  end
  don; $moc_sai = ->(l, _, r) { l == 'style' ? false : r }; d, k = do_mt; ok 'T7 Một loại mốc mỗi lần đọc ra đối tượng khác: loại ra từ đầu, không dùng', d && k['moc_khong_on_dinh'] == ['style'] && !L.moc_tin.include?('style')
end
nhom('T8') do
  L::ThuMoiTruong::CACH.each_key do |cach|
    [CA_MOC.map(&:to_s), ['layer']].each do |loai|
      don; n = 0; trong = false; d = k = nil
      thay(L::ThuMoiTruong, :mot_lan, ->(c) { n += 1 if c == cach; trong = c == cach && n == 7; begin; g5_mot_lan(c); ensure; trong = false; end }) do
        $moc_sai = ->(l, _, r) { trong && loai.include?(l) && !r && caller.any? { |x| x.include?('mot_lan') } ? true : r }; d, k = do_mt
      end
      dem = k['doi_chung_duong'][cach]['moc_bao_dung']
      if loai.size == 3 then ok "T8 #{L::ThuMoiTruong::CACH[cach]}: mọi mốc chỉ đúng 19/20: từ chối", !d && dem.values == [19, 19, 19]
      else ok "T8 #{L::ThuMoiTruong::CACH[cach]}: riêng layer 19/20: bỏ layer, dùng hai mốc còn lại", d && dem['layer'] == 19 && k['moc_duoc_dung'] == %w[style entities] end
    end
  end
  L::ThuMoiTruong::CACH.each do |cach, ten|
    don; n = 0; d = k = nil
    thay(L::ThuMoiTruong, :mot_lan, ->(c) { n += 1 if c == cach; $su_kien = c == cach && n == 3 ? :khong : nil; g5_mot_lan(c) }) { d, k = do_mt }
    ok "T8 #{ten}: sự kiện chỉ đúng 19/20: từ chối", !d && k['doi_chung_duong'][cach]['su_kien_dung'] == 19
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
    don; che_do(cd); do_mt; L.bat_dau_phien!; e = nil; pid = nil
    L.nhip_kin do
      $layer_cu_con_song = song; L.nhan_tu_trong!; L.trong_luc_sua { Sketchup.active_model.entities.add_group }; f = File.join(L.tam, 'x.skp'); L.luu_ban_sao(Sketchup.active_model, f); L.dong_model; L.mo_ban_sao(f); L.dong_cua_so_su_kien
      p = Sketchup.that.path; vt = L::ChuKy.van_tay(Sketchup.that); id = Sketchup.that.entities.to_a[0].persistent_id; Sketchup.quan_sat.clear unless nghe
      Sketchup.open_file(p); $da_dong = []; pid = Sketchup.that.path == p && L::ChuKy.van_tay(Sketchup.that) == vt && Sketchup.that.entities.to_a[0].persistent_id == id
      L.dong_model
    rescue L::LoiSoHuu => x then e = x; raise
    end rescue nil
    ok "T10 Mở lại cùng đường dẫn, nội dung và ID (#{cd}, #{nghe ? 'có' : 'không'} sự kiện#{', layer cũ còn valid?' if song}): không nhận lại, không đóng", pid && e && e.message.include?('mở lại') && $da_dong.empty? && Sketchup.that.valid?
  end
end

# ================= D: kiểm môi trường =================
nhom('D') do
  don; d, k = do_mt
  ok 'D Bốn tình huống, mỗi tình huống 20 lần, đối chứng âm riêng, có độ trễ', d && k['doi_chung_duong'].keys == %w[tao_moi mo_khac mo_lai mo_ban_sao] && k['doi_chung_duong'].all? { |_, x| x['so_lan'] == 20 } && k['doi_chung_am'].values_at('so_lan_kiem', 'bao_sai') == [36, 0] && k['tre_ms']['lon_nhat'].is_a?(Float) && k['chi_tiet'].values.flatten.all? { |r| r['tre_ms'] }
  ok 'D Ghi rõ là giả lập, và không nhận là chứng minh API', k['nguon'].include?('GIẢ LẬP') && k['luu_y'].include?('không chứng minh')
  [0, 5, 12, 15, 25].each do |n|
    don; n0 = Dir.children(A).size; quen; L.chup(A, chi: CHI); nhip(n); nguoi; UI.chay_het
    ok "D Người dùng mở model khác khi đang kiểm môi trường, nhịp #{n}: từ chối, model còn nguyên, không tạo thư mục", nguyen? && L.luot.nil? && Dir.children(A).size == n0 && !L.moi_truong_do['dat'] && L.moc_tin.nil? && nha_het? && TAM.call.empty?
  end
  don; quen; L.chup(A, chi: CHI); nhip(3); L.dung; UI.chay_het; ok 'D Dừng giữa lúc kiểm môi trường: không chụp, lần sau đo lại', L.luot.nil? && $hop.last.include?('chưa chụp gì') && !L.moi_truong_da_dat? && L.moc_tin.nil? && nha_het?
  don; quen; $cam_xoa = ->(f) { f.include?('thu_p') }; n0 = Dir.children(A).size; L.chup(A, chi: CHI); UI.chay_het; ok 'D Đo đạt nhưng không xóa được file thử: từ chối, nêu tên file', L.luot.nil? && Dir.children(A).size == n0 && $hop.last.include?('thu_p.skp') && $hop.last.include?('KHÔNG ĐẠT')
  don; do_mt; L.instance_variable_set(:@moi_truong_pid, 1); ok 'D Kết quả của lần chạy SketchUp khác không được dùng lại', !L.moi_truong_da_dat?
  [IOError, Interrupt].each do |loai|
    don; quen; n = 0; n0 = Dir.children(A).size; L.chup(A, chi: CHI)
    e = thay(L::ThuMoiTruong, :mot_lan, ->(c) { (n += 1) == 33 ? raise(loai, 'cố ý') : g5_mot_lan(c) }) { begin; UI.chay_het; nil; rescue Interrupt => x; x; end }
    ok "D #{loai} giữa lúc đo: từ chối, nhả hết, dọn sạch", L.luot.nil? && Dir.children(A).size == n0 && !L.moi_truong_do['dat'] && nha_het? && TAM.call.empty? && (loai == IOError || e)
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
  'S3 chọn style khác' => ['mâu thuẫn', ->(m) { m.styles.selected_style = m.styles.to_a[1] }], 'S3 thêm style' => ['style', ->(m) { m.styles.them('Mới') }],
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
  don; n = Dir.children(A).size; e = thay(sm, :axes, ->(*) { raise 'x' }) { begin; L.chup(A, chi: CHI); rescue StandardError => x; x; end }
  ok 'S7 Không đọc được ngay từ đầu: không chụp, không tạo thư mục, không sót phiên', e.is_a?(L::LoiSoHuu) && Dir.children(A).size == n && nha_het?
end
nhom('S89') do
  don; quen; L.chup(A); sai = []; nhip_so = 0; tt0 = nil
  thay(SC, :dung_ca, lambda { |lu, tt| r = g5_dung_ca(lu, tt); m = Sketchup.active_model; m.styles.them("S#{tt[:ca][:id]}"); m.pages.add('Trong nhịp'); r }) do
    until UI::Q.empty?
      UI::Q.shift.call; nhip_so += 1; m = Sketchup.that; tt = TT.doc(m, true); tt0 ||= tt
      x = [m.path == '', !m.modified?, m.entities.to_a.empty?, tt == tt0, Sketchup.dang_mo == [''], L.model_con_mo.empty?, !L.dang_giu?, L.instance_variable_get(:@tam).nil? || L.luot.nil? || Dir.glob("#{L.instance_variable_get(:@tam)}/*").empty?]
      sai << [nhip_so, x] unless x.all?
    end
  end
  hs = L.luot.ho_so
  ok 'S8 Chụp ảnh, đổi camera, thêm style và scene trong nhịp kín: không dừng, đủ 96 ca', hs.count { |h| h['sig01']['dat'] } == 96 && $hop.last.include?('Xong. Đã chụp 96/96')
  ok "S9 Sau mỗi nhịp (#{nhip_so} nhịp, gồm kiểm môi trường): model mới, trống, chưa sửa, không model tạm nào mở", sai.empty? && nhip_so > 120, sai.first(2).inspect
  mau = %w[kiem trong giu dong trong giu dong trong]
  ok 'F Mỗi ca nằm trọn trong một nhịp, mở và đóng cân nhau, kết thúc ở model trống', hs.all? { |h| h['vong_doi'].first == 'kiem' && h['vong_doi'].last == 'trong' && h['vong_doi'].count('giu') == h['vong_doi'].count('dong') && h['vong_doi'].count('giu') == (h['file'].key?('skp_truoc') ? 3 : 2) } && hs[0]['vong_doi'] == mau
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
        hs = l.ho_so; nk = File.read(File.join(l.dir, 'nhat_ky.log')); dut = nk.include?('LƯỢT BỊ ĐỨT'); tam = TAM.call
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
  ok 'E Không đóng được model tạm: dừng cả lượt, không sang ca sau, lỗi gốc và lỗi dọn ghi riêng', m.valid? && l.ho_so.empty? && Dir.children(File.join(l.dir, 'truong_hop')) == ['BASE-001'] && d['loi_goc'].include?('Không đóng được') && d['loi_don_dep'].any? && File.read(File.join(l.dir, 'nhat_ky.log')).include?('LỖI DỌN DẸP. Không đóng được model') && nha_het?(l.dir)
  don; $hop.clear; l = chup_(CHI); thay(SC, :mo_tho, ->(p) { m0 = g5_mo_tho(p); $loi_khi_dong = IOError.new('kẹt'); m0 }) { UI.chay_het }; $loi_khi_dong = nil; f = Sketchup.that.path
  ok 'E Không đóng được bản sao SKP: file của nó còn nguyên để kiểm tra, nêu đường dẫn, không thử xóa', File.exist?(f) && f.include?('tam_') && $hop[0].include?(f) && $xoa_mo.empty? && l.ho_so.empty? && nha_het?(l.dir)
  don; $hop.clear; l = chup_(CHI); $cam_xoa = ->(x) { x.include?('/tam_1_') || x.include?('_BASE-001.skp') }; UI.chay_het; $cam_xoa = nil; h = l.ho_so[0]
  ok 'E File tạm bị Windows giữ: hồ sơ ghi tên file, cuối lượt báo CHƯA dọn sạch', h['file_tam_chua_xoa'].size == 1 && $hop.last.include?('CHƯA dọn sạch') && !$hop.last.include?('Xong.')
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
  ok 'E Gọi chụp, chạy tiếp, nhịp lồng nhau từ trong một nhịp: đều bị từ chối, nhịp ngoài không hỏng', !loi.include?(:lot) && loi.size == 2 && $hop.count { |h| h.include?('Đang có một lượt chạy') } >= 1 && l.ho_so[0]['sig01']['dat'] && l.ho_so[0]['vong_doi'].first(4) == %w[kiem trong giu dong], [loi, $hop].inspect
  don; $hop.clear; l = chup_(CHI); thay(SC, :dung_ca, ->(*a) { L.dung; g5_dung_ca(*a) }) { UI.chay_het }
  ok 'E Lệnh dừng giữa ca: ca đang chạy chạy hết rồi mới dừng, không sang ca sau', l.ho_so.map { |h| [h['id'], h['sig01']['dat']] } == [['BASE-001', true]] && $hop[0].include?('Đã dừng theo yêu cầu') && nha_het?(l.dir)
  don; L.bat_dau_phien!; e = begin; L.nhip_kin { L.nhan_tu_trong! }; rescue L::LoiVongDoi => x; x; end; ok 'E Nhịp kết thúc mà còn giữ model: bị chặn', e.is_a?(L::LoiVongDoi)
  don; L.bat_dau_phien!; e = begin; L.nhip_kin { L.nhan_tu_trong!; L.luu_ban_sao(Sketchup.active_model, f = File.join(L.tam, 'y.skp')); L.dong_model; L.mo_ban_sao(f); L.instance_variable_set(:@cua_minh, nil) }; rescue L::LoiVongDoi => x; x; end
  ok 'E Nhịp kết thúc mà sổ còn model tạm mở: bị chặn', e.is_a?(L::LoiVongDoi) && e.message.include?('chưa đóng')
end
nhom('E4') do
  ma = Dir[File.join(CC, 'ma', '*.rb')].map { |f| [File.basename(f), File.readlines(f, encoding: 'UTF-8').map { |x| x.sub(/(^|\s)#(?!\{).*/, '') }] }.to_h
  dem = ->(re) { ma.flat_map { |f, ds| ds.each_index.select { |i| ds[i] =~ re }.map { |i| "#{f}:#{i + 1}" } } }
  ok 'E Mã chỉ có một chỗ gọi Model#close, một chỗ open_file (hai nhánh tham số), một chỗ set_attribute', dem.call(/\.close\(/).size == 1 && dem.call(/Sketchup\.open_file/).size == 1 && dem.call(/\.set_attribute\(/).size == 1, [dem.call(/\.close\(/), dem.call(/Sketchup\.open_file/), dem.call(/\.set_attribute\(/)].inspect
  ok 'E Mã không dùng onCloseModel, active_section_planes, Model#save, file_new', dem.call(/onCloseModel|active_section_planes|\.save\(|file_new|send_action/).empty?
  ok 'E Ngưỡng khớp đỉnh vẫn 0,01 mm; 96 ID không đổi', L::ChuKy::So::NG_DINH == 0.01 && L::DanhSach.tat_ca.map { |c| c[:id] } == (1..96).map { |i| format('BASE-%03d', i) }
end
puts "TỔNG: #{$tong}"
