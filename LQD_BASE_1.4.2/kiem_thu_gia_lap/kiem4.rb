# encoding: UTF-8
# Bài thử cho bản 1.3.0. Mỗi bài kiểm cùng lúc: kết quả, model người dùng, file BASE, file tạm, khóa, @dang_chay
require_relative 'gia_lap'
P0, RA, CC = ARGV
PL = File.join(RA, 'plugins'); FileUtils.rm_rf(RA); FileUtils.mkdir_p(PL); FileUtils.cp_r(Dir[File.join(P0, '{LQD_Stair.rb,LQD_Stair}')], PL); $thu_muc_plugins = PL
load File.join(PL, 'LQD_Stair.rb'); require File.join(PL, 'LQD_Stair', 'main.rb'); load File.join(CC, 'chay.rb'); require_relative 'chung'

# Sửa sau rà soát 1.3.1: model đang mở phải được người dùng cho phép. Bài cũ không thử bước hỏi này nên trả lời sẵn
# "có"; phần kiểm model trống vẫn chạy thật. Bước hỏi thật được thử ở nhóm M của kiem5.rb
class << LqdBase; alias hoi_that hoi_xac_nhan; def hoi_xac_nhan(*a) $hoi_that ? hoi_that(*a) : true end; end

# 1.3.1: kiểm môi trường chạy qua nhiều nhịp trước khi có lượt. Hàm này chạy hết phần đó rồi trả về lượt
def chup_(*a, **k)
  LqdBase.chup(*a, **k)
  UI::Q.shift.call until LqdBase.luot || UI::Q.empty?
  LqdBase.luot
end
def do_lai_moi_truong; LqdBase.instance_variable_set(:@moi_truong_do, nil) end
# 1.3.1: mở model tạm chỉ được trong một nhịp. Vào nhịp bằng tay cho các bài gọi hàm trực tiếp
def vao_nhip; L.xin_model_dau!; L.bat_dau_phien!; L.sang(:kiem); L.kiem_nghi!; L.instance_variable_set(:@trong, L.instance_variable_get(:@nghi)); L.sang(:trong) end
$hop = []; module UI; def self.messagebox(t, *) $hop << t; 1 end; end
L = LqdBase; G = LqdBase::Ghi
$tong = Hash.new(0)
def ok(t, d) $tong[d ? 'ĐẠT' : 'HỎNG'] += 1; puts "#{d ? 'ĐẠT ' : 'HỎNG'} #{t}" end
Dir.mkdir(A = File.join(RA, 'a'))
TAM = -> { Dir.glob(File.join(Dir.tmpdir, "LQD_BASE_#{Process.pid}_*")) }
CHE_DO = { 'đối tượng model mới' => [false, false], 'dùng lại đối tượng model' => [true, false], 'nhiều cửa sổ' => [false, true] }
def che_do(ten) $dung_lai_doi_tuong, $nhieu_cua_so = CHE_DO[ten] end
def moi; $nhieu_cua_so = false; L.ket_phien; Sketchup.moi; Sketchup.that.instance_variable_set(:@mod, false) end
# model của người dùng, và phép kiểm nó còn nguyên
def nguoi(path = 'C:/nha/khach.skp') Sketchup.moi(path); m = Sketchup.that; g = m.entities.add_group; g.name = 'việc của tôi'; g.entities.add_line([0, 0, 0], [9, 0, 0]); $da_dong = []; $nd = [m, L::ChuKy.van_tay(m)] end
def nguyen?(nd = $nd) nd[0].valid? && !($da_dong || []).any? { |x| x.equal?(nd[0]) } && L::ChuKy.van_tay(nd[0]) == nd[1] && nd[0].entities.to_a.all? { |e| e.attribute_dictionaries.nil? } end
# trạng thái chung sau khi một lượt bị đứt hoặc kết thúc
def sach?(dir) k = L::Khoa.giu(dir); L::Khoa.nha(k); !L.dang_chay && Sketchup.quan_sat.empty? && TAM.call.empty? rescue false end
def nhip(n) n.times { UI::Q.shift.call unless UI::Q.empty? } end
def thay(lop, ham, khoi) lop.send(:alias_method, :goc_ham4, ham); lop.send(:define_method, ham, &khoi); yield ensure lop.send(:alias_method, ham, :goc_ham4) end
SC = L.singleton_class

