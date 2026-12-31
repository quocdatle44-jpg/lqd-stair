# encoding: UTF-8
# Ba điểm A, B, C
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
$dung_lai_doi_tuong = false # [1.4.0] bài này nhận ra model người dùng bằng equal? của đối tượng Ruby
$hop = []; module UI; def self.messagebox(t, *) $hop << t; 1 end; end
L = LqdBase
def ok(t, d) puts "#{d ? 'ĐẠT ' : 'HỎNG'} #{t}"; end
Dir.mkdir(a = File.join(RA, 'a'))
tam = -> { Dir.glob(File.join(Dir.tmpdir, "LQD_BASE_#{Process.pid}_*")).flat_map { |d| Dir.glob("#{d}/*") } }
nguoi = lambda { |ten| m = Sketchup.moi(ten); g = m.entities.add_group; g.name = "việc của tôi"; $da_dong = []; m }
con = ->(m) { Sketchup.active_model.equal?(m) && !$da_dong.any? { |x| x.equal?(m) } && m.entities.to_a.size == 1 && m.entities.to_a[0].attribute_dictionaries.nil? }
nhip = ->(n) { n.times { UI::Q.shift.call unless UI::Q.empty? } }
# ---- A ----
$ghi_rac = ->(p) { p.end_with?('BASE-078_truoc.skp') }; Sketchup.moi; l = chup_(a, chi: %w[BASE-001 BASE-078 BASE-082 BASE-085]); UI.chay_het; $ghi_rac = nil
h = l.ho_so.map { |x| [x['id'], x] }.to_h
# [1.4.0] Không mở lại được SKP là lỗi API (L4): dừng cả lượt, không chạy ca sau (thiết kế 6.2)
ok 'A1 _truoc.skp hỏng: đúng ca đó KHÔNG ĐẠT, ca trước vẫn đạt, dừng cả lượt', h.keys == %w[BASE-001 BASE-078] && h['BASE-001']['sig01']['dat'] && h['BASE-078']['trang_thai'] == 'KHÔNG ĐẠT' && h['BASE-078']['loai_loi'] == 'L4' && h['BASE-078']['loi'].include?('BASE-078_truoc.skp') && !h['BASE-078']['sig01']['dat'] && dut_moi_nhat(l)['luot'] == 'CHƯA HOÀN THÀNH'
Sketchup.moi; l = chup_(a, chi: %w[BASE-001 BASE-078 BASE-082 BASE-085]); UI.chay_het; h = l.ho_so.map { |x| [x['id'], x] }.to_h
ok 'A2 Ca có _truoc: mở lại và so cả hai SKP', h['BASE-082']['sig01']['mo_lai'].keys.sort == %w[skp skp_truoc] && h['BASE-001']['sig01']['mo_lai'].keys == %w[skp]
$ghi_rac = ->(p) { p.end_with?('BASE-001.skp') }; Sketchup.moi; l1 = chup_(a, chi: %w[BASE-001]); UI.chay_het; $ghi_rac = nil; ok 'A3 File .skp chính hỏng: KHÔNG ĐẠT', l1.ho_so[0]['trang_thai'] == 'KHÔNG ĐẠT'
sai = lambda { |p| p.end_with?('BASE-082_truoc.skp') }
Sketchup::Model.class_eval { alias sc save_copy; define_method(:save_copy) { |p| if sai[p] then x = entities.to_a.last; entities.to_a.grep(Sketchup::Group)[0].name = 'khac'; r = sc(p); entities.to_a.grep(Sketchup::Group)[0].name = 'LQD_Stair'; r else sc(p) end } }
Sketchup.moi; l2 = chup_(a, chi: %w[BASE-082]); UI.chay_het; k = l2.ho_so[0]; ok 'A4 _truoc.skp mở được nhưng khác nội dung: SIG-01 không đạt', !k['sig01']['dat'] && khac_biet_file(l2, 'BASE-082', 'skp_truoc').any?
Sketchup::Model.class_eval { alias save_copy sc }
$ghi_rac = ->(p) { p.include?('thu_p.skp') }; do_lai_moi_truong; Sketchup.moi; n = so_luot(a); $hop.clear; chup_(a); ok 'A5 Bản sao thử không mở lại được: từ chối chụp', so_luot(a) == n && $hop[0].include?('KHÔNG ĐẠT') && $hop[0].include?('Không mở được thu_p.skp'); $ghi_rac = nil
ok 'A6 Danh sách ca có _truoc: 16', L::DanhSach.tat_ca.count { |c| c[:truoc] } == 16
# ---- B: lỗi ở từng bước ----
base = File.join(l.thu_muc('BASE-082'), 'BASE-082.skp'); sha = L::Ghi.sha(base)
chay = lambda { vao_tay; s = L::Sig02.new(L.mo_ban_sao(base)); s }
gai = { 'mở bản sao' => [L.singleton_class, :mo_ban_sao, 1], 'lưu SKP tạm' => [L.singleton_class, :luu_ban_sao, 1], 'mở lại SKP tạm' => [L.singleton_class, :mo_ban_sao, 2],
        'đọc lần đầu' => [L::ChuKy.singleton_class, :doc, 1], 'đọc chữ ký' => [L::ChuKy.singleton_class, :doc, 2], 'ghi thuộc tính' => [Sketchup::Entity, :set_attribute, 1] }
