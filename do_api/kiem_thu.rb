# encoding: UTF-8
# Bài thử của do_api.rb. TẤT CẢ LÀ GIẢ LẬP, không phải SketchUp thật, không cho biết SketchUp thật chạy ra sao.
# Chỉ kiểm: script làm đúng trình tự, dừng đúng lúc, không đụng model hay file của người khác.
# ruby kiem_thu.rb <thư mục LQD_BASE_1.3.1> <thư mục tạm, SẼ BỊ XÓA> [đường dẫn do_api.rb khác]
CC = File.expand_path(ARGV[0]); RA = File.expand_path(ARGV[1])
require File.join(CC, 'kiem_thu_gia_lap', 'gia_lap')
FileUtils.rm_rf(RA); FileUtils.mkdir_p(RA)
LQD_DO_API_THU = true
module LqdDoApi; BASE = CC; NOI_GHI = File.join(RA, 'kq'); end
load(ARGV[2] || File.join(__dir__, 'do_api.rb'))
D = LqdDoApi

# Giả lập theo điều đã thấy trên máy thật: save_copy đòi model đã lưu
module Sketchup
  class Model
    alias sao_cu save_copy
    def save_copy(p)
      ($goi ||= []) << [:save_copy, p]
      raise ArgumentError, 'Model must be saved before copying.' if @path.empty?
      return $save_copy_tra if defined?($save_copy_tra) && !$save_copy_tra.nil?
      sao_cu(p)
    end

    def save(p)
      ($goi ||= []) << [:save, p]
      raise $loi_save if $loi_save
      return $save_tra unless $save_tra.nil?
      raise 'giả lập: đã có file' if File.exist?(p)
      @path = p; @mod = false
      $sau_save&.call(self)
      File.binwrite(p, Marshal.dump(self)); true
    end
    alias dong_cu close
    def close(x) ($goi ||= []) << [:close, @path, x]; dong_cu(x) end
  end
  class << self
    alias mo_cu open_file
    def open_file(p, **k)
      ($goi ||= []) << [:open, p, that.path, that.modified?]
      return false if $open_hong
      r = mo_cu(p, **k); $sau_mo&.call(that); r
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
def ok(t, d, them = nil) TONG[d ? 'ĐẠT' : 'HỎNG'] += 1; puts "#{d ? 'ĐẠT ' : 'HỎNG'} #{t}#{" | #{them}" if !d && them}" end
def don
  UI::Q.clear; $goi = []; $hop.clear; $hoi.clear; $ok = 1; $go = ['DONG']; $da_dong = []
  $save_tra = $save_copy_tra = $loi_save = $sau_save = $sau_mo = $open_hong = $trong_hop = $loi_khi_dong = $template = $su_kien = nil
  $dung_lai_moc = $save_copy_hong = nil; $dung_lai_doi_tuong = false
  Sketchup.moi # nhả file đang mở trước khi xóa, giả lập có khóa file như Windows
  FileUtils.rm_rf(D::NOI_GHI); Dir.mkdir(D::NOI_GHI); File.write("#{D::NOI_GHI}/cua_nguoi_dung.txt", 'x')
  Sketchup.instance_variable_set(:@x, [Ext.new('LQD_Stair')]); Sketchup.instance_variable_set(:@qs, [])
  D.instance_variable_set(:@dang_chay, false); D.instance_variable_set(:@ds_su_kien, nil)
  Sketchup.moi; Sketchup.dat_san(Sketchup.that); Sketchup.that.instance_variable_set(:@mod, false); Sketchup.that