# ===== Chuẩn bị: một lượt nhỏ và một lượt đủ 96 =====
moi; l96 = chup_(A); UI.chay_het
BASE = File.join(l96.thu_muc('BASE-082'), 'BASE-082.skp'); SHA = G.liet_ke(File.join(l96.dir, 'truong_hop')).select { |f| f.end_with?('.skp') }.map { |f| [f, G.sha(File.join(l96.dir, 'truong_hop', f))] }.to_h
base_nguyen = -> { SHA.all? { |f, h| G.sha(File.join(l96.dir, 'truong_hop', f)) == h } }
ok '0 Lượt đủ 96: 96/96 SIG-01, SIG-02 đạt, không sót gì', l96.ho_so.count { |h| h['sig01']['dat'] } == 96 && L::BaoCao.moi_nhat(l96.dir, 'SIG-02')['dat'] && sach?(l96.dir)
sl = File.join(RA, 'saoluu'); Dir.mkdir(sl); L.sao_luu(l96.dir, sl); BS = File.join(sl, l96.id)
kq = ->(ten) { L::BaoCao.moi_nhat(l96.dir, ten) }
ok '0 BAK-01, BAK-02 đạt khi đủ', kq['BAK-01']['dat'] && kq['BAK-02']['dat']
bak3 = -> { moi; L.bak03(l96.dir, BS); UI.chay_het; kq['BAK-03'] }
r = bak3.call; ok '0 BAK-03 đạt khi đủ, đọc 112 SKP', r['dat'] && r['ket_qua'].count { |x| x['dat'] && x['bản gốc'] && x['bản sao lưu'] } == 112 # [1.4.0] mỗi cặp mở cả hai bản

# ===== A =====
mot = lambda { |chi, &b| moi; b.call if b; l = chup_(A, chi: chi); UI.chay_het; l }
sua = lambda do |l, id, ten, &b| f = File.join(l.thu_muc(id), "#{id}_#{ten}"); File.chmod(0o644, f); cu = File.binread(f); b.call(f); [f, cu] end
tra = ->((f, cu)) { File.binwrite(f, cu) }
l = nil
thay(SC, :doc_lai, ->(lu, tt) { x = tt[:file]['skp_truoc']; File.chmod(0o644, x); File.delete(x); goc_ham4(lu, tt) }) { l = mot.call(%w[BASE-082]) }
h = l.ho_so[0]; # [1.4.0] Lỗi bằng chứng là L2: hồ sơ ghi KHÔNG ĐẠT và dừng cả lượt, trước đây ghi LỖI rồi chạy tiếp
ok 'A Thiếu _truoc.skp: KHÔNG ĐẠT, SIG-01 không đạt', h['trang_thai'] == 'KHÔNG ĐẠT' && !h['sig01']['dat'] && h['sig01']['ly_do'].any? { |x| x.include?('skp_truoc') } && sach?(l.dir)
thay(SC, :doc_lai, ->(lu, tt) { File.delete(tt[:file]['chu_ky_truoc']); goc_ham4(lu, tt) }) { l = mot.call(%w[BASE-082]) }
h = l.ho_so[0]; ok 'A Thiếu _truoc_chu_ky.json: KHÔNG ĐẠT', h['trang_thai'] == 'KHÔNG ĐẠT' && h['loi'].include?('chữ ký') && !h['sig01']['dat']
$ghi_rac = ->(p) { p.end_with?('BASE-082_truoc.skp') }; l = mot.call(%w[BASE-082]); $ghi_rac = nil
h = l.ho_so[0]; ok 'A _truoc.skp không mở được: KHÔNG ĐẠT, không sót file tạm', h['trang_thai'] == 'KHÔNG ĐẠT' && !h['sig01']['dat'] && sach?(l.dir)
thay(SC, :doc_lai, ->(lu, tt) { f = tt[:file]['chu_ky_truoc']; d = G.doc_json(f); d['doi_tuong'][0]['tag'] = 'khac'; File.binwrite(f, JSON.generate(d)); goc_ham4(lu, tt) }) { l = mot.call(%w[BASE-082]) }
h = l.ho_so[0]; ok 'A _truoc.skp mở được nhưng sai chữ ký: SIG-01 không đạt, nêu lý do', !h['sig01']['dat'] && h['sig01']['ly_do'].any? { |x| x =~ /skp_truoc: S6: sai chữ ký/ }
[['sau khi đọc', ->(m) { r0 = goc_ham4(m); m.touch if gach(m.path).include?('_truoc'); r0 }, 'phép đọc làm model']].each do |t, k, chua|
  thay(L::ChuKy.singleton_class, :doc, k) { l = mot.call(%w[BASE-082]) }
  h = l.ho_so[0]; ok "A modified? bật #{t}: SIG-01 không đạt", h['trang_thai'] == 'KHÔNG ĐẠT' && !h['sig01']['dat'] && h['sig01']['ly_do'].any? { |x| x.include?(chua) } && khac_biet_file(l, 'BASE-082', 'skp_truoc').empty?
