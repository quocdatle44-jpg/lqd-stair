# encoding: UTF-8
# Bài thử của do_api.rb. TẤT CẢ LÀ GIẢ LẬP, không phải SketchUp thật, không cho biết SketchUp thật chạy ra sao.
# Chỉ kiểm: script làm đúng trình tự, dừng đúng lúc, không đụng model hay file của người khác.
# ruby kiem_thu.rb <thư mục LQD_BASE_1.3.1> <thư mục tạm, SẼ BỊ XÓA> [đường dẫn do_api.rb khác]
CC = File.expand_path(ARGV[0]); RA = File.expand_path(ARGV[1])
require 'stringio'
require File.join(CC, 'kiem_thu_gia_lap', 'gia_lap')
FileUtils.rm_rf(RA); FileUtils.mkdir_p(RA)
LQD_DO_API_THU = true
module LqdDoApi; BASE = CC; NOI_GHI = File.join(RA, 'kq'); end
load(ARGV[2] || File.join(__dir__, 'do_api.rb'))
D = LqdDoApi

# Giả lập theo điều đã thấy trên máy thật: save_copy đòi model đã lưu
module Sketchup
  # Giả lập của BASE không đưa definition của group vào model.definitions, SketchUp thật thì có (ComponentDefinition#group?)
  class Entities
    alias nhom_cu add_group
    def add_group; nhom_cu.tap { |g| @model.definitions.instance_variable_get(:@l) << g.definition } end
  end
  class Model
    LOAD_STATUS_SUCCESS = 0; LOAD_STATUS_SUCCESS_MORE_RECENT = 1 # khớp số đọc được trên SketchUp 22.0.316
    # Theo lần chạy thật 29/12/2026: model mới từ Plan View có temp và GeoReference, không có GSU_ContributorsInfo.
    # LQD_META=1 giả một template khác, mang sẵn cả ba từ điển
    alias khoi_tao initialize
    def initialize
      khoi_tao
      return if ENV['LQD_META']
      Sketchup.dat_san(self); @d.delete('GSU_ContributorsInfo'); @mod = false
    end

    def gsu(h, con = nil) (@d ||= {})['GSU_ContributorsInfo'] = Sketchup::Dict.new('GSU_ContributorsInfo').tap { |x| x.h.merge!(h); x.con = con } end
    alias sao_cu save_copy
    def save_copy(p)
      ($goi ||= []) << [:save_copy, p]
      raise ArgumentError, 'Model must be saved before copying.' if @path.empty?
      return $save_copy_tra unless $save_copy_tra.nil?
      gsu('LastModifiedByKey' => '', 'VersionKey' => 1000) if @mod # đã đo: chỉ khi model đang sửa, vào cả model lẫn file, cờ modified? giữ nguyên
      sao_cu(p).tap { $sau_sao&.call(self, p) }
    end

    def save(p)
      ($goi ||= []) << [:save, p]
      raise $loi_save if $loi_save
      return $save_tra unless $save_tra.nil?
      raise 'giả lập: đã có file' if File.exist?(p)
      @path = p; @mod = false
      $sau_save&.call(self)
      File.binwrite(p.sub(/skp\z/, 'skb'), '') # đã đo: save tạo thêm file .skb 0 byte
      File.binwrite(p, Marshal.dump(self)); true
    end
    alias dong_cu close
    def close(x)
      ($goi ||= []) << [:close, @path, x]
      return dong_cu(x) && nil unless $dong_tre
      # close trả về nil nhưng model mới tới trễ $dong_tre nhịp; trong lúc đó $luc_cho quyết định thấy gì
      $con_tre = $dong_tre; $model_dong = self; nil
    end
  end
  class << self
    alias mo_cu open_file
    def open_file(p, **k)
      ($goi ||= []) << [:open, p, that.path, that.modified?]
      return false if $open_hong
      mo_cu(p, **k); $sau_mo&.call(that); $ma_mo.nil? ? 0 : $ma_mo
    end
    def platform; :platform_win end
    def template; 'C:/x/Temp03b - AEC.skp' end
  end
end
Ext = Struct.new(:name) { def loaded?; true end }
$hop = []; $hoi = []
module UI
  def self.messagebox(t, *) $hop << t; $trong_hop&.call; $ok end
  def self.inputbox(n, *) $hoi << n; $go end
end
TONG = Hash.new(0)
def ok(t, d, them = nil) TONG[d ? 'ĐẠT' : 'HỎNG'] += 1; puts "#{d ? 'ĐẠT ' : 'HỎNG'} #{t}#{" | #{them}" if !d && them}"; exit!(1) if !d && ENV['DUNG_SOM'] && $stdout.flush end
def don
  UI::Q.clear; $goi = []; $hop.clear; $hoi.clear; $ok = 1; $go = ['DONG']; $da_dong = []
  $save_tra = $save_copy_tra = $loi_save = $sau_save = $sau_mo = $open_hong = $trong_hop = $loi_khi_dong = $template = $su_kien = nil
  $dung_lai_moc = $save_copy_hong = $ma_mo = $sau_sao = $dong_tre = $con_tre = $model_dong = $an_model = $khoa_doc = nil; $dung_lai_doi_tuong = false
  Sketchup.moi # nhả file đang mở trước khi xóa, giả lập có khóa file như Windows
  FileUtils.rm_rf(D::NOI_GHI); Dir.mkdir(D::NOI_GHI); File.write("#{D::NOI_GHI}/cua_nguoi_dung.txt", 'x')
  Sketchup.instance_variable_set(:@x, [Ext.new('LQD_Stair')]); Sketchup.instance_variable_set(:@qs, [])
  D.instance_variable_set(:@dang_chay, false); D.instance_variable_set(:@ds_su_kien, nil)
  Sketchup.moi; Sketchup.that
end
# Mỗi nhịp trôi qua, model mới tới gần hơn một nhịp
def troi
  return unless $con_tre
  $con_tre -= 1
  return if $con_tre.positive?
  m = $model_dong; $con_tre = $model_dong = nil; $an_model = false; m.dong_cu(true)
end
module Sketchup; class << self; alias am_cu active_model; def active_model; $an_model && $con_tre ? nil : am_cu end; end; end
def tm; Dir.glob("#{D::NOI_GHI}/do_api_*").first end
def nk; File.read("#{tm}/nhat_ky.jsonl", encoding: 'UTF-8').lines.map { |l| JSON.parse(l) } end
# Chạy từng nhịp; khối nhận số nhịp đã chạy, để chen việc vào giữa hai bước
def chay_het; n = 0; until UI::Q.empty? do troi; UI::Q.shift.call; n += 1; yield n if block_given? end; n end
def tu_te; ($goi.select { |g| %i[save save_copy open].include?(g[0]) }.all? { |g| tm && g[1].start_with?("#{tm}/") }) && $goi.select { |g| g[0] == :close }.all? { |g| tm && g[1].start_with?("#{tm}/") && g[2] == true } && File.read("#{D::NOI_GHI}/cua_nguoi_dung.txt") == 'x' && Sketchup.quan_sat.empty? && !D.dang_chay end
def buoc(n) D.viec[n - 1][0] end
def xong_buoc?(k) D.instance_variable_get(:@xong)&.size == k && D.instance_variable_get(:@pha) == :truoc end
# Từ 021 (API-10), lỗi có nhắc GSU_ContributorsInfo hoặc LastModifiedByKey bị ẩn toàn bộ. Khi đó lý do chi tiết được đối
# chiếu với chính ngoại lệ, còn lỗi được ghi phải đúng y câu cố định
CAU_AN = 'nội dung có nhắc từ điển GSU_ContributorsInfo hoặc khóa của nó nên đã được ẩn, xem mục tu_dien trong nhật ký'
def loi_dung?(l, chu) g = $loi_goc; g && g.message.to_s =~ /GSU_ContributorsInfo|LastModifiedByKey/ ? l == "#{g.class}: #{CAU_AN}" && g.message =~ chu : l =~ chu end
def dung?(ten, chu) x = nk.last; x['loai'] == 'ket_thuc' && x['buoc'].include?(ten) && loi_dung?(x['du_lieu']['loi'].to_s, chu) && $hop.last.include?('DỪNG') && $hop.last.include?('để nguyên') end

# ---- 0. Đồ dùng chung của các nhóm ----
%w[ghi chu_ky trang_thai model_dau so_huu].each { |f| require "#{CC}/ma/#{f}.rb" }
# Từ 019 (API-08), hộp thoại trước khi bắt đầu chỉ có loại ngoại lệ và câu cố định. Lý do chi tiết vì vậy được đối chiếu
# với chính ngoại lệ, còn hộp thoại phải đúng dạng cố định
class << D; alias ket_thuc_cu ket_thuc; def ket_thuc(e) $loi_goc = e; ket_thuc_cu(e) end; end
hop_co_dinh = -> { $hop.last =~ /\ADÒ API không chạy\.\n([\w:]+): (.+)\n\nModel được để nguyên\.\z/ && $1 == $loi_goc.class.name && (D::LY_DO_TRUOC.values + [D::LY_DO_KHAC]).include?($2) }
khong = lambda do |t, chu, &pha|
  m = don; pha.call(m); $loi_goc = nil; D.chay; chay_het
  ok "2 #{t}: không chạy, không tạo gì", tm.nil? && $goi.empty? && m.valid? && Sketchup.that.equal?(m) && ($loi_goc ? $loi_goc.message =~ chu && hop_co_dinh.call : $hop.last =~ chu), "#{$loi_goc&.message} | #{$hop.last}"
end
def con_dung?(b, chu, dong)
  x = nk.last; bc = JSON.parse(File.read("#{tm}/bao_cao.json", encoding: 'UTF-8'))
  dung?(buoc(b), chu) && Sketchup.that.valid? && $goi.count { |g| g[0] == :close } == dong && tu_te && x['du_lieu']['buoc_da_xong'].size == b - 1 &&
    bc['ket_qua'] == 'DUNG' && bc['buoc_cuoi'].include?(buoc(b)) && bc.key?('model_dang_mo') && bc.key?('file_da_tao') && bc['gioi_han'].include?('Không phải 80 lần')
end
loi = ->(t, b, chu, dong = 0, sau = nil, &pha) { don; pha.call; D.chay; chay_het(&sau); ok "3 #{t}: dừng ở #{buoc(b)}, để nguyên model", con_dung?(b, chu, dong), $hop.last }
GSU = 'GSU_ContributorsInfo'
doc_file = ->(f) { Marshal.load(File.binread("#{tm}/#{f}")).instance_variable_get(:@d) || {} }
log = -> { File.read("#{tm}/nhat_ky.jsonl", encoding: 'UTF-8') + File.read("#{tm}/bao_cao.json", encoding: 'UTF-8') + $hop.join }
yen = ->(k) { nk.find { |x| x['buoc'] == buoc(k) && x['loai'] == 'da_yen' }&.fetch('du_lieu') }
DOI_KHANG = { 'chuỗi có dấu chấm phẩy' => 'dauLO1; duoiLO2', 'chuỗi có ngoặc đóng' => 'dauLO1)duoiLO2', 'chuỗi có ngoặc kép và gạch chéo' => "dauLO1\"giuaLO3\\duoiLO2/cuoiLO4", 'chuỗi Unicode' => 'NguyễnLỗ; Đặng)ThịLọt☃cuốiLộ',
              'chuỗi nhiều dòng' => "dauLO1\nduoiLO2\r\ncuoiLO4", 'chuỗi giả dạng câu báo' => 'dauLO1; VersionKey = 1000) duoiLO2; LastModifiedByKey = cuoiLO4', 'mảng' => ['dauLO1; duoiLO2', ['trongLO5)']],
              'Hash' => { 'khoaLO6' => 'dauLO1)duoiLO2', 'x' => { 'y' => 'trongLO5; z' } } }.freeze
