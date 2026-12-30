# encoding: UTF-8
# Khung chung của các bài N1 đến N14, chép từ phần đầu của kiem5.rb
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