end
thay(Sketchup::Model, :mo, ->(p) { goc_ham4(p); @mod = true if p.include?('BASE-001_') }) { l = mot.call(%w[BASE-001]) }
h = l.ho_so[0]; ok 'A modified? đã bật ngay khi mở: SIG-01 không đạt', !h['sig01']['dat'] && h['sig01']['ly_do'].any? { |x| x.include?('ngay khi mở') }
thay(SC, :kiem_mo_lai, ->(p, c, i, s, **k) { r0 = goc_ham4(p, c, i, s, **k); File.chmod(0o644, p); File.open(p, 'ab') { |f| f.write('x') }; r0 }) { l = mot.call(%w[BASE-001]) }
ok 'A SKP bị đổi sau khi đọc: BAK-01 báo sai', !L.bak01(l) && L::BaoCao.moi_nhat(l.dir, 'BAK-01')['thieu'].any? { |x| x =~ /BASE-001: bằng chứng SIG-01 của skp không thuộc file/ }
an = lambda do |goc, ten, &b| f = File.join(goc, 'truong_hop', ten); FileUtils.mv(f, f + '.an'); b.call; FileUtils.mv(f + '.an', f) end
an.call(l96.dir, 'BASE-082/BASE-082_truoc.skp') { ok 'A BAK-01 thiếu file trước: không đạt', !L.bak01(l96) && kq['BAK-01']['thieu'].any? { |x| x =~ /BASE-082.*skp_truoc/ } }
hs_sua = lambda do |&b| f = File.join(l96.thu_muc('BASE-082'), 'BASE-082_ho_so.json'); cu = File.binread(f); d = G.doc_json(f); b.call(d); File.binwrite(f, JSON.generate(d)); [f, cu] end
g = hs_sua.call { |d| d['sig01']['mo_lai'].delete('skp_truoc') }; ok 'A BAK-01 thiếu bằng chứng đọc lại _truoc, dù cờ SIG-01 ghi đạt: không đạt', !L.bak01(l96) && kq['BAK-01']['thieu'].size == 1; tra.call(g)
g = hs_sua.call { |d| d['file'].delete('skp_truoc') }; r = bak3.call
# [1.4.0] BAK-03 kiểm đủ file trước, thiếu là không mở file nào
ok 'A BAK-03 hồ sơ mất khóa skp_truoc: không bỏ qua, không đạt', !r['dat'] && r['thieu'] == ['BASE-082: hồ sơ không có skp_truoc'] && r['ket_qua'].empty?; tra.call(g)
an.call(BS, 'BASE-078/BASE-078_truoc.skp') { r = bak3.call }
ok 'A BAK-03 bản sao lưu thiếu _truoc.skp: không đạt, đúng ca', !r['dat'] && r['thieu'] == ['BASE-078: bản sao lưu thiếu BASE-078_truoc.skp']
an.call(l96.dir, 'BASE-005/BASE-005_ho_so.json') { r = bak3.call }; ok 'A BAK-03 mất cả hồ sơ một ca: không đạt', !r['dat'] && r['thieu'] == ['BASE-005: không có hồ sơ']
ok 'A BAK-01 đạt lại khi đủ file, file BASE không đổi', L.bak01(l96) && base_nguyen.call

