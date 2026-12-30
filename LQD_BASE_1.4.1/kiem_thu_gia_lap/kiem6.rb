# encoding: UTF-8
# Bài thử mới của bản 1.4.0, nhóm N1 đến N14 (thiết kế, mục 10.1). TẤT CẢ LÀ GIẢ LẬP, không phải SketchUp thật.
# kiem6.rb <thư mục plugin gốc> <thư mục làm việc> <LQD_BASE> [nhóm, ví dụ N1,N11]
require_relative 'khung'
CT = L::ChupTrangThai; NK = L::NhatKyApi; CR = L::CuaRa; BP = L::BienPlugin; DN = L::DanhSach
GSU = L::Gsu::TEN; NG = L::Gsu::NGUOI
def nhomn(n) return if CHON && !CHON.include?(n); san; yield; rescue Exception => e; ok "#{n} chạy hết nhóm", false, "#{e.class}: #{e.message} #{(e.backtrace || []).first(4).join(' < ')}" end

# Mọi thứ ra Console
$con = +''
# [1.4.1] Công cụ ghi bằng write, nên bắt ở write
module BatConsole; def write(*a) $con << a.join if $bat_con; super end end
$stdout.singleton_class.prepend(BatConsole)

def san; don; do_mt unless L.moi_truong_da_dat?; $hop.clear; $goi.clear; $da_dong = [] end
# Chụp danh sách ca với một lỗi được gài. Trả về [lượt, số lệnh API sau lúc gài]
def chay_loi(chi = CHI) san; l = chup_(chi); $goi.clear; $moc = nil; yield if block_given?; begin; UI.chay_het; rescue Interrupt; nil; end; [l, $moc ? $goi.size - $moc : nil] end
def dut(l) L::BaoCao.moi_nhat(l.dir, 'DUT') || Hash.new('') end # chưa đứt thì mọi mục là chuỗi rỗng, để bài thử báo hỏng chứ không sập
def hs0(l) l.ho_so[0] || { 'sig01' => {} } end
def tep(l, id, duoi) f = File.join(l.thu_muc(id), "#{id}#{duoi}"); File.exist?(f) ? G.doc_json(f) : nil end
def dung?(l) d = dut(l); d && d['luot'] == 'CHƯA HOÀN THÀNH' && $hop.size == 1 && !$hop[0].include?('Xong.') && l.ho_so.none? { |h| h['trang_thai'] == 'ĐÃ CHỤP' } && !L.dang_chay && Sketchup.quan_sat.empty? end
def lan(n) i = 0; ->(*) { (i += 1) == n } end
def gan_td(o, ten, h) o.instance_variable_set(:@d, {}) unless o.instance_variable_get(:@d); o.instance_variable_get(:@d)[ten] = Sketchup::Dict.new(ten).tap { |x| x.h.merge!(h) } end
GOC_GSU = { NG => '', 'VersionKey' => 1000 }.freeze

# Chỉ dựng một lượt đủ 96 rồi thoát, cho kiem_nguoc.py
if CHON == ['MAU'] then don; do_mt; chup_(nil); UI.chay_het; exit end

# ================= N1: vòng đời =================
nhomn('N1') do
  # Lỗi ngay ở kết quả của lệnh API. [mã, tên, loại lỗi, cách gài, chuỗi phải có trong lỗi]
  md = Sketchup::Model
  gai = lambda do |ma, ten, loai, chua, toi_da = 0, chi = CHI, &cai|
    l, sau = chay_loi(chi, &cai)
    d = dut(l)
    x = [dung?(l), d && d['loai'] == loai, d && d['loi_goc'].include?(chua), sau && sau <= toi_da, l.ho_so.size <= 1, $xoa_mo.empty?]
    ok "#{ma} #{ten}: dừng, #{loai}, không gọi thêm API#{toi_da.zero? ? '' : " ngoài #{toi_da} lần đóng"}", x.all?, [x, d && d.values_at('loai', 'loi_goc'), sau].inspect
  ensure
    $xoa_mo.clear
  end
  bay = -> { $moc ||= $goi.size }
  { 'false' => false, 'nil' => nil, 'chuỗi "true"' => 'true', '1' => 1 }.each_with_index { |(t, v), i| gai.call("N1-SAVE-#{i + 1}", "save trả về #{t}", 'L4', 'save') { $loi_save = ->(p) { bay.call; m = Sketchup.that; m.instance_variable_set(:@path, p); m.instance_variable_set(:@mod, false); File.binwrite(p, Marshal.dump(m)); v } } } # mọi thứ khác đều đúng, chỉ giá trị trả về sai
  gai.call('N1-SAVE-5', 'save trả về true nhưng không tạo tệp', 'L4', 'không tạo được tệp nháp') { $loi_save = ->(p) { bay.call; Sketchup.that.instance_variable_set(:@path, p); true } }
  gai.call('N1-SAVE-6', 'save trả về true nhưng đường dẫn không đổi', 'L4', 'đường dẫn sau save') { $loi_save = ->(p) { bay.call; File.binwrite(p, 'x'); true } }
  that_save = lambda { |them| lambda { |p| bay.call; m = Sketchup.that; m.instance_variable_set(:@path, p); m.instance_variable_set(:@mod, false); File.binwrite(p, Marshal.dump(m)); them.call(m); true } }
  gai.call('N1-SAVE-7', 'save làm đổi tên model', 'L4', 'save làm đổi thêm') { $loi_save = that_save.call(->(m) { m.instance_variable_set(:@name, 'x') }) }
  gai.call('N1-SAVE-8', 'save làm xuất hiện từ điển GSU', 'L4', 'save làm đổi thêm') { $loi_save = that_save.call(->(m) { gan_td(m, GSU, GOC_GSU) }) }
  gai.call('N1-SAVE-9', 'save sinh sự kiện mở file', 'L4', 'sự kiện ngoài dự kiến') { $loi_save = that_save.call(->(_) { Sketchup.bao_su_kien('onOpenModel') }) }
  gai.call('N1-SAVE-10', 'model bị thay ngay trong lúc save', 'L4', 'mốc nhận dạng đổi') { $loi_save = ->(p) { bay.call; Sketchup.moi(p); File.binwrite(p, 'x'); true } }
  gai.call('N1-SAVE-11', 'save báo lỗi', 'L4', 'hỏng đĩa') { $loi_save = ->(_) { bay.call; raise IOError, 'hỏng đĩa' } }

  sc = ->(tra, &them) { ->(p) { bay.call; them ? them.call(self, p) : g5_save_copy(p); tra } }
  { 'false' => false, 'nil' => nil, '1' => 1 }.each_with_index { |(t, v), i| san; gai_sc = v; thay(md, :save_copy, ->(p) { g5_save_copy(p); $moc ||= $goi.size; gai_sc }) { gai.call("N1-SC-#{i + 1}", "save_copy trả về #{t} dù đã tạo file", 'L4', 'save_copy không tạo được', 1) {} } }
  thay(md, :save_copy, ->(_) { $moc ||= $goi.size; true }) { gai.call('N1-SC-4', 'save_copy trả về true nhưng không có file', 'L4', 'save_copy không tạo được', 1) {} }
  thay(md, :save_copy, ->(p) { r = g5_save_copy(p); @path = p; $moc ||= $goi.size; r }) { gai.call('N1-SC-5', 'save_copy làm đổi đường dẫn model', 'L4', 'đổi đường dẫn') {} }
  thay(md, :save_copy, ->(p) { r = g5_save_copy(p); Sketchup.bao_su_kien('onNewModel'); $moc ||= $goi.size; r }) { gai.call('N1-SC-6', 'save_copy sinh sự kiện tạo model', 'L3', 'sự kiện ngoài dự kiến') {} }
  thay(md, :save_copy, ->(_) { $moc ||= $goi.size; raise 'Model must be saved before copying.' }) { gai.call('N1-SC-7', 'save_copy báo lỗi', 'L4', 'must be saved', 1) {} }

  { 'true' => true, 'false' => false, '0' => 0 }.each_with_index { |(t, v), i| gai.call("N1-CLOSE-#{i + 1}", "close trả về #{t}", 'L3', 'close trả về') { $moc = 3; $tra_ve_close = v } }
  gai.call('N1-CLOSE-4', 'close không sinh sự kiện', 'L3', 'đúng một sự kiện') { $moc = 3; $su_kien = :khong }
  gai.call('N1-CLOSE-5', 'close sinh hai sự kiện', 'L3', 'nhận được 2') { $moc = 3; $su_kien = :doi }
  CA_M = %i[layer style entities].freeze
  CA_M.each_with_index { |k, i| gai.call("N1-CLOSE-#{6 + i}", "sau close, riêng mốc #{k} vẫn khớp", 'L3', "vẫn còn hiệu lực (#{k})") { $moc = 3; $moc_sai = ->(lo, _, r) { lo == k.to_s && $goi.include?(:close) ? true : r } } }
  gai.call('N1-CLOSE-9', 'model mới sau close có một tag lạ', 'L3', 'Model mới không trống') { $moc = 3; $template = ->(m) { m.layers.add('La') } }
  $template = nil
  gai.call('N1-CLOSE-10', 'model mới sau close có từ điển khác model trống đầu phiên', 'L3', 'từ điển thuộc tính khác') { $moc = 3; $template = ->(m) { gan_td(m, 'temp', 'temp' => 0) unless m.attribute_dictionaries&.any? { |x| x.name == 'temp' }; (m.attribute_dictionaries || []).each { |x| x.h['GeoReferenceNorthAngle'] = 0.5 if x.name == 'GeoReference' } } }
  $template = nil
  thay(md, :close, ->(x) { r = g5_close(x); Sketchup.that.touch; r }) { gai.call('N1-CLOSE-11', 'model mới sau close đã bị đánh dấu sửa', 'L3', 'không ở model mới, trống') { $moc = 3 } }

  { 'true' => true, 'false' => false, '2' => 2, '0.0' => 0.0, 'chuỗi "0"' => '0' }.each_with_index { |(t, v), i| gai.call("N1-OPEN-#{i + 1}", "open_file trả về #{t}", 'L4', 'không phải mã thành công', 1) { $moc = 4; $ma_mo = v } }
  thay(Sketchup.singleton_class, :open_file, ->(p, **k) { g5_open_file(p, **k); nil }) { gai.call('N1-OPEN-6', 'open_file trả về nil', 'L4', 'không phải mã thành công', 1) { $moc = 4 } }
  gai.call('N1-OPEN-7', 'open_file mở ra đường dẫn khác', 'L4', 'Không mở') { $moc = 4; $khi_mo = ->(m, _) { m.instance_variable_set(:@path, 'C:/khac.skp') } }
  thay(Sketchup.singleton_class, :open_file, ->(p, **k) { $su_kien = :khong; r = g5_open_file(p, **k); $su_kien = nil; r }) { gai.call('N1-OPEN-8', 'open_file không sinh sự kiện', 'L3', 'đúng một sự kiện', 1) { $moc = 4 } }
  thay(Sketchup.singleton_class, :open_file, ->(p, **k) { $su_kien = :doi; r = g5_open_file(p, **k); $su_kien = nil; r }) { gai.call('N1-OPEN-9', 'open_file sinh hai sự kiện', 'L3', 'nhận được 2', 1) { $moc = 4 } }
  gai.call('N1-OPEN-10', 'modified? là true ngay khi mở', 'L2', 'đánh dấu sửa ngay khi mở', 1) { $moc = 4; $khi_mo = ->(m, _) { m.touch } }
  CA_M.each_with_index { |k, i| gai.call("N1-OPEN-#{11 + i}", "sau open_file, riêng mốc #{k} của model trống vẫn khớp", 'L3', "vẫn còn khớp (#{k})", 1) { $moc = 4; $moc_sai = ->(lo, _, r) { lo == k.to_s && $goi.include?(:open_file) ? true : r } } }
  gai.call('N1-OPEN-14', 'nội dung file mở lại khác lúc lưu', 'L2', 'S4: sai chữ ký', 1) { $moc = 4; $khi_mo = ->(m, _) { m.entities.to_a.grep(Sketchup::Group)[0].instance_variable_set(:@name, 'khac') } }
  gai.call('N1-OPEN-15', 'model mở lại khác tên model: chữ ký BASE không thấy, dữ liệu bổ sung phải thấy', 'L2', 'S7: dữ liệu bổ sung', 1) { $moc = 4; $khi_mo = ->(m, _) { m.instance_variable_set(:@name, 'khac') } }
  gai.call('N1-OPEN-16', 'definition chưa đặt bị thêm khi mở lại', 'L2', 'S7: dữ liệu bổ sung', 1) { $moc = 4; $khi_mo = ->(m, _) { m.definitions.add('La') } }

  # Hai lần đọc khác nhau: dừng ngay, không đọc lần ba, không đóng
  { 1 => 'trước khi lưu nháp', 2 => 'sau khi lưu nháp', 3 => 'trước save_copy', 4 => 'sau save_copy', 5 => 'trước thao tác sửa' }.each do |cap, luc|
    n = 0; m0 = nil
    thay(CT.singleton_class, :chup, ->(m) { r = g5_chup(m); n += 1; n == cap * 2 ? (m0 = Sketchup.that; $da_dong = []; $moc = $goi.size; r.merge('ma_doi_tuong' => [['x', []]])) : r }) do
      l, sau = chay_loi(%w[BASE-078 BASE-079]); d = dut(l); x = tep(l, 'BASE-078', '_dut.json')
      ok "N1-DOC-#{cap} Hai lần đọc #{luc} khác nhau: dừng, L3, không đọc lần ba, không đóng, không gọi API, ghi KHÔNG ỔN ĐỊNH", dung?(l) && d['loai'] == 'L3' && d['loi_goc'].include?('KHÔNG ỔN ĐỊNH') && n == cap * 2 && sau.zero? && $da_dong.empty? && m0.valid? && x['chan_doan']['khac_biet'].any? && l.ho_so.empty?, [n, sau, d].inspect
    end
  end
  n = 0; thay(L::ChuKy.singleton_class, :doc, ->(m) { r = g5_doc(m); gach(m.path).include?('/tam_') && (n += 1) == 2 ? r.merge('mat_roi' => r['mat_roi'].merge('khac' => ['La'])) : r }) { l, = chay_loi; ok 'N1-DOC-6 Hai lần đọc file mở lại khác nhau: dừng, L3, không đóng model', dung?(l) && dut(l)['loai'] == 'L3' && n == 2 && l.ho_so.empty? && gach(Sketchup.that.path).include?('/tam_') && Sketchup.that.valid?, [n, dut(l)].inspect }

  san; l = chup_(CHI); $goi.clear; m = Sketchup.that; thay(md, :axes, -> { raise 'hỏng' }) { UI.chay_het }
  ok 'N1-DOC-7 Đầu nhịp, model nghỉ có mục không đọc được: dừng ngay, chưa gọi API nào, không đóng', $goi.empty? && dut(l)['loi_goc'].include?('Model nghỉ đã bị thay đổi') && dut(l)['loi_goc'].include?('không đọc được') && m.valid? && l.ho_so.empty?, dut(l).inspect[0, 300]
  # DA_LUU về NHAP (mục 3.2.1). BASE-078 là ca DOILC
  c78 = %w[BASE-078 BASE-079].freeze
  sua_truoc = lambda do |ma, ten, loai, chua, toi_da, f|
    thay(L::Ghi.singleton_class, :chu_ky, ->(p, t) { r = g5_chu_ky(p, t); if p.end_with?('_truoc_chu_ky.json') then $moc = $goi.size; f.call(Sketchup.that) end; r }) { gai.call(ma, ten, loai, chua, toi_da, c78) {} }
  end
  sua_truoc.call('N1-VE-1', 'nội dung đổi sau khi lưu _truoc, trước thao tác sửa', 'L2', 'khác lúc vừa lưu', 1, ->(m) { m.entities.add_group })
  sua_truoc.call('N1-VE-2', 'GSU đổi sau khi lưu _truoc, trước thao tác sửa', 'L2', 'khác lúc vừa lưu', 1, ->(m) { gan_td(m, GSU, NG => 'khac', 'VersionKey' => 1000) })
  sua_truoc.call('N1-VE-3', 'đường dẫn đổi sau khi lưu _truoc', 'L3', 'Không chắc model', 0, ->(m) { m.instance_variable_set(:@path, 'C:/x.skp') })
  sua_truoc.call('N1-VE-4', 'model bị thay sau khi lưu _truoc', 'L3', 'Không chắc model', 0, ->(m) { p = gach(m.path); Sketchup.moi(p) })
  sau_sua = lambda do |ma, ten, chua, f|
    thay(L::ThucHien, :ap_dung, ->(*a) { r = a.size == 3 ? g5_ap_dung(a[0], a[1], a[2]) : g5_ap_dung(*a); $moc = $goi.size; f.call(Sketchup.that); r }) { gai.call(ma, ten, 'L2', chua, 1, c78) {} }
  end
  sau_sua.call('N1-VE-5', 'GSU đổi trong lúc sửa', 'GSU đổi trong lúc sửa', ->(m) { gan_td(m, GSU, NG => 'khac', 'VersionKey' => 1000) })
  sau_sua.call('N1-VE-6', 'GSU mất trong lúc sửa', 'GSU đổi trong lúc sửa', ->(m) { m.instance_variable_get(:@d).delete(GSU) })
  sau_sua.call('N1-VE-7', 'trục bị dời trong lúc sửa', 'trục đổi', ->(m) { m.axes.to_a[0] = P3[7, 0, 0] })
  sau_sua.call('N1-VE-8', 'đơn vị đổi trong lúc sửa', 'đơn vị đổi', ->(m) { m.options[0]['LengthUnit'] = 4 })
  sau_sua.call('N1-VE-9', 'scene thêm trong lúc sửa', 'scene đổi', ->(m) { m.pages.add('x') })
  sau_sua.call('N1-VE-10', 'mặt cắt thêm trong lúc sửa', 'mặt cắt đổi', ->(m) { m.entities.add_section_plane([0, 0, 1.0, 0.0]) })
  sau_sua.call('N1-VE-11', 'tên model đổi trong lúc sửa', 'tên hoặc mô tả đổi', ->(m) { m.name = 'x' })
  sau_sua.call('N1-VE-12', 'thân thang đổi ở ca DOILC', 'thân thang đổi', ->(m) { t = m.entities.grep(Sketchup::Group).find { |g| g.name == 'LQD_Stair' }; t.entities.erase_entities([t.entities.grep(Sketchup::Group).find { |g| !g.name.start_with?('Lan can') }]) })
  l, = chay_loi(%w[BASE-078]) {}; h = l.ho_so[0]; d = tep(l, 'BASE-078', '_delta.json'); nk = G.doc_jsonl(File.join(l.thu_muc('BASE-078'), 'BASE-078_su_kien.jsonl')).select { |x| x['dong'] == 'truoc' }.map { |x| x['lenh'] }
  ok 'N1-VE-13 Ca DOILC bình thường: A, B của hai file giữ riêng, GSU xuất hiện ở lần lưu đầu và giữ nguyên ở lần sau, đúng 8 lệnh API', h['sig01']['dat'] && d['file'].keys == %w[skp_truoc skp] && (ENV['LQD_META'] ? [3, 3] : [2, 3]) == d['file'].values.map { |x| x['dong'] } && d['truoc_va_sau_sua'].any? && nk == %w[save save_copy save_copy close open_file close open_file close] && h['vong_doi'] == %w[kiem trong nhap da_luu nhap da_luu dong trong mo dong trong mo dong trong], [h['vong_doi'], nk].inspect
  e = [[:nghi, :nhap], [:trong, :da_luu], [:da_luu, :mo], [:mo, :nhap], [:kiem, :nhap], [:nhap, :trong]].map { |a, b| don; L.instance_variable_set(:@buoc, a); begin; L.sang(b); nil; rescue L::LoiVongDoi => x; x; end }
  ok 'N1-VD-1 Chuyển sai sơ đồ đều bị chặn', e.all?
  don; e = begin; L.xin_model_dau!; Sketchup::Model.send(:remove_const, :LOAD_STATUS_SUCCESS_MORE_RECENT); [L.bat_dau_phien!, L.bat_dau_phien!] rescue $!; ensure Sketchup::Model.const_set(:LOAD_STATUS_SUCCESS_MORE_RECENT, 1); end
  ok 'N1-VD-2 Thiếu một mã thành công của open_file: không chạy', e.is_a?(L::LoiMoFile) && e.message.include?('1/2') && nha_het?