end
def tm; Dir.glob("#{D::NOI_GHI}/do_api_*").first end
def nk; File.read("#{tm}/nhat_ky.jsonl", encoding: 'UTF-8').lines.map { |l| JSON.parse(l) } end
# Chạy từng nhịp; khối nhận số nhịp đã chạy, để chen việc vào giữa hai bước
def chay_het; n = 0; until UI::Q.empty? do UI::Q.shift.call; n += 1; yield n if block_given? end; n end
def tu_te; ($goi.select { |g| %i[save save_copy open].include?(g[0]) }.all? { |g| tm && g[1].start_with?("#{tm}/") }) && $goi.select { |g| g[0] == :close }.all? { |g| tm && g[1].start_with?("#{tm}/") && g[2] == true } && File.read("#{D::NOI_GHI}/cua_nguoi_dung.txt") == 'x' && Sketchup.quan_sat.empty? && !D.dang_chay end
def buoc(n) D.viec[n - 1][0] end
def dung?(ten, chu) x = nk.last; x['loai'] == 'ket_thuc' && x['buoc'].include?(ten) && x['du_lieu']['loi'].to_s =~ chu && $hop.last.include?('DỪNG') && $hop.last.include?('để nguyên') end

# ---- 1. Chạy trọn ----
m0 = don; D.chay; chay_het; l = nk
ok '1 Chạy trọn 17 bước, đúng thứ tự', l.select { |x| x['loai'] == 'xong' }.map { |x| x['buoc'] } == D.viec.map(&:first) && $hop.last.include?('xong 17/17'), $hop.last
ok '1 Chỉ đụng file trong thư mục riêng, gỡ quan sát, file có sẵn còn nguyên', tu_te
ok '1 Không bao giờ đóng model chưa có file', $goi.select { |g| g[0] == :close }.size == 4 && $goi.none? { |g| g[0] == :close && g[1].empty? }
ok '1 Không mở đè khi model đang mở còn cờ sửa', $goi.select { |g| g[0] == :open }.size == 4 && $goi.none? { |g| g[0] == :open && g[3] }
ok '1 Mỗi bước có dòng bat_dau ghi TRƯỚC khi làm', D.viec.all? { |t, _| a = l.index { |x| x['buoc'] == t && x['loai'] == 'bat_dau' }; b = l.index { |x| x['buoc'] == t && x['loai'] == 'xong' }; a && b && a < b }
ok '1 Có số liệu của mọi mục cần đo', %w[cung_doi_tuong_model model_cu_con_valid moc_cu_van_khop moc_cu_con_song trang_thai_doi tu_dien_doi chu_ky_doi].all? { |k| l.select { |x| x['loai'] == 'xong' }.all? { |x| x['du_lieu']['so_voi_truoc_buoc'].key?(k) } }
ok '1 Đủ 6 file SKP và SHA256SUMS đúng', Dir.children(tm).grep(/skp\z/).sort == %w[c0.skp c1.skp c2.skp c3.skp p1.skp p2.skp].sort && File.read("#{tm}/SHA256SUMS.txt").lines.all? { |x| s, f = x.chomp.split('  ', 2); Digest::SHA256.file("#{tm}/#{f}").hexdigest == s }, Dir.children(tm).inspect
mo = l.select { |x| x['loai'] == 'xong' && x['buoc'].include?('_mo_') }
ok '1 Mỗi lần mở đều so chữ ký với lúc save_copy', mo.size == 4 && mo.all? { |x| x['du_lieu']['them'].key?('chu_ky_so_voi_luc_save_copy') }, mo.map { |x| x['buoc'] }.inspect
ok '1 Nhãn ô gõ là "Gõ DONG: KHÔNG LƯU"', $hoi == [['Gõ DONG: KHÔNG LƯU']]
ok '1 Hộp cảnh báo có đủ 7 giá trị GeoReference, nói sẽ lưu file và nhắc Recent files', LqdBase::ModelDau::KHUON['GeoReference'].keys.all? { |k| $hop[0].include?("- #{k}: ") } && $hop[0].include?('LƯU MODEL') && $hop[0].include?('Recent files')
tho = File.read("#{tm}/nhat_ky.jsonl")
ok '1 LastModifiedByKey được che trong nhật ký, vẫn thấy có mặt', !tho.include?('95561946') && tho.include?('đã che')
ok '1 Sự kiện mở và tạo mới được ghi cùng tên bước', l.flat_map { |x| (x['du_lieu'] || {})['su_kien'] || [] rescue [] }.any? { |s| s['ten'] == 'onOpenModel' && s['buoc'] == buoc(9) }