# ===== B: gọi trực tiếp hai bài h, i =====
vao = lambda { moi; vao_nhip; L::Sig02.new(L.mo_ban_sao(BASE)) }
GAI = { 'mở bản sao' => [SC, :mo_ban_sao, 1], 'mở xong nhưng lỗi trước khi trả về' => [SC, :ghi_so, 1], 'đọc lần đầu' => [L::ChuKy.singleton_class, :doc, 1],
        'gài lỗi' => [SC, :chi_model_tam!, 1], 'lưu SKP tạm' => [Sketchup::Model, :save_copy, 1], 'mở lại, lỗi trước khi trả về' => [SC, :ghi_so, 2], 'đọc chữ ký' => [L::ChuKy.singleton_class, :doc, 2] }
%w[h i].each do |bai|
  GAI.each do |ten, (lop, ham, lan)|
    [ArgumentError, Interrupt].each do |loai|
      s = vao.call; d = 0; cau = bai == 'i' ? 1 : 0; dang = 0; q = nil
      thay(L::Sig02, :mot_bai, ->(*x, &b) { dang += 1; d = 0; goc_ham4(*x, &b) }) do
        lop.send(:alias_method, :goc_ham5, ham)
        lop.send(:define_method, ham) { |*x| raise(loai, 'cố ý') if dang == cau + 1 && (d += 1) == lan; goc_ham5(*x) }
        begin; q = s.qua_dia(BASE); rescue Interrupt, L::LoiLuu => e; q = e; ensure lop.send(:alias_method, ham, :goc_ham5); end
      end
      b = s.ket_qua.find { |x| x['loi_gai'].start_with?("#{bai}.") }; kia = s.ket_qua.find { |x| x['loi_gai'].start_with?(bai == 'h' ? 'i.' : 'h.') }
      dung = loai == Interrupt ? q.is_a?(Interrupt) && q.message == 'cố ý' : (ten == 'lưu SKP tạm' ? q.is_a?(L::LoiLuu) : q.is_a?(Array) && kia['dat'])
      ok "B#{bai} #{loai} khi #{ten}: không đạt, giữ lỗi gốc, dọn sạch thật", dung && b && !b['dat'] && b['da_don_sach'] && b['loi'].include?(loai == Interrupt ? 'ngắt' : 'cố ý') && Sketchup.dang_mo.reject(&:empty?).empty? && L.don_tam.empty? && TAM.call.empty? && base_nguyen.call
    end
  end
