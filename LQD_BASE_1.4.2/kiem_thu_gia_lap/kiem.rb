# encoding: UTF-8
require_relative 'gia_lap'
P0, RA, CC = ARGV
PL = File.join(RA, 'plugins'); FileUtils.rm_rf(RA); FileUtils.mkdir_p(PL)
FileUtils.cp_r(Dir[File.join(P0, '{LQD_Stair.rb,LQD_Stair}')], PL)
$thu_muc_plugins = PL
File.write(File.join(PL, 'plugin_khac.rb'), 'module Khac; end')
load File.join(PL, 'LQD_Stair.rb'); require File.join(PL, 'LQD_Stair', 'main.rb')
load File.join(CC, 'chay.rb'); require_relative 'chung'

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
$hop = []; module UI; def self.messagebox(t, *) $hop << t; 1 end; end
def ok(t, d) puts "#{d ? 'ĐẠT ' : 'HỎNG'} #{t}"; end
goc_cc = Ghi = LqdBase::Ghi
sha_tat = ->(d) { Ghi.liet_ke(d).map { |f| [f, Ghi.sha(File.join(d, f))] }.to_h }
cc0, pl0 = sha_tat[CC], sha_tat[PL]
Dir.mkdir(a = File.join(RA, 'a')); Dir.mkdir(sl = File.join(RA, 'saoluu'))
# môi trường
f = File.join(PL, 'LQD_Stair/frame.rb'); old = File.binread(f); File.binwrite(f, old + "\n#")
Sketchup.moi; $hop.clear; chup_(a); ok 'Plugin bị sửa một file: từ chối, không tạo gì', $hop[0].include?('frame.rb') && so_luot(a).zero?
File.binwrite(f, old)
File.write(la = File.join(PL, 'LQD_Stair/x.rb'), ''); $hop.clear; chup_(a); ok 'Có file lạ trong plugin: từ chối', $hop[0].include?('x.rb') && so_luot(a).zero?; File.delete(la)
Sketchup.active_model.touch; $hop.clear; chup_(a); ok 'Model đang mở đã sửa: từ chối', so_luot(a).zero?
class << Sketchup; alias v0 version; def version; '24.0.1' end end
Sketchup.moi; chup_(a); ok 'Sai phiên bản SketchUp: từ chối', so_luot(a).zero?
class << Sketchup; alias version v0 end
# vấn đề 6: hai cấp thư mục, hàm bị sửa trong bộ nhớ
tu_choi = ->(ten, chua) { $hop.clear; chup_(a); ok ten, $hop[0].to_s.include?(chua) && so_luot(a).zero? }
Sketchup.moi
{ 'LQD_Stair (1).rb' => '', 'lqd-stair-fix.rbe' => '', 'va_loi.rb' => 'module LQD_Stair; end' }.each { |f2, nd| x = File.join(PL, f2); File.write(x, nd); tu_choi["File lạ ở thư mục Plugins (#{f2}): từ chối", f2]; File.delete(x) }
ngoai = File.join(RA, 'plugins2'); FileUtils.mkdir_p(File.join(ngoai, 'Plugins')); File.write(File.join(ngoai, 'Plugins', 'LQD_Stair.rb'), ''); $LOAD_PATH << File.join(ngoai, 'Plugins')
tu_choi['Bản cài thứ hai ở thư mục Plugins khác: từ chối', 'plugins2']; $LOAD_PATH.pop
eval("module LQD_Stair; def self.ham_la; end; end", TOPLEVEL_BINDING, '/x/plugin_ma_hoa.rbe'); tu_choi['Plugin khác chèn hàm vào LQD_Stair trong bộ nhớ: từ chối', 'plugin_ma_hoa']; LQD_Stair.singleton_class.send(:remove_method, :ham_la)
$thu_muc_plugins = '/khac'; tu_choi['Plugin không nằm trong thư mục Plugins: từ chối', 'không thuộc']; $thu_muc_plugins = PL
# vấn đề 1: save_copy hỏng
$save_copy_hong = ->(_) { true }; do_lai_moi_truong; tu_choi['save_copy hỏng ngay từ đầu: từ chối, không chuyển sang save', 'save_copy']
$save_copy_hong = ->(p) { p.include?('BASE-003') }; Sketchup.moi; $hop.clear; lh = chup_(a); UI.chay_het; $save_copy_hong = nil
ok 'save_copy hỏng ở ca 3: dừng cả lượt, model đang mở không gắn file BASE', $hop.last.include?('Dừng vì lỗi') && lh.ho_so.map { |h| h['id'] } == %w[BASE-001 BASE-002] && !gach(Sketchup.active_model.path).include?('BASE-') && !File.exist?(File.join(lh.thu_muc('BASE-004'), ''))
Sketchup.moi; FileUtils.chmod_R(0o755, lh.dir); FileUtils.rm_rf(lh.dir)
# vấn đề 2: hộp thoại
g = LqdBase::GiaoDien; tv = RA; nk = []
goc3 = [UI.method(:messagebox), UI.method(:inputbox), Sketchup.method(:read_default)].map(&:source_location)
nay3 = -> { [UI.method(:messagebox), UI.method(:inputbox), Sketchup.method(:read_default)].map(&:source_location) }
$hop.clear; g.chay(tv, nk) { UI.messagebox('của plugin khác') }; ok 'Plugin khác gọi hộp thoại khi đang chụp: tới hàm gốc', $hop == ['của plugin khác'] && nk[0][0] == 'PLUGIN KHÁC'
gt = nil; g.chay(tv, nk) { gt = Sketchup.read_default('LQD_Stair', 'library_dir', 'cũ') }; ok 'Plugin khác đọc cấu hình: nhận giá trị thật', gt == 'cũ'
r = begin; g.chay(tv, nk) { g.chay(tv, nk) {} }; 'không chặn'; rescue g::LoiGiaoDien => e; e.message; end; ok 'Chạy chồng: bị chặn, hàm gốc đã trả lại', r.include?('không chạy chồng') && nay3[] == goc3
n = 0; g.singleton_class.send(:alias_method, :dat0, :dat); g.define_singleton_method(:dat) { |*x| (n += 1) == 2 ? raise('lỗi giữa chừng') : dat0(*x) }
begin; g.chay(tv, nk) {}; rescue RuntimeError; end; g.singleton_class.send(:alias_method, :dat, :dat0); ok 'Lỗi khi đang thay hàm thứ hai: trả lại đủ, nhả khóa', nay3[] == goc3 && !g::KHOA.locked?
begin; g.chay(tv, nk) { raise Interrupt }; rescue Interrupt; end; ok 'Ngắt đột ngột giữa ca: trả lại đủ, nhả khóa', nay3[] == goc3 && !g::KHOA.locked?
kh = LqdBase::Khoa.giu(a); r = begin; LqdBase::Khoa.giu(a); 'không chặn'; rescue RuntimeError => e; e.message; end; LqdBase::Khoa.nha(kh); ok 'Hai cửa sổ xử lý cùng một lượt: bị chặn', r.include?('cửa sổ SketchUp khác')
Dir.children(a).each { |x| FileUtils.rm_rf(File.join(a, x)) }
# dừng giữa chừng, lỗi giữa chừng, chạy tiếp
Sketchup.moi; l = chup_(a)
6.times { UI::Q.shift.call }; LqdBase.dung; UI.chay_het
n = l.ho_so.size; $hop.clear; ok "Dừng giữa chừng: còn #{n} ca đã xong", n.between?(1, 20)
giu = l.ho_so.map { |h| [h['id'], sha_tat[l.thu_muc(h['id'])]] }.to_h
LqdBase::ThucHien.class_eval { alias tu_do0 tu_do; def tu_do; raise 'lỗi cố ý' end }
Sketchup.moi; LqdBase.tiep_tuc(l.dir); UI.chay_het
loi = l.ho_so.select { |h| h['trang_thai'] == 'LỖI' }.map { |h| h['id'] }
ok "Ca lỗi được ghi, các ca khác vẫn chạy (#{loi.join(', ')})", loi.size == 2 && l.ho_so.size == 96
LqdBase::ThucHien.class_eval { alias tu_do tu_do0 }
Sketchup.moi; LqdBase.tiep_tuc(l.dir); UI.chay_het
ok 'Chạy tiếp đủ 96, ca lỗi cũ được giữ lại', l.ho_so.all? { |h| h['trang_thai'] == 'ĐÃ CHỤP' } && l.ho_so.size == 96 && loi.all? { |i| File.directory?("#{l.thu_muc(i)}.loi_1") }
ok 'Chạy tiếp không đụng ca đã xong', giu.all? { |i, h| sha_tat[l.thu_muc(i)] == h }
sum = File.join(l.dir, 'SHA256SUMS_03.txt'); ok 'sha256sum -c của lượt chụp', system("cd '#{l.dir}' && sha256sum -c --quiet '#{sum}'")
# sao lưu
LqdBase.sao_luu(l.dir, sl); ok 'BAK-01, BAK-02 đạt', $hop.last =~ /BAK-01: ĐẠT\nBAK-02: ĐẠT/
$hop.clear; LqdBase.sao_luu(l.dir, sl); ok 'Sao lưu lần hai cùng chỗ: không ghi đè', $hop[0].include?('Không ghi đè')
b = File.join(sl, l.id); truoc = sha_tat[File.join(l.dir, 'truong_hop')]
Sketchup.moi; LqdBase.bak03(l.dir, b); UI.chay_het; ok 'BAK-03 đạt', $hop.last == 'BAK-03: ĐẠT'
ok 'File BASE không đổi sau BAK-03', truoc == sha_tat[File.join(l.dir, 'truong_hop')]
t = LqdBase::BaoCao.tong(l); ok 'Mọi mục cổng đạt trong giả lập, riêng Môi trường thật thì không', t[:cong].reject { |x| x[1] }.map { |x| x[0] } == ['Môi trường SketchUp 2022 thật trên Windows']; ok 'Báo cáo giả lập không in ĐẠT ở cổng', LqdBase::BaoCao.md(l, t).lines.select { |x| x.start_with?('| BAK', '| SIG', '| BASE đủ') }.none? { |x| x.include?('| ĐẠT') }
s = File.join(b, 'truong_hop/BASE-010/BASE-010.skp'); File.chmod(0o644, s); vao_tay; m = LqdBase.mo_ban_sao(s); m.entities.grep(Sketchup::Group)[0].entities.erase_entities(m.entities.grep(Sketchup::Group)[0].entities.grep(Sketchup::Group).last); m.save_copy(s)
# [1.4.0] BAK-03 kiểm SHA256 của mọi file trước khi mở file nào, nên bắt được ngay ở vòng kiểm file
Sketchup.moi; LqdBase.bak03(l.dir, b); UI.chay_het; k = LqdBase::BaoCao.moi_nhat(l.dir, 'BAK-03'); ok 'BAK-03 bắt được model sao lưu bị sửa', $hop.last.start_with?('BAK-03: KHÔNG ĐẠT') && !k['dat'] && k['thieu'] == ['BASE-010: bản sao lưu sai SHA256 ở BASE-010.skp']
FileUtils.mv(File.join(l.dir, 'truong_hop/BASE-020/BASE-020_iso.png'), RA); ok 'BAK-01 bắt được ảnh bị thiếu', !LqdBase.bak01(l); FileUtils.mv(File.join(RA, 'BASE-020_iso.png'), File.join(l.dir, 'truong_hop/BASE-020/'))
# lượt hai, đối chiếu
LqdBase.don_tam; Sketchup.moi; l2 = chup_(a); UI.chay_het; ok 'Chụp đủ 96 xong: không sót thư mục hay file tạm', Dir.glob(File.join(Dir.tmpdir, "LQD_BASE_#{Process.pid}_*")).empty?
d = LqdBase.doi_chieu(l.dir, l2.dir); ok 'Chạy lại lượt hai: 96/96 trùng, thư mục riêng', Ghi.doc_json(File.join(d, 'doi_chieu.json'))['ket_qua'].all? { |r| r['dat'] } && l.dir != l2.dir
cf = File.join(l2.thu_muc('BASE-025'), 'BASE-025_chu_ky.json'); c = Ghi.doc_json(cf); c['doi_tuong'][0]['thuoc_tinh']['LQD_Stair']['steel'] = 'x'; File.binwrite(cf, JSON.generate(c))
r = Ghi.doc_json(File.join(LqdBase.doi_chieu(l.dir, l2.dir), 'doi_chieu.json'))['ket_qua'].reject { |x| x['dat'] }; ok 'Khác biệt không khai báo: NGOÀI Ý MUỐN', r.map { |x| x['id'] } == ['BASE-025']
File.write(ph = File.join(RA, 'p.json'), JSON.generate([{ truong_hop: 'BASE-025', cho: 'LQD_Stair', loai: 'Thuộc tính', khoa: 'LQD_Stair.steel', b: 'x' }]))
r = Ghi.doc_json(File.join(LqdBase.doi_chieu(l.dir, l2.dir, ph), 'doi_chieu.json'))['ket_qua']; ok 'Khác biệt đã khai báo: CHỦ ĐÍCH', r.all? { |x| x['dat'] } && r.flat_map { |x| x['khac_biet'] }.size == 1
begin; Ghi.moi(sum, 'x'); ok 'Ghi đè bị chặn', false; rescue Errno::EEXIST; ok 'Ghi đè bị chặn', true; end
# SketchUp bỏ qua phép dời nhỏ hơn dung sai
$bo_qua_nho = true; vao_tay; m = LqdBase.mo_ban_sao(File.join(l.thu_muc('BASE-082'), 'BASE-082.skp')); q = LqdBase::Sig02.new(m).chay; ok 'SIG-02a: SketchUp bỏ qua 0,02 mm thì ghi chưa đủ bằng chứng, không ghi đạt', !q[0]['dat'] && q[0]['ghi_chu'].to_s.include?('CHƯA ĐỦ') && q[1]['dat']
vao_tay; m = LqdBase.mo_ban_sao(File.join(l.thu_muc('BASE-082'), 'BASE-082.skp')); q = LqdBase::Sig02.new(m).qua_dia(File.join(l.thu_muc('BASE-082'), 'BASE-082.skp')); ok 'SIG-02i: SketchUp không giữ 0,02 mm khi lưu thì chưa đủ bằng chứng', q[0]['dat'] && !q[1]['dat'] && q[1]['ghi_chu'].to_s.include?('CHƯA ĐỦ')
$bo_qua_nho = false
s2 = LqdBase::BaoCao.moi_nhat(l.dir, 'SIG-02'); ok 'SIG-02 đủ 9 bài, file BASE không đổi', s2['dat'] && s2['file_base_khong_doi'] && s2['ket_qua'].count { |x| !x['tham_khao'] } == 9
ok 'Bộ công cụ và RBZ gốc không đổi', cc0 == sha_tat[CC]; ok 'File plugin không đổi', pl0 == sha_tat[PL]
ok 'Hộp thoại thật của plugin được trả lại sau khi chạy', UI.method(:messagebox).owner == UI.singleton_class && (UI.messagebox('tra lai'); $hop.last == 'tra lai')
LqdBase.don_tam
puts l2.dir