# ---- 2. Không được bắt đầu ----
khong = ->(t, chu, &pha) { m = don; pha.call(m); D.chay; chay_het; ok "2 #{t}: không chạy, không tạo gì", tm.nil? && $goi.empty? && m.valid? && Sketchup.that.equal?(m) && $hop.last =~ chu, $hop.last }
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
loi = ->(t, b, chu, dong = 0, &pha) { don; pha.call; D.chay; chay_het; ok "3 #{t}: dừng ở #{buoc(b)}, để nguyên model", dung?(buoc(b), chu) && Sketchup.that.valid? && $goi.count { |g| g[0] == :close } == dong && tu_te && nk.last['du_lieu']['buoc_da_xong'].size == b - 1, $hop.last }
loi.call('save báo lỗi', 1, /hỏng đĩa/) { $loi_save = 'hỏng đĩa' }
[false, 0, 'x'].each { |v| loi.call("save trả về #{v.inspect}", 1, /save trả về/) { $save_tra = v } }
loi.call('save trả về true nhưng không có file', 1, /save trả về true/) { $save_tra = true }
loi.call('save_copy trả về false', 2, /save_copy trả về false/) { $save_copy_tra = false }
loi.call('close báo lỗi', 8, /không đóng được/, 1) { $loi_khi_dong = RuntimeError.new('không đóng được') }
loi.call('open_file trả về false', 9, /open_file trả về false/, 1) { $open_hong = true }
loi.call('Mở xong model có cờ sửa: không mở đè, tránh hộp hỏi lưu', 10, /cờ modified/, 1) { $sau_mo = ->(m) { m.touch } }
loi.call('Model mới sau khi đóng không trống', 9, /không phải model trống/, 1) { $template = ->(m) { m.entities.add_line([0, 0, 0], [1, 0, 0]) } }
loi.call('NotImplementedError từ save', 1, /NotImplementedError/) { $loi_save = NotImplementedError.new('x') }

# ---- 4. Người dùng hoặc plugin chen vào giữa hai bước ----
chen = lambda do |t, chu, &pha|
  (1..16).each do |k|
    don; D.chay; m = nil; goi = nil
    chay_het { |n| (pha.call; m = Sketchup.that; goi = $goi.size) if n == k }
    ok "4 #{t} sau #{buoc(k)}: dừng ngay, model còn nguyên", nk.last['du_lieu']['loi'].to_s =~ chu && m.valid? && Sketchup.that.equal?(m) && $goi.size == goi && !D.dang_chay && Sketchup.quan_sat.empty? && $hop.last.include?('để nguyên'), $hop.last
  end
end
chen.call('Vẽ thêm một đường, modified? vẫn như cũ', /hình/) { m = Sketchup.that; c = m.modified?; m.entities.add_line([5, 5, 5], [9, 9, 9]); m.instance_variable_set(:@mod, c) }
chen.call('Người dùng mở bản vẽ của họ', /Model đã đổi|Không/) { Sketchup.moi('D:/ban_ve_khach.skp') }
chen.call('Người dùng tạo model mới', /Model đã đổi/) { Sketchup.moi }
chen.call('Không đọc được trạng thái', /không đọc được/) { Sketchup.that.rendering_options.instance_variable_set(:@loi_duyet, RuntimeError) }
chen.call('Đổi tên model', /ten_mo_ta/) { m = Sketchup.that; m.instance_variable_set(:@name, 'Nhà anh A') }