end
# người dùng chuyển model khi model tạm còn mở
[['dùng lại đối tượng model', false], ['đối tượng model mới', false], ['nhiều cửa sổ', true]].each do |cd, con_mo|
  s = vao.call; che_do(cd); L.nhan_model(Sketchup.active_model); nd = nil
  e = begin
    thay(SC, :luu_ban_sao, ->(m, f) { r0 = goc_ham4(m, f); nd = nil; Object.send(:nguoi); r0 }) { s.qua_dia(BASE) }
  rescue L::LoiSoHuu => x then x end
  b = s.ket_qua.last; con = TAM.call.flat_map { |d| Dir.glob("#{d}/*") }
  dung = e.is_a?(L::LoiSoHuu) && !b['dat'] && b['khong_dong_model'] && nguyen?
  dung &&= con_mo ? (!b['da_don_sach'] && b['model_tam_con_mo'].size == 1 && b['chua_xoa_duoc'] == b['model_tam_con_mo'] && con == b['model_tam_con_mo']) : (b['da_don_sach'] && con.empty?)
  ok "B Chuyển model giữa bài h (#{cd}): #{con_mo ? 'model tạm còn mở thì nêu tên, không xóa, không báo sạch' : 'model tạm đã bị thay, dọn sạch'}", dung && base_nguyen.call
  $nhieu_cua_so = false; $dung_lai_doi_tuong = false; Sketchup.instance_variable_get(:@mo).each { |m| m.huy unless m.equal?(Sketchup.that) }; L.don_tam; L.ket_phien
end
s = vao.call; $cam_xoa = ->(f) { f.include?('sig02_') && !f.include?('/tam_') }; q = s.qua_dia(BASE); $cam_xoa = nil
ok 'B Windows từ chối xóa file: không đạt, không báo sạch, nêu tên', q.all? { |x| !x['dat'] && !x['da_don_sach'] && x['chua_xoa_duoc'].size == 1 } && !L.don_tam.nil?
s = vao.call; $loi_khi_dong = nil; t = 0
thay(SC, :luu_ban_sao, ->(m, f) { r0 = goc_ham4(m, f); $loi_khi_dong = IOError.new('SketchUp không đóng được'); r0 }) { q = begin; s.qua_dia(BASE); rescue StandardError => e; e; end }
b = s.ket_qua[0]; $loi_khi_dong = nil
ok 'B Không đóng được model tạm: file đang mở không bị xóa, không báo sạch, lỗi gốc còn', !b['dat'] && !b['da_don_sach'] && b['model_tam_con_mo'].size == 1 && File.exist?(b['model_tam_con_mo'][0]) && b['loi'].include?('không đóng được')
L.sang(:dut); L.dong_model if L.cua_minh?; L.don_tam; L.ket_phien
s = vao.call; f = L.xoa_tam([BASE]); ok 'B xoa_tam từ chối file ngoài thư mục tạm', f == [BASE] && File.exist?(BASE); L.dong_model; L.don_tam

# ===== C: qua hàng đợi =====
CHI = %w[BASE-001 BASE-002]
CHE_DO.each_key do |cd|
  { 'mở model khác' => 'C:/nha/khach.skp', 'mở model chưa lưu' => '' }.each do |t, p|
    dem = 0; dat = 0
    (0..4).each do |n|
      moi; che_do(cd); $hop.clear; l = chup_(A, chi: CHI); nhip(n); next UI.chay_het if UI::Q.empty?
      cu = Sketchup.that; nguoi(p); UI.chay_het; dem += 1
      con = !cu.path.empty? # 1.3.1: luôn phải là false
      xong = nguyen? && $hop.last.include?(n == 4 ? 'Xong.' : 'CHƯA hoàn thành') && !L.dang_chay && Sketchup.quan_sat.empty? && (k = L::Khoa.giu(l.dir); L::Khoa.nha(k); true)
      dat += 1 if xong && (con ? !TAM.call.empty? && $hop.last.include?('Model tạm còn mở') : TAM.call.empty?)
      $nhieu_cua_so = false; (Sketchup.instance_variable_get(:@mo) || []).each { |m| m.huy unless m.equal?(Sketchup.that) }; L.don_tam
    end
    ok "C Người dùng #{t} ở từng nhịp, #{cd}: #{dat}/#{dem} dừng đúng, model còn nguyên", dat == dem && dem == 5
  end