manh = ->(v) { (v.is_a?(Hash) ? v.to_a : [v]).flatten.flat_map { |x| x.is_a?(Hash) ? x.to_a.flatten : [x] }.flat_map { |x| x.to_s.split(/[^[:alnum:]]+/) }.select { |x| x.size > 4 && !%w[VersionKey LastModifiedByKey ContributorsInfo].include?(x) } }
dau_ra = -> { $hop.join("\n") + $hoi.join + (tm ? Dir.glob("#{tm}/*.{jsonl,json,txt}").map { |f| File.read(f, encoding: 'UTF-8') }.join("\n") : '') }
# không có mảnh nào, không có độ dài, không có SHA256 của giá trị ở bất kỳ dạng nào
kin = lambda do |v, chu = dau_ra.call|
  dang = [v.to_s, v.inspect, JSON.generate([v])[1..-2]]
  manh.(v).size >= 2 && manh.(v).none? { |x| chu.include?(x) } && dang.none? { |x| chu.include?(Digest::SHA256.hexdigest(x)[0, 8]) } && dang.none? { |x| chu =~ /dài #{x.size}\b/ } && chu !~ /dài \d/
end
bat_man_hinh = lambda do |&viec| # bắt mọi thứ in ra Console
  cu_ra, cu_loi = $stdout, $stderr; $stdout = $stderr = StringIO.new
  viec.call; $stdout.string
ensure
  $stdout, $stderr = cu_ra, cu_loi
end
NGOAI_LE = DOI_KHANG.merge('chuỗi có tên từ điển và tên khóa' => 'GSU_ContributorsInfo; LastModifiedByKey = dauLO1) duoiLO2').freeze
thay = lambda do |doi_tuong, ham, moi, &viec| # thay tạm một hàm, luôn trả lại
  lop = doi_tuong.singleton_class; cu = doi_tuong.method(ham); rieng = doi_tuong.singleton_methods(false).include?(ham)
  lop.send(:define_method, ham, &moi); viec.call
ensure
  rieng ? lop.send(:define_method, ham, cu.unbind) : lop.send(:remove_method, ham)
end
chay_ngay = -> { D.chay; chay_het }
CK = LqdBase::ChuKy.method(:doc); VT = LqdBase::ChuKy.method(:van_tay)
CHUAN = { 'LastModifiedByKey' => '', 'VersionKey' => 1000 }.freeze
T1, T2 = 'tenLO1 mot', 'tenLO2 hai'

# ---- 1. Chạy trọn ----
m0 = don; D.chay; chay_het; l = nk
ok '1 Chạy trọn 17 bước, đúng thứ tự', l.select { |x| x['loai'] == 'xong' }.map { |x| x['buoc'] } == D.viec.map(&:first) && l.last['du_lieu']['ket_qua'] == 'XONG' && $hop.last.include?('xong 17/17'), $hop.last
ok '1 Chỉ đụng file trong thư mục riêng, gỡ quan sát, file có sẵn còn nguyên', tu_te
ok '1 Không bao giờ đóng model chưa có file', $goi.select { |g| g[0] == :close }.size == 4 && $goi.none? { |g| g[0] == :close && g[1].empty? }
ok '1 Không mở đè khi model đang mở còn cờ sửa', $goi.select { |g| g[0] == :open }.size == 4 && $goi.none? { |g| g[0] == :open && g[3] }
ok '1 Mỗi bước có dòng bat_dau ghi TRƯỚC khi làm', D.viec.all? { |t, _| a = l.index { |x| x['buoc'] == t && x['loai'] == 'bat_dau' }; b = l.index { |x| x['buoc'] == t && x['loai'] == 'ngay_sau_khi_goi' }; c = l.index { |x| x['buoc'] == t && x['loai'] == 'xong' }; a && b && c && a < b && b < c }
ok '1 Có số liệu của mọi mục cần đo', %w[cung_doi_tuong_model model_cu_con_valid moc_cu_van_khop moc_cu_con_song trang_thai_doi tu_dien_doi chu_ky_doi].all? { |k| l.select { |x| x['loai'] == 'da_yen' }.all? { |x| x['du_lieu']['so_voi_truoc_buoc'].key?(k) } }
ok '1 Đủ 6 file SKP và SHA256SUMS đúng', Dir.children(tm).grep(/skp\z/).sort == %w[c0.skp c1.skp c2.skp c3.skp p1.skp p2.skp].sort && File.read("#{tm}/SHA256SUMS.txt").lines.all? { |x| s, f = x.chomp.split('  ', 2); Digest::SHA256.file("#{tm}/#{f}").hexdigest == s }, Dir.children(tm).inspect
mo = l.select { |x| x['loai'] == 'da_yen' && x['buoc'].include?('_mo_') }
ok '1 Mỗi lần mở đều so chữ ký với lúc save_copy', mo.size == 4 && mo.all? { |x| x['du_lieu']['so_voi_luc_save_copy'].is_a?(Hash) && x['du_lieu']['so_voi_luc_save_copy']['chu_ky'] == [] }, mo.map { |x| x['buoc'] }.inspect
ok '1 Nhãn ô gõ là "Gõ DONG: KHÔNG LƯU"', $hoi == [['Gõ DONG: KHÔNG LƯU']]
ok '1 Hộp cảnh báo có đủ 7 giá trị GeoReference, nói sẽ lưu file và nhắc Recent files', LqdBase::ModelDau::KHUON['GeoReference'].keys.all? { |k| $hop[0].include?("- #{k}: ") } && $hop[0].include?('LƯU MODEL') && $hop[0].include?('Recent files')
tho = File.read("#{tm}/nhat_ky.jsonl")
ok '1 LastModifiedByKey được che trong nhật ký, vẫn thấy có mặt', !tho.include?('95561946') && tho.include?('đã che')
ok '1 Sự kiện mở và tạo mới được ghi cùng tên bước', l.flat_map { |x| (x['du_lieu'] || {})['su_kien'] || [] rescue [] }.any? { |s| s['ten'] == 'onOpenModel' && s['buoc'] == buoc(9) }

# ---- 2. Không được bắt đầu ----
khong.call('Model có một đường', /không phải model trống/) { |m| m.entities.add_line([0, 0, 0], [1, 0, 0]); m.instance_variable_set(:@mod, false) }
khong.call('Model đã có file', /không phải model trống/) { |m| m.instance_variable_set(:@path, 'D:/ban_ve.skp') }
khong.call('Model có từ điển V-Ray', /VRayInfo/) { |m| m.set_attribute('VRayInfo', 'version', 1); m.instance_variable_set(:@mod, false) }
khong.call('Không đọc được trạng thái', /không phải model trống|Không đọc được/) { |m| m.rendering_options.instance_variable_set(:@loi_duyet, RuntimeError) }
khong.call('Còn extension khác', /1 extension khác/) { |_| Sketchup.extensions << Ext.new('V-Ray') }
khong.call('Bấm Cancel', /Đã hủy/) { |_| $ok = 2 }
[['DON'], [''], ['ĐÓNG'], false, nil].each { |g| khong.call("Gõ #{g.inspect}", /Đã hủy/) { |_| $go = g } }
khong.call('Model bị vẽ thêm khi hộp hỏi đang mở', /đã thay đổi/) { |m| $trong_hop = -> { m.entities.add_line([0, 0, 0], [1, 0, 0]) } }
khong.call('Thiếu thư mục kết quả', /Không có thư mục/) { |_| FileUtils.rm_rf(D::NOI_GHI); $trong_hop = nil }
ver = Sketchup.method(:version); Sketchup.define_singleton_method(:version) { '23.0.1' }; khong.call('SketchUp 2023', /Chỉ chạy trên SketchUp 2022/) { |_| }; Sketchup.define_singleton_method(:version) { '22.0.354' }
giu = D::SHA_BASE; D.send(:remove_const, :SHA_BASE); D.const_set(:SHA_BASE, giu.merge('chu_ky' => '0' * 64)); khong.call('File BASE khác bản đã rà soát', /chu_ky/) { |_| }; D.send(:remove_const, :SHA_BASE); D.const_set(:SHA_BASE, giu)
don; D.chay; so = $hop.size; D.chay; ok '2 Gọi lần hai khi đang chạy: từ chối', $hop.size == so + 1 && $hop.last.include?('Đang chạy') && Dir.glob("#{D::NOI_GHI}/do_api_*").size == 1; chay_het

# ---- 3. API lỗi hoặc trả sai: dừng, không làm bước sau, không đóng ----
loi.call('save báo lỗi', 1, /hỏng đĩa/) { $loi_save = 'hỏng đĩa' }
[false, 0, 'x', nil.to_a].each { |v| loi.call("save trả về #{v.inspect}", 1, /save trả về/) { $save_tra = v } }
loi.call('save trả về true nhưng không có file', 1, /Không thấy p1.skp/) { $save_tra = true }
loi.call('save làm đổi thứ ngoài dự kiến (tên model)', 1, /ten_mo_ta/) { $sau_save = ->(m) { m.instance_variable_set(:@name, 'x') } }
loi.call('save làm đổi đơn vị', 1, /don_vi/) { $sau_save = ->(m) { m.options.first.h['LengthUnit'] = 4 } }
loi.call('Sau save, modified? vẫn là true', 1, /modified\? là true/) { $sau_save = ->(m) { m.touch } }
loi.call('save sinh từ điển lạ', 1, /VRayInfo/) { $sau_save = ->(m) { m.set_attribute('VRayInfo', 'v', 1); m.instance_variable_set(:@mod, false) } }
loi.call('save sinh GSU_ContributorsInfo sai khuôn (thừa khóa)', 1, /thừa 1 khóa/) { $sau_save = ->(m) { (m.instance_variable_get(:@d) || m.instance_variable_set(:@d, {}))['GSU_ContributorsInfo'] = Sketchup::Dict.new('GSU_ContributorsInfo').tap { |x| x.h.merge!('LastModifiedByKey' => 'a', 'VersionKey' => 1, 'La' => 2) } } }
loi.call('save_copy trả về false', 2, /save_copy trả về false/) { $save_copy_tra = false }
loi.call('save_copy làm đổi hình', 2, /hình/) { $sau_sao = ->(m, _) { c = m.modified?; m.entities.add_line([5, 5, 5], [9, 9, 9]); m.instance_variable_set(:@mod, c) } }
loi.call('Thông báo lỗi không phải UTF-8', 1, /Kh\?ng/) { $loi_save = "Kh\xF4ng ghi".dup.force_encoding('BINARY') }
loi.call('NotImplementedError từ save', 1, /NotImplementedError/) { $loi_save = NotImplementedError.new('x') }
loi.call('close báo lỗi', 8, /không đóng được/, 1) { $loi_khi_dong = RuntimeError.new('không đóng được') }

# API-01: mã trạng thái của open_file
[2, 99, -1, true, 'ok', nil.to_a, 0.0, 1.0].each { |v| loi.call("API-01 open_file mở được nhưng trả về #{v.inspect}", 9, /chỉ chấp nhận \[0, 1\]/, 1) { $ma_mo = v } }
loi.call('API-01 open_file trả về false', 9, /open_file trả về false/, 1) { $open_hong = true }
ok '3 API-01 Mã gốc được ghi trong nhật ký', nk.find { |x| x['loai'] == 'loi' }['du_lieu']['tra_ve'] == 'false'
[0, 1].each { |v| don; $ma_mo = v; D.chay; chay_het; ok "3 API-01 open_file trả về đúng mã thành công #{v}: chạy tiếp tới cùng", $hop.last.include?('17/17'), $hop.last }
hs = %i[LOAD_STATUS_SUCCESS LOAD_STATUS_SUCCESS_MORE_RECENT].map { |h| [h, Sketchup::Model.const_get(h)] }
dat = ->(h) { hs.each { |k, _| Sketchup::Model.send(:remove_const, k) if Sketchup::Model.const_defined?(k) }; h.each { |k, v| Sketchup::Model.const_set(k, v) } }
dat.call([]); khong.call('API-01 SketchUp không có hằng số nào', /LOAD_STATUS_SUCCESS/) { |_| }
dat.call([[hs[0][0], nil]]); khong.call('API-01 Hằng số không phải số nguyên', /LOAD_STATUS_SUCCESS/) { |_| }
# API-07: phải đủ cả hai mã, là số nguyên, khác nhau
dat.call([hs[0]]); khong.call('API-07 Thiếu hằng số MORE_RECENT', /đủ hai mã.*LOAD_STATUS_SUCCESS = 0, LOAD_STATUS_SUCCESS_MORE_RECENT = không có/) { |_| }
dat.call([hs[1]]); khong.call('API-07 Thiếu hằng số SUCCESS', /đủ hai mã.*LOAD_STATUS_SUCCESS = không có, LOAD_STATUS_SUCCESS_MORE_RECENT = 1/) { |_| }
# Đối xứng cho cả hai hằng số. Từ chối ngay ở bước điều kiện: chỉ có đúng một hộp báo lý do, chưa hỏi gì, chưa tạo gì, chưa gọi API nào
CHON_THU_MUC = D.method(:chon_thu_muc!).unbind
dung_ngay = lambda do |t, chu|
  m = don; truoc = Dir.children(D::NOI_GHI); so_buoc = 0
  D.singleton_class.send(:define_method, :chon_thu_muc!) { so_buoc += 1; CHON_THU_MUC.bind(self).call } # đếm bước ngay sau dieu_kien!
  $loi_goc = nil; D.chay; hen = UI::Q.size; chay_het
  D.singleton_class.send(:define_method, :chon_thu_muc!, CHON_THU_MUC)
  { 'dừng ở bước điều kiện, trước mọi bước khác' => so_buoc.zero? && $hop.size == 1 && $loi_goc&.message =~ chu && hop_co_dinh.call, 'không hiện hộp xác nhận hay ô gõ' => $hoi.empty? && $hop.none? { |h| h.include?('OK để sang bước gõ') },
    'không tạo thư mục hay file nào' => tm.nil? && Dir.children(D::NOI_GHI) == truoc, 'không gọi API thử nghiệm nào, không hẹn timer' => $goi.empty? && hen.zero? && Sketchup.quan_sat.empty? && m.valid? && Sketchup.that.equal?(m) && !m.modified?
  }.each { |y, d| ok "2 API-07 #{t}: #{y}", d, $hop.inspect[0, 300] }
end
hs.each_with_index do |(h, _), i|
  [nil, true, '1', 1.0].each do |v|
    dat.call(i.zero? ? [[h, v], hs[1]] : [hs[0], [h, v]])
    dung_ngay.call("#{h} là #{v.inspect}, hằng số kia đúng", /đủ hai mã.*#{h} = #{Regexp.escape(v.is_a?(Float) ? '(Float)' : v.inspect)}/)
  end
end
dat.call([hs[0], [hs[1][0], hs[0][1]]]); khong.call('API-07 Hai hằng số trùng giá trị', /đủ hai mã/) { |_| }
dat.call(hs)

# API-02: cỡ và SHA256 là hàng rào
class << Digest::SHA256; alias file_cu file; def file(p) raise Errno::EACCES, p.to_s if $khoa_doc&.call(p.to_s); file_cu(p) end; end
%w[p1.skp c0.skp c1.skp c2.skp c3.skp].zip([1, 2, 4, 6, 7]).each { |f, b| loi.call("API-02 Không đọc được SHA256 của #{f} khi vừa tạo", b, /Không đọc được cỡ hoặc SHA256 của #{f}/) { $khoa_doc = ->(p) { p.end_with?("/#{f}") } } }
don; n = 0; $khoa_doc = ->(p) { p.end_with?('/p1.skp') && (n += 1) <= 3 }; D.chay; chay_het; ok '3 API-02 File chỉ bị khóa trong chốc lát: thử lại rồi chạy tới cùng', $hop.last.include?('17/17'), $hop.last
pha_file = lambda do |t, f, k, chu, &pha|
  don; D.chay; goi = nil; lam = false
  chay_het { (pha.call("#{tm}/#{f}"); goi = $goi.size; lam = true) if !lam && xong_buoc?(k) }
  bc = JSON.parse(File.read("#{tm}/bao_cao.json", encoding: 'UTF-8'))
  ok "3 API-02 #{f} #{t} sau #{buoc(k)}: dừng trước bước sau, không gọi API nào nữa", lam && nk.last['du_lieu']['loi'] =~ chu && $goi.size == goi && bc['file_da_tao'][f]['hien_tai'].to_s =~ chu && Sketchup.that.valid?, $hop.last
end
them = ->(p) { File.open(p, 'ab') { |x| x.write('x') } }
cung_co = ->(p) { d = File.binread(p); d.setbyte(d.size - 1, d.getbyte(d.size - 1) ^ 1); File.binwrite(p, d) }
[['p1.skp', 3], ['c1.skp', 4], ['c2.skp', 6], ['c1.skp', 8], ['c2.skp', 9], ['c2.skp', 11], ['c3.skp', 12], ['p2.skp', 16]].each do |f, k|
  pha_file.call('bị thêm byte', f, k, /đã bị thay đổi/, &them)
  pha_file.call('bị đổi nội dung nhưng cùng cỡ', f, k, /đã bị thay đổi/, &cung_co)
  $khong_khoa_file = true; pha_file.call('bị xóa', f, k, /Mất file/) { |p| File.delete(p) }; $khong_khoa_file = false
end
don; cp = FileUtils.method(:cp); FileUtils.define_singleton_method(:cp) { |a, b, **k| cp.call(a, b, **k); File.open(b, 'ab') { |x| x.write('x') } if b.to_s.end_with?('c3.skp') }
D.chay; chay_het; FileUtils.define_singleton_method(:cp) { |a, b, **k| cp.call(a, b, **k) }
ok '3 API-02 Bản chép khác file nguồn: dừng ở bước chép', con_dung?(7, /khác file nguồn/, 0), $hop.last
# gọi thẳng hàm mở và chép, để biết chúng tự kiểm chứ không chỉ dựa vào lần kiểm giữa hai bước
{ 'mở' => -> { D.mo('c1.skp', tu_trong: true) }, 'chép' => -> { D.chep('c1.skp', 'x.skp') } }.each do |t, f|
  don; D.chay; chay_het { break if xong_buoc?(8) }; them.call("#{tm}/c1.skp"); g = $goi.size
  e = begin; f.call; nil; rescue D::Dung => x; x; end
  ok "3 API-02 Hàm #{t} tự kiểm SHA256 ngay trước khi làm", e && e.message.include?('đã bị thay đổi') && $goi.size == g && !File.exist?("#{tm}/x.skp")
end

# API-04: close trả về nil, model mới tới trễ hoặc không dùng được
[1, 3, 9].each { |n| don; $dong_tre = n; D.chay; chay_het; ok "3 API-04 Model mới tới trễ #{n} nhịp: chờ rồi chạy tới cùng, không gọi open_file sớm", $hop.last.include?('17/17') && (n == 1 || nk.any? { |x| x['loai'] == 'cho_model_moi' }), $hop.last }
don; $dong_tre = 3; $an_model = true; D.chay; chay_het { $an_model = true if $con_tre }; ok '3 API-04 active_model là nil trong lúc chờ: chờ tiếp', nk.any? { |x| x['loai'] == 'cho_model_moi' && x['du_lieu']['ly_do'] == ['chưa có model nào'] } && $hop.last.include?('17/17'), $hop.last
loi.call('API-04 Model cũ không bao giờ đóng', 8, /chờ 10 nhịp.*model cũ vẫn đang mở/, 1) { $dong_tre = 500 }
loi.call('API-04 Không bao giờ có model mới', 8, /chờ 10 nhịp.*chưa có model nào/, 1, ->(_) { $an_model = true if $con_tre }) { $dong_tre = 500 }
$an_model = nil
loi.call('API-04 Model mới có hình', 8, /chờ 10 nhịp.*Edge/, 1) { $template = ->(m) { m.entities.add_line([0, 0, 0], [1, 0, 0]) } }
loi.call('API-04 Model mới có từ điển V-Ray', 8, /VRayInfo/, 1) { $template = ->(m) { m.set_attribute('VRayInfo', 'v', 1) } }
loi.call('API-04 Model mới không đọc được', 8, /không đọc được/i, 1) { $template = ->(m) { m.rendering_options.instance_variable_set(:@loi_duyet, RuntimeError) } }
loi.call('Mở xong model có cờ sửa', 9, /modified\? là true/, 1) { $sau_mo = ->(m) { m.touch } }

# API-05: nơi ghi và báo cáo
File.singleton_class.send(:alias_method, :ghi_cu, :writable?); File.define_singleton_method(:writable?) { |p| p == D::NOI_GHI ? false : ghi_cu(p) }
khong.call('API-05 Thư mục kết quả không ghi được', /Không ghi được vào thư mục/) { |_| }; File.define_singleton_method(:writable?) { |p| ghi_cu(p) }
t0 = Time.now; Time.singleton_class.send(:alias_method, :now_cu, :now); Time.define_singleton_method(:now) { t0 }
don; Dir.mkdir("#{D::NOI_GHI}/do_api_#{t0.strftime('%Y%m%d_%H%M%S')}"); D.chay; ok '3 API-05 Thư mục chạy đã có: không chạy, không dùng lại', $hop.last.include?(D::LY_DO_TRUOC[:trung_thu_muc]) && $goi.empty? && Dir.children(tm).empty?, $hop.last
Time.define_singleton_method(:now) { now_cu }
don; D.chay; x = nk.first; chay_het
ok '3 API-05 Dòng đầu nhật ký ghi thư mục, giới hạn, SHA256, phiên bản, mã thành công, thay đổi dự kiến; có trước mọi lệnh API', x['loai'] == 'moi_truong' && %w[thu_muc gioi_han sha_script sha_base sketchup ruby platform ma_open_file_thanh_cong du_kien_tung_buoc].all? { |k| x['du_lieu'].key?(k) } && x['du_lieu']['thu_muc'] == tm
ok '3 API-05 Hộp cảnh báo và hộp kết thúc đều nói đây là một lần đo, không cấp quyền cho BASE', $hop[0].include?(tm) && [$hop[0], $hop.last].all? { |h| h.include?('Không phải 80 lần') && h.include?('Không cấp quyền') }
bc = JSON.parse(File.read("#{tm}/bao_cao.json", encoding: 'UTF-8'))
ok '3 API-05 Báo cáo có cỡ, SHA256 và tình trạng của đủ 6 file', bc['file_da_tao'].size == 6 && bc['file_da_tao'].values.all? { |v| v['luc_tao']['co'].positive? && v['luc_tao']['sha256'].size == 64 && v['hien_tai'] == 'khớp' }, bc['file_da_tao'].inspect

# ---- 4. API-03: người dùng hoặc plugin làm đổi model ngoài các bước ----
cam_moi = -> { Sketchup.that.active_view.camera = Sketchup::Camera.new(Geom::Point3d.new(1, 2, 3), Geom::Point3d.new(0, 0, 0), Geom::Vector3d.new(0, 0, 1), true) }
giu_co = ->(f) { -> { m = Sketchup.that; c = m.modified?; f.call(m); m.instance_variable_set(:@mod, c) } }
DOI = {
  'Vẽ thêm một đường' => [/hình/, giu_co.(->(m) { m.entities.add_line([5, 5, 5], [9, 9, 9]) })],
  'Đổi tên model' => [/ten_mo_ta/, giu_co.(->(m) { m.name = 'x' })],
  'Đổi camera' => [/camera/, cam_moi],
  'Đổi kiểu hiển thị' => [/hien_thi/, giu_co.(->(m) { m.rendering_options['RenderMode'] = 7 })],
  'Đổi bóng' => [/bong/, giu_co.(->(m) { m.shadow_info['DisplayShadows'] = true })],
  'Đổi đơn vị' => [/don_vi/, giu_co.(->(m) { m.options.first['LengthUnit'] = 4 })],
  'Dời trục' => [/truc/, giu_co.(->(m) { m.axes.to_a = [Geom::Point3d.new(1, 0, 0)] + m.axes.to_a.drop(1) })],
  'Đổi style' => [/style/, giu_co.(->(m) { m.styles.selected_style.name = 'khac' })],
  'Lật cờ modified?' => [/modified/, -> { m = Sketchup.that; m.instance_variable_set(:@mod, !m.modified?) }],
  'Từ điển đặt sẵn đổi giá trị hoặc xuất hiện' => [/từ điển GeoReference/, giu_co.(->(m) { Sketchup.dat_san(m); m.instance_variable_get(:@d)['GeoReference'].h['Latitude'] = 1.5 })],
  'GSU_ContributorsInfo đúng khuôn xuất hiện hoặc đổi' => [/từ điển GSU_ContributorsInfo/, giu_co.(->(m) { m.gsu('LastModifiedByKey' => "n#{rand(9**9)}", 'VersionKey' => 1000) })],
  'Từ điển lạ' => [/VRayInfo/, giu_co.(->(m) { m.set_attribute('VRayInfo', 'v', 1) })],
  'Thêm vật liệu' => [/vật liệu/, giu_co.(->(m) { m.materials.add('Gỗ') })],
  'Mục không đọc được' => [/không đọc được/, -> { Sketchup.that.rendering_options.instance_variable_set(:@loi_duyet, RuntimeError) }],
  'Mở bản vẽ của người dùng' => [/không phải của script/, -> { Sketchup.moi('D:/khach_hang_bi_mat.skp') }],
  'Tạo model mới' => [/đối tượng model|duong_dan/, -> { Sketchup.moi }]
}.freeze
DOI.each do |t, (chu, pha)|
  hong = (1..16).reject do |k|
    don; D.chay; m = goi = nil
    chay_het { (pha.call; m = Sketchup.that; goi = $goi.size) if m.nil? && xong_buoc?(k) }
    x = nk; g = x.select { |y| y['loai'] == 'giua_hai_buoc' }.last
    loi_dung?(x.last['du_lieu']['loi'].to_s, chu) && m && m.valid? && Sketchup.that.equal?(m) && $goi.size == goi && tu_te && $hop.last.include?('để nguyên') && g && !File.read("#{tm}/nhat_ky.jsonl", encoding: 'UTF-8').include?('khach_hang')
  end
  ok "4 #{t}, chen sau mỗi bước 1 đến 16: luôn dừng trước lệnh API kế tiếp, model còn nguyên, nhật ký có trước/sau", hong.empty?, "không dừng sau bước #{hong.inspect}: #{$hop.last}"
end
# chen vào giữa lúc gọi API và lúc model yên, ở các bước không thay model
DOI.each do |t, (chu, pha)|
  hong = [1, 2, 3, 4, 5, 6, 7, 15].reject do |k|
    don; D.chay; m = nil
    chay_het { (pha.call; m = Sketchup.that) if m.nil? && D.instance_variable_get(:@pha) == :cho && D.instance_variable_get(:@xong).size == k - 1 }
    phep = D::DU_KIEN[D.viec[k - 1][1]]
    # lật modified? sau save_copy là thay đổi đã khai trong danh sách của bước đó; bước kế tiếp vẫn chạy
    next true if t == 'Lật cờ modified?' && phep[:tt].include?('modified') && D.viec[k - 1][1] == 'save_copy' && nk.any? { |y| y['loai'] == 'da_yen' && y['du_lieu']['so_voi_ngay_sau_khi_goi']['trang_thai_doi'].any? { |z| z[0] == '/modified' } }
    # tương tự, GSU_ContributorsInfo được phép đổi ở đúng bước save và save_copy, không ở bước nào khác
    next true if t.start_with?('GSU') && %w[save save_copy].include?(D.viec[k - 1][1]) && nk.any? { |y| y['loai'] == 'xong' && y['buoc'] == buoc(k) }
    x = nk.last['du_lieu']
    x['loi'] && x['buoc_da_xong'].size == k - 1 && m.valid? && Sketchup.that.equal?(m)
  end
  ok "4 #{t}, chen ngay sau khi gọi API: bước đó không được tính là xong", hong.empty?, "lọt ở bước #{hong.inspect}: #{$hop.last}"
end
%w[close open].each do |lenh|
  k = lenh == 'close' ? 8 : 10
  don; D.chay; chay_het { break if xong_buoc?(k - 1) }; cam_moi.call; g = $goi.size
  e = begin; lenh == 'close' ? D.dong : D.mo('c2.skp'); nil; rescue D::Dung => x; x; end
  ok "4 API-03 Hàm #{lenh} tự kiểm lại model ngay trước khi gọi API", e && e.message.include?('camera') && $goi.size == g, e.inspect
end
{ 'đóng' => -> { D.dong }, 'mở đè' => -> { D.mo('c1.skp') }, 'vẽ' => -> { D.ve([[0, 0, 0], [1, 0, 0], [0, 1, 0]]) } }.each do |t, f|
  don; D.chay; chay_het { (Sketchup.moi('D:/ban_ve_khach.skp'); break) if xong_buoc?(6) }
  m = Sketchup.that; g = $goi.size; e = begin; f.call; nil; rescue D::Dung => x; x; end
  ok "4 Gọi thẳng hàm #{t} trên bản vẽ của người dùng: bị chặn", e.is_a?(D::Dung) && m.valid? && Sketchup.that.equal?(m) && $goi.size == g && m.entities.to_a.empty?
end

# ---- 5. Điều cần đo thì được ghi lại, không làm dừng ----
gsu = ->(m) { (m.instance_variable_get(:@d) || m.instance_variable_set(:@d, {}))['GSU_ContributorsInfo'] = Sketchup::Dict.new('GSU_ContributorsInfo').tap { |x| x.h.merge!('LastModifiedByKey' => "tk-#{rand(9**9)}", 'VersionKey' => 1000) } }
don; $sau_save = gsu; $sau_sao = ->(m, _) { gsu.call(m) }; D.chay; chay_het
b1 = nk.find { |x| x['buoc'] == buoc(1) && x['loai'] == 'da_yen' }
ok '5 save và save_copy làm GSU_ContributorsInfo xuất hiện hoặc đổi: ghi rõ, che giá trị, chạy tới cùng', b1['du_lieu']['so_voi_truoc_buoc']['tu_dien_doi'].any? { |x| x[0].include?('GSU_ContributorsInfo') } && $hop.last.include?('17/17') && !File.read("#{tm}/nhat_ky.jsonl", encoding: 'UTF-8').include?('tk-'), $hop.last
don; $sau_mo = ->(m) { m.instance_variable_get(:@entities).list.first&.instance_variable_set(:@name, 'khac'); m.active_view.camera = Sketchup::Camera.new(Geom::Point3d.new(7, 7, 7), Geom::Point3d.new(0, 0, 0), Geom::Vector3d.new(0, 0, 1), true) }; D.chay; chay_het
b9 = nk.find { |x| x['buoc'] == buoc(9) && x['loai'] == 'da_yen' }
ok '5 Model mở lại khác lúc save_copy: ghi rõ khác ở đâu, chạy tới cùng', b9 && b9['du_lieu']['so_voi_luc_save_copy']['trang_thai'].any? { |x| x[0].start_with?('/camera') } && $hop.last.include?('17/17'), $hop.last
don; $dung_lai_moc = %i[entities]; D.chay; chay_het
ok '5 Mốc bị SketchUp dùng lại sau khi đóng: ghi đúng là vẫn khớp', nk.find { |x| x['buoc'] == buoc(8) && x['loai'] == 'da_yen' }['du_lieu']['so_voi_truoc_buoc']['moc_cu_van_khop']['entities'] == true, $hop.last
don; D.chay; q = UI::Q.shift; q.call; n = $goi.size; q.call; ok '5 SketchUp gọi lại cùng một timer: bỏ qua', $goi.size == n && UI::Q.size == 1; chay_het

# ---- 6. API-06: so sánh không được cắt bớt ----
nhieu = ->(n, x) { { 'definition' => Array.new(n) { |i| i + x }, 'truc' => x } } # mục được phép đứng trước, mục cấm đứng sau
[199, 200, 201, 5000].each { |n| kq = D.so_sau(nhieu.(n, 0), nhieu.(n, 1)); ok "6 API-06 #{n} khác biệt rồi thêm một: trả về đủ #{n + 1}, có mục cuối", kq.size == n + 1 && kq.last == ['/truc', 0, 1], kq.size }
d = { 'trang_thai_doi' => D.so_sau(nhieu.(5000, 0), nhieu.(5000, 1)), 'tu_dien_doi' => [], 'vat_lieu_doi' => [] }
ok '6 API-06 Mục cấm đứng sau 5000 khác biệt được phép: vẫn bị phát hiện', D.ngoai_du_kien(d, { tt: %w[definition], td: [], danh_tinh: true }) == ['truc']
# chạy trọn: 300 mục hiển thị đổi khi mở lại file, trục (đọc sau hiển thị) cũng đổi. Nhật ký phải có đủ
don
dem = ->(m) { m.rendering_options.h.keys.grep(/\AThu/).each { |k| m.rendering_options.h[k] = 1 }; m.axes.to_a = [Geom::Point3d.new(1, 0, 0)] + m.axes.to_a.drop(1) }
300.times { |i| Sketchup.that.rendering_options.h[format('Thu%03d', i)] = 0 }; $sau_mo = dem; D.chay; chay_het
x = nk.find { |y| y['buoc'] == buoc(9) && y['loai'] == 'da_yen' }; x &&= x['du_lieu']['so_voi_luc_save_copy']['trang_thai'].map(&:first)
ok '6 API-06 Nhật ký thật sự ghi đủ 300 mục hiển thị và mục trục phía sau, chạy tới cùng', x && x.count { |t| t.start_with?('/hien_thi/') } == 300 && x.any? { |t| t.start_with?('/truc') } && $hop.last.include?('17/17'), "#{x&.size} | #{$hop.last}"

# ---- 7. Ghi báo cáo không phụ thuộc bảng mã mặc định của Ruby ----
cu_ma = Encoding.default_internal; im = $VERBOSE; $VERBOSE = nil
[nil, Encoding::UTF_8].each do |e|
  Encoding.default_internal = e; don; D.chay; chay_het
  ok "7 Encoding.default_internal là #{e.inspect}: báo cáo và SHA256SUMS được ghi đủ", $hop.last.include?('17/17') && !$hop.last.include?('Không ghi được') && File.size?("#{tm}/bao_cao.json") && File.size?("#{tm}/SHA256SUMS.txt") && JSON.parse(File.binread("#{tm}/bao_cao.json").force_encoding('UTF-8'))['ket_qua'] == 'XONG', $hop.last
end
Encoding.default_internal = cu_ma; $VERBOSE = im
# hai giá trị encoding: ghi đúng, chỉ để chẩn đoán, script không tự đổi
cu_ngoai = Encoding.default_external; $VERBOSE = nil
[[nil, 'UTF-8'], ['UTF-8', 'UTF-8'], [nil, 'Windows-1258'], ['UTF-8', 'Windows-1252']].each do |trong, ngoai|
  Encoding.default_internal = trong; Encoding.default_external = ngoai; don; D.chay; chay_het
  sau = [Encoding.default_internal&.name, Encoding.default_external.name]; Encoding.default_internal = cu_ma; Encoding.default_external = cu_ngoai
  mt = nk.first; x = mt['du_lieu']
  ok "7 Encoding internal #{trong.inspect}, external #{ngoai}: dòng moi_truong ghi đúng, không chặn chạy, không bị script đổi", mt['loai'] == 'moi_truong' && x.key?('encoding_default_internal') && x['encoding_default_internal'] == trong && x['encoding_default_external'] == ngoai && sau == [trong, ngoai] && $hop.last.include?('17/17'), "#{x['encoding_default_internal'].inspect} #{x['encoding_default_external'].inspect} #{$hop.last}"
end
$VERBOSE = im
don; D.chay; chay_het; e = begin; D.moi("#{tm}/bao_cao.json", 'x'); nil; rescue Errno::EEXIST => x; x; end
ok '7 Không ghi đè báo cáo đã có', e && File.size("#{tm}/bao_cao.json") > 1

# ---- 8. GSU_ContributorsInfo: khuôn riêng, đúng bước, che giá trị (015, mục 2) ----
don; D.chay; chay_het; b4 = yen.(4)
ok '8 Giống lần chạy thật: bước 4 chỉ có GSU_ContributorsInfo đổi, LastModifiedByKey rỗng, VersionKey 1000, modified? vẫn true, chạy tiếp tới cùng', b4 && b4['so_voi_truoc_buoc'].values_at('trang_thai_doi', 'vat_lieu_doi', 'chu_ky_doi') == [[], [], []] && b4['so_voi_truoc_buoc']['tu_dien_doi'].all? { |x| x[0].start_with?("/#{GSU}") } && b4['model']['modified'] == true && b4['model']['tu_dien'][GSU] == { 'LastModifiedByKey' => ['String', '(đã che, rỗng)'], 'VersionKey' => ['Integer', 1000] } && $hop.last.include?('17/17'), $hop.last
ok '8 Từ điển rỗng tên nằm trong file bản sao lúc đang sửa, không có trong file save và bản sao lúc chưa sửa', doc_file.('c1.skp')[GSU]&.h == { 'LastModifiedByKey' => '', 'VersionKey' => 1000 } && (ENV['LQD_META'] || (!doc_file.('p1.skp').key?(GSU) && !doc_file.('c0.skp').key?(GSU)))
ok '8 save tạo p1.skb 0 byte: script không xóa, không coi là file của mình, vẫn ghi vào nhật ký', File.size("#{tm}/p1.skb").zero? && nk.any? { |x| ((x['du_lieu'] || {})['file'] || {})['p1.skb']&.fetch('co') == 0 rescue false } && JSON.parse(File.read("#{tm}/bao_cao.json", encoding: 'UTF-8'))['file_khac_trong_thu_muc'].include?('p1.skb')
ok '8 Bước mở file ghi riêng: từ điển lúc save_copy, sau khi mở, giống nhau hay không', [9, 10, 12, 13].all? { |k| g = yen.(k)&.fetch('gsu_khi_mo'); g.is_a?(Hash) && g['giong_nhau'] == true && g['sau_khi_mo'] } && yen.(8)['gsu_khi_mo'].nil?
don; $sau_sao = ->(m, _) { m.gsu('LastModifiedByKey' => 'tai-khoan-bi-mat', 'VersionKey' => 1000) }; D.chay; chay_het
ok '8 LastModifiedByKey không rỗng: chấp nhận, không lộ giá trị, độ dài hay SHA256', $hop.last.include?('17/17') && !log.call.include?('tai-khoan') && !log.call.include?(Digest::SHA256.hexdigest('tai-khoan-bi-mat')[0, 8]) && log.call.include?('đã che, giá trị thứ'), $hop.last

sai = { 'LastModifiedByKey là nil' => [{ 'LastModifiedByKey' => nil, 'VersionKey' => 1000 }, /LastModifiedByKey có kiểu NilClass/], 'LastModifiedByKey là số' => [{ 'LastModifiedByKey' => 98_765_432, 'VersionKey' => 1000 }, /LastModifiedByKey có kiểu Integer/],
        'LastModifiedByKey là mảng' => [{ 'LastModifiedByKey' => ['98765432'], 'VersionKey' => 1000 }, /LastModifiedByKey có kiểu Array/], 'thiếu LastModifiedByKey' => [{ 'VersionKey' => 1000 }, /thiếu khóa LastModifiedByKey/],
        'thiếu VersionKey' => [{ 'LastModifiedByKey' => '' }, /thiếu khóa VersionKey/], 'VersionKey là chuỗi' => [{ 'LastModifiedByKey' => '', 'VersionKey' => '1000' }, /VersionKey có kiểu String/],
        'VersionKey là số thực' => [{ 'LastModifiedByKey' => '', 'VersionKey' => 1000.0 }, /VersionKey có kiểu Float/], 'VersionKey là nil' => [{ 'LastModifiedByKey' => '', 'VersionKey' => nil }, /VersionKey có kiểu NilClass/],
        'VersionKey là 999' => [{ 'LastModifiedByKey' => '', 'VersionKey' => 999 }, /VersionKey = 999/], 'VersionKey là 1001' => [{ 'LastModifiedByKey' => '', 'VersionKey' => 1001 }, /VersionKey = 1001/],
        'thừa khóa' => [{ 'LastModifiedByKey' => '', 'VersionKey' => 1000, 'La' => 1 }, /thừa 1 khóa/], 'có từ điển con' => [{ 'LastModifiedByKey' => '', 'VersionKey' => 1000 }, /có từ điển con/, [Sketchup::Dict.new('con')]] }
sai.each do |t, (h, chu, con)|
  loi.call("GSU #{t}, ở save", 1, chu) { $sau_save = ->(m) { m.gsu(h, con) } }
  loi.call("GSU #{t}, ở save_copy khi đang sửa", 4, chu) { $sau_sao = ->(m, _) { m.gsu(h, con) if m.modified? } }
  ok "8 GSU #{t}: thông báo và nhật ký không lộ giá trị", !log.call.include?('98765432')
  loi.call("GSU #{t}, trong file mở lại", 9, chu, 1) { $sau_mo = ->(m) { m.gsu(h, con) } }
end
loi.call('GSU đúng khuôn nhưng kèm từ điển V-Ray: ngoại lệ không che từ điển khác', 4, /VRayInfo/) { $sau_sao = ->(m, _) { (m.set_attribute('VRayInfo', 'v', 1); m.touch) if m.modified? } }
loi.call('Từ điển V-Ray có sẵn trong file vừa mở', 9, /VRayInfo/, 1) { $sau_mo = ->(m) { m.set_attribute('VRayInfo', 'v', 1); m.instance_variable_set(:@mod, false) } }
loi.call('GeoReference sai khuôn trong file vừa mở', 9, /GeoReference/, 1) { $sau_mo = ->(m) { m.instance_variable_get(:@d)['GeoReference'].h['La'] = 1 } }
loi.call('GeoReference đổi trong save_copy: ngoại lệ không che từ điển khác', 4, /từ điển GeoReference/) { $sau_sao = ->(m, _) { m.instance_variable_get(:@d)['GeoReference'].h['Latitude'] = 1.5 if m.modified? } }
loi.call('GSU tên rỗng trong model mới sau close: khuôn model trống của BASE không nới', 8, /chờ 10 nhịp.*GSU_ContributorsInfo/m, 1) { $template = ->(m) { m.gsu('LastModifiedByKey' => '', 'VersionKey' => 1000) } }
loi.call('GSU có tên trong model mới sau close, BASE nhận nhưng khác model trống lúc đầu', 8, /khác model trống lúc đầu: GSU_ContributorsInfo/, 1) { $template = ->(m) { m.gsu('LastModifiedByKey' => 'nguoi-khac', 'VersionKey' => 1000) } }
khong.call('GSU tên rỗng trong model lúc bắt đầu: khuôn model trống của BASE không nới', /không phải model trống/) { |m| m.gsu('LastModifiedByKey' => '', 'VersionKey' => 1000) }
khong.call('GSU sai kiểu lúc bắt đầu: hộp báo không lộ giá trị', /GSU_ContributorsInfo không đúng khuôn, không nêu giá trị \(LastModifiedByKey: Integer, VersionKey: Integer\)/) { |m| m.gsu('LastModifiedByKey' => 98_765_432, 'VersionKey' => 1000) }
ok '8 Hộp báo từ chối ở trên không chứa giá trị', !$hop.join.include?('98765432')
don; $sau_mo = ->(m) { m.gsu('LastModifiedByKey' => 'sau-khi-mo', 'VersionKey' => 1000) }; D.chay; chay_het
ok '8 Từ điển khác đi khi mở file, vẫn đúng khuôn: ghi là khác, không lộ giá trị, chạy tiếp', yen.(9) && yen.(9)['gsu_khi_mo']['giong_nhau'] == false && $hop.last.include?('17/17') && !log.call.include?('sau-khi-mo'), $hop.last
[9, 10].each do |k|
  don; D.chay; da = false
  chay_het { (Sketchup.that.gsu('LastModifiedByKey' => 'tre', 'VersionKey' => 1000); da = true) if !da && D.instance_variable_get(:@pha) == :cho && D.instance_variable_get(:@xong).size == k - 1 }
  ok "8 Từ điển đổi sau khi open_file đã trả về, #{buoc(k)}: dừng, không coi là ngoại lệ của save", da && dung?(buoc(k), /Bước mo làm đổi thứ không dự kiến: từ điển GSU_ContributorsInfo/), $hop.last
end

# ---- 9. Dữ liệu đối kháng: không phần nào của LastModifiedByKey lọt ra ngoài (017, mục 2) ----
DOI_KHANG.each do |t, v|
  # mảng và Hash tự nó đã sai kiểu. Chuỗi thì đúng kiểu, nên cho sai khuôn ở VersionKey để script phải dừng và phải nêu lý do
  h = { 'LastModifiedByKey' => v, 'VersionKey' => v.is_a?(String) ? 999 : 1000 }
  khong.call("9 #{t}, có sẵn lúc bắt đầu", /không phải model trống.*GSU_ContributorsInfo/m) { |m| m.gsu(h.merge('La' => 1)) }; ok "9 #{t}, có sẵn lúc bắt đầu: hộp thoại không lộ", kin.(v)
  { 'ở save' => [1, 0, -> { $sau_save = ->(m) { m.gsu(h) } }], 'ở save_copy khi đang sửa' => [4, 0, -> { $sau_sao = ->(m, _) { m.gsu(h) if m.modified? } }],
    'trong model mới sau close' => [8, 1, -> { $template = ->(m) { m.gsu(h) } }], 'trong file mở lại' => [9, 1, -> { $sau_mo = ->(m) { m.gsu(h) } }] }.each do |cho, (b, dong, pha)|
    loi.call("9 #{t}, #{cho}", b, /GSU_ContributorsInfo/, dong) { pha.call }
    ok "9 #{t}, #{cho}: hộp thoại, nhật ký, báo cáo không lộ mảnh nào, độ dài hay SHA256", kin.(v)
  end
  loi.call("9 #{t} nằm ở khóa thừa", 1, /thừa 1 khóa/) { $sau_save = ->(m) { m.gsu('LastModifiedByKey' => '', 'VersionKey' => 1000, 'La' => v) } }; ok "9 #{t} nằm ở khóa thừa: không lộ", kin.(v)
  loi.call("9 #{t} nằm ở VersionKey", 1, /VersionKey có kiểu/) { $sau_save = ->(m) { m.gsu('LastModifiedByKey' => '', 'VersionKey' => v) } }; ok "9 #{t} nằm ở VersionKey: không lộ", kin.(v)
  if v.is_a?(String)
    don; $sau_sao = ->(m, _) { m.gsu('LastModifiedByKey' => v, 'VersionKey' => 1000) }; D.chay; chay_het
    ok "9 #{t}, đúng khuôn: chạy tới cùng mà không lộ", $hop.last.include?('17/17') && kin.(v), $hop.last
  end
  # đường qua ModelDau.ly_do: lấy đúng câu của BASE. Chuỗi thì BASE hiện không in ra, nên dựng câu báo như BASE sẽ in
  m = don; m.gsu(h); goc = LqdBase::ModelDau.ly_do(m)
  goc = ["từ điển thuộc tính \"GSU_ContributorsInfo\" ở model, khác khuôn đặt sẵn (LastModifiedByKey = #{v.inspect}; VersionKey = 999)", "từ điển khác, LastModifiedByKey = #{v}"] if v.is_a?(String)
  that = LqdBase::ModelDau.method(:ly_do); LqdBase::ModelDau.define_singleton_method(:ly_do) { |_| goc }
  sach = D.ly_do(m); e = begin; D.kiem_trong!(m); nil; rescue D::Dung => x; x.message; end
  LqdBase::ModelDau.define_singleton_method(:ly_do, that)
  ok "9 #{t}, qua ModelDau.ly_do: câu gốc của BASE có giá trị, câu của script thì không, vẫn đủ số lý do và vẫn dừng", manh.(v).any? { |x| goc.join.include?(x) } && kin.(v, sach.join("\n") + e.to_s) && sach.size == goc.size && e, sach.inspect
end
ok '9 Câu báo không liên quan tới từ điển này được giữ nguyên', (m = don; m.entities.add_line([0, 0, 0], [1, 0, 0]); D.ly_do(m) == LqdBase::ModelDau.ly_do(m) && D.ly_do(m).join.include?('Edge'))

# ---- 10. API-08: lỗi trước khi bắt đầu không đưa nội dung ngoại lệ ra ngoài (019) ----
# mọi chỗ có thể phát sinh ngoại lệ trước khi @dang_chay = true
DIEM = { 'đọc extension' => [Sketchup, :extensions], 'kiểm model trống' => [LqdBase::ModelDau, :ly_do], 'chụp trạng thái model' => [LqdBase::ModelDau, :dau], 'hộp cảnh báo' => [LqdBase::ModelDau, :canh_bao_geo],
         'ô gõ xác nhận' => [UI, :inputbox], 'kiểm lại sau khi hỏi' => [LqdBase::ModelDau, :doi_khop!], 'tạo thư mục' => [Dir, :mkdir] }.freeze
LOAI = [RuntimeError, D::Dung, LqdBase::LoiSoHuu, NotImplementedError].freeze
NGOAI_LE.each do |t, v|
  kq = DIEM.to_a.product(LOAI).map do |(cho, (dt, ham)), loai|
    m = don; truoc = Dir.children(D::NOI_GHI); so = Sketchup.dang_mo.size; $loi_goc = nil; ra = ''
    thay.call(dt, ham, ->(*_) { raise loai, "lỗi: #{v}" }) { ra = bat_man_hinh.call { D.chay; chay_het } }
    tat = "#{$hop.join("\n")}\n#{$hoi.join}\n#{ra}"
    { 'có thật sự gặp ngoại lệ mang dữ liệu thử' => $loi_goc.is_a?(loai) && $loi_goc.message.include?(v.to_s), 'hộp thoại và Console không chứa mảnh nào, độ dài hay SHA256' => kin.(v, tat) && ra.empty?,
      'hộp thoại chỉ có loại ngoại lệ và câu cố định' => hop_co_dinh.call, 'model nguyên trạng' => m.valid? && Sketchup.that.equal?(m) && !m.modified? && m.path.empty? && m.entities.to_a.empty? && Sketchup.dang_mo.size == so,
      'không tạo thư mục hay file' => tm.nil? && Dir.children(D::NOI_GHI) == truoc, 'không gọi API nào, không hẹn timer, không để lại observer, không ở trạng thái đang chạy' => $goi.empty? && UI::Q.empty? && Sketchup.quan_sat.empty? && !D.dang_chay }.map { |k, d| [k, d ? nil : "#{cho}/#{loai}"] }.to_h
  end
  kq[0].each_key { |k| sai = kq.map { |x| x[k] }.compact; ok "10 API-08 #{t}, #{DIEM.size} chỗ x #{LOAI.size} loại ngoại lệ: #{k}", sai.empty?, sai.first(4).inspect }
end
ok '10 API-08 Mỗi lý do có một câu cố định riêng', D::LY_DO_TRUOC.values.uniq.size == D::LY_DO_TRUOC.size && D::LY_DO_TRUOC.values.none? { |x| x.include?("\n") || x.include?(D::NOI_GHI) } && !D::LY_DO_TRUOC.value?(D::LY_DO_KHAC)

# ---- 11. API-09: lỗi khi gỡ observer không đưa nội dung ra Console (019) ----
chay_thu = ->(&pha) { don; pha&.call; vang = nil; ra = bat_man_hinh.call { begin; D.chay; chay_het; rescue StandardError => e; vang = "lỗi vọt ra ngoài: #{e.class}"; end }; next [ra + vang, :vang] if vang; [ra, $goi.map(&:first), Dir.children(tm).sort, $hop.last.sub(/do_api_\d+_\d+/, ''), nk.last['du_lieu']['buoc_da_xong'].size, nk.last['du_lieu']['ket_qua'], Sketchup.that.valid?] }
{ 'chạy trọn' => nil, 'dừng giữa chừng' => -> { $sau_sao = ->(m, _) { m.name = 'x' if m.modified? } } }.each do |luc, pha|
  chuan = chay_thu.call(&pha)
  NGOAI_LE.each do |t, v|
    [RuntimeError, ArgumentError].each do |loai|
      kq = nil; thay.call(Sketchup, :remove_observer, ->(_) { raise loai, "lỗi: #{v}" }) { kq = chay_thu.call(&pha) }
      ra = kq[0]; tat = ra + dau_ra.call
      ok "11 API-09 #{t}, #{loai}, #{luc}: Console chỉ có câu cố định và loại ngoại lệ", ra == "Không gỡ được phần quan sát (#{loai}); chi tiết đã được ẩn.\n", ra.inspect
      ok "11 API-09 #{t}, #{loai}, #{luc}: Console, hộp thoại, nhật ký, báo cáo không chứa mảnh nào", kin.(v, tat)
      ok "11 API-09 #{t}, #{loai}, #{luc}: kết thúc như khi gỡ được: cùng lệnh API, cùng file, cùng kết quả, không đóng thêm model", kq[1..-1] == chuan[1..-1] && !D.dang_chay && UI::Q.empty?, kq[1..-1].inspect[0, 300]
    end
  end
end
# ---- 12. API-10: lỗi trong lúc chạy có nhắc GSU thì ẩn toàn bộ, ở mọi kênh (021) ----
RIENG = DOI_KHANG.select { |_, v| v.is_a?(String) }.merge('chuỗi đứng trước tên' => nil).freeze
CO_TEN = { 'tên từ điển' => 'GSU_ContributorsInfo', 'tên khóa' => 'LastModifiedByKey', 'cả hai tên' => 'GSU_ContributorsInfo, LastModifiedByKey' }.freeze
THUONG = 'Model must be saved before copying.'
# mỗi đường: [bước dừng, nil là không dừng; khối nhận câu lỗi rồi chạy]
nem_o = ->(dt, ham, k) { lambda { |c| cu = dt.method(ham); thay.call(dt, ham, ->(*a, **o) { D.instance_variable_get(:@xong)&.size == k - 1 && D.dang_chay ? raise(RuntimeError, c) : (o.empty? ? cu.call(*a) : cu.call(*a, **o)) }, &chay_ngay) } }
DUONG = {
  'API save' => [1, ->(c) { $loi_save = RuntimeError.new(c); chay_ngay.call }], 'API save_copy' => [2, ->(c) { $sau_sao = ->(*_) { raise ArgumentError, c }; chay_ngay.call }],
  'API close' => [8, ->(c) { $loi_khi_dong = RuntimeError.new(c); chay_ngay.call }], 'API open_file' => [9, ->(c) { $sau_mo = ->(_) { raise IOError, c }; chay_ngay.call }],
  'NotImplementedError của API' => [1, ->(c) { $loi_save = NotImplementedError.new(c); chay_ngay.call }],
  'lam_buoc, trước khi gọi API' => [3, nem_o.(D, :kiem_yen!, 3)], 'cho_yen, sau khi gọi API' => [4, nem_o.(D, :hau_kiem!, 4)],
  'thu, lỗi chỉ được ghi lại' => [nil, ->(c) { thay.call(Sketchup, :platform, -> { raise RuntimeError, c }, &chay_ngay) }],
  'thu, lỗi trong lúc lập báo cáo' => [nil, ->(c) { thay.call(D, :cua_script?, ->(m) { D.dang_chay ? !m.path.empty? : raise(RuntimeError, c) }, &chay_ngay) }],
  'đọc trạng thái model' => [1, ->(c) { $sau_save = ->(m) { m.active_view.define_singleton_method(:camera) { raise c } }; thay.call(Marshal, :dump, ->(_) { 'giả lập' }, &chay_ngay) }],
  'đọc cỡ file' => [1, ->(c) { cu = File.method(:size); thay.call(File, :size, ->(p) { p.to_s.end_with?('p1.skp') ? raise(IOError, c) : cu.call(p) }, &chay_ngay) }],
  'ket_thuc, không ghi được báo cáo' => [nil, ->(c) { thay.call(D, :moi, ->(*_) { raise IOError, c }, &chay_ngay) }],
  'ket_thuc, dừng vì một lỗi rồi lại không ghi được báo cáo' => [1, ->(c) { $loi_save = RuntimeError.new(c); thay.call(D, :moi, ->(*_) { raise IOError, c }, &chay_ngay) }]
}.freeze
do_mot = lambda do |f, c|
  don; ra = bat_man_hinh.call { f.call(c) }; x = nk
  { tat: ra + dau_ra.call, hop: $hop.last, nk: x, loi: x.last['du_lieu']['loi'], goi: $goi.map(&:first), xong: x.last['du_lieu']['buoc_da_xong'], cuoi: x.last['buoc'], file: Dir.children(tm).sort, song: Sketchup.that.valid? && !D.dang_chay && Sketchup.quan_sat.empty? }
end
DUONG.each do |duong, (b, f)|
  goc = do_mot.call(f, THUONG)
  so_lan = goc[:tat].scan(THUONG).size
  ok "12 API-10 #{duong}, lỗi bình thường: giữ nguyên văn \"#{THUONG}\"#{' trong nhật ký, báo cáo và hộp kết thúc' if b && goc[:file].include?('bao_cao.json')}", so_lan.positive? && !goc[:tat].include?(CAU_AN) && (b.nil? || (goc[:cuoi].include?(buoc(b)) && goc[:loi].include?(THUONG) && goc[:hop].include?(THUONG) && goc[:nk].to_s.include?(THUONG) && (!goc[:file].include?('bao_cao.json') || File.read("#{tm}/bao_cao.json", encoding: 'UTF-8').include?(THUONG)))), goc[:hop]
  CO_TEN.each do |ten, n|
    kq = RIENG.map do |t, v|
      c = v ? "#{n} = #{v}" : "dauLO1) duoiLO2; #{n}"
      x = do_mot.call(f, c)
      { 'nhật ký, báo cáo, hộp kết thúc, Console không có mảnh nào, độ dài hay SHA256' => kin.(v || 'dauLO1) duoiLO2', x[:tat]) && !x[:tat].include?(Digest::SHA256.hexdigest(c)[0, 8]),
        'thay toàn bộ nội dung bằng câu cố định, giữ loại ngoại lệ, đủ ở mọi chỗ như lỗi bình thường' => x[:tat].scan(CAU_AN).size == so_lan && x[:loi].to_s.gsub(CAU_AN, THUONG) == goc[:loi].to_s.sub(/\A(.*?): .*Không đọc được cỡ.*\z/m, "\\1: #{THUONG}").sub(/\A(\S+): Có mục không đọc được.*\z/m, "\\1: #{THUONG}"),
        'dừng đúng bước, cùng lệnh API, cùng file như lỗi bình thường' => %i[goi xong cuoi file song].all? { |k| x[k] == goc[k] } }.map { |k, d| [k, d ? nil : "#{t}: #{x[:loi]} #{x[:tat].scan(CAU_AN).size}/#{so_lan}"] }.to_h
    end
    kq[0].each_key { |k| sai = kq.map { |x| x[k] }.compact; ok "12 API-10 #{duong}, lỗi có #{ten}, #{RIENG.size} dạng chuỗi: #{k}", sai.empty?, sai.first(2).inspect[0, 500] }
  end
end
RIENG.each do |t, v|
  next unless v
  don; $save_tra = "GSU_ContributorsInfo #{v}"; ra = bat_man_hinh.call(&chay_ngay)
  ok "12 API-10 save trả về một chuỗi có nhắc từ điển, #{t}: dừng, không lộ ở mục tra_ve hay ở lỗi", dung?(buoc(1), /save trả về/) && kin.(v, ra + dau_ra.call), $hop.last
end

# ---- 13. API-11: tên khóa thừa của GSU_ContributorsInfo không ra ngoài, nhưng vẫn bị phát hiện (021) ----
KHOA_LA = { 'giống thông tin cá nhân' => 'nguyenLO1.vanLO2@congtyLO3.vn', 'Unicode' => 'NguyễnLỗ ThịLọt☃', 'có dấu chấm phẩy' => 'dauLO1; duoiLO2', 'có dấu ngoặc' => 'dauLO1)giuaLO3(duoiLO2]', 'có ngoặc kép và gạch chéo' => "dauLO1\"giuaLO3\\duoiLO2/cuoiLO4",
            'nhiều dòng' => "dauLO1\nduoiLO2\r\ncuoiLO4", 'giả dạng câu báo' => 'dauLO1, VersionKey: duoiLO2; LastModifiedByKey: cuoiLO4' }.freeze
KHOA_LA.each do |t, k|
  h = CHUAN.merge(k => 'gtriLO7')
  { 'lúc save' => [1, 0, -> { $sau_save = ->(m) { m.gsu(h) } }], 'lúc save_copy' => [4, 0, -> { $sau_sao = ->(m, _) { m.gsu(h) if m.modified? } }],
    'trong model mới sau close' => [8, 1, -> { $template = ->(m) { m.gsu(h) } }], 'lúc open_file' => [9, 1, -> { $sau_mo = ->(m) { m.gsu(h) } }] }.each do |cho, (b, dong, pha)|
    don; pha.call; ra = bat_man_hinh.call(&chay_ngay); x = nk
    ok "13 API-11 Tên khóa #{t}, #{cho}: vẫn bị từ chối, dừng đúng bước", con_dung?(b, b == 8 ? /GSU_ContributorsInfo không đúng khuôn/ : /thừa 1 khóa/, dong), $hop.last
    ok "13 API-11 Tên khóa #{t}, #{cho}: hộp thoại, Console, nhật ký, báo cáo không có mảnh nào của tên hay giá trị", kin.(k, ra + dau_ra.call) && !dau_ra.call.include?('LO7')
    td = x.map { |y| (y['du_lieu'] || {})['model'] }.compact.map { |y| y['tu_dien'] && y['tu_dien'][GSU] }.compact.last
    ok "13 API-11 Tên khóa #{t}, #{cho}: nhật ký ghi hai khóa chuẩn đúng tên và một nhãn trung tính", td && td.keys == ['LastModifiedByKey', 'VersionKey', 'khóa_thừa_1'] && td['VersionKey'] == ['Integer', 1000] && td['LastModifiedByKey'] == ['String', '(đã che, rỗng)'], td.inspect
  end
  m = don; m.gsu(h); ra = bat_man_hinh.call(&chay_ngay)
  ok "13 API-11 Tên khóa #{t}, có sẵn lúc bắt đầu: không chạy, không lộ", tm.nil? && $goi.empty? && $loi_goc.ma == :khong_trong && kin.(k, ra + dau_ra.call)
  d = LqdBase::TrangThai::Doc.new(m); tdg = m.attribute_dictionaries.find { |x| x.name == GSU }
  D.instance_variable_set(:@ma_khoa, nil)
  ok "13 API-11 Tên khóa #{t}: sai_gsu, kieu_gsu, ly_do nêu đúng nội dung trung tính", D.sai_gsu(d, tdg) == 'từ điển GSU_ContributorsInfo khác khuôn (thừa 1 khóa)' && D.kieu_gsu(m) == 'LastModifiedByKey: String rỗng, VersionKey: Integer, khóa_thừa_1: String' && kin.(k, D.ly_do(m).join) && D.ly_do(m).size == LqdBase::ModelDau.ly_do(m).size, [D.sai_gsu(d, tdg), D.kieu_gsu(m)].inspect
  don; $sau_mo = ->(x) { g = x.entities.to_a.find { |e| e.is_a?(Sketchup::Group) }; g.instance_variable_set(:@d, { GSU => Sketchup::Dict.new(GSU).tap { |y| y.h.merge!('LastModifiedByKey' => "ma#{k}", k => 'gtriLO7') } }) if g }; ra = bat_man_hinh.call(&chay_ngay)
  ok "13 API-11 Tên khóa #{t}, từ điển nằm ở group trong file vừa mở: nhật ký thấy khác, không lộ", $goi.map(&:first).include?(:open) && File.read("#{tm}/nhat_ky.jsonl", encoding: 'UTF-8').include?('khóa_thừa_1') && kin.(k, ra + dau_ra.call) && !dau_ra.call.include?('LO7'), $hop.last
end
# kiểm thẳng sai_gsu: chu_loi che cả câu, nên nếu chỉ xem các kênh thì không biết chính hàm này có lộ giá trị hay không
DOI_KHANG.flat_map { |t, v| [[t, 'VersionKey', v]] + (v.is_a?(String) ? [] : [[t, 'LastModifiedByKey', v]]) }.each do |t, k, v|
  m = don; m.gsu(CHUAN.merge(k => v)); c = D.sai_gsu(LqdBase::TrangThai::Doc.new(m), m.attribute_dictionaries.find { |x| x.name == GSU })
  ok "13 API-11 sai_gsu, #{t} ở #{k}: chỉ nêu tên khóa chuẩn và kiểu, không nêu giá trị", c == "từ điển GSU_ContributorsInfo khác khuôn (#{k} có kiểu #{v.class})" && kin.(v, c), c
end
hai = lambda do |a, b| # hai lần chụp trong cùng một lần chạy, chỉ khác nhau ở từ điển
  m = don; D.instance_variable_set(:@ma_che, {}); D.instance_variable_set(:@ma_khoa, {})
  m.gsu(a); x = D.chup; m.gsu(b); y = D.chup; [D.so(x, y)['tu_dien_doi'], D.ngoai_du_kien(D.so(x, y), D::DU_KIEN['xem']), x, y]
end
{ 'thêm khóa thừa' => [CHUAN, CHUAN.merge(T1 => 1)], 'xóa khóa thừa' => [CHUAN.merge(T1 => 1), CHUAN], 'đổi tên khóa thừa, giữ giá trị' => [CHUAN.merge(T1 => 1), CHUAN.merge(T2 => 1)], 'thêm khóa thừa thứ hai' => [CHUAN.merge(T1 => 1), CHUAN.merge(T1 => 1, T2 => 1)],
  'xóa một trong hai khóa thừa' => [CHUAN.merge(T1 => 1, T2 => 1), CHUAN.merge(T2 => 1)], 'đổi giá trị khóa thừa' => [CHUAN.merge(T1 => 1), CHUAN.merge(T1 => 2)], 'đổi tên thành đúng chữ khóa_thừa_1' => [CHUAN.merge(T1 => 1), CHUAN.merge('khóa_thừa_1' => 1)],
  'xóa khóa chuẩn' => [CHUAN, { 'VersionKey' => 1000 }], 'đổi VersionKey' => [CHUAN, CHUAN.merge('VersionKey' => 1001)], 'đổi LastModifiedByKey' => [CHUAN, CHUAN.merge('LastModifiedByKey' => 'x')] }.each do |t, (a, b)|
  d, l, x, y = hai.(a, b)
  ok "13 API-11 So hai lần chụp, #{t}: vẫn phát hiện, không nêu tên khóa", !d.empty? && l == ["từ điển #{GSU}"] && ![d, x[:td], y[:td], x[:la], y[:la]].to_s.match?(/tenLO/), d.inspect
end
ok '13 API-11 So hai lần chụp giống hệt, kể cả khóa thừa đổi thứ tự: không báo khác', hai.(CHUAN.merge(T1 => 1, T2 => 2), { T2 => 2, T1 => 1 }.merge(CHUAN))[0].empty?
loi.call('API-11 Hai khóa thừa: đếm đúng', 1, /thừa 2 khóa\)/) { $sau_save = ->(m) { m.gsu(CHUAN.merge(T1 => 1, T2 => 2)) } }
loi.call('API-11 Từ điển con', 1, /có từ điển con/) { $sau_save = ->(m) { m.gsu(CHUAN, [Sketchup::Dict.new('con')]) } }
ok '13 API-11 Có từ điển con: lý do vẫn thấy được trong nhật ký', nk.any? { |x| ((x['du_lieu'] || {})['model'] || {})['xet_model_trong'].to_s.include?('có từ điển con') }

# ---- 14. API-12: đúng từng mã lý do và từng câu (021) ----
# Chép tay ở đây, không lấy từ bảng của script
CAU = {
  phien_ban: 'Script chỉ chạy trên SketchUp 2022.', ma_mo_file: 'Không đọc được đủ hai mã thành công riêng biệt, dạng số nguyên, của open_file.', file_base: 'File BASE không đúng bản đã rà soát.',
  extension: 'Còn extension khác đang được nạp. Tắt hết trừ LQD_Stair rồi khởi động lại SketchUp.', base_dang_chay: 'Công cụ BASE đang chạy.', khong_thu_muc: 'Không có thư mục kết quả.', khong_ghi_duoc: 'Không ghi được vào thư mục kết quả.',
  trung_thu_muc: 'Thư mục của lần chạy đã có, không dùng lại.', khong_model: 'Không có model đang mở.', khong_trong: 'Model đang mở không phải model trống, hoặc có mục không đọc được.', khong_doc: 'Không đọc được trạng thái model.',
  da_doi: 'Model đã thay đổi hoặc không đọc được trong lúc hỏi xác nhận.'
}.freeze
CAU_KHAC = 'Lỗi trước khi bắt đầu; chi tiết đã được ẩn.'
doi_hang = lambda do |mod, ten, gt, &viec|
  cu = mod.const_get(ten); mod.send(:remove_const, ten); mod.const_set(ten, gt); viec.call
ensure
  mod.send(:remove_const, ten); mod.const_set(ten, cu)
end
tinh_huong = {
  phien_ban: ->(_) { thay.call(Sketchup, :version, -> { '23.0.LO1' }, &chay_ngay) },
  ma_mo_file: ->(_) { doi_hang.call(Sketchup::Model, :LOAD_STATUS_SUCCESS, 'riengLO1', &chay_ngay) },
  file_base: ->(_) { doi_hang.call(D, :SHA_BASE, D::SHA_BASE.merge('chu_ky' => 'riengLO1'), &chay_ngay) },
  extension: ->(_) { Sketchup.extensions << Ext.new('riengLO1'); chay_ngay.call },
  base_dang_chay: ->(_) { co = LqdBase.respond_to?(:dang_chay); LqdBase.define_singleton_method(:dang_chay) { false } unless co; begin; thay.call(LqdBase, :dang_chay, -> { true }, &chay_ngay); ensure LqdBase.singleton_class.send(:remove_method, :dang_chay) unless co; end },
  khong_thu_muc: ->(_) { FileUtils.rm_rf(D::NOI_GHI); chay_ngay.call },
  khong_ghi_duoc: ->(_) { thay.call(File, :writable?, ->(_) { false }, &chay_ngay) },
  trung_thu_muc: ->(_) { t = Time.now; Dir.mkdir("#{D::NOI_GHI}/do_api_#{t.strftime('%Y%m%d_%H%M%S')}"); thay.call(Time, :now, -> { t }, &chay_ngay) },
  khong_model: ->(_) { thay.call(Sketchup, :active_model, -> { nil }, &chay_ngay) },
  khong_trong: ->(m) { m.set_attribute('riengLO1', 'riengLO2', 1); m.instance_variable_set(:@mod, false); chay_ngay.call },
  khong_doc: ->(m) { m.active_view.define_singleton_method(:camera) { raise 'riengLO1' }; chay_ngay.call },
  da_doi: ->(m) { $trong_hop = -> { m.name = 'riengLO1'; $trong_hop = nil }; chay_ngay.call }
}
ok '14 API-12 Bảng có đúng 12 mã, đúng từng câu đã quy định, và có tình huống thử cho từng mã', D::LY_DO_TRUOC == CAU && D::LY_DO_KHAC == CAU_KHAC && tinh_huong.keys == CAU.keys && CAU.size == 12
tinh_huong.each do |ma, f|
  m = don; tr = nil; ra = bat_man_hinh.call { tr = Dir.children(D::NOI_GHI).sort; f.call(m) }; g = $loi_goc
  ok "14 API-12 #{ma}: tình huống thật tạo đúng mã", ma == :da_doi ? g.instance_of?(LqdBase::LoiSoHuu) : g.instance_of?(D::Dung) && g.ma == ma, "#{g.class} #{g.respond_to?(:ma) && g.ma.inspect} #{g&.message}"
  ok "14 API-12 #{ma}: hộp thoại đúng nguyên câu của mã đó", $hop.last == "DÒ API không chạy.\n#{ma == :da_doi ? 'LqdBase::LoiSoHuu' : 'LqdDoApi::Dung'}: #{CAU[ma]}\n\nModel được để nguyên.", $hop.last
  ok "14 API-12 #{ma}: hộp thoại và Console không có nội dung ngoại lệ, đường dẫn hay dữ liệu riêng", ra.empty? && !$hop.last.match?(/LO\d/) && !$hop.last.include?(D::NOI_GHI) && !$hop.last.match?(%r{[A-Za-z]:/|/home|/tmp}), $hop.last
  sau = File.directory?(D::NOI_GHI) ? Dir.children(D::NOI_GHI).sort : []
  thua = ma == :trung_thu_muc ? sau.reject { |x| Dir.exist?("#{D::NOI_GHI}/#{x}") && Dir.empty?("#{D::NOI_GHI}/#{x}") } - tr : ma == :khong_thu_muc ? sau : sau - tr
  ok "14 API-12 #{ma}: không tạo thư mục, file, không gọi API, không hẹn timer, không để lại observer", thua.empty? && $goi.empty? && UI::Q.empty? && Sketchup.quan_sat.empty? && !D.dang_chay && m.valid?, thua.inspect
end
{ 'mã không có trong bảng' => D::Dung.new('riengLO1', :khong_co_ma_nay), 'Dung không kèm mã' => D::Dung.new('riengLO1'), 'mã là chuỗi thay vì ký hiệu' => D::Dung.new('riengLO1', 'extension'), 'ngoại lệ khác' => RuntimeError.new('riengLO1'),
  'NotImplementedError' => NotImplementedError.new('riengLO1') }.each { |t, e| ok "14 API-12 #{t}: đúng câu LY_DO_KHAC", D.ly_do_truoc(e) == CAU_KHAC, D.ly_do_truoc(e) }
CAU.each { |ma, c| ok "14 API-12 ly_do_truoc với mã #{ma}: đúng câu, không phụ thuộc nội dung ngoại lệ", D.ly_do_truoc(D::Dung.new('riengLO1', ma)) == c }
[LqdBase::LoiSoHuu, LqdBase::LoiDongModel].each { |x| ok "14 API-12 #{x}: đúng câu của da_doi", D.ly_do_truoc(x.new('riengLO1')) == CAU[:da_doi] }

# ---- 15. API-13: không mã SHA256 nào tính từ dữ liệu chưa che ra ngoài (023) ----
# Ghi lại mọi mã mà BASE tính từ dữ liệu gốc trong lúc chạy: tên hình 20 ký tự, và vân tay của cả model
$ma_goc = []
LqdBase::ChuKy::Doc.prepend(Module.new { def hinh(e) super.tap { |x| $ma_goc |= [x] if $ma_goc } end }) # cả hình của definition chưa đặt vào model
theo_doi = lambda do |&viec|
  $ma_goc = []; kq = nil
  thay.call(LqdBase::ChuKy, :doc, ->(m) { CK.call(m).tap { |x| $ma_goc |= x['hinh'].keys } }) { thay.call(LqdBase::ChuKy, :van_tay, ->(m) { VT.call(m).tap { |x| $ma_goc |= [x] } }) { kq = viec.call } }
  kq
end
khong_ma = ->(chu) { !$ma_goc.empty? && $ma_goc.none? { |x| chu.include?(x[0, 12]) } }
nut_het = ->(ns) { ns.flat_map { |n| [n] + nut_het.(n['con']) } }
khop_nhan = ->(ck) { nut_het.(ck['doi_tuong']).map { |n| n['hinh'] }.uniq.sort == ck['hinh'].keys.sort && ck['hinh'].keys.all? { |x| x =~ /\Ahình_\d+\z/ } }
# Một đối tượng có mặt, cạnh, và một group con cũng có mặt. Loại nào cũng nằm trong đó
dung_hinh = lambda do |m, component|
  if component
    d = Sketchup::Definition.new(m, 'CK'); m.definitions.instance_variable_get(:@l) << d; o = m.entities.add_instance(d, Geom::Transformation.new)
  else
    o = m.entities.add_group
  end
  o.definition.entities.add_face([[0, 0, 0], [40, 0, 0], [40, 30, 0], [0, 30, 0]].map { |p| Geom::Point3d.new(*p) }); o
end
NOI = { 'Group' => [false, ->(o) { o }], 'ComponentInstance' => [true, ->(o) { o }], 'ComponentDefinition' => [true, ->(o) { o.definition }],
        'Face' => [false, ->(o) { o.definition.entities.grep(Sketchup::Face).first }], 'Edge' => [false, ->(o) { o.definition.entities.grep(Sketchup::Edge).first }] }.freeze
gan = ->(e, h) { e.instance_variable_set(:@d, h && { GSU => Sketchup::Dict.new(GSU).tap { |x| x.h.merge!(h) } }) }
CHUOI = DOI_KHANG.select { |_, v| v.is_a?(String) }.freeze
goc_co = ->(m, v) { ck = CK.call(m); ck.delete('thuoc_tinh_model'); manh.(v).any? { |x| ck.to_s.include?(x) } } # dữ liệu thử thật sự nằm trong chữ ký gốc
NOI.each do |noi, (component, lay)|
  # a) so hai lần chụp, qua cả hai đường dùng trong script: chu_ky_doi của so, và chu_ky của so_luc_sao
  cap = lambda do |a, b, them_con = false|
    m = don; %i[@ma_che @ma_khoa @ma_hinh].each { |x| D.instance_variable_set(x, {}) }
    o = dung_hinh.(m, component); (c = o.definition.entities.add_group; c.entities.add_face([[1, 1, 5], [2, 1, 5], [2, 2, 5]].map { |p| Geom::Point3d.new(*p) }); gan.(lay.(o).is_a?(Sketchup::Face) ? c.entities.grep(Sketchup::Face).first : c, a)) if them_con
    theo_doi.call do
      gan.(lay.(o), a); x = D.chup; gan.(lay.(o), b); y = D.chup
      D.instance_variable_set(:@luc_sao, { 'c1.skp' => x }); D.instance_variable_set(:@cho_path, 'c1.skp')
      [D.so(x, y)['chu_ky_doi'], D.so_luc_sao(y)['chu_ky'], x[:ck], y[:ck], D.ngoai_du_kien(D.so(x, y), D::DU_KIEN['xem'])]
    end
  end
  goc = CHUAN.merge(T1 => 'gtriLO7')
  kq = cap.(goc, goc)
  ok "15 API-13 #{noi}: hai lần chụp giống nhau thì không báo khác", kq[0] == [] && kq[1] == [] && kq[2] == kq[3], kq[0].inspect[0, 300]
  ok "15 API-13 #{noi}: khóa thừa đổi thứ tự thì không báo khác", cap.(goc.merge(T2 => 1), { T2 => 1 }.merge(goc)).first(2) == [[], []]
  ok "15 API-13 #{noi}: nội dung được che, hai khóa chuẩn vẫn đúng tên, VersionKey vẫn là số", kq[2].to_s.include?(GSU) && kq[2].to_s !~ /LO\d/ && kq[2].to_s.include?('"VersionKey"=>1000') && kq[2].to_s.include?('"LastModifiedByKey"=>"(đã che, rỗng)"') && kq[2].to_s.include?('khóa_thừa_1')
  ok "15 API-13 #{noi}: bảng hình và mọi node, kể cả group con, dùng cùng một bộ nhãn, không còn mã cũ", (z = cap.(goc, goc, true); [kq, z].all? { |w| khop_nhan.(w[2]) && khop_nhan.(w[3]) && khong_ma.(w.to_s) } && z[2]['hinh'].size == 2), kq[2].inspect[0, 300]
  { 'thêm khóa thừa' => [CHUAN, goc], 'xóa khóa thừa' => [goc, CHUAN], 'đổi tên khóa thừa, giữ giá trị' => [goc, CHUAN.merge(T2 => 'gtriLO7')], 'đổi giá trị khóa thừa' => [goc, goc.merge(T1 => 'gtriLO8')],
    'đổi LastModifiedByKey' => [goc.merge('LastModifiedByKey' => 'taikhoanLO1'), goc.merge('LastModifiedByKey' => 'taikhoanLO2')], 'LastModifiedByKey từ rỗng thành có' => [goc, goc.merge('LastModifiedByKey' => 'taikhoanLO2')],
    'đổi VersionKey' => [goc, goc.merge('VersionKey' => 1001)], 'thêm cả từ điển' => [nil, goc], 'xóa cả từ điển' => [goc, nil] }.each do |t, (a, b)|
    x = cap.(a, b)
    ok "15 API-13 #{noi}, #{t}: chu_ky_doi và so_luc_sao đều phát hiện, không lộ, không có mã cũ", !x[0].empty? && !x[1].empty? && x.to_s !~ /LO\d/ && khong_ma.(x.to_s) && khop_nhan.(x[2]) && khop_nhan.(x[3]), x[0].inspect[0, 300]
    # mặt và cạnh: khác biệt phải thấy cả ở nhãn hình, vì đó là chỗ mã cũ từng nằm
    ok "15 API-13 #{noi}, #{t}: nhãn hình trong node cũng đổi", x[2]['doi_tuong'][0]['hinh'] != x[3]['doi_tuong'][0]['hinh'] if %w[Face Edge].include?(noi)
  end
  # b) chạy thật cả script: đối tượng ở bước 3 mang từ điển này, rồi giá trị bị đổi. Xem đủ bốn kênh
  chay_co = lambda do |h, &pha|
    ve_cu = D.method(:ve); lan = 0; don; pha&.call; ra = ''
    co = ->(m) { lay.(m.entities.to_a.find { |e| e.is_a?(component ? Sketchup::ComponentInstance : Sketchup::Group) }) }
    $co = co; $goc_co = false
    theo_doi.call { thay.call(D, :ve, ->(d) { (lan += 1) == 1 ? (m = Sketchup.that; gan.(lay.(dung_hinh.(m, component)), h); D.instance_variable_set(:@tra_ve, true)) : ve_cu.call(d) }) { ra = bat_man_hinh.call { D.chay; block = $chen; chay_het { block&.call } } } }
    ra + dau_ra.call
  end
  CHUOI.each do |t, v|
    h = CHUAN.merge('LastModifiedByKey' => "ma#{v}", v => 'gtriLO7'); h2 = CHUAN.merge('LastModifiedByKey' => "ma#{v}", v => 'gtriLO8')
    kin_het = ->(tat) { kin.(v, tat) && tat !~ /LO[78]/ && khong_ma.(tat) }
    $chen = nil; co_goc = false
    # BASE chỉ nhận từ điển lạ ở model trống; ở bản vẽ tạm của script thì không cản, nên script chạy tiếp
    tat = chay_co.(h) { $sau_sao = ->(m, _) { co_goc ||= goc_co.(m, v) } }
    mo_file = nk.select { |x| x['loai'] == 'da_yen' && x['du_lieu']['so_voi_luc_save_copy'].is_a?(Hash) }
    ok "15 API-13 #{noi}, #{t}, chạy trọn: hộp thoại, Console, nhật ký, báo cáo không có mảnh nào hay mã cũ; mở lại file không báo khác giả", co_goc && kin_het.(tat) && $hop.last.include?('17/17') && mo_file.size == 4 && mo_file.all? { |x| x['du_lieu']['so_voi_luc_save_copy']['chu_ky'] == [] } && tat.include?('hình_'), $hop.last
    tat = chay_co.(h) { $sau_mo = ->(m) { gan.($co.(m), h2) } }
    khac = nk.find { |x| x['loai'] == 'da_yen' && x['buoc'] == buoc(9) }
    ok "15 API-13 #{noi}, #{t}, file mở lại có giá trị khác: so_luc_sao ghi là khác, không lộ, không có mã cũ", khac && !khac['du_lieu']['so_voi_luc_save_copy']['chu_ky'].empty? && kin_het.(tat) && $hop.last.include?('17/17'), $hop.last
    da = false; $chen = -> { (m = Sketchup.that; gan.($co.(m), h2); da = true) if !da && xong_buoc?(4) }
    tat = chay_co.(h); $chen = nil
    g = nk.select { |x| x['loai'] == 'giua_hai_buoc' }.last
    ok "15 API-13 #{noi}, #{t}, giá trị đổi giữa hai bước: dừng, chu_ky_doi có trong nhật ký, không lộ, không có mã cũ", da && nk.last['du_lieu']['buoc_da_xong'].size == 4 && nk.last['du_lieu']['loi'].to_s =~ /ngoài các bước của script.*hình/ && !g['du_lieu']['doi']['chu_ky_doi'].empty? && kin_het.(tat), $hop.last
  end
end
# c) mã nằm trong phần trạng thái: definition chưa đặt vào model thì không có trong bảng hình
chup_dn = lambda do |a, b|
  m = don; %i[@ma_che @ma_khoa @ma_hinh @ma_nd].each { |x| D.instance_variable_set(x, {}) }
  o = dung_hinh.(m, true); m.entities.erase_entities([o]); f = o.definition.entities.grep(Sketchup::Face).first
  theo_doi.call { gan.(f, a); x = D.chup; gan.(f, b); [x, D.chup] }
end
x, y = chup_dn.(CHUAN, CHUAN)
ok '15 API-13 Definition chưa dùng, dữ liệu giống nhau: không báo khác, không có mã cũ trong trạng thái', D.so(x, y)['trang_thai_doi'] == [] && x[:tt] == y[:tt] && x[:tt]['definition'].size == 1 && khong_ma.(x[:tt].to_s), x[:tt]['definition'].inspect
x, y = chup_dn.(CHUAN.merge(T1 => 1), CHUAN.merge(T1 => 2)); d = D.so(x, y)
ok '15 API-13 Definition chưa dùng, giá trị ở mặt bị đổi: vẫn phát hiện, không có mã cũ', d['trang_thai_doi'].any? { |z| z[0].start_with?('/definition') } && D.ngoai_du_kien(d, D::DU_KIEN['xem']).include?('definition') && khong_ma.([d, x[:tt], y[:tt]].to_s), d['trang_thai_doi'].inspect
m = don; %i[@ma_che @ma_khoa @ma_hinh @ma_nd].each { |z| D.instance_variable_set(z, {}) }; o = dung_hinh.(m, false)
o.instance_variable_set(:@d, { 'TuDienKhac' => Sketchup::Dict.new('TuDienKhac').tap { |z| z.h['LastModifiedByKey'] = 'taikhoanLO1' } }); c = D.chup[:ck].to_s
ok '15 API-13 LastModifiedByKey nằm trong từ điển khác ở group: cũng được che', c.include?('TuDienKhac') && c.include?('đã che, giá trị thứ') && !c.include?('LO1')
ok '15 API-13 Node trỏ tới mã không có trong bảng: báo lỗi, không bỏ qua', (begin; D.nhan_hinh('hinh' => {}, 'doi_tuong' => [{ 'hinh' => 'a' * 20, 'con' => [] }]); false; rescue KeyError; true; end)

# ---- 16. API-14: node trỏ tới hình không có trong bảng thì dừng, và không lộ mã (025) ----
CAU_HINH = 'chữ ký có node trỏ tới một hình không có trong bảng, hoặc sai cấu trúc; chi tiết đã được ẩn' # chép tay
MA_THIEU = %w[mot hai ba bon].map { |x| Digest::SHA256.hexdigest("ma thieu #{x}")[0, 20] }.freeze
MA_CO = Digest::SHA256.hexdigest('hinh khac')[0, 20]
nut = ->(ma, *con) { { 'loai' => 'Group', 'ten' => 'thu', 'hinh' => ma, 'con' => con } }
co_hinh = ->(ck) { ck['hinh'].merge(MA_CO => { 'dinh' => [], 'canh' => [], 'mat' => [], 'khac' => [], 'thuoc_tinh_canh_mat' => [] }) }
THIEU = {
  'node ngoài, bảng rỗng' => ->(ck, ma) { ck.merge('hinh' => {}, 'doi_tuong' => [nut.(ma)] + ck['doi_tuong']) },
  'node ngoài, bảng có hình khác' => ->(ck, ma) { ck.merge('hinh' => co_hinh.(ck), 'doi_tuong' => ck['doi_tuong'] + [nut.(MA_CO), nut.(ma)]) },
  'chỉ node con, bảng có hình khác' => ->(ck, ma) { ck.merge('hinh' => co_hinh.(ck), 'doi_tuong' => ck['doi_tuong'] + [nut.(MA_CO, nut.(MA_CO), nut.(MA_CO, nut.(ma)))]) },
  'cả node ngoài và node con' => ->(ck, ma) { ck.merge('hinh' => co_hinh.(ck), 'doi_tuong' => ck['doi_tuong'] + [nut.(ma, nut.(ma))]) }
}.freeze
khong_lo = ->(ma, chu) { !chu.include?(ma[0, 8]) && !chu.include?(ma[-8, 8]) }
dem_goi = -> { $goi.map(&:first) }
# lúc chữ ký bị hỏng: [bước dừng; số bước đã xong; điều kiện để hỏng; chỉ hỏng một lần]
trong = ->(k, pha) { D.dang_chay && D.instance_variable_get(:@xong)&.size == k && D.instance_variable_get(:@pha) == pha }
LUC = {
  'ngay lần chụp đầu' => ['bat_dau', 0, -> { D.dang_chay && D.instance_variable_get(:@cuoi).nil? }, false],
  'giữa hai bước' => [buoc(4), 3, -> { trong.(3, :truoc) }, false], 'lúc model yên sau khi vẽ' => [buoc(3), 2, -> { trong.(2, :cho) }, false],
  'chỉ ở lần chụp lúc save_copy, sau đó bình thường' => [buoc(4), 3, -> { $goi.size == 3 && $goi.last[0] == :save_copy }, true], 'sau khi mở file' => [buoc(9), 8, -> { $goi.last && $goi.last[0] == :open }, false]
}.freeze
hong_luc = lambda do |sua, khi, mot_lan, &viec|
  lan = 0; $goi_luc_hong = nil
  thay.call(LqdBase::ChuKy, :doc, ->(m) { x = CK.call(m); next x unless khi.call && !(mot_lan && lan.positive?); lan += 1; $goi_luc_hong ||= dem_goi.call; sua.(x) }, &viec)
  lan
end
THIEU.each do |t, sua|
  kq = MA_THIEU.map do |ma|
    m = don; %i[@ma_che @ma_khoa @ma_hinh @ma_nd].each { |x| D.instance_variable_set(x, {}) }
    m.entities.add_group.entities.add_face([[0, 0, 0], [4, 0, 0], [4, 3, 0]].map { |p| Geom::Point3d.new(*p) }); goc = CK.call(m)
    tra = :chua; e = begin; tra = D.nhan_hinh(sua.(goc, ma)); nil; rescue StandardError => x; x; end
    het = e ? [e.message, e.inspect, e.full_message(highlight: false), D.chu_loi(e), (e.key rescue nil), (e.receiver rescue nil), e.cause.inspect, D.thu { raise e }].map { |y| y.to_s.dup.force_encoding('UTF-8') }.join("\n") : 'không có lỗi'
    c = nil; thay.call(LqdBase::ChuKy, :doc, ->(x) { sua.(CK.call(x), ma) }) { c = D.chup }
    d = begin; D.doc_duoc!(c); nil; rescue D::Dung => x; x; end
    { 'nhan_hinh báo lỗi, không trả về chữ ký nào' => e.is_a?(KeyError) && tra == :chua, 'ngoại lệ chỉ có câu cố định; message, inspect, key, cause, chu_loi, thu đều không có mã' => e && e.message == CAU_HINH && e.cause.nil? && khong_lo.(ma, het),
      'qua chup: ck là câu lỗi cố định, không phải chữ ký một phần, và doc_duoc! từ chối' => c[:ck] == "LỖI KeyError: #{CAU_HINH}" && d && d.message.include?(CAU_HINH) && khong_lo.(ma, d.message + D.chu_loi(d)) }.map { |k, v| [k, v ? nil : "#{ma}: #{het[0, 200]} #{c[:ck].inspect[0, 200]}"] }.to_h
  end
  kq[0].each_key { |k| sai = kq.map { |x| x[k] }.compact; ok "16 API-14 #{t}, #{MA_THIEU.size} mã: #{k}", sai.empty?, sai.first.to_s }
  LUC.each do |luc, (b, xong, khi, mot_lan)|
    kq = MA_THIEU.map do |ma|
      m = don; lan = 0; ra = bat_man_hinh.call { lan = hong_luc.(->(x) { sua.(x, ma) }, khi, mot_lan, &chay_ngay) }
      x = nk; bc = File.read("#{tm}/bao_cao.json", encoding: 'UTF-8'); log = File.read("#{tm}/nhat_ky.jsonl", encoding: 'UTF-8'); cuoi = x.last
      { 'dừng đúng bước, không gọi thêm API nào, không tính bước đó là xong, model để nguyên' => lan.positive? && cuoi['loai'] == 'ket_thuc' && cuoi['buoc'].include?(b) && cuoi['du_lieu']['ket_qua'] == 'DUNG' && cuoi['du_lieu']['buoc_da_xong'].size == xong && dem_goi.call == $goi_luc_hong && $hop.last.include?('DỪNG') && Sketchup.that.valid? && tu_te,
        'nhật ký, báo cáo, hộp kết thúc đều nêu câu cố định' => [log, bc, $hop.last].all? { |y| y.include?(CAU_HINH) }, 'nhật ký, báo cáo, hộp kết thúc, Console không có mã hay đoạn nào của mã' => khong_lo.(ma, ra + dau_ra.call) && ra.empty? }.map { |k, v| [k, v ? nil : "#{ma}: #{$hop.last}"] }.to_h
    end
    kq[0].each_key { |k| sai = kq.map { |x| x[k] }.compact; ok "16 API-14 #{t}, #{luc}: #{k}", sai.empty?, sai.first.to_s }
  end
end
# cấu trúc sai kiểu khác: Ruby 2.7 in cả đối tượng vào thông báo của NoMethodError, TypeError
{ 'node là chuỗi' => ->(ma) { { 'hinh' => {}, 'doi_tuong' => [ma] } }, 'danh sách con là Hash mang mã' => ->(ma) { { 'hinh' => { MA_CO => {} }, 'doi_tuong' => [nut.(MA_CO).merge('con' => { ma => ma })] } }, 'bảng hình là chuỗi' => ->(ma) { { 'hinh' => ma, 'doi_tuong' => [] } },
  'node không có mục hinh' => ->(ma) { { 'hinh' => { ma => {} }, 'doi_tuong' => [{ 'con' => [] }] } } }.each do |t, f|
  ma = MA_THIEU[0]; don; D.instance_variable_set(:@ma_hinh, {}); e = begin; D.nhan_hinh(f.(ma)); nil; rescue StandardError => x; x; end
  ok "16 API-14 Cấu trúc sai, #{t}: báo lỗi bằng câu cố định, không lộ mã", e.is_a?(KeyError) && e.message == CAU_HINH && khong_lo.(ma, e.full_message(highlight: false)), e&.message
end
don; $loi_khi_dong = nil; thay.call(LqdBase::ChuKy, :doc, ->(_) { raise 'API đọc hình bị lỗi' }) { D.chay; chay_het }
ok '16 API-14 Lỗi của chính SketchUp khi đọc hình vẫn giữ nguyên văn để chẩn đoán', nk.last['du_lieu']['loi'].to_s.include?('RuntimeError: API đọc hình bị lỗi') && $goi.empty?, $hop.last
puts "TỔNG: #{TONG}"