# Lớp kiểm cuối ngay trong hàm đóng, mở, vẽ: gọi thẳng khi model đang mở không phải của script
{ 'đóng' => -> { D.dong }, 'mở đè' => -> { D.mo('c1.skp') }, 'vẽ' => -> { D.ve([[0, 0, 0], [1, 0, 0], [0, 1, 0]]) } }.each do |t, f|
  don; D.chay; chay_het { |n| (Sketchup.moi('D:/ban_ve_khach.skp'); break) if n == 6 }
  m = Sketchup.that; g = $goi.size; e = begin; f.call; nil; rescue D::Dung => x; x; end
  ok "4 Gọi thẳng hàm #{t} trên bản vẽ của người dùng: bị chặn", e.is_a?(D::Dung) && m.valid? && Sketchup.that.equal?(m) && $goi.size == g && m.entities.to_a.empty?
end

# ---- 5. Thay đổi nhẹ được ghi lại và chạy tiếp ----
don; $sau_save = ->(m) { (m.instance_variable_get(:@d) || m.instance_variable_set(:@d, {}))['GSU_ContributorsInfo'] = Sketchup::Dict.new('GSU_ContributorsInfo').tap { |x| x.h.merge!('LastModifiedByKey' => 'khac', 'VersionKey' => 1) } }
Sketchup.that.instance_variable_get(:@d).delete('GSU_ContributorsInfo'); D.chay; chay_het
b1 = nk.find { |x| x['buoc'] == buoc(1) && x['loai'] == 'xong' }
ok '5 save làm xuất hiện GSU_ContributorsInfo: ghi rõ từ điển nào, chạy tiếp tới cùng', b1['du_lieu']['so_voi_truoc_buoc']['tu_dien_doi'].any? { |x| x[0].include?('GSU_ContributorsInfo') } && $hop.last.include?('17/17'), $hop.last
don; D.chay; chay_het { |n| Sketchup.that.active_view.camera = Sketchup::Camera.new(Geom::Point3d.new(1, 2, 3), Geom::Point3d.new(0, 0, 0), Geom::Vector3d.new(0, 0, 1), true) if n == 4 }
ok '5 Camera đổi giữa hai bước: ghi lại, chạy tiếp', nk.any? { |x| x['loai'] == 'giua_hai_buoc' && x['du_lieu']['doi']['trang_thai_doi'].any? { |y| y[0].start_with?('/camera') } } && $hop.last.include?('17/17'), $hop.last
$dung_lai_doi_tuong = false; don; $dung_lai_moc = %i[entities]; D.chay; chay_het
ok '5 Mốc bị SketchUp dùng lại sau khi đóng: ghi đúng là vẫn khớp', nk.find { |x| x['buoc'] == buoc(8) && x['loai'] == 'xong' }['du_lieu']['so_voi_truoc_buoc']['moc_cu_van_khop']['entities'] == true, $hop.last
don; D.chay; q = UI::Q.first; UI::Q.shift; q.call; n = $goi.size; q.call; ok '5 SketchUp gọi lại cùng một timer: bỏ qua', $goi.size == n; chay_het
don; D.chay; chay_het { |n| File.open("#{tm}/p1.skp", 'ab') { |f| f.write('x') } if n == 3 }
ok '5 File đã lưu bị đổi sau đó: thấy trong nhật ký', nk.any? { |x| ((x['du_lieu'] || {})['file'] || {}).dig('p1.skp', 'noi_dung_doi_ngoai_y_muon') rescue false }
class << Digest::SHA256; alias file_cu file; def file(p) raise Errno::EACCES, p.to_s if $khoa_doc && Sketchup.dang_mo.include?(p.to_s) && p.to_s.end_with?('.skp'); file_cu(p) end; end
don; $khoa_doc = true; D.chay; chay_het; $khoa_doc = false
ok '5 SketchUp khóa file đang mở, không đọc được SHA256: ghi lỗi đọc, vẫn chạy tới cùng', $hop.last.include?('17/17') && nk.any? { |x| ((x['du_lieu'] || {})['file'] || {}).dig('p1.skp', 'sha256').to_s.include?('EACCES') rescue false }, $hop.last
puts "TỔNG: #{TONG}"