end
$dung_lai_doi_tuong = false
# mở lại model cùng đường dẫn, cùng nội dung: bắt bằng từng dấu hiệu riêng
CHE_DO.keys.first(2).product([true, false]).each do |cd, nghe|
  moi; che_do(cd); vao_nhip; L.mo_ban_sao(BASE); L.dong_cua_so_su_kien; p = gach(Sketchup.that.path)
  Sketchup.quan_sat.clear unless nghe
  truoc = L::ChuKy.van_tay(Sketchup.that); Sketchup.open_file(p); m = Sketchup.that; $da_dong = []
  giong = L::ChuKy.van_tay(m) == truoc
  e = begin; L.dong_model; nil; rescue L::LoiSoHuu => x; x.message; end
  ok "C Mở lại đúng file tạm, cùng nội dung (#{cd}, #{nghe ? 'có' : 'không có'} sự kiện): không nhận lại, không đóng", giong && e && $da_dong.empty? && m.valid? && e.include?('đã được mở lại')
  L.ket_phien; Sketchup.moi; L.don_tam
end
$dung_lai_doi_tuong = false
SUA = { 'dời đỉnh trong group' => ->(m) { g = m.entities.grep(Sketchup::Group)[0].entities.grep(Sketchup::Group)[0]; v = g.entities.grep(Sketchup::Edge)[0].start; g.entities.transform_by_vectors([v], [Geom::Vector3d.new(1, 0, 0)]) },
        'xóa đối tượng trong group' => ->(m) { g = m.entities.grep(Sketchup::Group)[0]; g.entities.erase_entities(g.entities.grep(Sketchup::Group).last) },
        'đổi tag trong group' => ->(m) { m.entities.grep(Sketchup::Group)[0].entities.grep(Sketchup::Group)[1].layer = m.layers.add('khac') },
        'ghi thuộc tính trong group' => ->(m) { m.entities.grep(Sketchup::Group)[0].entities.grep(Sketchup::Group)[1].set_attribute('x', 'y', 1) },
        'thêm đối tượng ngoài cùng' => ->(m) { m.entities.add_group }, 'xóa đối tượng ngoài cùng' => ->(m) { m.entities.erase_entities(m.entities.grep(Sketchup::Group)[0]) },
        'đang mở group để sửa' => ->(_) { $dang_sua_group = true } }
SUA.each do |t, k|
  moi; $hop.clear; l = chup_(A, chi: CHI); m = vt = nil; thay(SC, :dong_model, -> { unless m then m = Sketchup.that; $da_dong = []; k.call(m); vt = L::ChuKy.van_tay(m) end; goc_ham4() }) { UI.chay_het }
  # [1.4.0] Model làm việc nay có tệp nháp. Để nguyên model thì tệp nháp cũng phải còn, và phải được nêu tên
  con = TAM.call.flat_map { |d| Dir.glob("#{d}/*") }; nhap = con.size == 2 && con.all? { |f| f.include?('/nhap_') } && $hop.last.include?("Model tạm còn mở: #{con.find { |f| f.end_with?('.skp') }}")
  ok "C Người dùng #{t}: dừng, không đóng, giữ nguyên phần đã sửa", m.valid? && $da_dong.empty? && L::ChuKy.van_tay(m) == vt && $hop.last.include?('CHƯA hoàn thành') && l.ho_so.empty? && nhap && !L.dang_chay && Sketchup.quan_sat.empty?
  m.huy; L.don_tam
  $dang_sua_group = false
end
# Interrupt trong hàng đợi
[1, 2, 3, 4].each do |n|
  moi; $hop.clear; l = chup_(A, chi: CHI); ham = %i[nhan_tu_trong! dung_ca doc_lai ghi_ho_so][n - 1]
  e = thay(SC, ham, ->(*_) { raise Interrupt, 'Ctrl+C' }) { begin; UI.chay_het; nil; rescue Interrupt => x; x; end }
  nk = File.read(File.join(l.dir, 'nhat_ky.log')); UI::Q.clear
  ok "C Interrupt ở việc #{ham}: ném tiếp, nhả khóa, bỏ @dang_chay, không báo xong", e && e.message == 'Ctrl+C' && sach?(l.dir) && $hop.empty? && nk.include?('LƯỢT BỊ ĐỨT. Interrupt') && Dir.glob("#{l.dir}/BAO_CAO*").empty?