gai.each do |ten, (lop, ham, lan)|
  [StandardError, Interrupt].each do |loai|
    s = chay.call; d = 0
    lop.send(:alias_method, :goc_ham, ham)
    lop.send(:define_method, ham) { |*x| raise(loai, 'cố ý') if (d += 1) == lan; goc_ham(*x) }
    q = begin; s.qua_dia(base); rescue Interrupt; :ngat; ensure lop.send(:alias_method, ham, :goc_ham); end
    h1 = s.ket_qua.find { |x| x['loi_gai'].start_with?('h.') }
    tot = h1 && !h1['dat'] && h1['da_xoa_skp_tam'] && Sketchup.active_model.path.empty? && L::Ghi.sha(base) == sha && tam.call.grep(/sig02_/).empty?
    tot &&= loai == Interrupt ? q == :ngat : (q.size == 2 && q[1]['dat'])
    tot &&= tam.call.empty?
    ok "B #{loai} ở bước #{ten}: dọn ngay, ghi không đạt#{', bài i vẫn chạy' if loai == StandardError}", tot
  end
end
s = chay.call; $cam_xoa = ->(f) { f.include?('sig02_') && !f.include?('tam_') }
q = s.qua_dia(base); $cam_xoa = nil
ok 'B Windows không cho xóa SKP tạm: bài KHÔNG ĐẠT, nêu tên file', q.all? { |x| !x['dat'] && x['chua_xoa_duoc'].size == 1 }; L.don_tam
# ---- C ----
Sketchup.moi; $hop.clear; l3 = chup_(a, chi: %w[BASE-001 BASE-002 BASE-003]); nhip[1]; m = nguoi['C:/nha/khach.skp']; UI.chay_het
ok 'C1 Người dùng mở model khác giữa hai nhịp: dừng, không đóng, không sửa', con[m] && $hop.last.include?('khach.skp') && l3.ho_so.size == 1 && !L.dang_chay
Sketchup.moi; L.tiep_tuc(l3.dir); L.dung; UI.chay_het; ok 'C2 Chạy tiếp được sau khi dừng vì đổi model', $hop.last.include?('Đã dừng theo yêu cầu')
12.times.each { |i| Sketchup.moi; l4 = chup_(a, chi: %w[BASE-078]); nhip[i]; next UI.chay_het if UI::Q.empty? ; m = nguoi['']; UI.chay_het; (@c3 ||= []) << con[m] }
ok "C3 Đổi sang model chưa lưu ở mọi nhịp (#{@c3.size} nhịp): không lần nào bị đóng hay sửa", @c3.all?
Sketchup.moi; chup_(a, chi: %w[BASE-001]); nhip[1]; m = Sketchup.active_model; $da_dong = []; g = m.entities.add_group; UI.chay_het; ok 'C4 Người dùng vẽ thêm vào model đang chụp: dừng, không đóng', Sketchup.active_model.equal?(m) && g.valid?
L.nhan_model(Sketchup.moi); m = nguoi['C:/nha/khach.skp']; r = begin; L::Sig02.new(m); L.chi_model_tam!(m); 1; rescue L::LoiSoHuu; 2; end; ok 'C5 SIG-02 từ chối sửa model người dùng', r == 2 && con[m]
L.nhan_model(m); r = begin; L.chi_model_tam!(m); 1; rescue L::LoiSoHuu; 2; end; ok 'C6 Ngoài thư mục tạm thì từ chối, kể cả khi dấu sở hữu khớp', r == 2
s = chay.call; goc = L.method(:luu_ban_sao); u = nil; L.define_singleton_method(:luu_ban_sao) { |x, y| r = goc.call(x, y); u = nguoi['C:/nha/khach.skp']; r }
r = begin; s.qua_dia(base); 1; rescue L::LoiSoHuu; 2; end; L.define_singleton_method(:luu_ban_sao, goc)
ok 'C7 Model bị đổi giữa bài SIG-02h: dừng, để nguyên model người dùng, vẫn xóa SKP tạm', r == 2 && con[u] && tam.call.grep(/sig02_/).empty? && s.ket_qua.last['khong_dong_model']
L.don_tam; ok 'Không còn file tạm nào', tam.call.empty?