end

# ================= N2: nhận dạng =================
nhomn('N2') do
  dung = lambda { don; vao_tay; m = Sketchup.that; L.nhan_model(Sketchup.active_model, :nhap); [m, L.instance_variable_get(:@cua_minh)] }
  _, c = dung.call; ok 'N2-1 Ba mốc khớp, đúng đường dẫn, không sự kiện lạ: đúng model đó', L.nhan_dang(c) == :dung
  _, c = dung.call; Sketchup.moi; Sketchup.that.instance_variable_set(:@path, ''); c[:path] = L.chuan_path('C:/a.skp'); ok 'N2-3 Không mốc nào khớp, đường dẫn rỗng: đã thành model mới', L.nhan_dang(c) == :model_moi
  _, c = dung.call; c[:path] = L.chuan_path('C:/a.skp'); Sketchup.moi('C:/a.skp'); ok 'N2-2 Không mốc nào khớp, cùng đường dẫn: đã được mở lại', L.nhan_dang(c) == :mo_lai
  _, c = dung.call; c[:path] = L.chuan_path('C:/a.skp'); Sketchup.moi('C:/b.skp'); ok 'N2-4 Không mốc nào khớp, đường dẫn khác: model khác', L.nhan_dang(c) == :bi_thay
  %w[layer style entities].each_with_index do |k, i|
    _, c = dung.call; $moc_sai = ->(l, _, r) { l == k ? !r : r }; a = L.nhan_dang(c); $moc_sai = nil
    _, c = dung.call; c[:path] = ''; Sketchup.moi; $moc_sai = ->(l, _, r) { l == k ? true : r }; b = L.nhan_dang(c); $moc_sai = nil
    ok "N2-5#{%w[a b c][i]} Riêng mốc #{k} trái với hai mốc kia, cả khi model còn nguyên lẫn khi đã bị thay: không rõ", [a, b] == %i[khong_ro khong_ro], [a, b].inspect
  end
  m, c = dung.call; m.instance_variable_set(:@path, 'C:/a.skp'); ok 'N2-6 Ba mốc khớp nhưng sai đường dẫn: không rõ', L.nhan_dang(c) == :khong_ro
  _, c = dung.call; Sketchup.bao_su_kien('onOpenModel'); ok 'N2-7 Ba mốc khớp, đúng đường dẫn, nhưng có sự kiện lạ: không rõ', L.nhan_dang(c) == :khong_ro
  _, c = dung.call; Sketchup.quan_sat.each { |o| o.onActivateModel(Sketchup.active_model) }; ok 'N2-8 Sự kiện chuyển cửa sổ cũng là sự kiện lạ', L.nhan_dang(c) == :khong_ro
  ma = Dir[File.join(CC, 'ma', '*.rb')].map { |f| [File.basename(f), File.readlines(f, encoding: 'UTF-8').map { |x| x.sub(/(^|\s)#(?!\{).*/, '') }] }.to_h
  bat = ma.flat_map { |f, ds| ds.each_with_index.select { |x, _| x =~ /active_model\.(equal\?|valid\?)|\bm\.equal\?|doi_tuong\]|\.object_id/ }.map { |x, i| "#{f}:#{i + 1}: #{x.strip}" } }
  ok 'N2-9 Mã không dùng equal?, valid?, object_id của model để quyết định; object_id chỉ ở một chỗ chẩn đoán của lệnh 1', bat.size == 2 && bat.all? { |x| x.start_with?('thu_moi_truong.rb') }, bat.inspect
  don; che_do('dùng lại đối tượng model'); do_mt; a = Sketchup.active_model; Sketchup.moi; ok 'N2-10 Giả lập khớp số đo: đối tượng Model, object_id, valid? không đổi khi model bị thay', a.equal?(Sketchup.active_model) && a.object_id == Sketchup.active_model.object_id && a.valid?
end

# ================= N3: delta =================
nhomn('N3') do
  goc = lambda do |ma, ten, f, muc|
    l, = chay_loi { $khi_luu = ->(m, _) { f.call(m); $khi_luu = nil } }
    d = dut(l); x = tep(l, 'BASE-001', '_delta.json'); r = x && x['file']['skp']
    ok "#{ma} save_copy làm đổi #{ten}: L2, dừng, nêu trong _delta.json", dung?(l) && d['loai'] == 'L2' && r && !r['dat'] && r['ngoai_du_kien'] > 0 && r['khac_biet'].any? { |y| y['cho'].include?(muc) } && hs0(l)['trang_thai'] == 'KHÔNG ĐẠT' && !hs0(l)['sig01']['dat'], [d && d['loi_goc'], r && r['khac_biet'].map { |y| y['cho'] }.uniq].inspect[0, 500]
  end
  g0 = ->(m) { m.entities.grep(Sketchup::Group)[0] }
  [['tên model', ->(m) { m.instance_variable_set(:@name, 'x') }, 'ten_mo_ta'], ['camera', ->(m) { m.active_view.camera.eye = P3[1, 1, 1] }, 'camera'], ['trục', ->(m) { m.axes.to_a[0] = P3[7, 0, 0] }, 'truc'],
   ['đơn vị', ->(m) { m.options[0].h['LengthUnit'] = 4 }, 'don_vi'], ['bóng đổ', ->(m) { m.shadow_info.h['DisplayShadows'] = true }, 'bong'], ['kiểu hiển thị', ->(m) { m.rendering_options.h['RenderMode'] = 1 }, 'hien_thi'],
   ['ẩn hiện tag', ->(m) { m.layers[0].instance_variable_set(:@an, true) }, 'tag'], ['màu tag', ->(m) { m.layers[0].instance_variable_set(:@color, Sketchup::Color.new(1, 2, 3)) }, 'tag'],
   ['thêm vật liệu chưa dùng', ->(m) { m.materials.add('La') }, 'vat_lieu'], ['màu vật liệu', ->(m) { m.materials.to_a[0].instance_variable_set(:@color, Sketchup::Color.new(1, 2, 3)) }, 'vat_lieu'], ['thêm definition chưa đặt', ->(m) { m.definitions.add('La') }, 'dinh_nghia'],
   ['thêm scene', ->(m) { m.pages.add('x') }, 'scene'], ['thêm style', ->(m) { m.styles.them('x') }, 'style'], ['thêm mặt cắt', ->(m) { m.entities.add_section_plane([0, 0, 1.0, 0.0]) }, 'mat_cat'], ['cờ modified?', ->(m) { m.instance_variable_set(:@mod, false) }, 'modified'],
   ['từ điển ở tag', ->(m) { gan_td(m.layers[0], 'La', 'a' => 1) }, 'tu_dien'], ['từ điển ở vật liệu', ->(m) { gan_td(m.materials.to_a[0], 'La', 'a' => 1) }, 'tu_dien'], ['từ điển ở style', ->(m) { gan_td(m.styles.selected_style, 'La', 'a' => 1) }, 'tu_dien'],
   ['từ điển khác ở cấp model', ->(m) { gan_td(m, 'La', 'a' => 1) }, 'tu_dien'], ['thuộc tính của thang', ->(m) { g0[m].instance_variable_get(:@d)['LQD_Stair'].h['data'] = 'x' }, 'chu_ky'],
   ['persistent_id của một group', ->(m) { g0[m].instance_variable_set(:@pid, 9_999_999) }, 'ma_doi_tuong'], ['vị trí một đỉnh, 0,000001 inch', ->(m) { v = g0[m].entities.grep(Sketchup::Group)[0].entities.grep(Sketchup::Edge)[0].start; v.position = P3[v.position.x.to_f + 1e-6, v.position.y, v.position.z] }, 'chu_ky'],
   ['xóa một group con', ->(m) { g = g0[m].entities; x = g.grep(Sketchup::Group).last; g.list.delete(x); x.definition.instances.delete(x) }, 'chu_ky'], ['chữ ghi chú', ->(m) { m.entities.add_text('a', P3[0, 0, 0]) }, 'doi_tuong_phu']].each_with_index { |(t, f, muc), i| goc.call(format('N3-%02d', i + 1), t, f, muc) }
  thay(TT::Doc, :bong, -> { $goi.include?(:save_copy) && gach(@m.path).include?('/nhap_') ? raise('hỏng') : g5_bong }) { l, = chay_loi {}; ok 'N3-25 Có mục không đọc được ở B: không đạt, dừng', dung?(l) && %w[L2 L3].include?(dut(l)['loai']), dut(l).inspect[0, 300] }
  thay(SC, :chup_anh, ->(m, d, id) { r = g5_chup_anh(m, d, id); Sketchup.that.definitions.add('Cho').entities.add_line([0, 0, 0], [1, 0, 0]); r }) { goc.call('N3-26', 'một đỉnh trong definition CHƯA ĐẶT, không đổi ID nào', ->(m) { v = m.definitions.to_a.find { |x| x.name == 'Cho' }.entities.grep(Sketchup::Edge)[0].start; v.position = P3[0, 0, 0.5] }, 'dinh_nghia') }
  # Bảy dòng của bảng 5.3, gọi thẳng phép xét với bản chụp thật
  m = Sketchup::Model.new; nen = CT.chup(m)
  voi = lambda do |gsu, noi = nil| x = Marshal.load(Marshal.dump(Sketchup::Model.new)); [gsu, noi].each_with_index { |g, i| next unless g; o = i.zero? ? x : (x.definitions.add('D')); gan_td(o, GSU, g) }; x end
  chup2 = lambda do |a, b| y = CT.chup(voi.call(*a)); z = CT.chup(voi.call(*b)); [y, z].each { |s| s['ma_doi_tuong'] = nen['ma_doi_tuong']; s['dinh_nghia'] = nen['dinh_nghia'] }; CT.xet_delta(y, z) end
  dg = GOC_GSU; sai = { NG => 1, 'VersionKey' => 1000 }
  unless ENV['LQD_META']
    [[1, [nil], [nil], true], [2, [nil], [dg], true], [3, [dg], [dg], true], [4, [nil], [sai], false], [5, [dg], [dg.merge(NG => 'khac')], false], [5, [dg], [nil], false], [6, [sai], [sai], false], [7, [nil], [dg, dg], false], [7, [dg, dg], [dg, dg], false]].each_with_index do |(dong, a, b, dat), i|
      r = chup2.call(a, b); ok "N3-D#{i + 1} Bảng delta dòng #{dong}: #{dat ? 'đạt' : 'không đạt'}", r['dong'] == dong && r['dat'] == dat, r.reject { |k, _| k == 'khac_biet' }.inspect
    end
  end
  a = CT.chup(voi.call(nil)); b = CT.chup(voi.call(dg)); b['trang_thai'] = b['trang_thai'].merge('camera' => ['x']); r = CT.xet_delta(a, b)
  g = { 'khoa' => "#{GSU}.#{NG}", 'a' => CT::KHONG_CO, 'b' => 'x' }
  ok 'N3-D11 Chỉ tha đúng hai chỗ của GSU ở cấp model, khớp nguyên đường dẫn, và chỉ khi A không có', CT::CHO_GSU.all? { |c| CT.cho_gsu?(g.merge('cho' => c)) } && ["chu_ky / doi_tuong / 0 / thuoc_tinh / #{GSU}", "tu_dien / group 1 / #{GSU}", "tu_dien / model 1 / #{GSU} (trùng tên 2)", "tu_dien / model 10 / #{GSU}", GSU].none? { |c| CT.cho_gsu?(g.merge('cho' => c)) } && !CT.cho_gsu?(g.merge('cho' => CT::CHO_GSU[0], 'a' => 'cu'))
  a = CT.chup(voi.call(nil)); a['trang_thai'] = a['trang_thai'].merge('bong' => { TT::KHONG_DOC => 'x' }); r = CT.xet_delta(a, a); ok 'N3-D12 Một mục không đọc được ở CẢ A và B, giống hệt nhau: vẫn không đạt', !r['dat'] && r['ngoai_du_kien'] > 0
  a = CT.chup(voi.call(nil)); b = CT.chup(voi.call(dg)); b['trang_thai'] = b['trang_thai'].merge('camera' => ['x']); r = CT.xet_delta(a, b)
  ok 'N3-D10 GSU đúng khuôn kèm một thay đổi khác: không đạt, chỉ tha đúng phần GSU', !r['dat'] && r['ngoai_du_kien'] == 1 || !ENV['LQD_META'].nil?
end

# ================= N4: GSU =================
MAT = 'nguoi-that-9c41e7@"\\x'.freeze
nhomn('N4') do
  CR.quen_het; ['true', '{"', '":', 'Group'].each { |v| CR.nho(v) }; p = File.join(RA, 'j0.json'); G.json(p, 'dat' => true, 'loai' => 'Group', 'x' => [1, { 'k' => 'a true b' }]); x = begin; G.doc_json(p); rescue JSON::ParserError; nil; end
  ok 'N4-J0 Giá trị mật trùng cú pháp JSON: file vẫn đọc được, chữ trong giá trị được che, true vẫn là true', x && x['dat'] == true && x['x'][1]['k'] == 'a (đã che) b', x.inspect; CR.quen_het
  sai = { 'NguoiSua là số' => { NG => 5, 'VersionKey' => 1000 }, 'NguoiSua là nil' => { NG => nil, 'VersionKey' => 1000 }, 'thiếu LastModifiedByKey' => { 'VersionKey' => 1000 }, 'thiếu VersionKey' => { NG => '' }, 'VersionKey = 1001' => { NG => '', 'VersionKey' => 1001 },
          'VersionKey = 1000.0' => { NG => '', 'VersionKey' => 1000.0 }, 'VersionKey là chuỗi' => { NG => '', 'VersionKey' => '1000' }, 'thừa một khóa' => GOC_GSU.merge('KhoaLaBiMat' => 'giaTriLaBiMat'), 'rỗng' => {} }
  sai.each_with_index do |(t, h), i|
    $bat_con = true; $con = +''
    l, = chay_loi { $gsu_moi = h; if ENV['LQD_META'] then thay_san = h; $khi_luu = ->(m, _) { gan_td(m, GSU, thay_san) } end }
    $bat_con = false; ra = $con + $hop.join + G.liet_ke(l.dir).reject { |f| f =~ /\.(skp|rbz|png)\z/ }.map { |f| File.binread(File.join(l.dir, f)).force_encoding('UTF-8') }.join
    ok "N4-K#{i + 1} GSU sai khuôn (#{t}) sau save_copy: L2, dừng, không lộ khóa thừa hay giá trị", dung?(l) && dut(l)['loai'] == 'L2' && !hs0(l)['sig01']['dat'] && !ra.include?('KhoaLaBiMat') && !ra.include?('giaTriLaBiMat'), dut(l)['loi_goc']
  end
  # Sai khuôn CÓ SẴN trong A và giữ nguyên ở B: phép so A với B không thấy gì, chỉ phép kiểm khuôn bắt được.
  # Cần cho META, nơi GSU đã có từ trước: ở N4-K, phép so A với B đã chặn trước phép kiểm khuôn
  ly_khuon = [/LastModifiedByKey sai kiểu/, /LastModifiedByKey sai kiểu/, /thiếu khóa LastModifiedByKey/, /thiếu khóa VersionKey/, /VersionKey sai kiểu/, /VersionKey sai kiểu/, /VersionKey sai kiểu/, /thừa 1 khóa/, /thiếu khóa LastModifiedByKey/]
  sai.each_with_index do |(t, h), i|
    thay(SC, :chup_anh, ->(m, d, id) { r = g5_chup_anh(m, d, id); gan_td(Sketchup.that, GSU, h); r }) do
      l, = chay_loi {}; ok "N4-S#{i + 1} GSU sai khuôn (#{t}) có sẵn trong A: dòng 6, dừng, nêu đúng lý do về khuôn", dung?(l) && dut(l)['loai'] == 'L2' && tep(l, 'BASE-001', '_delta.json')['file']['skp']['dong'] == 6 && dut(l)['loi_goc'] =~ ly_khuon[i] ? true : false, dut(l).inspect[0, 400]
    end
  end
  # Giá trị trùng với chữ hoặc cú pháp JSON không được làm hỏng file bằng chứng
  ['true', 'null', '","dat":"', 'khoa', 'String', '1000'].each_with_index { |v, i| l, = chay_loi { $gsu_moi = { NG => v, 'VersionKey' => 1000 }; $khi_luu = ->(m, _) { gan_td(m, GSU, NG => v, 'VersionKey' => 1001) } }; x = Dir.glob("#{l.dir}/**/*.json*").map { |f| (f.end_with?('l') ? G.doc_jsonl(f) : G.doc_json(f)) && nil rescue File.basename(f) }.compact; ok "N4-J#{i + 1} Giá trị GSU là #{v.inspect}: mọi file JSON vẫn đọc được, vẫn dừng vì sai khuôn", x.empty? && dung?(l), [x, dut(l) && dut(l)['loi_goc']].inspect }
  l, = chay_loi { $khi_luu = ->(m, _) { m.them_gsu; m.attribute_dictionaries.find { |x| x.name == GSU }.con = [Sketchup::Dict.new('con')] } }; ok 'N4-K10 GSU có từ điển con: L2, dừng', dung?(l) && dut(l)['loi_goc'].include?('từ điển con')
  # Đặt đúng khuôn nhưng sai chỗ
  thang = ->(m) { m.entities.grep(Sketchup::Group)[0] }
  cho = { 'definition' => ->(m) { thang[m].definition }, 'group' => thang, 'group lồng trong' => ->(m) { thang[m].entities.grep(Sketchup::Group)[0] }, 'mặt' => ->(m) { thang[m].entities.grep(Sketchup::Group)[0].entities.grep(Sketchup::Face)[0] },
          'cạnh' => ->(m) { thang[m].entities.grep(Sketchup::Group)[0].entities.grep(Sketchup::Edge)[0] }, 'vật liệu' => ->(m) { m.materials.to_a[0] }, 'tag' => ->(m) { m.layers[0] }, 'style' => ->(m) { m.styles.selected_style } }
  cho.each_with_index do |(t, f), i|
    # có sẵn trong A: gài lúc chụp ảnh, trước A
    thay(SC, :chup_anh, ->(m, d, id) { r = g5_chup_anh(m, d, id); gan_td(f.call(Sketchup.that), GSU, GOC_GSU); r }) { l, = chay_loi {}; ok "N4-A#{i + 1} GSU đúng khuôn ở #{t}, CÓ SẴN trong A: vẫn không đạt, dòng 7, dừng", dung?(l) && dut(l)['loai'] == 'L2' && tep(l, 'BASE-001', '_delta.json')['file']['skp']['dong'] == 7 && dut(l)['loi_goc'].include?('chỉ được phép ở cấp model'), dut(l).inspect[0, 300] }
    l, = chay_loi { $khi_luu = ->(m, _) { gan_td(f.call(m), GSU, GOC_GSU) } }; ok "N4-B#{i + 1} GSU ở #{t}, chỉ trong B: không đạt, dừng", dung?(l) && dut(l)['loai'] == 'L2' && dut(l)['loi_goc'].include?('chỉ được phép ở cấp model'), dut(l).inspect[0, 300]
    l, = chay_loi { $khi_mo = ->(m, _) { gan_td(f.call(m), GSU, GOC_GSU) } }; ok "N4-R#{i + 1} GSU ở #{t}, chỉ trong file mở lại: không đạt, dừng", dung?(l) && dut(l)['loai'] == 'L2' && dut(l)['loi_goc'].include?('S5: GSU sai quy tắc'), dut(l).inspect[0, 300]
  end
  thay(SC, :chup_anh, ->(m, d, id) { r = g5_chup_anh(m, d, id); mm = Sketchup.that; gan_td(mm.entities.add_instance(mm.definitions.add('C'), Geom::Transformation.new), GSU, GOC_GSU); r }) { l, = chay_loi {}; ok 'N4-A9 GSU ở component, có sẵn trong A: không đạt', dung?(l) && dut(l)['loi_goc'].include?('ở component') }
  thay(SC, :chup_anh, ->(m, d, id) { r = g5_chup_anh(m, d, id); mm = Sketchup.that; gan_td(mm.pages.add('S'), GSU, GOC_GSU); r }) { l, = chay_loi {}; ok 'N4-A10 GSU ở scene, có sẵn trong A: không đạt', dung?(l) && dut(l)['loi_goc'].include?('ở scene') }
  # Giá trị không rỗng
  l, = chay_loi(%w[BASE-001 BASE-078]) { $gsu_moi = { NG => MAT, 'VersionKey' => 1000 } }; ok 'N4-V1 LastModifiedByKey có giá trị, giữ nguyên suốt: đạt cả ca thường và ca có _truoc', l.ho_so.map { |h| h['sig01']['dat'] } == [true, true] && $hop[0].include?('Xong.'), $hop.inspect[0, 400]
  { 'giá trị khác' => { NG => 'khac', 'VersionKey' => 1000 }, 'mất hẳn' => nil, 'chuỗi rỗng thành nil' => { NG => nil, 'VersionKey' => 1000 } }.each_with_index do |(t, h), i|
    l, = chay_loi { $khi_mo = ->(m, _) { h ? gan_td(m, GSU, h) : m.instance_variable_get(:@d).delete(GSU) } }
    ok "N4-V#{i + 2} GSU của file mở lại #{t}: S5 không đạt, dừng", dung?(l) && dut(l)['loai'] == 'L2' && dut(l)['loi_goc'].include?('S5'), dut(l)['loi_goc']
  end
  n = 0; l, = chay_loi(%w[BASE-078]) { $khi_luu = ->(m, _) { n += 1; gan_td(m, GSU, NG => 'khac', 'VersionKey' => 1000) if n == 2 } }; ok 'N4-V5 GSU đổi giá trị ở lần save_copy thứ hai: dòng 5, dừng', dung?(l) && tep(l, 'BASE-078', '_delta.json')['file']['skp']['dong'] == 5
  l, = chay_loi(%w[BASE-087]) {}; ok 'N4-C7a BASE-087 khi definitions.load không mang GSU: đạt', l.ho_so[0]['sig01']['dat']
  l, = chay_loi(%w[BASE-087 BASE-088]) { $gsu_save_as = true }; ok 'N4-C7b BASE-087 khi definitions.load mang GSU vào definition: không đạt, dừng lượt', dung?(l) && dut(l)['loai'] == 'L2' && dut(l)['loi_goc'].include?('ở definition'), dut(l).inspect[0, 300]
  # Khuôn model trống không bị nới theo
  don; vao_tay; gan_td(Sketchup.that, GSU, GOC_GSU); ok 'N4-T1 GSU có LastModifiedByKey rỗng ở model TRỐNG: vẫn bị coi là không trống, khuôn cũ không đổi', L::ModelDau.ly_do(Sketchup.active_model).any? { |x| x.include?(GSU) }
  don
end

# ================= N5: cửa ra =================
def quet_mat(dir, them = []) Dir.glob("#{dir}/**/*").select { |f| File.file?(f) && f !~ /\.(skp|skb|rbz)\z/ }.map { |f| [f, File.binread(f)] } + them.each_with_index.map { |t, i| ["ra #{i}", t.dup.force_encoding('BINARY')] } end
nhomn('N5') do
  mat = [MAT, 'Nguyễn Văn Bí Mật', 'a1b2c3d4-e5f6-7890-abcd-ef0123456789', "xuong\ndong bi mat"]
  dang = ->(v) { [v, JSON.generate([v])[2..-3], v.inspect[1..-2], JSON.generate(v.unpack('U*').map { |c| c > 127 ? format('\\u%04x', c) : c.chr }.join)[1..-2], Digest::SHA256.hexdigest(v), Digest::SHA256.hexdigest(v)[0, 12], [v].pack('m0')].map { |x| x.dup.force_encoding('BINARY') }.uniq }
  soi = ->(ds, v) { ds.flat_map { |f, t| dang.call(v).select { |x| t.include?(x) }.map { |x| "#{File.basename(f)}: #{x[0, 20]}" } } }
  mat.each_with_index do |v, i|
    $con = +''; $bat_con = true
    l, = chay_loi(%w[BASE-001 BASE-078 BASE-082]) { $gsu_moi = { NG => v, 'VersionKey' => 1000 } }; ds = quet_mat(l.dir, [$con, $hop.join("\n"), Sketchup.status_text.to_s])
    ok "N5-1#{%w[a b c d][i]} Lượt đạt, giá trị #{i.zero? ? 'có ký tự đặc biệt' : %w[x tiếng-Việt dạng-UUID nhiều-dòng][i]}: không có ở file, Console, hộp thoại, dưới mọi dạng viết và mã băm", l.ho_so.count { |h| h['sig01']['dat'] } == 3 && soi.call(ds, v).empty? && ds.size > 30, soi.call(ds, v).first(5).inspect
    %w[dong_5 r_khac loi_doc].each_with_index do |kieu, j|
      $con = +''
      l, = chay_loi(%w[BASE-078]) do
        $gsu_moi = { NG => v, 'VersionKey' => 1000 }
        n = 0
        $khi_luu = ->(m, _) { n += 1; gan_td(m, GSU, NG => "#{v}2", 'VersionKey' => 1000, "khoa #{v}" => v) if n == 2 } if kieu == 'dong_5'
        $khi_mo = ->(m, _) { gan_td(m, GSU, NG => "#{v}3", 'VersionKey' => v) } if kieu == 'r_khac'
        $khi_mo = ->(_, _) { raise ArgumentError, "không đọc được #{GSU}: #{v}" } if kieu == 'loi_doc'
      end
      ds = quet_mat(l.dir, [$con, $hop.join("\n")])
      ok "N5-2#{%w[a b c d][i]}#{j + 1} Lượt hỏng (#{kieu}): không lộ trong bằng chứng, chẩn đoán, thông báo", dung?(l) && soi.call(ds, v).empty?, soi.call(ds, v).first(5).inspect
    end
    $bat_con = false
  end
  # LastModifiedByKey ở từ điển khác, và ở model của người dùng
  thay(SC, :chup_anh, ->(m, d, id) { r = g5_chup_anh(m, d, id); gan_td(Sketchup.that.entities.grep(Sketchup::Group)[0], 'Khac', NG => MAT, 'x' => 1); r }) { l, = chay_loi {}; ds = quet_mat(l.dir, $hop); ok 'N5-3 Khóa LastModifiedByKey nằm trong một từ điển khác: vẫn bị che ở chữ ký và mọi file', soi.call(ds, MAT).empty? && File.read(File.join(l.thu_muc('BASE-001'), 'BASE-001_chu_ky.json')).include?('(đã che, String)'), soi.call(ds, MAT).inspect }
  $con = +''; $bat_con = true; don; gan_td(Sketchup.that, GSU, NG => MAT, 'VersionKey' => 1000, 'KhoaRieng' => 'GiaTriRieng'); $sua.nil?; $hop.clear; L.chup(A, chi: CHI); $bat_con = false
  ok 'N5-4 Model của người dùng có GSU thừa khóa: từ chối, không nêu tên khóa thừa hay giá trị', $hop[0].include?('thừa 1 khóa') && ($hop.join + $con) !~ /KhoaRieng|GiaTriRieng|nguoi-that/, $hop.inspect
  l, = chay_loi { $khi_mo = ->(_, _) { raise ArgumentError, 'lỗi thường, không nhắc từ điển' } }; ok 'N5-5 Lỗi không liên quan GSU: thông báo gốc được giữ', dut(l)['loi_goc'].include?('lỗi thường, không nhắc từ điển')
  # Từng lớp che, thử riêng: giá trị quá ngắn hoặc không phải chuỗi thì chỉ có lớp che theo cấu trúc
  CR.quen_het; ra = ->(x) { JSON.generate(CR.sach(x)) }
  ok 'N5-S1 Che theo cấu trúc: giá trị 2 ký tự, số, mảng trong từ điển GSU và khóa thừa', (x = ra.call('n' => { GSU => { NG => 'q7', 'VersionKey' => 1000, 'kz' => 987_654, 'ky' => ['q8'] } })) !~ /q7|987654|q8|"kz"|"ky"/ && x.include?('(đã che, String)') && x.include?('1000'), x
  ok 'N5-S2 Che theo cấu trúc: giá trị trong danh sách khác biệt, mọi kiểu khóa', [["#{GSU}.#{NG}", 'q7'], ["#{GSU}.kz", 987_654], ["Khac.#{NG}", 'q7'], ["#{GSU}.VersionKey", 424_242]].all? { |k, v| ra.call([{ 'cho' => 'MODEL', 'khoa' => k, 'a' => v, 'b' => CT::GiaTri.new('String', 'q9') }]) !~ /q7|987654|q9|424242|kz/ }
  ok 'N5-S3 VersionKey đúng 1000 thì được ghi, để người đọc thấy đúng khuôn', CR.sach('khoa' => "#{GSU}.VersionKey", 'a' => CT::KHONG_CO, 'b' => CT::GiaTri.new('Integer', 1000)).values_at('a', 'b') == [CT::KHONG_CO, 1000]
  ok 'N5-S4 Lỗi lạ có nhắc GSU với giá trị CHƯA TỪNG đọc: ẩn cả câu, giữ loại lỗi', (x = CR.loi(ArgumentError.new("bad #{GSU} zz-la-hoac"))) == "ArgumentError: #{CR::CAU_AN}" && CR.loi(ArgumentError.new("#{NG.downcase}=zz-la-hoac")) !~ /zz-la/, x
  # Quét mã nguồn: không có đường ghi tắt
  ma = Dir[File.join(CC, 'ma', '*.rb')].map { |f| [File.basename(f), File.readlines(f, encoding: 'UTF-8').map { |x| x.sub(/(^|\s)#(?!\{).*/, '') }] }.to_h
  tim = ->(re, tru = []) { ma.reject { |f, _| f == 'cua_ra.rb' }.flat_map { |f, ds| ds.each_with_index.select { |x, _| x =~ re }.map { |x, i| "#{f}:#{i + 1} #{x.strip}" } }.reject { |x| tru.any? { |t| x.include?(t) } } }
  a = tim.call(/\bputs\b|\bprint\b|\bwarn\b|\$stdout|\$stderr|UI\.messagebox|UI\.inputbox|status_text\s*=|\bpp?\s+[a-z"]/, ['UI.method(:messagebox)'])
  b = tim.call(/File\.(open|write|binwrite|new)|IO\.(write|binwrite)|\.syswrite|FileUtils\.(mv|touch)/, ['lqd_base_#{ten}.lock'])
  c = tim.call(/e\.message|loi\.message|\.full_message|e\.inspect|\$!\.message/)
  ok 'N5-6 Mã nguồn: ngoài cua_ra.rb không nơi nào ghi Console, hộp thoại, thanh trạng thái', a.empty?, a.inspect
  ok 'N5-7 Mã nguồn: ngoài cua_ra.rb không nơi nào mở file để ghi, trừ file khóa rỗng', b.empty?, b.inspect
  ok 'N5-8 Mã nguồn: không nơi nào lấy thẳng thông báo ngoại lệ, đều qua CuaRa.loi', c.empty?, c.inspect
  ok 'N5-9 GSU không nằm trong bộ so chung: chữ ký so vẫn báo khác khi GSU khác', (x = ->(v) { { 'mat_roi' => { 'dinh' => [], 'canh' => [], 'mat' => [], 'khac' => [], 'thuoc_tinh_canh_mat' => [] }, 'doi_tuong' => [], 'hinh' => {}, 'vat_lieu' => {}, 'thuoc_tinh_model' => { GSU => { NG => v, 'VersionKey' => 1000 } } } }; L::ChuKy.so(x['a'], x['b']).size == 1 && !File.read(File.join(CC, 'ma', 'chu_ky.rb')).include?("GSU_Contributors"))
  don
end

# ================= N6: mã hình sau khi che =================
nhomn('N6') do
  vo = { 'dinh' => [[0.0, 0.0, 0.0], [1.0, 0.0, 0.0]], 'canh' => [[0, 1, 0, 0, 0, 'L']], 'mat' => [], 'khac' => [], 'thuoc_tinh_canh_mat' => [] }
  ck = ->(h) { { 'mat_roi' => vo.merge('dinh' => [], 'canh' => []), 'doi_tuong' => [{ 'loai' => 'Group', 'ten' => 'g', 'tag' => 'L', 'vat_lieu' => nil, 'an' => false, 'khoa' => false, 'phep' => L::ChuKy::DON_VI, 'thuoc_tinh' => {}, 'hinh' => 'x', 'con' => [] }], 'hinh' => { 'x' => h }, 'vat_lieu' => {}, 'thuoc_tinh_model' => {} } }
  a, b = ck[vo], ck[vo.merge('dinh' => [[0.0, 0.0, 0.0], [2.0, 0.0, 0.0]])]
  ca, cb = [a, b].map { |x| JSON.parse(JSON.generate(CR.che_ck(x))) }
  ok 'N6-1 Hai file có hình khác nhau nhưng cùng mã cũ: sau khi che mã khác nhau, bộ so thấy khác', ca['hinh'].keys != cb['hinh'].keys && L::ChuKy.so(ca, cb).any?
  ok 'N6-2 Mã trong file đúng là SHA256 của nội dung ĐÃ CHE', ca['hinh'].all? { |m, h| m == Digest::SHA256.hexdigest(JSON.generate(h))[0, 20] }
  bm = ->(v) { ck[vo.merge('thuoc_tinh_canh_mat' => [{ GSU => { NG => v, 'VersionKey' => 1000 } }])] }; x, y = %w[bimat1 bimat2].map { |v| CR.che_ck(bm[v]) }
  ok 'N6-3 Hình chỉ khác nhau ở giá trị bí mật: mã trong file giống nhau, tức là mã không mang dấu vết giá trị', x['hinh'].keys == y['hinh'].keys && !JSON.generate(x).include?('bimat')
  e = begin; CR.che_ck(ck[vo].merge('hinh' => {})); rescue L::LoiCongCu => z; z; end; ok 'N6-4 Nút trỏ tới hình không có trong bảng: báo lỗi, không ghi file', e.is_a?(L::LoiCongCu) && e.message.include?('không có trong bảng')
  goc = Marshal.dump(a); CR.che_ck(a); ok 'N6-5 Che không làm đổi dữ liệu gốc trong bộ nhớ', Marshal.dump(a) == goc
end

# ================= N7: loại lỗi và điều kiện qua ca =================
nhomn('N7') do
  hong = ->(*) { raise 'plugin hỏng' }
  thay(L::ThucHien, :dung, hong) { l, = chay_loi {}; h = l.ho_so; ok 'N7-1 Plugin không dựng được: L1, đủ chín điều kiện, chạy tiếp ca sau, không báo đạt', h.map { |x| [x['trang_thai'], x['loai_loi'], x['sig01']['dat']] } == [['LỖI', 'L1', false]] * 2 && h.all? { |x| x['dieu_kien_l1'].size == 8 && x['dieu_kien_l1'].values.all? && x['vong_doi'] == %w[kiem trong nhap dong trong] } && tep(l, 'BASE-001', '_loi.json')['loi'].include?('plugin hỏng') && $hop[0].include?('Xong. Đã chụp 0/96'), [h.map { |x| x['dieu_kien_l1'] }, $hop].inspect[0, 700] }
  thieu = lambda do |ma, ten, chua, &b|
    thay(L::ThucHien, :dung, hong) { l = nil; b.call(-> { l, = chay_loi {} }); x = dut(l); hs = l.ho_so; ok "#{ma} L1 nhưng #{ten}: dừng cả lượt, không sang ca sau", dung?(l) && hs.size <= 1 && !File.exist?(l.thu_muc('BASE-002')) && x['loi_goc'].include?(chua) && %w[L2 L3 L4].include?(x['loai']), [x && x.values_at('loai', 'loi_goc'), hs.size].inspect }
  end
  thieu.call('N7-2', '(1) bằng chứng của ca lỗi không ghi đủ', '1. bằng chứng') { |c| thay(L::Ghi.singleton_class, :json, ->(p, d) { p.end_with?('_loi.json') ? g5_json(p, d.merge('loi' => 'x')) : g5_json(p, d) }, &c) }
  thieu.call('N7-3', '(2) không chắc quyền sở hữu khi đóng', 'Không chắc model') { |c| thay(L::BienPlugin.singleton_class, :tra, -> { m = Sketchup.that; m.entities.add_group if gach(m.path).include?('/nhap_') && !@da; @da = true; g5_tra }) { L::BienPlugin.instance_variable_set(:@da, false); c.call } }
  thieu.call('N7-4', '(3) model mới sau khi đóng không trống', 'Model mới không trống') { |c| that = method(:chay_loi); $sau_san = true; thay(Sketchup::Model, :close, ->(x) { r = g5_close(x); Sketchup.that.layers.add('La') if L.luot; r }, &c); _ = that }
  thieu.call('N7-5', '(4) một mốc của model mới không khớp', 'model') { |c| thay(SC, :kiem_sau_ca, ->(tt) { r = g5_kiem_sau_ca(tt); $moc_sai = ->(l, _, y) { l == 'style' ? false : y }; r }, &c); $moc_sai = nil }
  thieu.call('N7-6', '(5) có tệp lạ trong thư mục tạm', 'tệp lạ') { |c| thay(SC, :ghi_loi_l1, ->(tt) { File.write(File.join(L.tam, 'cua_ai.txt'), 'x'); g5_ghi_loi_l1(tt) }, &c); ok 'N7-6b Tệp lạ được để nguyên, không bị xóa', Dir.glob("#{TAM.call[0]}/cua_ai.txt").size == 1 }
  thieu.call('N7-7', '(6) tệp tạm của ca không xóa được', 'tệp tạm') { |c| $giu = true; thay(SC, :ghi_loi_l1, ->(tt) { $cam_xoa = ->(f) { f.include?('/nhap_') }; g5_ghi_loi_l1(tt) }, &c); $cam_xoa = nil }
  thieu.call('N7-8', '(7) hộp thoại của plugin chưa trả lại', 'hộp thoại') { |c| cu = Sketchup.method(:read_default); thay(SC, :ghi_loi_l1, ->(tt) { Sketchup.define_singleton_method(:read_default) { |*| 'x' }; g5_ghi_loi_l1(tt) }, &c); Sketchup.define_singleton_method(:read_default, cu) }
  thieu.call('N7-9', '(7) công cụ Ruby còn bật', 'công cụ') { |c| thay(SC, :ghi_loi_l1, ->(tt) { $cong_cu = 'RubyTool'; g5_ghi_loi_l1(tt) }, &c); $cong_cu = nil }
  thieu.call('N7-10', '(8) biến plugin không trả lại được', 'biến plugin') { |c| thay(BP.singleton_class, :lech, -> { L.luot && gach(Sketchup.that.path).include?('/nhap_') ? ['PickTool.@@last còn khác'] : g5_lech }, &c) }
  n = 0; thieu.call('N7-11', '(9) hai lần chụp lại model nghỉ khác nhau', 'KHÔNG ỔN ĐỊNH') { |c| thay(SC, :kiem_hai_lan!, ->(a, b, luc) { L.luot && L.luot.ho_so.size == 1 ? g5_kiem_hai_lan!(a, b.merge('camera' => 1), luc) : g5_kiem_hai_lan!(a, b, luc) }, &c); n }
  # Phân loại
  bang = { L::LoiSoHuu => 'L3', L::LoiVongDoi => 'L3', L::LoiKhongOnDinh => 'L3', L::LoiDongModel => 'L4', L::LoiLuu => 'L4', L::LoiMoFile => 'L4', L::LoiBangChung => 'L2', L::LoiNhatKy => 'L2', L::LoiBienPlugin => 'L2', L::GiaoDien::LoiGiaoDien => 'L2', RuntimeError => 'L1', NotImplementedError => 'L1', Interrupt => 'L5', SystemExit => 'L5' }
  ok 'N7-12 Mỗi loại lỗi xếp đúng L1 đến L5', bang.all? { |k, v| L.loai_loi(k.new('x')) == v }, bang.map { |k, v| [k, L.loai_loi(k.new('x')), v] }.select { |x| x[1] != x[2] }.inspect
  thay(SC, :ghi_ho_so, ->(*) { raise IOError, 'đĩa đầy' }) { l, = chay_loi {}; ok 'N7-15 Lỗi thường ở bước ghi hồ sơ, không có loại riêng: coi là L3, dừng, không có hồ sơ', dung?(l) && dut(l)['loai'] == 'L3' && l.ho_so.empty? && tep(l, 'BASE-001', '_dut.json') }
  # Ca KHÔNG ĐẠT không được coi là đã xong khi chạy tiếp
  l, = chay_loi { $khi_luu = ->(m, _) { m.instance_variable_set(:@name, 'x') } }; $khi_luu = nil; $hop.clear; don; do_mt unless L.moi_truong_da_dat?; $hop.clear; L.tiep_tuc(l.dir); nhip(2); L.dung; UI.chay_het
  ok 'N7-13 Chạy tiếp lượt đã dừng vì L2: chụp lại ca đó, thư mục cũ được giữ lại, nhật ký API đánh số tiếp', l.ho_so[0]['trang_thai'] == 'ĐÃ CHỤP' && File.directory?("#{l.thu_muc('BASE-001')}.loi_1") && NK.kiem(NK.cac_file(l.dir)).empty? && G.doc_jsonl(File.join(l.thu_muc('BASE-001'), 'BASE-001_su_kien.jsonl'))[0]['so'] > 1, [$hop, NK.kiem(NK.cac_file(l.dir))].inspect
  l, = chay_loi {}; ok 'N7-14 Lượt đạt: không có file _dut.json, _loi.json', Dir.glob("#{l.dir}/**/*{_dut,_loi}.json").empty? && l.ho_so.all? { |h| h['sig01']['dat'] }
end

# ================= N8: không cắt =================
nhomn('N8') do
  thay(SC, :chup_anh, ->(m, d, id) { r = g5_chup_anh(m, d, id); 5000.times { |i| Sketchup.that.set_attribute('Nhieu', format('k%04d', i), i) }; r }) do
    l, = chay_loi(%w[BASE-001]) { $khi_mo = ->(m, _) { h = m.attribute_dictionaries.find { |x| x.name == 'Nhieu' }.h; h.each_key { |k| h[k] += 1 } } }
    x = tep(l, 'BASE-001', '_mo_lai.json')['file']['skp']; h = l.ho_so[0]['sig01']['mo_lai']['skp']
    ok 'N8-1 5000 khác biệt khi mở lại: _mo_lai.json ghi đủ 5000 ở cả hai phép so, hồ sơ ghi đúng số', x['khac_biet'].size == 5000 && x['khac_biet_bo_nho'].size == 5000 && h['khac_biet'] == 5000 && dung?(l), [x['khac_biet'].size, h['khac_biet']].inspect
    l, = chay_loi(%w[BASE-001]) { $khi_luu = ->(m, _) { h = m.attribute_dictionaries.find { |y| y.name == 'Nhieu' }.h; h.each_key { |k| h[k] += 1 } } }
    y = tep(l, 'BASE-001', '_delta.json')['file']['skp']; ok 'N8-2 5000 khóa đổi trong lúc save_copy: _delta.json ghi đủ, tính lại độc lập vẫn không đạt', y['ngoai_du_kien'] == 10_000 && y['khac_biet'].size >= 10_000 && L.tinh_lai_delta(y).any?, y['khac_biet'].size.inspect
  end
  ma = Dir[File.join(CC, 'ma', '*.rb')].flat_map { |f| File.readlines(f, encoding: 'UTF-8').each_with_index.map { |x, i| ["#{File.basename(f)}:#{i + 1}", x] } }.select { |_, x| x =~ /khac_biet.*\.first\(|kb\.first|so\.first\(\d/ }
  ok 'N8-3 Mã nguồn: chỗ duy nhất rút gọn khác biệt là báo cáo .md của lệnh 7, có ghi còn bao nhiêu dòng', ma.size == 1 && ma[0][0].start_with?('dieu_phoi.rb') && File.read(File.join(CC, 'ma', 'dieu_phoi.rb')).include?('dòng, đủ ở doi_chieu.json'), ma.inspect
end

# ================= N9: cô lập giữa hai ca =================
nhomn('N9') do
  de_lai = lambda do |ma, ten, chua, f, don_lai = nil|
    n = 0
    thay(SC, :kiem_sau_ca, ->(tt) { f.call if (n += 1) == 1; tt[:bien] = nil; g5_kiem_sau_ca(tt) }) { l, = chay_loi {}; x = dut(l); ok "#{ma} Ca trước để lại #{ten}: phát hiện, dừng, không sang ca sau", x && x['loi_goc'].include?(chua) && l.ho_so.size == 1 && !File.exist?(l.thu_muc('BASE-002')) && $hop[0].include?('CHƯA hoàn thành'), [x && x['loi_goc'], $hop].inspect[0, 400] }
  ensure
    don_lai&.call
  end
  de_lai.call('N9-1', 'tệp lạ trong thư mục tạm', 'tệp lạ', -> { File.write(File.join(L.tam, 'la.skp'), 'x') })
  de_lai.call('N9-2', 'tệp tạm trong sổ chưa xóa', 'tệp tạm chưa xóa', -> { File.write(L.dang_ky(L.ten_tam('nhap')), 'x') })
  de_lai.call('N9-3', 'vùng chọn', 'vùng chọn', -> { Sketchup.that.selection.add(1) })
  de_lai.call('N9-4', 'công cụ Ruby đang bật', 'công cụ Ruby', -> { $cong_cu = 'RubyTool' })
  de_lai.call('N9-5', 'PickTool.@@last', '@@last', -> { LQD_Stair::PickTool.class_variable_set(:@@last, { a: 1 }) })
  de_lai.call('N9-6', 'LQD_Stair.@rail_stair', '@rail_stair', -> { LQD_Stair.instance_variable_set(:@rail_stair, Sketchup::Group.allocate) })
  de_lai.call('N9-7', 'cửa sổ lan can của plugin', '@rail_dialog', -> { LQD_Stair.instance_variable_set(:@rail_dialog, Object.new) }, -> { LQD_Stair.remove_instance_variable(:@rail_dialog) })
  cu = UI.method(:inputbox); de_lai.call('N9-8', 'hàm hộp thoại bị thay', 'hộp thoại', -> { UI.define_singleton_method(:inputbox) { |*| 1 } }, -> { UI.define_singleton_method(:inputbox, cu) })
  thay(SC, :kiem_lai_plugin, ->(lu) { File.write(File.join(L.tam, 'la.txt'), 'x'); g5_kiem_lai_plugin(lu) }) { l, = chay_loi {}; ok 'N9-11 Tệp lạ xuất hiện ở bước cuối lượt: báo CHƯA dọn sạch, không báo Xong, tệp lạ còn nguyên', $hop[0].include?('CHƯA dọn sạch') && !$hop[0].include?('Xong.') && $hop[0].include?('la.txt'), $hop.inspect }
  l, = chay_loi(%w[BASE-087 BASE-093]) {}; tv = Dir.children(File.join(l.dir, 'thu_vien_rieng')).sort
  ok 'N9-9 Hai ca dùng mẫu cùng tên "Song A": mỗi ca một thư viện riêng theo ID, cả hai đạt và tái hiện đúng', tv == %w[BASE-087 BASE-093] && l.ho_so.all? { |h| h['sig01']['dat'] && h['bang_chung']['tai_hien'] }, [tv, l.ho_so.map { |h| h['bang_chung'] }].inspect
  thay(MT.singleton_class, :extension_la, -> { L.luot && L.luot.ho_so.size == 1 ? 1 : 0 }) { l, = chay_loi {}; ok 'N9-10 Extension khác được bật giữa lượt: dừng trước khi chụp ca sau', dut(l)['loi_goc'].include?('extension ngoài phạm vi') && l.ho_so.size == 1 && !File.exist?(l.thu_muc('BASE-002')) }
end

# ================= N11: nhật ký API =================
nhomn('N11') do
  LENH_API = %w[save save_copy close open_file].freeze
  loi_ghi = { 'đĩa đầy' => Errno::ENOSPC, 'file bị khóa' => Errno::EACCES, 'IOError' => IOError }
  LENH_API.each_with_index do |lenh, i|
    loi_ghi.each_with_index do |(t, lo), j|
      # Dòng "trước" không ghi được: lệnh không được gọi
      thay(CR.singleton_class, :ghi_them, ->(p, s, that) { raise lo, 'hỏng' if s.include?("\"dong\":\"truoc\",\"lenh\":\"#{lenh}\""); g5_ghi_them(p, s, that) }) do
        l, = chay_loi {}; d = dut(l)
        ok "N11-T#{i + 1}#{%w[a b c][j]} Không ghi được dòng \"trước\" của #{lenh} (#{t}): KHÔNG gọi #{lenh}, không gọi API nào nữa, dừng L2", !$goi.include?(lenh.to_sym) && $goi == LENH_API.first(i).map(&:to_sym).then { |x| lenh == 'open_file' ? %i[save save_copy close] : x } && d && d['loai'] == 'L2' && l.ho_so.none? { |h| h['trang_thai'] == 'ĐÃ CHỤP' } && !L.dang_chay, [$goi, d && d['loi_goc']].inspect
      end
      # Dòng "sau" không ghi được: lệnh đã chạy, dừng tại đó
      thay(CR.singleton_class, :ghi_them, ->(p, s, that) { raise lo, 'hỏng' if s.include?("\"dong\":\"sau\",\"lenh\":\"#{lenh}\""); g5_ghi_them(p, s, that) }) do
        l, = chay_loi {}; d = dut(l); truoc = { 'save' => %i[save], 'save_copy' => %i[save save_copy], 'close' => %i[save save_copy close], 'open_file' => %i[save save_copy close open_file] }[lenh]
        ok "N11-S#{i + 1}#{%w[a b c][j]} Không ghi được dòng \"sau\" của #{lenh} (#{t}): dừng ngay, THIẾU BẰNG CHỨNG, không gọi close", $goi == truoc && d && d['loai'] == 'L2' && d['loi_goc'].include?('THIẾU BẰNG CHỨNG') && l.ho_so.none? { |h| h['trang_thai'] == 'ĐÃ CHỤP' }, [$goi, d && d['loi_goc']].inspect
      end
    end
  end
  # Ghi thiếu một nửa dòng
  dem_co = 0; thay(File.singleton_class, :size, ->(f) { r = g5_size(f); f.to_s.end_with?('BASE-001_su_kien.jsonl') && (dem_co += 1) == 3 ? r - 3 : r }) { l, = chay_loi {}; ok 'N11-G1 Cỡ file nhật ký không tăng đủ: coi là không ghi được, dừng', dut(l)['loai'] == 'L2' && $goi == %i[save], [$goi, dut(l)].inspect[0, 300] }
  # Mất nhật ký khi model tạm còn mở: để nguyên, không xóa tệp, báo tên
  thay(CR.singleton_class, :ghi_them, ->(p, s, that) { raise IOError, 'hỏng' if s.include?('"dong":"sau","lenh":"save_copy"'); g5_ghi_them(p, s, that) }) do
    l, = chay_loi {}; p = gach(Sketchup.that.path)
    ok 'N11-G2 Mất nhật ký khi model tạm còn mở: để nguyên model, giữ tệp tạm, hộp thoại nêu tên tệp và bước dở', p.include?('/nhap_') && File.exist?(p) && $hop[0].include?(File.basename(p)) && $hop[0].include?('save_copy') && $hop[0].include?('không gọi close') && $xoa_mo.empty? && $da_dong.empty? && l.ho_so[0]['trang_thai'] == 'KHÔNG ĐẠT', $hop.inspect
  end
  don; vao_tay; $nk_thu, cu = nil, $nk_thu; $goi.clear; e = begin; L.nhan_tu_trong!; rescue L::LoiNhatKy => x; x; end; $nk_thu = cu; ok 'N11-G3 Chưa chỉ định chỗ ghi nhật ký: từ chối gọi API', e.is_a?(L::LoiNhatKy) && $goi.empty?
  don; vao_tay; $goi.clear; NK.instance_variable_set(:@hong, 'đã hỏng'); e = begin; L.nhan_tu_trong!; rescue L::LoiNhatKy => x; x; end; NK.bat_dau; ok 'N11-G4 Nhật ký đã hỏng một lần: mọi lệnh sau đều bị từ chối, dù file nay ghi được', e.is_a?(L::LoiNhatKy) && $goi.empty?
  l, = chay_loi {}; f = NK.cac_file(l.dir); ds = f.flat_map { |x| G.doc_jsonl(x) }
  ok 'N11-K1 Lượt đạt: số lệnh trong nhật ký đúng bằng số lệnh SketchUp nhận, mỗi số một cặp, liên tục, đúng thứ tự', NK.kiem(f, $goi.size).empty? && ds.select { |d| d['dong'] == 'truoc' }.map { |d| d['lenh'].to_sym } == $goi && $goi == %i[save save_copy close open_file close] * 2, [$goi.size, NK.kiem(f)].inspect
  nk = File.join(l.thu_muc('BASE-001'), 'BASE-001_su_kien.jsonl'); goc = File.read(nk)
  { 'mất một dòng sau' => ->(x) { x.delete_at(3) }, 'mất cả cặp ở giữa' => ->(x) { x.slice!(2, 2) }, 'đảo thứ tự một cặp' => ->(x) { x[2], x[3] = x[3], x[2] }, 'lặp một dòng' => ->(x) { x.insert(1, x[0]) } }.each_with_index { |(t, k), i| x = goc.lines; k.call(x); File.write(nk, x.join); ok "N11-K#{i + 2} Nhật ký #{t}: phép kiểm phát hiện", NK.kiem([nk]).any?; File.write(nk, goc) }
  ok 'N11-K6 Đường dẫn trong nhật ký chỉ là phần tương đối', ds.none? { |d| d.to_s =~ %r{/tmp/|/home/} } && ds.any? { |d| d['path'].to_s.start_with?('<tạm>/') }
end

# ================= N12: biến plugin =================
nhomn('N12') do
  pt = LQD_Stair::PickTool; dl = -> { pt.remove_class_variable(:@@last) if pt.class_variable_defined?(:@@last); LQD_Stair.remove_instance_variable(:@rail_stair) if LQD_Stair.instance_variable_defined?(:@rail_stair) }
  co = -> { [pt.class_variable_defined?(:@@last), LQD_Stair.instance_variable_defined?(:@rail_stair)] }
  dl.call; l, = chay_loi(%w[BASE-001 BASE-086]) {}; ok 'N12-1 Trước phiên chưa có biến nào: sau lượt (gồm BUG-02) biến biến mất hẳn, không để lại nil', l.ho_so.all? { |h| h['sig01']['dat'] } && co.call == [false, false], co.call.inspect
  pt.class_variable_set(:@@last, nil); LQD_Stair.instance_variable_set(:@rail_stair, nil); l, = chay_loi(%w[BASE-086]) {}; ok 'N12-2 Trước phiên là nil: sau lượt vẫn là nil', l.ho_so[0]['sig01']['dat'] && co.call == [true, true] && pt.class_variable_get(:@@last).nil? && LQD_Stair.instance_variable_get(:@rail_stair).nil?
  gt = { type: 'Bản đan', height: 3300.mm, steps: 21, corner_style: 'Gấp đứng' }; pt.class_variable_set(:@@last, gt); l, = chay_loi {}; x = pt.class_variable_get(:@@last)
  ok 'N12-3 Trước phiên có thông số: sau lượt trả lại đúng khóa, kiểu, giá trị', l.ho_so.size == 2 && x.keys == gt.keys && x[:height].is_a?(Length) && x[:height].to_f == gt[:height].to_f && x[:type] == 'Bản đan'; dl.call
  tu_choi = lambda do |ma, ten, chua, f|
    don; quen; f.call; n = so_luot(A); $goi.clear; $hop.clear; L.chup(A, chi: CHI); UI.chay_het; ok "#{ma} #{ten}: từ chối chạy, yêu cầu khởi động lại, không gọi API, không tự sửa biến", $goi.empty? && so_luot(A) == n && $hop.last.include?(chua) && $hop.last.include?('khởi động lại SketchUp') && nha_het?, $hop.inspect[0, 300]
  end
  g_cu = lambda { m = Sketchup.that; g = m.entities.add_group; Sketchup.moi; g }
  tu_choi.call('N12-4', '@rail_stair giữ group còn sống', '@rail_stair', -> { LQD_Stair.instance_variable_set(:@rail_stair, Sketchup::Group.new(Sketchup::Definition.new(Sketchup.that, 'x'))) }); ok 'N12-4b Biến còn nguyên như trước', LQD_Stair.instance_variable_get(:@rail_stair).is_a?(Sketchup::Group); dl.call
  tu_choi.call('N12-5', '@rail_stair giữ group của model cũ ĐÃ ĐÓNG', '@rail_stair', -> { x = g_cu.call; raise 'phải đã chết' if x.valid?; LQD_Stair.instance_variable_set(:@rail_stair, x) }); dl.call
  tu_choi.call('N12-6', '@@last chứa entity của model cũ đã đóng', '@@last', -> { pt.class_variable_set(:@@last, { type: 'a', x: [1, { y: g_cu.call }] }) }); dl.call
  tu_choi.call('N12-7', '@@last chứa chính Model', '@@last', -> { pt.class_variable_set(:@@last, { m: Sketchup.that }) }); dl.call
  %i[@rail_dialog @song_dialog].each_with_index { |b, i| tu_choi.call("N12-#{8 + i}", "bảng #{b} của plugin đang mở", b.to_s, -> { LQD_Stair.instance_variable_set(b, Object.new) }); LQD_Stair.remove_instance_variable(b) }
  tu_choi.call('N12-10', 'bảng chọn kiểu của plugin đang mở', '@dialog', -> { LQD_Stair::TypeDialog.instance_variable_set(:@dialog, Object.new) }); LQD_Stair::TypeDialog.remove_instance_variable(:@dialog)
  dem = 0; thay(L::ThucHien, :ap_dung, ->(*a) { (dem += 1) == 1 && LQD_Stair.instance_variable_get(:@rail_stair) ? raise('lỗi giữa BUG-02') : (a.size == 3 ? g5_ap_dung(a[0], a[1], a[2]) : g5_ap_dung(*a)) }) do
    l, = chay_loi(%w[BASE-086 BASE-088]) {}; ok 'N12-11 BUG-02 lỗi đúng lúc @rail_stair đang trỏ tới group: L1, biến được trả lại, không còn tham chiếu chết, ca sau vẫn đạt', l.ho_so.map { |h| [h['trang_thai'], h['loai_loi']] } == [['LỖI', 'L1'], ['ĐÃ CHỤP', nil]] && co.call == [false, false], [l.ho_so.map { |h| [h['trang_thai'], h['loi']] }, co.call].inspect
  end
  thay(L::ThucHien, :ap_dung, ->(*) { raise Interrupt }) { chay_loi(%w[BASE-086]) {}; ok 'N12-12 Interrupt giữa BUG-02: biến vẫn được trả lại khi giải phóng', co.call == [false, false], co.call.inspect }
  thay(BP.singleton_class, :chep, ->(v) { v == :khong ? v : (v.is_a?(Hash) ? v.map { |a, b| [a, b.is_a?(Length) ? b.to_f : b] }.to_h : v) }) { pt.class_variable_set(:@@last, gt); l, = chay_loi {}; ok 'N12-13 Giá trị trả lại trông giống nhưng khác kiểu (Length thành số thực): không được coi là đã khôi phục, dừng', dut(l) && dut(l)['loi_goc'] =~ /biến|@@last/ ? true : false, dut(l).inspect[0, 300] }; dl.call
  thay(BP.singleton_class, :doc_last, -> { L.luot && gach(Sketchup.that.path).include?('/nhap_') ? { hong: 1 } : g5_doc_last }) { l, = chay_loi(%w[BASE-001]) {}; ok 'N12-15 Gán xong nhưng đọc lại không khớp, ở ca cuối cùng: thấy ngay ở ca đó', hs0(l)['co_lap'].to_a.any? { |x| x.include?('biến plugin') }, hs0(l)['co_lap'].inspect }; dl.call
  bp = L::BienPlugin; ok 'N12-14 So từng phần tử: "giống nhau" đòi đúng kiểu', !bp.giong?(1, 1.0) && !bp.giong?({ a: 1.mm }, { a: 1.mm.to_f }) && !bp.giong?({ a: 1, b: 2 }, { b: 2, a: 1 }) && !bp.giong?(nil, :chua_co) && bp.giong?({ a: [1.mm, 'x'] }, { a: [1.mm, 'x'] })
end

# ================= N13: BAK-03 =================
nhomn('N13') do
  don; do_mt; l = chup_(nil); UI.chay_het; sl = File.join(RA, 'sl'); Dir.mkdir(sl); L.sao_luu(l.dir, sl); bs = File.join(sl, l.id); k = ->(t) { L::BaoCao.moi_nhat(l.dir, t) }
  ok 'N13-0 Lượt đủ 96, BAK-01, BAK-02 đạt', k['BAK-01']['dat'] && k['BAK-02']['dat'], k['BAK-01']['thieu'].first(5).inspect
  chay = lambda { |&b| don; do_mt unless L.moi_truong_da_dat?; $hop.clear; $goi.clear; $mo_cung_luc = 0; b&.call; L.bak03(l.dir, bs); begin; UI.chay_het; rescue Interrupt; nil; end; k['BAK-03'] }
  r = chay.call; ok 'N13-1 Đủ 112 cặp, mỗi cặp mở bản gốc rồi bản sao lưu: 224 lần mở, 224 lần đóng, luôn xen kẽ nên mỗi lúc chỉ một model', r['dat'] && $goi == %i[open_file close] * 224 && r['ket_qua'].size == 112 && $hop.last == 'BAK-03: ĐẠT', [$goi.size, r['tom_tat'], $hop.last].inspect
  f = ->(goc, id, ten) { File.join(goc, 'truong_hop', id, ten) }
  tam = lambda { |p, &b| cu = File.binread(p); File.chmod(0o644, p); b.call(p); x = chay.call; File.binwrite(p, cu); File.chmod(0o444, p) if p.end_with?('.skp'); x }
  { 'N13-2 file gốc sai SHA256' => l.dir, 'N13-3 file sao lưu sai SHA256' => bs }.each { |t, g| r = tam.call(f[g, 'BASE-050', 'BASE-050.skp']) { |p| File.open(p, 'ab') { |x| x.write('x') } }; ok "#{t}: không mở file nào, nêu đúng file", !r['dat'] && $goi.empty? && r['thieu'].size == 1 && r['thieu'][0].include?('BASE-050') && r['ket_qua'].empty?, r.inspect[0, 300] }
  a, b = f[bs, 'BASE-010', 'BASE-010.skp'], f[bs, 'BASE-020', 'BASE-020_chu_ky.json']; [a, b].each { |p| File.rename(p, "#{p}.an") }; r = chay.call; [a, b].each { |p| File.rename("#{p}.an", p) }
  ok 'N13-4 Thiếu hai file ở hai ca: liệt kê cả hai trong một lần, không mở file nào', r['thieu'].size == 2 && $goi.empty?
  # Lỗi ở từng bước của cặp thứ 3. Sau đó không được mở thêm file nào
  buoc = lambda do |ma, ten, loai, chua, mo_toi_da, &b|
    r = chay.call(&b); d = L::BaoCao.moi_nhat(l.dir, 'DUT'); kiem = r['ket_qua'].reject { |x| x['trang_thai'] == 'CHƯA KIỂM' }
    ok "#{ma} #{ten}: dừng, không mở thêm file, #{112 - kiem.size} cặp ghi CHƯA KIỂM", !r['dat'] && r['loai'] == loai && r['loi'].include?(chua) && $goi.count(:open_file) == mo_toi_da && kiem.size == 3 && kiem.first(2).all? { |x| x['dat'] } && !kiem[2]['dat'] && r['ket_qua'].size == 112 && $hop.last.start_with?('BAK-03: KHÔNG ĐẠT') && d['loai'] == loai, [$goi.count(:open_file), kiem.size, r['loai'], r['loi']].inspect
  end
  sha_thu = ->(n, f0) { i = 0; ->(p) { p.include?('BASE-003') && p.end_with?('.skp') && L.instance_variable_get(:@trong_nhip) && f0[p] && (i += 1) == n ? '0' * 64 : g5_sha(p) } }
  voi_sha = lambda { |ma, ten, chua, mo, loc, n = 1| thay(G.singleton_class, :sha, sha_thu.call(n, loc)) { buoc.call(ma, ten, 'L2', chua, mo) } }
  voi_sha.call('N13-5', 'bước 1: SHA256 file gốc lệch ngay trước khi mở', 'không khớp hồ sơ', 4, ->(p) { p.start_with?(l.dir) })
  voi_sha.call('N13-6', 'bước 2, 3: SHA256 file sao lưu lệch ngay trước khi mở', 'không khớp hồ sơ', 4, ->(p) { p.start_with?(bs) })
  voi_sha.call('N13-7', 'bước 5: bản chép của file gốc sai SHA256', 'sai SHA256, không mở', 4, ->(p) { p.include?('/tam_') })
  voi_sha.call('N13-8', 'bước 11: bản chép của file sao lưu sai SHA256', 'sai SHA256, không mở', 5, ->(p) { p.include?('/tam_') }, 2)
  mo_n = ->(n, &x) { i = 0; $khi_mo = ->(m, p) { x.call(m, p) if (i += 1) == n } }
  buoc.call('N13-9', 'bước 6: không mở được file gốc', 'L4', 'Không mở', 5) { mo_n.call(5) { |_, _| raise IOError, 'hỏng' } }
  buoc.call('N13-10', 'bước 7: chữ ký file gốc khác file chữ ký', 'L2', 'S6: sai chữ ký', 5) { mo_n.call(5) { |m, _| m.entities.grep(Sketchup::Group)[0].instance_variable_set(:@name, 'x') } }
  buoc.call('N13-11', 'bước 7: GSU của file gốc nằm sai chỗ', 'L2', 'S5: GSU sai quy tắc', 5) { mo_n.call(5) { |m, _| gan_td(m.layers[0], GSU, GOC_GSU) } }
  buoc.call('N13-12', 'bước 8, 9: đóng bản gốc xong model mới không trống', 'L3', 'Model mới không trống', 5) { i = 0; $template = ->(m) { m.layers.add('La') if (i += 1) == 5 } }; $template = nil
  buoc.call('N13-13', 'bước 12: không mở được file sao lưu', 'L4', 'Không mở', 6) { mo_n.call(6) { |_, _| raise IOError, 'hỏng' } }
  buoc.call('N13-14', 'bước 13: GSU bản sao lưu khác bản gốc, chỉ thấy được trong bộ nhớ', 'L2', 'S5: GSU khác', 6) { mo_n.call(6) { |m, _| gan_td(m, GSU, NG => 'khac-han', 'VersionKey' => 1000) } }
  buoc.call('N13-15', 'bước 13: dữ liệu bổ sung của bản sao lưu khác bản gốc', 'L2', 'S7', 6) { mo_n.call(6) { |m, _| m.instance_variable_set(:@name, 'x') } }
  buoc.call('N13-16', 'bước 14, 15: đóng bản sao lưu không sinh sự kiện', 'L3', 'đúng một sự kiện', 6) { $khi_mo = nil; i = 0; $template = ->(_) { $su_kien = :khong if (i += 1) == 6 } }; $template = nil; $su_kien = nil
  r = thay(SC, :bak03_mot_cap, ->(*a) { a[2][:id] == 'BASE-003' ? raise(Interrupt, 'x') : g5_bak03_mot_cap(*a) }) { chay.call }; ok 'N13-17 Interrupt giữa BAK-03: ghi KHÔNG ĐẠT, 110 cặp CHƯA KIỂM', !r['dat'] && r['loai'] == 'L5' && r['ket_qua'].count { |x| x['trang_thai'] == 'CHƯA KIỂM' } == 110
  ok 'N13-18 Kết quả BAK-03 không chứa dữ liệu gốc của model', Dir.glob("#{l.dir}/kiem_cong_cu/BAK-03_*.json").none? { |p| File.read(p) =~ /chu_ky:|"goc"|khac-han/ }
  # BAK-01 tính lại từ số liệu
  sua = lambda { |ten, &b| p = f[l.dir, 'BASE-082', "BASE-082_#{ten}"]; cu = File.binread(p); hp = f[l.dir, 'BASE-082', 'BASE-082_ho_so.json']; hc = File.binread(hp); d = G.doc_json(p); b.call(d); File.binwrite(p, JSON.generate(d)); if ten != 'ho_so.json' then h = G.doc_json(hp); h['file'][ten.sub('.json', '')]['sha256'] = G.sha(p); File.binwrite(hp, JSON.generate(h)) end; L.bak01(l); x = k['BAK-01']; File.binwrite(p, cu); File.binwrite(hp, hc); x }
  r = sua.call('delta.json') { |d| d['file']['skp']['khac_biet'] << { 'cho' => 'trang_thai / camera', 'khoa' => 'camera', 'a' => 1, 'b' => 2 } }; ok 'N13-19 BAK-01: _delta.json có khác biệt lạ dù cờ "dat" vẫn true và SHA256 đã sửa theo: không đạt', !r['dat'] && r['thieu'].size == 1 && r['thieu'][0].include?('ngoài dự kiến'), r['thieu'].inspect
  r = sua.call('mo_lai.json') { |d| d['file']['skp_truoc']['khac_biet_bo_nho'] << {} }; ok 'N13-20 BAK-01: _mo_lai.json có khác biệt dù hồ sơ ghi 0: không đạt', !r['dat'] && r['thieu'][0].include?('S4'), r['thieu'].inspect
  r = sua.call('ho_so.json') { |d| d['sig01']['mo_lai']['skp'].delete('gsu') }; ok 'N13-21 BAK-01: hồ sơ thiếu kết quả GSU: không đạt', !r['dat'], r['thieu'].inspect
  p = f[l.dir, 'BASE-001', 'BASE-001_su_kien.jsonl']; cu = File.binread(p); File.binwrite(p, cu.lines[0..-2].join); L.bak01(l); r = k['BAK-01']; File.binwrite(p, cu); ok 'N13-22 BAK-01: nhật ký API thiếu một dòng: không đạt', !r['dat'] && r['thieu'].any? { |x| x.include?('nhật ký API') }
  # Bản công khai, làm trên lượt đủ 96
  ra = File.join(RA, 'ck'); Dir.mkdir(ra); d = L::CongKhai.tao(l.dir, ra); tat = quet_mat(d); chu = tat.reject { |x, _| x.end_with?('.png') }.map(&:last).join
  sk = Dir.glob("#{l.dir}/truong_hop/*/*.skp"); cam = sk.map { |x| G.sha(x) } + sk.map { |x| "\"#{File.size(x)}\"" } + [l.dir, RA, Dir.tmpdir + '/LQD']
  ok 'N5-CK1 Bản công khai của lượt 96 ca: không SKP, không SHA256 hay cỡ SKP, không đường dẫn máy, có danh sách đã bỏ', cam.none? { |x| chu.include?(x.b) } && chu !~ /[0-9a-f]{64}/ && Dir.glob("#{d}/**/*.{skp,rbz}").empty? && File.exist?("#{d}/DA_LOAI_BO.md") && tat.size > 900, [tat.size, cam.select { |x| chu.include?(x.b) }.first(3)].inspect
  ma = File.read("#{d}/CAM_KET_TOAN_VEN.md")[/`((?:[0-9a-f]{8} ){7}[0-9a-f]{8})`/, 1].to_s.delete(' '); ky = Dir.glob("#{l.dir}/SHA256SUMS_*.txt").max; ok 'N5-CK2 Đúng một mã cam kết, là SHA256 của SHA256SUMS mới nhất, kèm giới hạn', ma == G.sha(ky) && File.read("#{d}/CAM_KET_TOAN_VEN.md").include?('KHÔNG chứng minh')
  e = begin; L::CongKhai.tao(l.dir, ra); rescue L::LoiBangChung => x; x; end; ok 'N5-CK3 Đã có bản công khai: không ghi đè', e.is_a?(L::LoiBangChung) && File.directory?(d)
  thu = lambda do |ma2, ten, &b| r2 = File.join(RA, "ck_#{ma2}"); Dir.mkdir(r2); q = File.join(l.dir, 'truong_hop', 'BASE-001', 'BASE-001_them.json'); File.write(q, JSON.generate(b.call)); e = begin; L::CongKhai.tao(l.dir, r2); rescue L::LoiBangChung => x; x; end; File.delete(q); ok "#{ma2} #{ten}: không tạo bản công khai nào, không nêu giá trị bị sót", e.is_a?(L::LoiBangChung) && e.message.include?('còn sót') && Dir.children(r2).empty?, e.inspect[0, 300] end
  thu.call('N5-CK4', 'Còn sót một địa chỉ email') { { 'ghi' => 'ai.do@example.com' } }
  thu.call('N5-CK5', 'Còn sót SHA256 của SKP viết lẫn trong chuỗi hex dài hơn') { { 'x' => "a#{G.sha(sk[0])}b" } }
  if ENV['LQD_META'] then thu.call('N5-CK6', 'Còn sót một tọa độ') { { 'x' => 'vi do 40.018309 do' } }; ok 'N5-CK7 GeoReference đã bỏ ở mọi file', !chu.include?('40.018309') && !chu.include?('105.242139') end
  $luot96 = l
end

# ================= N14: lệnh 1 =================
nhomn('N14') do
  don; quen; n = Dir.children(A).size; d, k = do_mt; dir = File.join(A, Dir.children(A).select { |x| x.start_with?('KIEM') }.max_by { |x| File.mtime(File.join(A, x)) }); bang = File.read(File.join(__dir__, '..', '..', 'thiet_ke', 'BASE_1.4.0', 'BANG_80_LAN_LENH_1.md'), encoding: 'UTF-8')
  ids = bang.scan(/^\| (MT-[A-Z]+-\d\d) /).flatten; co = Dir.children(dir).map { |x| x.sub('.json', '') }
  ok 'N14-1 Đủ mọi ID của bảng 80 lần và 18 nhịp để yên, mỗi ID một file bằng chứng, kèm MT-CB, MT-CT, KET_QUA, SHA256SUMS', d && ids.size == 98 && (ids - co).empty? && (%w[MT-CB MT-CT KET_QUA SHA256SUMS.txt] - co).empty? && Dir.children(A).size == n + 1, (ids - co).first(5).inspect
  ok 'N14-2 Đúng 252 lệnh API: 2 save, 4 save_copy, 142 open_file, 104 close, đủ cặp dòng', (x = G.doc_jsonl(File.join(dir, 'lenh_1_su_kien.jsonl')).select { |y| y['dong'] == 'truoc' }.group_by { |y| y['lenh'] }.transform_values(&:size)) == { 'save' => 2, 'save_copy' => 4, 'open_file' => 142, 'close' => 104 }, x.inspect
  # Sai một cột ở một lần bất kỳ
  cot = { 'giá trị trả về' => ->(bat) { $khi_mo = nil; $ma_mo = bat ? 7 : nil; $tra_ve_close = bat ? 1 : nil }, 'mốc layer' => 'layer', 'mốc style' => 'style', 'mốc entities' => 'entities', 'sự kiện thiếu' => ->(bat) { $su_kien = bat ? :khong : nil }, 'sự kiện thừa' => ->(bat) { $su_kien = bat ? :doi : nil },
          'đường dẫn' => ->(bat) { $khi_mo = bat ? ->(m, _) { m.instance_variable_set(:@path, 'C:/khac.skp') } : nil }, 'model sau không trống' => ->(bat) { $template = bat ? ->(m) { m.layers.add('La') } : nil }, 'nội dung file mở khác' => ->(bat) { $khi_mo = bat ? ->(m, _) { m.entities.add_group; m.instance_variable_set(:@mod, false) } : nil } }
  r = Random.new(20261230); so = 0
  L::ThuMoiTruong::CACH.each_key do |cach|
    cot.each do |ten, f|
      thu = 1 + r.rand(20); i = 0; d = kq = nil; don; quen; m0 = so_luot(A)
      thay(L::ThuMoiTruong, :mot_lan, ->(c) { i += 1 if c == cach; bat = c == cach && i == thu; f.is_a?(String) ? ($moc_sai = bat ? ->(lo, _, y) { lo == f && caller.any? { |z| z =~ /mot_lan|dong_model|mo_tho/ } ? !y : y } : nil) : f.call(bat); begin; g5_mot_lan(c); ensure; f.is_a?(String) ? $moc_sai = nil : f.call(false); end }) { d, kq = do_mt }
      x = kq['doi_chung_duong'][cach]
      ok format('N14-%s-%02d %s sai ở lần %d của "%s": từ chối, dừng tại đó, có bằng chứng của lần sai', L::ThuMoiTruong::MA[cach], so += 1, ten, thu, L::ThuMoiTruong::CACH[cach]), !d && !kq['dat'] && x['so_lan'] == thu && x['dat'] == thu - 1 && so_luot(A) == m0 && !L.moi_truong_da_dat? && L.moc_tin.nil? && (f2 = Dir.glob(File.join(A, kq['thu_muc'], format('MT-%s-%02d.json', L::ThuMoiTruong::MA[cach], thu)))).size == 1 && G.doc_json(f2[0])['dat'] == false, [x, kq['ly_do']].inspect[0, 400]
    end
  end
  { 'layer' => 0, 'style' => 1, 'entities' => 2 }.each do |m1, i|
    don; quen; $moc_sai = ->(lo, _, y) { lo == m1 && !y && caller.any? { |z| z.include?("in `mot_lan'") } && caller.none? { |z| z =~ /in `(mo_tho|dong_model|dong_tho|nhan_model|goi_api|mo)'/ } ? true : y }; d, kq = do_mt
    ok "N14-3#{%w[a b c][i]} Riêng mốc #{m1} của lần mở P thứ nhất vẫn khớp ở lần mở thứ hai, mọi phép kiểm khác đều đúng: từ chối", !d && !kq['dat'], kq['ly_do'].inspect
  end
  don; quen; n = 0; d = kq = nil; thay(L::ThuMoiTruong, :mot_lan, ->(c) { r = g5_mot_lan(c); if (n += 1) == 1 then mo(@p); L.dong_model end; r }) { d, kq = do_mt }; ok 'N14-4 Mọi lần đều đạt nhưng tổng số lệnh API không phải 252: từ chối', !d && kq['ly_do'].join.include?('có 254 lệnh, cần 252'), kq['ly_do'].inspect
  hong = lambda { |ma, ten, chua, &b| don; quen; $goi.clear; b.call; d, kq = do_mt; ok "#{ma} #{ten}: từ chối chụp", !d && !kq['dat'] && kq['ly_do'].join.include?(chua), kq['ly_do'].inspect }
  hong.call('N14-CT1', 'Chu trình đầy đủ: GSU sai khuôn', 'GSU') { i = 0; $khi_luu = ->(m, _) { gan_td(m, GSU, { NG => 1 }) if (i += 1) == 3 } }
  hong.call('N14-CT2', 'Chu trình đầy đủ: GSU đổi ở lần lưu thứ hai', 'GSU') { i = 0; $khi_luu = ->(m, _) { gan_td(m, GSU, NG => 'khac', 'VersionKey' => 1000) if (i += 1) == 4 } }
  hong.call('N14-CB1', 'Phần chuẩn bị: save_copy làm đổi thứ khác', 'ngoài dự kiến') { $khi_luu = ->(m, _) { m.instance_variable_set(:@name, 'x') } }
  hong.call('N14-CB2', 'Xuất hiện tệp .skb lạ cạnh file thử', 'tệp lạ') { $khi_mo = ->(_, p) { File.write(p.sub('.skp', '.skb'), '') if p.include?('thu_p') } }
  don; quen; MT.singleton_class.send(:alias_method, :kiem_n, :kiem); ex = Sketchup.extensions; la = SketchupExtension.new('Khac', 'x'); ex << la; $hop.clear; $goi.clear; m0 = Dir.children(A).size; L.chup(A, chi: CHI); a = [$hop.last.to_s.include?('1 extension khác'), !$hop.last.to_s.include?('Khac'), $goi.empty?, Dir.children(A).size == m0]; ex.delete(la)
  ok 'N14-EX1 Có extension khác đang nạp: từ chối trước khi hỏi model, chỉ nêu số lượng, không nêu tên', a.all?, $hop.inspect
  def la.loaded?; false end; ex << la; ok 'N14-EX2 Extension khác đã tắt: không chặn', MT.extension_la == 0; ex.delete(la)
  thay(Sketchup.singleton_class, :extensions, -> { raise 'hỏng' }) { ok 'N14-EX3 Không đọc được danh sách extension: không đạt', MT.kiem.find { |x| x[0].include?('extension duy nhất') }[1] == false }
  nam = %w[BASE-001 BASE-064 BASE-085 BASE-087 BASE-082]; ct = SC::CHUP_THU
  don; ok 'N14-L2 Lệnh 2 đúng năm ca đã chốt, đúng thứ tự, không trùng, đều thuộc 96 ca, BASE-082 cuối cùng', ct == nam && ct.uniq.size == 5 && (ct - DN.tat_ca.map { |c| c[:id] }).empty? && DN.tat_ca.find { |c| c[:id] == ct.last }[:ma] == 'DOILC-SATGO' && SC::LENH[1] == '2. Chụp thử 5 trường hợp', ct.inspect
  # Đi đúng đường của người dùng: bảng lệnh, chọn lệnh 2, chọn thư mục
  UI.define_singleton_method(:select_directory) { |*| A }; hn = UI.method(:inputbox)
  lenh2 = lambda do |&b|
    san; $thu_tu = []; $lan_sig = 0
    UI.define_singleton_method(:inputbox) { |*| [SC::LENH[1]] }
    thay(L::Luot, :mo_ca, ->(id) { $thu_tu << id; g5_mo_ca(id) }) do
      thay(SC, :chay_sig02, ->(lu, *a) { next if $bo_sig; $lan_sig += 1; $thu_tu << (lu.ho_so.any? { |h| h['id'] == 'BASE-082' } ? 'SIG-02 sau khi 082 có hồ sơ' : 'SIG-02'); g5_chay_sig02(lu, *a) }) do
        L.bang_lenh; b&.call; begin; UI.chay_het; rescue Interrupt; nil; end
      end
    end
    l = L.luot; [l, L::BaoCao.moi_nhat(l.dir, 'CHUP_THU'), L::BaoCao.moi_nhat(l.dir, 'SIG-02'), File.read(File.join(l.dir, 'nhat_ky.log'))]
  end
  l, kl, sig, nk = lenh2.call
  ok 'N14-L2a Lệnh 2 từ bảng lệnh: chạy đúng năm ca theo thứ tự, SIG-02 được gọi đúng một lần, sau khi BASE-082 xong', $thu_tu == nam + ['SIG-02 sau khi 082 có hồ sơ'] && $lan_sig == 1 && l.ho_so.map { |h| [h['id'], h['trang_thai'], h['sig01']['dat']] }.sort == nam.sort.map { |i| [i, 'ĐÃ CHỤP', true] }, $thu_tu.inspect
  bai = sig['ket_qua'].reject { |r| r['tham_khao'] }
  ok 'N14-L2b SIG-02 của lệnh 2 chạy trên SKP BASE-082 của chính lượt này, đủ chín bài a đến i, bài nào cũng đạt', sig['dat'] && sig['model'] == 'BASE-082' && bai.map { |r| r['loi_gai'][0] } == %w[a b c d e f g h i] && bai.all? { |r| r['dat'] == true } && (x = sig['ban_chep'].select { |q| q['file'] == 'BASE-082.skp' }).size == 3 && x.all? { |q| q['sha256'] == l.ho_so.find { |h| h['id'] == 'BASE-082' }['file']['skp']['sha256'] }, bai.map { |r| [r['loi_gai'], r['dat']] }.inspect
  ok 'N14-L2c Lệnh 2 kết luận ĐẠT ở file, hộp thoại và báo cáo; không có dòng "SIG-02 CHƯA CHẠY"', kl['dat'] && kl['can'] == nam && kl['ly_do'].empty? && $hop.last.include?('LỆNH 2: ĐẠT. 5/5 ca, SIG-02 9/9 bài') && !nk.include?('CHƯA CHẠY') && File.read(Dir.glob("#{l.dir}/BAO_CAO_*.md").max).include?('Lệnh 2: năm ca và SIG-02'), [$hop.last, kl].inspect[0, 500]
  File.write(File.join(RA, 'LENH_2.json'), JSON.pretty_generate('nguon' => 'GIẢ LẬP, không phải SketchUp thật', 'thu_tu_chay' => $thu_tu, 'ket_luan' => kl.reject { |k, _| k == 'luc' }, 'sig02' => { 'model' => sig['model'], 'dat' => sig['dat'], 'bai' => sig['ket_qua'].map { |r| [r['loi_gai'], r['tham_khao'] ? 'tham khảo' : (r['dat'] ? 'ĐẠT' : 'KHÔNG ĐẠT')] } }) + "\n")
  khong = lambda do |ma, ten, ly, b = nil, &boc|
    l, kl, sig, nk = boc ? boc.call(-> { lenh2.call(&b) }) : lenh2.call(&b)
    ok "#{ma} #{ten}: lệnh 2 KHÔNG ĐẠT, SIG-02 không được ghi là đạt hay bỏ qua", kl && kl['dat'] == false && kl['ly_do'].any? { |y| y.include?(ly) } && $hop.last.include?('LỆNH 2: KHÔNG ĐẠT') && !$hop.last.include?('LỆNH 2: ĐẠT') && !(sig && sig['dat'] && ly.include?('SIG')) && !nk.include?('SIG-02 CHƯA CHẠY'), [$hop.last, kl && kl['ly_do'], sig && sig['dat']].inspect[0, 500]
  end
  khong.call('N14-L2d', 'BASE-082 lỗi khi dựng (L1)', 'SIG-02 không đạt') { |c| thay(L::ThucHien, :doi_lan_can, -> { raise 'hỏng' }) { c.call } }
  khong.call('N14-L2e', 'Danh sách thiếu BASE-082', 'SIG-02 không đạt') { |c| cu = SC.send(:remove_const, :CHUP_THU); SC.const_set(:CHUP_THU, cu - ['BASE-082']); begin; c.call; ensure; SC.send(:remove_const, :CHUP_THU); SC.const_set(:CHUP_THU, cu); end }
  khong.call('N14-L2f', 'File SKP của BASE-082 mất trước khi SIG-02 chạy', 'SIG-02 không đạt') { |c| thay(SC, :ghi_ho_so, ->(lu, tt) { r = g5_ghi_ho_so(lu, tt); if tt[:ca][:id] == 'BASE-082' then f = tt[:file]['skp']; File.chmod(0o644, f); File.delete(f) end; r }) { c.call } }
  khong.call('N14-L2g', 'Một bài SIG-02 bị lỗi', 'SIG-02 không đạt') { |c| thay(L::Sig02, :doi_dinh_that, ->(_) { raise 'hỏng' }) { c.call } }
  khong.call('N14-L2h', 'SIG-02 chỉ ghi tám bài, bài nào cũng đạt', 'đủ chín bài') { |c| thay(L::Sig02, :qua_dia, ->(*a) { g5_qua_dia(*a).first(1) }) { c.call } }
  khong.call('N14-L2i', 'SIG-02 sập giữa chừng', 'SIG-02 không đạt') { |c| thay(L::Sig02, :chay, -> { raise 'hỏng' }) { c.call } }
  khong.call('N14-L2j', 'BASE-087 có GSU sai cấp, lượt đứt trước BASE-082', 'lượt bị đứt', -> { $gsu_save_as = true })
  khong.call('N14-L2k', 'Người dùng dừng sau ca đầu', 'bị dừng giữa chừng', -> { nhip(1); L.dung })
  khong.call('N14-L2l', 'SIG-02 bị bỏ hẳn, không được gọi', 'SIG-02 chưa chạy') { |c| $bo_sig = true; begin; c.call; ensure; $bo_sig = false; end }
  UI.define_singleton_method(:inputbox, hn)
  m1 = lambda { don; quen; do_mt; L.xin_model_dau!; [L.moi_truong_da_dat?, L.instance_variable_set(:@moi_truong_pid, 1), L.moi_truong_da_dat?].values_at(0, 2) }; ok 'N14-P1 Kết quả lệnh 1 không dùng được ở lần mở SketchUp khác', m1.call == [true, false]
end
$template = nil
ok 'CUỐI Không lần nào thử xóa file của model đang mở', $xoa_mo.empty?, $xoa_mo.first(3).inspect
puts "TỔNG: #{$tong}"