end
moi; $hop.clear; l = chup_(A, chi: %w[BASE-082])
e = thay(Sketchup::Entity, :set_attribute, ->(t, k, v) { raise Interrupt, 'Ctrl+C' if t == 'LQD_BASE_THU'; goc_ham4(t, k, v) }) { begin; UI.chay_het; nil; rescue Interrupt => x; x; end }
s2 = L::BaoCao.moi_nhat(l.dir, 'SIG-02'); f = File.join(l.thu_muc('BASE-082'), 'BASE-082.skp'); UI::Q.clear
ok 'C Interrupt từ SIG-02h qua chay_sig02 lên chay_hang: ghi không đạt, dọn sạch, nhả hết', e && sach?(l.dir) && $hop.empty? && s2 && !s2['dat'] && s2['loi'].include?('Interrupt') && s2['ket_qua'].last['da_don_sach'] && s2['file_base_khong_doi'] && G.sha(f) == l.ho_so[0]['file']['skp']['sha256']
moi; L.tiep_tuc(l.dir); nhip(2); L.dung; UI.chay_het; ok 'C Chạy tiếp được sau Interrupt', $hop.last.include?('Đã dừng theo yêu cầu') && sach?(l.dir)
moi; l = chup_(A, chi: %w[BASE-082]); thay(SC, :luu_ban_sao, ->(m, p) { r0 = goc_ham4(m, p); Object.send(:nguoi) if p.include?('sig02_'); r0 }) { UI.chay_het }
s2 = L::BaoCao.moi_nhat(l.dir, 'SIG-02'); ok 'C Người dùng chuyển model lúc SIG-02h chạy trong hàng đợi: dừng, model còn nguyên, SIG-02 không đạt', nguyen? && !s2['dat'] && $hop.last.include?('CHƯA hoàn thành') && sach?(l.dir)
moi; e = thay(SC, :bak03_mot_cap, ->(*x) { raise Interrupt if x[2][:id] == 'BASE-003'; goc_ham4(*x) }) { L.bak03(l96.dir, BS); begin; UI.chay_het; nil; rescue Interrupt => x; x; end }; UI::Q.clear
ok 'C Interrupt giữa BAK-03: ghi KHÔNG ĐẠT, không giữ kết quả đạt cũ', e && !kq['BAK-03']['dat'] && kq['BAK-03']['tom_tat'].include?('2/112') && sach?(l96.dir)
moi; n = 0; e = thay(UI.singleton_class, :start_timer, ->(*_) { raise IOError, 'timer' }) { begin; chup_(A, chi: CHI); rescue IOError => x; x; end }; ok 'C Không tạo được timer: nhả khóa, bỏ @dang_chay', e && !L.dang_chay && Sketchup.quan_sat.empty? && TAM.call.empty?
moi; l = chup_(A, chi: CHI); $cam_xoa = ->(f) { f.include?('/tam_') }; $hop.clear; nhip(1); nguoi; # [1.4.0] còn tệp tạm sau một ca là dừng ngay, nên thông báo có từ nhịp này
 UI.chay_het; $cam_xoa = nil
ok 'C Hàng đợi đứt mà không xóa được file tạm: nói rõ, không báo sạch', $hop.last.include?('Còn file tạm') && nguyen?; L.don_tam
ok 'Cuối: 112 SKP BASE của lượt 96 không đổi', base_nguyen.call
ok 'Cuối: hàm giao diện gốc đã trả lại', !L::GiaoDien::KHOA.locked?
puts "TỔNG: #{$tong}"
