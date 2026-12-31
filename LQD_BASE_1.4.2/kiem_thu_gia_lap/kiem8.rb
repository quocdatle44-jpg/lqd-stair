# encoding: UTF-8
# Bài thử của bản 1.4.2: kết luận có thẩm quyền của lệnh 2 (trao_doi/044 câu 2, 046, 048). TẤT CẢ LÀ GIẢ LẬP.
# C1 đến C5: có từ 047; dấu [048] là bài đổi kỳ vọng vì cách chốt đổi. C6: FIX-01. C7: FIX-02. C8: FIX-04. C9: kiểm môi trường.
# C10: lỗi Console (050, mục IV); dấu [050] là bài đổi kỳ vọng theo 050
# kiem8.rb <thư mục plugin gốc> <thư mục làm việc> <LQD_BASE> [nhóm, ví dụ C1,C3]
require_relative 'khung'
require 'stringio'; require 'rbconfig'
unless defined?(L::ChotLenh2) # không có module thì không chạy được bài nào khác, nhưng phải báo hỏng chứ không được sập
  ok 'C8-00 chay.rb nạp được module chot_lenh_2', false; puts "TỔNG: #{$tong}"; exit!
end
CR = L::CuaRa; CL = L::ChotLenh2; KQ = CL::KQ; TH = CL::THU_HOI; MF = 'SHA256SUMS_01.txt'
def nhoms(n) return if CHON && !CHON.include?(n); don; quen; yield; rescue Exception => e; ok "#{n} chạy hết nhóm", false, "#{e.class}: #{e.message} #{(e.backtrace || []).first(4).join(' < ')}" end

# Lệnh 2 đi đúng đường người dùng: bảng lệnh, chọn lệnh 2, chọn thư mục. Trả về [lượt, ngoại lệ ném ra ngoài]
def lenh2(do_lai: false, &b)
  $nem = nil
  do_lai ? (don; quen) : (don; do_mt unless L.moi_truong_da_dat?; $hop.clear)
  UI.define_singleton_method(:select_directory) { |*| A }; UI.define_singleton_method(:inputbox) { |*| [SC::LENH[1]] }
  L.instance_variable_set(:@luot, nil); L.bang_lenh; b&.call
  e = begin; UI.chay_het; nil; rescue Interrupt => x; x; end
  [L.luot, e]
end
# Người đọc độc lập với công cụ: tự đọc theo quy tắc trong thiết kế, mục 3, không gọi ChotLenh2, không biết gì về file thu hồi hay bản nháp
def doc_lap(d)
  f = File.join(d, KQ); return :chua_chot unless File.exist?(f)
  k = JSON.parse(File.read(f, encoding: 'UTF-8')) rescue (return :khong_dat)
  return :khong_dat unless k['dat'] == true && k['trang_thai'] == 'ĐẠT' && k['lenh'] == 2 && k['luot'] == File.basename(d)
  b = k['manifest']['ten']; return :khong_dat unless b =~ /\ASHA256SUMS_\d+\.txt\z/ && File.exist?(m = File.join(d, b))
  ds = File.read(m, encoding: 'UTF-8').lines.map { |x| x.chomp.split('  ', 2) }
  co = `cd '#{d}' && find . ! -type d -print0`.force_encoding('UTF-8').split("\0").map { |x| x.sub('./', '') } # không dùng Ruby để liệt kê
  ds.map(&:last).sort == (co - ['nhat_ky.log', b]).sort && ds.all? { |h, x| Digest::SHA256.file(File.join(d, x)).hexdigest == h } ? :dat : :khong_dat
end
def rut(tt) { khong_hop_le: :khong_dat, khong_ro: :khong_dat }.fetch(tt, tt) end
def khop_bang?(d, b = MF) CL.lech_thu_muc(d, b).empty? end
def kq(d) JSON.parse(File.read(File.join(d, KQ), encoding: 'UTF-8')) rescue nil end
def moi_tho(d) File.binread(File.join(d, KQ)).force_encoding('UTF-8') rescue '' end
# Đĩa, hộp thoại, cách đọc của công cụ và người đọc độc lập phải nói cùng một điều
def hop_noi; h = $hop.last.to_s[/LỆNH 2: .*/].to_s; h.start_with?('LỆNH 2: ĐẠT') ? :dat : h.start_with?('LỆNH 2: CHƯA CHỐT') ? :chua_chot : h.start_with?('LỆNH 2: KHÔNG ĐẠT', 'LỆNH 2: KHÔNG XÁC MINH') ? :khong_dat : :khong_noi end
def nhat_quan?(d, mong) [doc_lap(d), rut(CL.doc(d)[0]), hop_noi].uniq == [mong] end

# Một lượt lệnh 2 đo đạt, chụp lại ngay trước lúc chốt. Mỗi bài chốt trên một bản chép riêng, cùng tên lượt
$mau = nil
def mau
  return $mau if $mau
  m = File.join(RA, 'mau'); Dir.mkdir(m)
  thay(SC, :ket_lenh_2, ->(l, a, b) { FileUtils.cp_r(l.dir, m, preserve: true); g5_ket_lenh_2(l, a, b) }) { lenh2 }
  $mau = Dir.glob("#{m}/BASE_*")[0]
end
$so_ban = 0
def ban(sua = nil) d = File.join(RA, "ban#{$so_ban += 1}"); Dir.mkdir(d); FileUtils.cp_r(mau, d, preserve: true); x = File.join(d, File.basename(mau)); sua&.call(x); x end
# Lỗi ném ra từ lúc chốt được giữ lại thành một bài hỏng, không làm sập cả nhóm
def chot(d, dung = false, sot = []) $hop.clear; CR.quen_loi_console; $nem = nil; begin; L.ket_lenh_2(L::Luot.new(d), dung, sot); rescue StandardError => e; $nem = e; end; d end
# Điều kiện đọc phải file không có thì là không đạt
def thu; yield; rescue StandardError; false end
$bang = []
def bai(ma, ten, d, mong, dk, them = nil)
  k = kq(d)
  $bang << { 'bai' => ma, 'tinh_huong' => ten, KQ => k ? { 'dat' => k['dat'], 'trang_thai' => k['trang_thai'], 'ly_do' => k['ly_do'], 'manifest' => k['manifest'] } : 'không có', 'ban_nhap_con_lai' => Dir.children(d).grep(/NHAP/).sort, 'co_file_thu_hoi' => File.exist?(File.join(d, TH)), 'cong_cu_doc' => CL.doc(d)[0].to_s, 'doc_tu_dia' => doc_lap(d).to_s, 'hop_thoai' => $hop.last.to_s.lines.first(2).join.strip.gsub(RA, '<thư mục>') }
  ok "#{ma} #{ten}", dk && $nem.nil? && nhat_quan?(d, mong), [$nem, CL.doc(d), k && k['ly_do'], $hop.last, them].inspect[0, 800]
end
def quyen(d, ten) f = File.join(d, ten); File.chmod(0o644, f); f end
hong_ghi = ->(ten, loai = Errno::ENOSPC, lan = nil, &c) { n = 0; thay(CR.singleton_class, :file_moi, ->(p, *a, **q) { File.basename(p) =~ ten && (lan.nil? || (n += 1) <= lan) ? raise(loai, 'x') : g5_file_moi(p, *a, **q) }, &c) }
ghi_do = ->(ten, lan = nil, &c) { n = 0; thay(CR.singleton_class, :file_moi, ->(p, t, **q) { if File.basename(p) =~ ten && (lan.nil? || (n += 1) <= lan) then File.binwrite(p, t.b[0, t.bytesize - 12]); raise(Errno::ENOSPC, 'x') else g5_file_moi(p, t, **q) end }, &c) }
sau_ghi = ->(ten, viec, &c) { thay(CR.singleton_class, :file_moi, ->(p, *a, **q) { r = g5_file_moi(p, *a, **q); viec.call(p) if File.basename(p) =~ ten; r }, &c) }
RK = /\AKET_QUA_LENH_2_NHAP_/; RM = /\ASHA256SUMS_/
# Gài vào đúng điểm chốt: File.rename sang file kết luận. truoc: trước khi đổi tên, sau: ngay sau khi đổi tên xong
$doi = []
gai_chot = ->(truoc: nil, sau: nil, &c) { $doi = []; thay(File.singleton_class, :rename, ->(a, b) { chinh = File.basename(b) == KQ; $doi << [File.basename(a), File.basename(b)]; truoc&.call(b) if chinh; r = g5_rename(a, b); sau&.call(b) if chinh; r }, &c) }
dem_lan = ->(n, loi) { i = 0; ->(_) { raise loi, 'x' if (i += 1) <= n } }

# ================= C1: lượt đạt, thứ tự ghi =================
nhoms('C1') do
  thu = []; l = nil
  thay(CR.singleton_class, :file_moi, ->(p, *a, **q) { r = g5_file_moi(p, *a, **q); thu << [File.basename(p), File.exist?(File.join(File.dirname(p), KQ))]; r }) { l, = lenh2(do_lai: true) }
  d = l.dir; k = kq(d); ten = thu.map(&:first); m = File.read(File.join(d, MF), encoding: 'UTF-8').lines.map { |x| x.chomp.split('  ', 2) }
  bai 'C1-01', 'Trọn lệnh 2 từ bảng lệnh, phiên chưa đo môi trường: ĐẠT ở file, hộp thoại, cách đọc của công cụ và người đọc độc lập', d, :dat, k['dat'] && k['kiem_moi_truong']['dat'] && k['ca'].map { |x| x['id'] } == SC::CHUP_THU && k['ca'].all? { |x| x['sig01'] } && k['sig02']['bai'].size == 9 && k['sig02']['bai'].all? { |x| x[1] } && k['plugin_con_nguyen'] && k['ly_do'].empty?
  c = ten.last(6); ok 'C1-02 [048] Thứ tự: CHUP_THU, ba file báo cáo, bảng SHA256, bản nháp, rồi đổi tên thành KET_QUA_LENH_2.json; không còn bản nháp', c == ['CHUP_THU_01.json', 'BAO_CAO_01.md', 'DANH_SACH_01.csv', 'BAO_CAO_01.html', MF, 'KET_QUA_LENH_2_NHAP_01.txt'] && thu.none?(&:last) && Dir.children(d).grep(/NHAP|THU_HOI/).empty?, c.inspect
  ok 'C1-03 Lúc ghi bảng SHA256, trên đĩa chưa có file kết luận; bảng đã có mã của nó và khớp', thu.find { |x| x[0] == MF }[1] == false && m.count { |h, f| f == KQ && h == G.sha(File.join(d, KQ)) } == 1
  ok 'C1-04 Bảng gồm đúng mọi file của lượt, trừ nhật ký chung và chính nó; không trùng dòng, đều khớp', m.map(&:last).sort == (G.liet_ke(d) - ['nhat_ky.log', MF]).sort && m.all? { |h, f| G.sha(File.join(d, f)) == h } && k['manifest'] == { 'ten' => MF, 'trang_thai' => 'HỢP LỆ', 'ngoai_le' => ['nhat_ky.log', MF] }
  ok 'C1-05 trang_thai và dat là hai khóa cuối', k.keys.last(2) == %w[trang_thai dat]
  ct = L::BaoCao.moi_nhat(d, 'CHUP_THU'); ok 'C1-06 CHUP_THU ghi rõ là số đo, không phải kết luận, và chỉ sang file kết luận', ct['vai_tro'].to_s.include?('KHÔNG phải kết luận') && ct['vai_tro'].include?(KQ)
  bc = File.read(File.join(d, 'BAO_CAO_01.md'), encoding: 'UTF-8')[/^\| Lệnh 2: .*$/]; ok 'C1-07 Báo cáo viết trước khi chốt: ghi CHƯA CHỐT, có số đo, chỉ sang file kết luận, không ghi đạt', bc.include?('| CHƯA CHỐT |') && bc.include?('5/5 ca, SIG-02 9/9 bài') && bc.include?(KQ) && bc !~ /ĐẠT|Đạt/, bc
  bc = CL.dong_bao_cao(d); ok 'C1-08 [048] Dòng báo cáo lập sau khi chốt lấy từ file có thẩm quyền: đạt', bc[1] == true && doc_lap(d) == :dat, bc.inspect
  Dir.mkdir(x = File.join(RA, 'ck')); r = L::CongKhai.tao(d, x); s = G.liet_ke(r).map { |f| File.binread(File.join(r, f)) }.join; ok 'C1-09 Tạo được bản công khai: có file kết luận, không có bảng SHA256, không mã SHA256, không đường dẫn máy', File.exist?(File.join(r, KQ)) && !File.exist?(File.join(r, MF)) && s !~ /(?<![0-9a-f])[0-9a-f]{64}(?![0-9a-f])/ && !s.include?(RA)
  FileUtils.cp_r(d, x2 = Dir.mktmpdir(nil, RA), preserve: true); ok 'C1-10 Bản sao nguyên vẹn của lượt ở nơi khác: vẫn đọc là đạt', CL.doc(File.join(x2, File.basename(d)))[0] == :dat
  l, = lenh2; ok 'C1-11 Lệnh 2 lần nữa trong cùng phiên: dùng lại kết quả môi trường, thư mục mới, lượt cũ không đổi', l.dir != d && doc_lap(l.dir) == :dat && doc_lap(d) == :dat && kq(l.dir)['kiem_moi_truong']['thu_muc'] == k['kiem_moi_truong']['thu_muc']
  L.chup(A, chi: %w[BASE-001]); UI.chay_het; l = L.luot; ok 'C1-12 Lượt không phải lệnh 2: không có file kết luận, báo cáo không có dòng lệnh 2, bảng SHA256 vẫn được ghi như trước', !File.exist?(File.join(l.dir, KQ)) && !File.read(File.join(l.dir, 'BAO_CAO_01.md'), encoding: 'UTF-8').include?('Lệnh 2:') && File.exist?(File.join(l.dir, MF)) && $hop.last.include?('Đã chụp 1/96') && CL.doc(l.dir)[0] == :chua_chot
  File.write(File.join(RA, 'KET_QUA_LENH_2_mau_dat.json'), JSON.pretty_generate(k) + "\n")
end

# ================= C2: không ghi được =================
nhoms('C2') do
  d = chot(ban); bai 'C2-01', 'Đối chứng: chốt trên bản chép, không gài lỗi: ĐẠT', d, :dat, true
  d = ban; hong_ghi.call(RM) { chot(d) }; bai 'C2-02', 'Không ghi được bảng SHA256: KHÔNG ĐẠT, nêu đúng file, ghi rõ không có bảng', d, :khong_dat, thu { kq(d)['ly_do'].all? { |x| x.include?(MF) } && !File.exist?(File.join(d, MF)) && kq(d)['manifest']['ten'].nil? }
  d = ban; ghi_do.call(RM) { chot(d) }; bai 'C2-03', 'Bảng SHA256 lần nào cũng ghi dở: để nguyên phần dở, KHÔNG ĐẠT, không kèm bảng', d, :khong_dat, thu { File.exist?(File.join(d, MF)) && kq(d)['manifest']['ten'].nil? }
  d = ban; ghi_do.call(RM, 1) { chot(d) }; bai 'C2-18', '[048] Bảng SHA256 chỉ ghi dở lần đầu: vẫn KHÔNG ĐẠT, kèm bảng mới hợp lệ có cả phần dở', d, :khong_dat, thu { kq(d)['manifest']['ten'] == 'SHA256SUMS_02.txt' && khop_bang?(d, 'SHA256SUMS_02.txt') && File.read(File.join(d, 'SHA256SUMS_02.txt')).include?("  #{MF}\n") }
  d = ban; sau_ghi.call(RM, ->(p) { File.binwrite(p, File.binread(p).sub(/\A./, 'x')) }) { chot(d) }; bai 'C2-04', 'Bảng SHA256 ghi không báo lỗi nhưng sai trên đĩa: đọc lại thấy, KHÔNG ĐẠT', d, :khong_dat, thu { kq(d)['ly_do'][0].include?('khác nội dung đã ghi') }
  d = ban; hong_ghi.call(RK) { chot(d) }; bai 'C2-05', '[048] Không ghi được bản nháp kết luận, cả ba đợt: không có file kết luận, hộp thoại nói CHƯA CHỐT, không nói là đã ghi KHÔNG ĐẠT', d, :chua_chot, kq(d).nil? && $hop.last.include?('Trên đĩa KHÔNG có kết luận nào')
  d = ban; ghi_do.call(RK, 1) { chot(d) }; bai 'C2-06', '[048] Bản nháp ghi dở một lần: phần dở để nguyên tên nháp, chốt KHÔNG ĐẠT', d, :khong_dat, thu { File.binread(File.join(d, 'KET_QUA_LENH_2_NHAP_01.txt')) !~ /^  "dat": true/ && khop_bang?(d, kq(d)['manifest']['ten']) }
  d = ban; ghi_do.call(RK) { chot(d) }; bai 'C2-07', '[048] Bản nháp lần nào cũng ghi dở: không có file kết luận, CHƯA CHỐT', d, :chua_chot, !File.exist?(File.join(d, KQ))
  d = ban; gai_chot.call(sau: ->(_) { raise Errno::EACCES, 'báo lỗi sau khi đã đổi tên xong' }) { chot(d) }; bai 'C2-08', '[048] Lệnh đổi tên báo lỗi nhưng file kết luận đã đúng từng byte: hỏi đĩa, ĐẠT, nhật ký không ghi là chốt hỏng', d, :dat, $doi.size == 1 && !File.read(File.join(d, 'nhat_ky.log'), encoding: 'UTF-8').include?('KHÔNG CHỐT ĐƯỢC')
  d = ban(->(x) { File.write(File.join(x, KQ), 'có sẵn') }); chot(d); bai 'C2-09', 'Đã có sẵn file kết luận: để nguyên từng byte, KHÔNG ĐẠT', d, :khong_dat, moi_tho(d) == 'có sẵn' && File.exist?(File.join(d, TH))
  gia = { 'lenh' => 2, 'luot' => File.basename(mau), 'manifest' => { 'ten' => MF }, 'trang_thai' => 'ĐẠT', 'dat' => true }
  d = ban(->(x) { File.write(File.join(x, KQ), JSON.pretty_generate(gia)) }); chot(d); bai 'C2-10', 'File có sẵn tự ghi là ĐẠT: để nguyên, không đọc thành đạt, có file thu hồi', d, :khong_dat, JSON.parse(moi_tho(d)) == gia && File.exist?(File.join(d, TH))
  d = ban(->(x) { File.write(File.join(x, 'KET_QUA_LENH_2_NHAP_01.txt'), 'cũ') }); chot(d); bai 'C2-11', '[048] Đã có bản nháp cũ: không ghi đè, dùng tên khác, bản cũ nằm trong bảng', d, :dat, File.read(File.join(d, 'KET_QUA_LENH_2_NHAP_01.txt')) == 'cũ' && File.read(File.join(d, MF)).include?('NHAP_01.txt') && !File.exist?(File.join(d, 'KET_QUA_LENH_2_NHAP_02.txt'))
  d = ban; hong_ghi.call(/\ACHUP_THU_/) { chot(d) }; bai 'C2-12', 'Không ghi được số đo CHUP_THU: KHÔNG ĐẠT, vẫn có kết luận và hộp thoại', d, :khong_dat, thu { kq(d)['ly_do'] == ['KHÔNG GHI ĐƯỢC số đo CHUP_THU (Errno::ENOSPC)'] }
  d = ban; hong_ghi.call(/\ADANH_SACH_/) { chot(d) }; bai 'C2-13', 'Không ghi được báo cáo: KHÔNG ĐẠT, vẫn có kết luận và hộp thoại', d, :khong_dat, thu { kq(d)['ly_do'] == ['KHÔNG GHI ĐƯỢC báo cáo (Errno::ENOSPC)'] }
  d = ban; hong_ghi.call(/./) { chot(d) }; bai 'C2-14', '[048] Đĩa đầy từ đầu: không có file kết luận, hộp thoại CHƯA CHỐT và nêu từng lỗi', d, :chua_chot, ['CHUP_THU', 'báo cáo', MF, KQ].all? { |x| $hop.last.include?(x) }
  d = ban; sau_ghi.call(RK, ->(p) { File.binwrite(p, File.binread(p).sub('5/5', '4/5')) }) { chot(d) }; bai 'C2-15', '[048] Bản nháp ghi không báo lỗi nhưng sai trên đĩa: không được đổi tên thành kết luận', d, :chua_chot, !File.exist?(File.join(d, KQ))
  d = ban; thay(L::Luot, :log, ->(*) { raise Errno::ENOSPC, 'x' }) { chot(d) }; bai 'C2-16', 'Không ghi được dòng nhật ký sau khi chốt: kết luận và hộp thoại không đổi', d, :dat, true
  d = ban; m0 = UI.method(:messagebox); UI.define_singleton_method(:messagebox) { |*| raise 'kẹt' }; $con_ghi = []; $nem = nil; begin; L.ket_lenh_2(L::Luot.new(d), false, []); rescue StandardError => e; $nem = e; ensure; con = $con_ghi.join; $con_ghi = nil; UI.define_singleton_method(:messagebox, m0); end
  ok 'C2-17 Hộp thoại hỏng sau khi chốt: kết luận trên đĩa không đổi, câu kết luận ra Console', $nem.nil? && doc_lap(d) == :dat && con.include?('LỆNH 2: ĐẠT') && !File.exist?(File.join(d, 'kiem_cong_cu', 'DUT_01.json')), con[0, 200]
end

# ================= C3: bằng chứng bị đổi, bị mất =================
nhoms('C3') do
  skp = 'truong_hop/BASE-001/BASE-001.skp'
  d = ban(->(x) { File.binwrite(quyen(x, skp), 'khác') }); chot(d); bai 'C3-01', 'SKP bị đổi sau khi chụp, trước khi chốt: khác hồ sơ, KHÔNG ĐẠT', d, :khong_dat, kq(d)['ly_do'].any? { |x| x.include?('BASE-001.skp sai SHA256') }
  d = ban(->(x) { File.delete(quyen(x, skp)) }); chot(d); bai 'C3-02', 'SKP bị mất trước khi chốt: KHÔNG ĐẠT', d, :khong_dat, kq(d)['ly_do'].any? { |x| x.include?('BASE-001.skp không tồn tại') }
  d = ban; thay(File.singleton_class, :lstat, ->(f) { f.end_with?(skp) ? raise(Errno::EACCES, 'x') : g5_lstat(f) }) { chot(d) }; bai('C3-03', 'Không xác minh được một SKP: KHÔNG ĐẠT, không nói là mất', d, :khong_dat, kq(d)['ly_do'].any? { |x| x.include?('không xác minh được còn hay mất (Errno::EACCES)') })
  d = ban; thay(G.singleton_class, :sha, ->(f) { f.end_with?(skp) ? raise(Errno::EACCES, 'x') : g5_sha(f) }) { chot(d) }; bai 'C3-04', 'Một SKP không đọc được để tính SHA256: KHÔNG ĐẠT', d, :khong_dat, kq(d)['ly_do'].any? { |x| x.include?('không đọc được') }
  d = ban; sau_ghi.call(RM, ->(_) { File.binwrite(quyen(d, skp), 'khác') }) { chot(d) }; bai 'C3-05', 'SKP bị đổi ngay sau khi ghi bảng SHA256: phát hiện trước khi ghi file kết luận', d, :khong_dat, thu { kq(d)['ly_do'][0].include?('BASE-001.skp sai SHA256') && kq(d)['manifest']['ten'] == 'SHA256SUMS_02.txt' && khop_bang?(d, 'SHA256SUMS_02.txt') }
  d = ban; gai_chot.call(sau: ->(_) { File.binwrite(quyen(d, skp), 'khác') }) { chot(d) }; bai 'C3-06', '[048] SKP bị đổi ngay sau điểm chốt: đọc lại thấy, thu hồi, file kết luận không bị sửa', d, :khong_dat, File.exist?(File.join(d, TH)) && kq(d)['dat'] == true && $hop.last.include?('BASE-001.skp sai SHA256')
  d = ban; gai_chot.call(sau: ->(_) { File.write(File.join(d, 'la.txt'), 'x') }) { chot(d) }; bai 'C3-07', '[048] File lạ xuất hiện ngay sau điểm chốt: thu hồi, nêu tên file; xóa file lạ đi cũng không đọc lại thành đạt', d, :khong_dat, thu { $hop.last.include?('la.txt không có trong') && File.delete(File.join(d, 'la.txt')) && CL.doc(d)[0] == :khong_dat && doc_lap(d) == :khong_dat }
  d = ban; thay(CL.singleton_class, :danh_sach, ->(x, *a) { File.exist?(File.join(d, KQ)) ? raise(Errno::EIO, 'x') : g5_danh_sach(x, *a) }) { chot(d) }; bai 'C3-08', '[048] Không liệt kê được thư mục khi đọc lại sau điểm chốt: thu hồi, KHÔNG ĐẠT', d, :khong_dat, File.exist?(File.join(d, TH)) && $hop.last.include?('Errno::EIO')
  d = ban(->(x) { File.write(File.join(x, 'truong_hop/BASE-064/BASE-064_ho_so.json'), '{') }); chot(d); bai 'C3-09', 'Hồ sơ một ca không đọc được: không lập được số liệu, vẫn có kết luận KHÔNG ĐẠT', d, :khong_dat, thu { kq(d)['ly_do'][0].include?('Không lập được kết luận') }
  # Sau khi đã chốt ĐẠT
  sau = lambda { |ma, ten, ly, &c| x = chot(ban); c.call(x); ok "#{ma} #{ten}: không còn đọc là đạt", doc_lap(x) != :dat && CL.doc(x)[0] != :dat && CL.doc(x)[1].join('; ').include?(ly), CL.doc(x).inspect }
  sua_kq = ->(x, &c) { k = kq(x); c.call(k); File.write(File.join(x, KQ), JSON.pretty_generate(k) + "\n") }
  sau.call('C3-10', 'Đã chốt, rồi SKP bị đổi', 'BASE-001.skp sai SHA256') { |x| File.binwrite(quyen(x, skp), 'khác') }
  sau.call('C3-11', 'Đã chốt, rồi file kết luận bị sửa một chữ', "#{KQ} sai SHA256") { |x| sua_kq.call(x) { |k| k['tom_tat'] = '5/5' } }
  sau.call('C3-12', 'Đã chốt, rồi mất bảng SHA256', 'không đọc được') { |x| File.delete(File.join(x, MF)) }
  sau.call('C3-13', 'Đã chốt, rồi mất file kết luận', 'chưa có') { |x| File.delete(File.join(x, KQ)) }
  sau.call('C3-14', 'Bảng SHA256 không có dòng của file kết luận', 'đúng một dòng') { |x| m = File.join(x, MF); File.write(m, File.readlines(m).reject { |y| y.include?(KQ) }.join) }
  sau.call('C3-15', 'Bảng SHA256 có hai dòng của file kết luận', 'trùng dòng') { |x| m = File.join(x, MF); y = File.readlines(m); File.write(m, (y + [y.find { |z| z.include?(KQ) }]).join) }
  dong_lai = ->(x) { m = File.join(x, MF); File.write(m, File.readlines(m).map { |y| y.include?(KQ) ? "#{G.sha(File.join(x, KQ))}  #{KQ}\n" : y }.join) } # sửa cả bảng cho khớp
  sau.call('C3-16', 'File kết luận của lượt khác, mã đã được làm cho khớp', 'không thuộc lệnh 2') { |x| sua_kq.call(x) { |k| k['luot'] = 'BASE_khac' }; dong_lai.call(x) }
  sau.call('C3-17', 'dat true nhưng trang_thai không phải ĐẠT, mã đã khớp', 'tự mâu thuẫn') { |x| sua_kq.call(x) { |k| k['trang_thai'] = 'KHÔNG ĐẠT' }; dong_lai.call(x) }
  sau.call('C3-18', 'dat là chuỗi "true", mã đã khớp', 'không đúng khuôn') { |x| sua_kq.call(x) { |k| k['dat'] = 'true' }; dong_lai.call(x) }
  sau.call('C3-19', 'Tên bảng SHA256 trỏ ra ngoài lượt', 'không rõ tên bảng') { |x| sua_kq.call(x) { |k| k['manifest']['ten'] = '../SHA256SUMS_01.txt' }; FileUtils.cp(File.join(x, MF), File.dirname(x)); dong_lai.call(x) }
  x = chot(ban); r = thay(File.singleton_class, :lstat, ->(f) { File.basename(f) == KQ ? raise(Errno::EACCES, 'x') : g5_lstat(f) }) { CL.doc(x) }; ok 'C3-20 Không xác minh được file kết luận còn hay mất: không đạt, không gọi là chưa chốt', r[0] == :khong_ro && r[1][0].include?('Errno::EACCES'), r.inspect
end

# ================= C4: dừng, đứt, bị ngắt =================
nhoms('C4') do
  l, = lenh2 { nhip(1); L.dung }; d = l.dir; k = kq(d)
  bai 'C4-01', 'Người dùng dừng sau ca đầu: CHƯA HOÀN THÀNH, KHÔNG ĐẠT, có số liệu tiến độ, bảng SHA256 khớp', d, :khong_dat, k['trang_thai'] == 'CHƯA HOÀN THÀNH' && k['chua_xong'] && k['ly_do'].include?('bị dừng giữa chừng') && k['ca'].count { |x| x['trang_thai'] == 'CHƯA CHỤP' }.between?(1, 4) && khop_bang?(d, k['manifest']['ten'])
  File.write(File.join(RA, 'KET_QUA_LENH_2_mau_dung.json'), JSON.pretty_generate(k) + "\n")
  # Chạy nốt bằng lệnh 4: kết luận của lệnh 2 không tự đổi thành đạt
  cu = moi_tho(d); $hop.clear; L.xin_model_dau!; thay(L::DanhSach.singleton_class, :tat_ca, -> { x = g5_tat_ca; caller.any? { |y| y.include?("chay_tiep'") } ? x.select { |c| SC::CHUP_THU.include?(c[:id]) } : x }) { L.tiep_tuc(d); UI.chay_het }
  ok 'C4-02 Chạy nốt lượt đó bằng lệnh 4, đủ năm ca đạt: file kết luận của lệnh 2 giữ nguyên từng byte, vẫn KHÔNG ĐẠT', L::Luot.new(d).ho_so.count { |h| h['sig01']['dat'] } == 5 && moi_tho(d) == cu && CL.doc(d)[0] == :khong_dat && doc_lap(d) == :khong_dat && $hop.any? && $hop.none? { |x| x.include?('LỆNH 2') }
  $gsu_save_as = nil; l, = lenh2 { $gsu_save_as = true }; d = l.dir; k = kq(d); bai 'C4-03', 'Lượt đứt giữa chừng: có file kết luận KHÔNG ĐẠT, có DUT trong bảng SHA256, hộp thoại nêu lỗi', d, :khong_dat, k['ly_do'][0].start_with?('lượt bị đứt') && k['loai_loi'] == 'L2' && !k['chua_xong'] && File.read(File.join(d, MF)).include?('DUT_01.json') && khop_bang?(d) && nha_het?(d)
  e = nil; thay(SC, :chay_sig02, ->(*) { raise Interrupt }) { l, e = lenh2 }; d = l.dir; k = kq(d)
  ok 'C4-04 Bị ngắt (Interrupt) khi đang chạy: ghi CHƯA HOÀN THÀNH, KHÔNG ĐẠT, bảng khớp, Interrupt được ném lại, không hiện hộp thoại', e.is_a?(Interrupt) && k['trang_thai'] == 'CHƯA HOÀN THÀNH' && !k['dat'] && k['loai_loi'] == 'L5' && khop_bang?(d) && doc_lap(d) == :khong_dat && $hop.empty? && nha_het?(d), [e.class, k && k['ly_do'], $hop].inspect
  File.write(File.join(RA, 'KET_QUA_LENH_2_mau_ngat.json'), JSON.pretty_generate(k) + "\n")
  ngat = lambda { |ma, ten, mau_ten, truoc, mong, &dk| x = ban; y = begin; thay(CR.singleton_class, :file_moi, ->(p, *a, **q) { trung = File.basename(p) =~ mau_ten && !@da_ngat; if trung && truoc then @da_ngat = true; raise Interrupt end; r = g5_file_moi(p, *a, **q); if trung then @da_ngat = true; raise Interrupt end; r }) { chot(x) }; nil; rescue Interrupt => z; z; ensure; CR.instance_variable_set(:@da_ngat, nil); end
    ok "#{ma} #{ten}", y.is_a?(Interrupt) && doc_lap(x) == mong && CL.doc(x)[0] == mong && dk.call(x, kq(x)), [y.class, CL.doc(x), kq(x)].inspect[0, 600] }
  chua = ->(_, q) { q['trang_thai'] == 'CHƯA HOÀN THÀNH' && q['ly_do'].last.include?('Bị ngắt khi đang chốt') }
  ngat.call('C4-05', 'Bị ngắt khi đang viết báo cáo: ghi CHƯA HOÀN THÀNH, ném lại', /\ABAO_CAO_/, true, :khong_dat, &chua)
  ngat.call('C4-06', 'Bị ngắt ngay sau khi ghi bảng SHA256, trước file kết luận: không có file ĐẠT, ném lại', RM, false, :khong_dat, &chua)
  x = ban; y = begin; gai_chot.call(sau: ->(_) { raise Interrupt }) { chot(x) }; nil; rescue Interrupt => z; z; end; ok 'C4-07 [048] Bị ngắt ngay sau khi đổi tên xong: đã qua điểm chốt nên giữ ĐẠT, không sửa gì, ném lại', y.is_a?(Interrupt) && doc_lap(x) == :dat && CL.doc(x)[0] == :dat && Dir.children(x).grep(/NHAP|THU_HOI/).empty?, CL.doc(x).inspect
  d = ban; y = begin; m0 = UI.method(:messagebox); UI.define_singleton_method(:messagebox) { |*| raise Interrupt }; L.ket_lenh_2(L::Luot.new(d), false, []); nil; rescue Interrupt => z; z; ensure; UI.define_singleton_method(:messagebox, m0); end
  ok 'C4-08 Bị ngắt ở hộp thoại, sau khi đã xác minh xong: kết luận đã chốt không đổi, ném lại', y.is_a?(Interrupt) && doc_lap(d) == :dat && CL.doc(d)[0] == :dat
  d = chot(ban, false, ['Còn file tạm: x.skp']); bai 'C4-09', 'Dọn dẹp chưa sạch: KHÔNG ĐẠT, nêu ở file và hộp thoại', d, :khong_dat, kq(d)['ly_do'] == ['chưa dọn sạch'] && kq(d)['trang_thai'] == 'KHÔNG ĐẠT' && kq(d)['chua_don'] == ['Còn file tạm: x.skp'] && $hop.last.include?('Còn file tạm: x.skp')
  d = ban(->(x) { f = File.join(x, 'moi_truong.json'); j = G.doc_json(f); j['kiem_moi_truong'] = nil; File.write(f, JSON.generate(j)) }); chot(d); bai 'C4-10', 'Lượt không có kết quả kiểm môi trường đạt: KHÔNG ĐẠT', d, :khong_dat, kq(d)['ly_do'] == ['không có kết quả kiểm môi trường đạt']
  so = Dir.children(A).grep(/\ABASE_/).size; $ma_mo = 7; $hop.clear; don; quen; $ma_mo = 7; L.bang_lenh; UI.chay_het; $ma_mo = nil; ok 'C4-11 Kiểm môi trường không đạt: lệnh 2 không tạo lượt, không có kết luận nào', Dir.children(A).grep(/\ABASE_/).size == so && $hop.last.include?('KHÔNG ĐẠT, chưa chụp gì')
  thay(SC, :chay_sig02, ->(*) { raise L::LoiBangChung, 'gài' }) { hong_ghi.call(/\ADUT_/) { l, = lenh2 } }; d = l.dir; ok 'C4-12 Lượt đứt mà không ghi được cả DUT: không có file kết luận, đọc là chưa chốt, hộp thoại báo lỗi và chưa hoàn thành', doc_lap(d) == :chua_chot && CL.doc(d)[0] == :chua_chot && $hop.last.include?('Dừng vì lỗi') && $hop.last.include?('CHƯA hoàn thành') && !$hop.last.include?('LỆNH 2: ĐẠT'), $hop.last
end

# ================= C5: phạm vi sửa =================
nhoms('C5') do
  goc = ENV['LQD_GOC_141'] || File.expand_path('../../LQD_BASE_1.4.1', __dir__)
  if File.directory?(goc)
    f = ->(x) { Dir.children(File.join(x, 'ma')).sort }; khac = f[goc].reject { |x| File.binread(File.join(goc, 'ma', x)) == File.binread(File.join(CC, 'ma', x)) }
    ok 'C5-01 So với 1.4.1: chỉ thêm chot_lenh_2.rb, chỉ sửa bao_cao, dieu_phoi, moi_truong; mã lệnh 1 giống hệt từng byte', f[CC] - f[goc] == ['chot_lenh_2.rb'] && (f[goc] - f[CC]).empty? && khac == %w[bao_cao.rb dieu_phoi.rb moi_truong.rb], khac.inspect
    a, b = [goc, CC].map { |x| File.readlines(File.join(x, 'ma', 'moi_truong.rb'), encoding: 'UTF-8') }; ok 'C5-02 moi_truong.rb chỉ đổi số phiên bản', a.size == b.size && a.zip(b).select { |x, y| x != y } == [["  PHIEN_BAN = '1.4.1'.freeze\n", "  PHIEN_BAN = '1.4.2'.freeze\n"]]
    ok 'C5-03 goc/ giống hệt 1.4.1', Dir.children(File.join(goc, 'goc')).all? { |x| File.binread(File.join(goc, 'goc', x)) == File.binread(File.join(CC, 'goc', x)) }
  end
  t = File.read(File.join(CC, 'ma', 'chot_lenh_2.rb'), encoding: 'UTF-8'); ok 'C5-04 chot_lenh_2.rb không gọi API của SketchUp, không xóa file nào; chỉ đổi tên đúng một chỗ, sang file kết luận', t.scan(/File\.rename\(/).size == 1 && t !~ /Sketchup\.|UI\.|active_model|File\.delete|unlink|rm_/
end
# ================= C6: thư mục phải đúng bảng cả SAU khi đã chốt (048, FIX-01) =================
nhoms('C6') do
  nen = chot(ban); ok 'C6-01 Lượt vừa chốt: công cụ và người đọc độc lập đều đọc là đạt', CL.doc(nen)[0] == :dat && doc_lap(nen) == :dat
  la = lambda do |ma, ten, f, nd = 'x'|
    p = File.join(nen, f); FileUtils.mkdir_p(File.dirname(p)); File.write(p, nd); a = CL.doc(nen); b = doc_lap(nen); File.delete(p); c = [CL.doc(nen)[0], doc_lap(nen)]
    ok "#{ma} Thêm #{ten} sau khi chốt: KHÔNG HỢP LỆ, nêu tên file, người đọc độc lập cũng không nhận; bỏ file đó đi thì thư mục lại đúng bảng nên đọc lại là đạt", a[0] == :khong_hop_le && a[1] == ["#{f} không có trong #{MF}"] && b == :khong_dat && c == [:dat, :dat], [a, b, c].inspect
  end
  la.call('C6-02', 'một file ở gốc', 'la.bin'); la.call('C6-03', 'một file .txt', 'ghi_chu.txt'); la.call('C6-04', 'một file .json', 'them.json', '{}')
  la.call('C6-05', 'một file trong thư mục con', 'truong_hop/BASE-064/la.skp'); la.call('C6-06', 'một file ẩn', '.an'); la.call('C6-07', 'một file ở thư mục con mới, ba cấp', 'moi/a/b.txt'); FileUtils.rm_rf(File.join(nen, 'moi'))
  la.call('C6-08', 'một bảng SHA256 khác', 'SHA256SUMS_99.txt', File.read(File.join(nen, MF))); la.call('C6-09', 'nhat_ky.log nhưng ở thư mục con', 'kiem_cong_cu/nhat_ky.log'); la.call('C6-10', 'một bản nháp kết luận', 'KET_QUA_LENH_2_NHAP_01.txt', moi_tho(nen))
  File.symlink('/etc/hostname', x = File.join(nen, 'lien_ket')); a = CL.doc(nen); b = doc_lap(nen); File.delete(x); ok 'C6-11 Có thứ không phải file thường (liên kết): không nhận', a[0] == :khong_hop_le && a[1][0].include?('không phải file thường') && b == :khong_dat, a.inspect
  File.open(File.join(nen, 'nhat_ky.log'), 'a') { |f| f.write("thêm\n") }; ok 'C6-12 Nhật ký chung được ghi thêm, đúng ngoại lệ đã quy định: vẫn đạt', CL.doc(nen)[0] == :dat && doc_lap(nen) == :dat
  Dir.mkdir(x = File.join(nen, 'rong')); a = CL.doc(nen)[0]; Dir.rmdir(x); ok 'C6-13 Thư mục con rỗng không phải bằng chứng: không làm đổi kết luận, đúng chính sách', a == :dat
  r = thay(Dir.singleton_class, :entries, ->(p, **k) { p.end_with?('BASE-085') ? raise(Errno::EACCES, 'x') : g5_entries(p, **k) }) { CL.doc(nen) }; ok 'C6-14 Không liệt kê được một thư mục con: không đạt, nêu loại lỗi', r[0] == :khong_ro && r[1][0].include?('Errno::EACCES'), r.inspect
  r = thay(File.singleton_class, :lstat, ->(p) { p.end_with?('moi_truong.json') ? raise(Errno::EIO, 'x') : g5_lstat(p) }) { CL.doc(nen) }; ok 'C6-15 Không đọc được loại của một file: không đạt', r[0] == :khong_ro, r.inspect
  m = File.readlines(File.join(nen, MF)).map { |y| y.chomp.split('  ', 2)[1] }; ok 'C6-16 Lập bảng và đọc dùng cùng một cách liệt kê: danh_sach của thư mục đúng bằng bảng cộng hai ngoại lệ', CL.danh_sach(nen).sort == (m + ['nhat_ky.log', MF]).sort && CL.ngoai_le(MF) == ['nhat_ky.log', MF]
  t = File.read(File.join(CC, 'ma', 'chot_lenh_2.rb'), encoding: 'UTF-8'); ok 'C6-17 Mã nguồn: chot_lenh_2.rb không còn cách liệt kê thứ hai', t.scan('Dir.entries').size == 1 && !t.include?('liet_ke') && t !~ /Dir\.(glob|children|\[)/
  # Các lệnh khác không được ghi vào lượt đã chốt ĐẠT
  truoc = G.liet_ke(nen).map { |f| [f, G.sha(File.join(nen, f))] }; Dir.mkdir(hai = File.join(RA, 'noi_hai'))
  { 'C6-18 Lệnh 4 (chạy tiếp)' => -> { L.tiep_tuc(nen) }, 'C6-19 Lệnh 5 (BAK-01, BAK-02)' => -> { L.sao_luu(nen, hai) }, 'C6-20 Lệnh 6 (BAK-03)' => -> { L.bak03(nen, File.join(hai, File.basename(nen))) } }.each do |ten, viec|
    $hop.clear; $hoi_that = true; viec.call; UI.chay_het; $hoi_that = nil
    ok "#{ten} trên lượt lệnh 2 đã chốt ĐẠT: từ chối, không hỏi model, không file nào đổi, kết luận còn hiệu lực", $hop.size == 1 && $hop[0].include?('đã chốt kết luận') && G.liet_ke(nen).map { |f| [f, G.sha(File.join(nen, f))] } == truoc && doc_lap(nen) == :dat && Dir.children(hai).empty?, $hop.inspect
  end
  File.write(File.join(nen, 'la.txt'), 'x'); bc = CL.dong_bao_cao(nen); ok 'C6-21 Báo cáo đọc lượt có file lạ: ghi KHÔNG ĐẠT, nêu file', bc[1] == false && bc[2].include?('la.txt'), bc.inspect
end

# ================= C7: điểm chốt (048, FIX-02) =================
nhoms('C7') do
  skp = 'truong_hop/BASE-001/BASE-001.skp'
  nguyen = ->(d) { kq(d) && kq(d)['dat'] == true && kq(d)['trang_thai'] == 'ĐẠT' } # file đã chốt không bị ai sửa
  d = ban; gai_chot.call { chot(d) }; bai 'C7-01', 'Chốt bình thường: đúng một lần đổi tên, từ bản nháp sang file kết luận', d, :dat, $doi == [['KET_QUA_LENH_2_NHAP_01.txt', KQ]]
  d = ban; co = nil; gai_chot.call(truoc: ->(b) { co = [File.exist?(b), CL.lech_thu_muc(d, MF, nhap: 'KET_QUA_LENH_2_NHAP_01.txt')] }) { chot(d) }; bai 'C7-02', 'Ngay trước điểm chốt: chưa có file kết luận, mọi phép kiểm thư mục đã xong và khớp', d, :dat, co == [false, []], co.inspect
  d = ban; gai_chot.call(truoc: dem_lan.call(2, Errno::EACCES)) { chot(d) }; bai 'C7-03', 'Đổi tên lỗi nhất thời hai lần, như Windows đang giữ file: thử lại, ĐẠT', d, :dat, $doi.size == 3
  d = ban; gai_chot.call(truoc: dem_lan.call(4, Errno::EACCES)) { chot(d) }; bai 'C7-04', 'Đổi tên lỗi suốt đợt đầu: trên đĩa chưa có gì phải hạ, chốt KHÔNG ĐẠT ở đợt sau', d, :khong_dat, thu { kq(d)['ly_do'][0].include?('bước đổi tên bản nháp') && khop_bang?(d, kq(d)['manifest']['ten']) }
  d = ban; gai_chot.call(truoc: ->(_) { raise Errno::EACCES, 'x' }) { chot(d) }; bai 'C7-05', 'Đổi tên lỗi mãi: CHƯA CHỐT ở cả ba nơi, không tuyên bố đã ghi KHÔNG ĐẠT', d, :chua_chot, !$hop.last.include?('LỆNH 2: KHÔNG ĐẠT') && $hop.last.include?('Trên đĩa KHÔNG có kết luận nào')
  # Tình huống 048 nêu đích danh: đã có ĐẠT trên đĩa, phát sinh lỗi, đổi tên hỏng, ghi lại hỏng, đọc độc lập
  tat = lambda { |viec, &c| khoa = false; hong = ->(goc) { ->(p, *a, **q) { khoa ? raise(Errno::EACCES, 'x') : send(goc, p, *a, **q) } }; thay(CR.singleton_class, :file_moi, hong[:g5_file_moi]) { gai_chot.call(truoc: ->(_) { raise Errno::EACCES, 'x' if khoa }, sau: ->(_) { viec.call; khoa = true }, &c) } }
  d = ban; tat.call(-> { File.binwrite(quyen(d, skp), 'khác') }) { chot(d) }; bai 'C7-06', 'ĐẠT đã ghi, SKP bị đổi, từ đó mọi lần đổi tên và ghi file đều hỏng: ba nơi cùng nói không đạt', d, :khong_dat, nguyen[d] && !File.exist?(File.join(d, TH)) && CL.doc(d)[0] == :khong_hop_le && $doi.size == 1 && $hop.last.include?("không ghi được #{TH}")
  d = ban; tat.call(-> { File.write(File.join(d, 'la.txt'), 'x') }) { chot(d) }; bai 'C7-07', 'Như trên, lỗi là file lạ: ba nơi cùng nói không đạt', d, :khong_dat, nguyen[d] && !File.exist?(File.join(d, TH))
  d = ban; tat.call(-> { File.delete(quyen(d, skp)) }) { chot(d) }; bai 'C7-08', 'Như trên, lỗi là mất SKP: ba nơi cùng nói không đạt', d, :khong_dat, nguyen[d] && !File.exist?(File.join(d, TH))
  d = ban; r = nil; tat.call(-> {}) { thay(CL.singleton_class, :danh_sach, ->(x, *a) { File.exist?(File.join(d, KQ)) ? raise(Errno::EIO, 'x') : g5_danh_sach(x, *a) }) { chot(d); r = CL.doc(d)[0] } }
  ok 'C7-09 ĐẠT đã ghi, sau đó công cụ không đọc lại được và cũng không ghi được gì: hộp thoại nói KHÔNG XÁC MINH ĐƯỢC, không nói ĐẠT, cũng không tuyên bố là KHÔNG ĐẠT', r == :khong_ro && $hop.last.include?('LỆNH 2: KHÔNG XÁC MINH ĐƯỢC') && $hop.last.include?('chưa biết kết luận') && !$hop.last.include?('LỆNH 2: KHÔNG ĐẠT'), [$hop.last, r].inspect
  d = ban; n = 0; thay(CL.singleton_class, :danh_sach, ->(x, *a) { File.exist?(File.join(d, KQ)) && a.empty? && (n += 1) <= 2 ? raise(Errno::EIO, 'x') : g5_danh_sach(x, *a) }) { chot(d) }; bai 'C7-10', 'Đọc lại lỗi nhất thời hai lần: hỏi lại, ĐẠT, không thu hồi', d, :dat, n >= 2 && !File.exist?(File.join(d, TH))
  d = ban; thay(File.singleton_class, :binread, ->(p, *a) { File.basename(p) =~ /NHAP/ ? raise(Errno::EIO, 'x') : g5_binread(p, *a) }) { chot(d) }; bai 'C7-11', 'Không đọc lại được bản nháp: không đổi tên, CHƯA CHỐT', d, :chua_chot, true
  cat = lambda { |ma, ten, mong, gai, &dk| x = ban; y = begin; gai.call(x); nil; rescue Interrupt => z; z; end; r = [doc_lap(x), CL.doc(x)[0]]; ok "#{ma} #{ten}", y.is_a?(Interrupt) && r == [mong, mong] && $hop.empty? && (dk.nil? || dk.call(x)), [y.class, r, kq(x) && kq(x)['ly_do']].inspect }
  mot = ->(loi) { da = false; ->(*) { unless da then da = true; raise loi end } }
  cat.call('C7-12', 'Bị ngắt TRƯỚC điểm chốt (sau khi ghi bản nháp): chốt CHƯA HOÀN THÀNH, ném lại', :khong_dat, ->(x) { sau_ghi.call(RK, mot[Interrupt]) { chot(x) } }) { |x| kq(x)['trang_thai'] == 'CHƯA HOÀN THÀNH' && khop_bang?(x, kq(x)['manifest']['ten']) }
  cat.call('C7-13', 'Bị ngắt NGAY TẠI điểm chốt, chưa đổi tên: chốt CHƯA HOÀN THÀNH, ném lại', :khong_dat, ->(x) { gai_chot.call(truoc: mot[Interrupt]) { chot(x) } }) { |x| kq(x)['trang_thai'] == 'CHƯA HOÀN THÀNH' }
  cat.call('C7-14', 'Bị ngắt NGAY TẠI điểm chốt, đã đổi tên xong: giữ ĐẠT, ném lại', :dat, ->(x) { gai_chot.call(sau: mot[Interrupt]) { chot(x) } }, &nguyen)
  cat.call('C7-15', 'Bị ngắt SAU điểm chốt, đang đọc lại: giữ ĐẠT, ném lại', :dat, ->(x) { thay(CL, :doc_lai, -> { raise Interrupt }) { chot(x) } }, &nguyen)
  cat.call('C7-16', 'Bị ngắt trước điểm chốt và không ghi được gì nữa: CHƯA CHỐT, ném lại', :chua_chot, ->(x) { m = mot[Interrupt]; thay(CR.singleton_class, :file_moi, ->(p, *a, **q) { File.basename(p) =~ RM ? (m.call; raise(Errno::ENOSPC, 'x')) : File.basename(p) =~ RK ? raise(Errno::ENOSPC, 'x') : g5_file_moi(p, *a, **q) }) { chot(x) } })
  # Đi đúng hàng đợi thật
  l = e = nil; thay(CR.singleton_class, :hop, ->(*) { raise Interrupt }) { l, e = lenh2 }; d = l.dir
  ok 'C7-17 Trọn lệnh 2, bị ngắt ở hộp thoại cuối: không ghi DUT vào lượt đã chốt, chỉ thêm dòng ở nhật ký chung, kết luận vẫn đạt, ném lại', e.is_a?(Interrupt) && doc_lap(d) == :dat && CL.doc(d)[0] == :dat && Dir.glob("#{d}/kiem_cong_cu/DUT*").empty? && File.read(File.join(d, 'nhat_ky.log'), encoding: 'UTF-8').include?('BỊ NGẮT ở bước kết thúc lệnh 2') && nha_het?(d), [e.class, CL.doc(d)].inspect
  da = false; e = nil; thay(CR.singleton_class, :file_moi, ->(p, *a, **q) { if File.basename(p) =~ RM && !da then da = true; raise Interrupt end; g5_file_moi(p, *a, **q) }) { l, e = lenh2 }; d = l.dir
  ok 'C7-18 Trọn lệnh 2, bị ngắt khi đang ghi bảng SHA256: CHƯA HOÀN THÀNH, không đạt, có DUT, ném lại', e.is_a?(Interrupt) && doc_lap(d) == :khong_dat && kq(d)['trang_thai'] == 'CHƯA HOÀN THÀNH' && Dir.glob("#{d}/kiem_cong_cu/DUT*").size == 1 && nha_het?(d), [e.class, CL.doc(d)].inspect
  d = chot(ban); File.write(File.join(d, KQ), moi_tho(d).sub(/^  "dat": true/, '  "dat": false')); ok 'C7-19 File kết luận bị sửa thành false sau khi chốt: đọc là không đạt', CL.doc(d)[0] == :khong_dat && doc_lap(d) == :khong_dat
  d = ban; $console_hong = IOError.new('kẹt'); chot(d); $console_hong = nil; bai 'C7-20', '[050] Console hỏng khi lập kết luận: KHÔNG ĐẠT, có loại lỗi và số lần', d, :khong_dat, thu { kq(d)['loi_console']['loai'] == 'IOError' && kq(d)['ly_do'].any? { |x| x.start_with?('Console không ghi được trước khi chốt') } }
  b = $bang.map { |x| x.values_at('doc_tu_dia', 'cong_cu_doc') }; ok 'C7-21 Mọi tình huống chốt đã thử trong lần chạy này: không có trường hợp nào người đọc độc lập ra đạt mà công cụ không ra đạt, hoặc ngược lại', b.size >= 10 && b.all? { |x, y| (x == 'dat') == (y == 'dat') }, b.size
  d = ban; thay(CL.singleton_class, :lech_thu_muc, ->(x, b, **q) { r = g5_lech_thu_muc(x, b, **q); File.write(File.join(d, KQ), 'của người khác') if q[:nhap] && !File.exist?(File.join(d, KQ)); r }) { gai_chot.call { chot(d) } }; bai 'C7-23', 'File kết luận lạ xuất hiện sau khi đã xác minh thư mục, ngay trước lúc đổi tên: không đè, không đổi tên, KHÔNG ĐẠT', d, :khong_dat, moi_tho(d) == 'của người khác' && $doi.empty?
  doi = File.join(RA, 'doi.txt'); File.write(doi, 'a'); File.write("#{doi}2", 'b'); File.rename(doi, "#{doi}2"); ok 'C7-22 File.rename đè được file có sẵn, nên phải kiểm trước khi đổi tên; C7-23 chứng minh có kiểm', File.read("#{doi}2") == 'a'
end

# ================= C8: chay.rb nạp module (048, FIX-04) =================
nhoms('C8') do
  ok 'C8-00 chay.rb nạp được module chot_lenh_2', defined?(L::ChotLenh2) == 'constant'
  loi = StringIO.new; cu, $stderr, v = $stderr, loi, $VERBOSE; $VERBOSE = true; begin; load File.join(CC, 'chay.rb'); load File.join(CC, 'chay.rb'); ensure; $stderr, $VERBOSE = cu, v; end
  ds = $LOADED_FEATURES.select { |f| f.include?('/ma/') && f.start_with?(File.realpath(CC)) }.map { |f| File.basename(f) }
  ok 'C8-01 Nạp chay.rb thêm hai lần: mỗi module đúng một lần, không có cảnh báo định nghĩa lại hằng', ds.size == Dir.children(File.join(CC, 'ma')).size && ds.uniq.size == ds.size && !loi.string.include?('already initialized'), [ds.size, loi.string[0, 200]].inspect
  chay = File.read(File.join(CC, 'chay.rb'), encoding: 'UTF-8'); mod = chay[/%w\[(.*?)\]\.each/m, 1].split; ok 'C8-02 Danh sách nạp trong chay.rb đúng bằng các file trong ma/, không trùng; chot_lenh_2 đứng sau bao_cao, trước dieu_phoi', mod.sort == Dir.children(File.join(CC, 'ma')).map { |f| f.sub('.rb', '') }.sort && mod.uniq.size == mod.size && mod.index('bao_cao') < mod.index('chot_lenh_2') && mod.index('chot_lenh_2') < mod.index('dieu_phoi') && mod.last == 'dieu_phoi'
  goc = ENV['LQD_GOC_141'] || File.expand_path('../../LQD_BASE_1.4.1', __dir__)
  if File.directory?(goc)
    a, b = [goc, CC].map { |x| File.readlines(File.join(x, 'chay.rb'), encoding: 'UTF-8') }; k = a.zip(b).reject { |x, y| x == y }
    ok 'C8-03 chay.rb so với 1.4.1: chỉ hai dòng chú thích đổi số phiên bản, và thêm đúng một tên module', a.size == b.size && k.size == 3 && k.first(2).all? { |x, y| x.start_with?('#') && x.gsub('1.4.1', '1.4.2') == y } && k[2][0].sub('bao_cao cong_khai', 'bao_cao chot_lenh_2 cong_khai') == k[2][1], k.inspect
  end
  # Chạy trong tiến trình Ruby riêng, trên bản chép có module hỏng
  thu_nap = lambda do |viec|
    x = Dir.mktmpdir(nil, RA); FileUtils.cp_r([File.join(CC, 'chay.rb'), File.join(CC, 'ma'), File.join(CC, 'goc')], x); m = File.join(x, 'ma', 'chot_lenh_2.rb'); giu = File.read(m); viec.call(m)
    kb = File.join(x, 'thu.rb'); File.write(kb, <<~K)
      require #{File.join(__dir__, 'gia_lap').inspect}
      $thu_muc_plugins = #{PL.inspect}; load #{File.join(PL, 'LQD_Stair.rb').inspect}; require #{File.join(PL, 'LQD_Stair', 'main.rb').inspect}
      $hop = []; module UI; def self.messagebox(t, *) $hop << t; 1 end; end
      nap = -> { begin; load #{File.join(x, 'chay.rb').inspect}; 'khong loi'; rescue ScriptError, StandardError => e; e.class.to_s; end }
      kq = [nap.call, defined?(LqdBase) && LqdBase.respond_to?(:bang_lenh) ? 'co lenh' : 'khong co lenh', $hop.size]
      File.write(#{m.inspect}, #{giu.inspect})
      kq += [nap.call, LqdBase.respond_to?(:bang_lenh) ? 'co lenh' : 'khong co lenh', $LOADED_FEATURES.count { |f| f.end_with?('chot_lenh_2.rb') }]
      $stderr.puts 'KQ ' + kq.join('|')
    K
    `#{RbConfig.ruby} -w #{kb} 2>&1`.force_encoding('UTF-8')
  end
  { 'C8-04 Thiếu file chot_lenh_2.rb' => [->(m) { File.delete(m) }, 'LoadError'], 'C8-05 chot_lenh_2.rb hỏng cú pháp' => [->(m) { File.write(m, "module LqdBase\n") }, 'SyntaxError'], 'C8-06 chot_lenh_2.rb ném lỗi khi nạp' => [->(m) { File.write(m, "raise 'hỏng'\n") }, 'RuntimeError'] }.each do |ten, (viec, loai)|
    r = thu_nap.call(viec); ok "#{ten}: báo #{loai}, không có bảng lệnh nào, nên không lệnh nào chạy được khi thiếu module; đặt lại file đúng rồi nạp lại thì đủ, không nạp trùng", r.include?("KQ #{loai}|khong co lenh|0|khong loi|co lenh|1") && !r.include?('already initialized'), r[-400..-1]
  end
  don; quen; dat, k = do_mt; ok 'C8-07 Lệnh 1 không đổi: 80/80, 36/36, 252 lệnh API, thư mục bằng chứng không có file nào của lệnh 2', dat && k['tom_tat'] == '80/80 lần thay model, 36/36 lần để yên, chu trình đầy đủ ĐẠT, 252 lệnh API' && Dir.glob("#{A}/KIEM*/*").none? { |f| f.include?('LENH_2') }, k['tom_tat']
end

# ================= C9: kiểm môi trường của lệnh 2 (048, mục V.6) =================
nhoms('C9') do
  so = -> { Dir.children(A).grep(/\AKIEM/).size }
  cu = Dir.children(A); l1, = lenh2(do_lai: true); n1 = so.call; moi = (Dir.children(A) - cu).grep(/\AKIEM/); ok 'C9-01 Chưa có kết quả môi trường: lệnh 2 tự đo trước khi chụp, kết luận mang đúng thư mục đo đó', moi.size == 1 && kq(l1.dir)['kiem_moi_truong']['thu_muc'] == moi[0] && doc_lap(l1.dir) == :dat
  l2, = lenh2; ok 'C9-02 Cùng tiến trình, kết quả còn hợp lệ: dùng lại, không đo thêm', so.call == n1 && kq(l2.dir)['kiem_moi_truong'] == kq(l1.dir)['kiem_moi_truong'] && doc_lap(l2.dir) == :dat
  mo = lambda { UI.define_singleton_method(:select_directory) { |*| A }; UI.define_singleton_method(:inputbox) { |*| [SC::LENH[1]] }; L.instance_variable_set(:@luot, nil); L.bang_lenh; UI.chay_het; L.luot }
  don; L.instance_variable_set(:@moi_truong_pid, Process.pid + 1); l3 = mo.call; ok 'C9-03 Kết quả của tiến trình SketchUp khác: không dùng, đo lại', so.call == n1 + 1 && kq(l3.dir)['kiem_moi_truong']['thu_muc'] != kq(l1.dir)['kiem_moi_truong']['thu_muc'] && doc_lap(l3.dir) == :dat
  don; L.instance_variable_set(:@moi_truong_do, L.moi_truong_do.merge('dat' => false)); mo.call; ok 'C9-04 Kết quả cũ là không đạt: không dùng, đo lại', so.call == n1 + 2
  n = Dir.children(A).grep(/\ABASE_/).size; don; quen; $ma_mo = 7; mo.call; $ma_mo = nil; ok 'C9-05 Đo lại mà không đạt: không tạo lượt, không có kết luận lệnh 2', Dir.children(A).grep(/\ABASE_/).size == n && $hop.last.include?('chưa chụp gì')
end
# ================= C10: Console là điều kiện bắt buộc của lệnh 2 (048 điều kiện 30, 050 mục IV) =================
nhoms('C10') do
  hong = -> { $console_hong = IOError.new('kẹt') }; het = -> { $console_hong = nil }
  nk = ->(d) { File.read(File.join(d, 'nhat_ky.log'), encoding: 'UTF-8') }
  da_chup = ->(d) { kq(d)['ca'].reject { |x| x['trang_thai'] == 'CHƯA CHỤP' }.map { |x| x['id'] } }
  # Mỗi tình huống: file kết luận, hộp thoại, nhật ký chung, cách đọc của công cụ và người đọc độc lập (bai gọi nhat_quan?)
  $con_ghi = []; l, = lenh2(do_lai: true); c = $con_ghi.join.force_encoding('UTF-8'); $con_ghi = nil; d = l.dir; moc = c.scan(/^LQD BASE, lệnh 2: (.*)$/).flatten
  bai 'C10-01', 'Console bình thường: ghi thử trước ca đầu, sau cả bảy nhịp và khi lập kết luận; ĐẠT, loi_console là null', d, :dat, moc == ['bắt đầu', *(1..7).map { |i| "xong nhịp #{i}/7" }, 'lập kết luận'] && kq(d).key?('loi_console') && kq(d)['loi_console'].nil? && nk[d].include?('LỆNH 2 ĐẠT'), moc.inspect
  l, = lenh2 { hong.call }; het.call; d = l.dir
  bai 'C10-02', 'Console hỏng TRƯỚC khi chạy năm ca: dừng ngay, không chụp ca nào, KHÔNG ĐẠT, có DUT, model đã nhả', d, :khong_dat, thu { da_chup[d].empty? && kq(d)['ly_do'][0].include?('Dừng ở mốc "bắt đầu"') && kq(d)['loi_console']['loai'] == 'IOError' && nk[d].include?('LỆNH 2 KHÔNG ĐẠT') && Dir.glob("#{d}/kiem_cong_cu/DUT*").size == 1 && khop_bang?(d) && nha_het?(d) }
  don; thay(L::ThuMoiTruong, :ket_thuc, ->(*a) { r = g5_ket_thuc(*a); $console_hong = IOError.new('kẹt'); CR.console('gài'); $console_hong = nil; r }) { l, = lenh2(do_lai: true) }; d = l.dir
  bai 'C10-03', 'Console hỏng lúc chính lệnh 2 đang đo môi trường, sau đó ghi lại được: vẫn dừng trước ca đầu, KHÔNG ĐẠT', d, :khong_dat, thu { da_chup[d].empty? && kq(d)['ly_do'][0].include?('lúc kiểm môi trường, Console không ghi được') && nha_het?(d) }
  don; do_mt; CR.loi_console = 'IOError'; CR.so_loi_console = 3; l, = lenh2; d = l.dir
  bai 'C10-04', 'Lỗi Console còn lại từ một phiên lệnh 1 trước, kết quả môi trường dùng lại: không tính cho lệnh 2, ĐẠT', d, :dat, kq(d)['loi_console'].nil?
  thay(SC, :ghi_ho_so, ->(lu, tt) { r = g5_ghi_ho_so(lu, tt); if tt[:ca][:id] == 'BASE-064' then hong.call; CR.console('gài'); het.call end; r }) { l, = lenh2 }; d = l.dir
  bai 'C10-05', 'Console hỏng một lần TRONG ca thứ hai rồi ghi lại được: dừng sau ca đó, ba ca sau không chụp, KHÔNG ĐẠT', d, :khong_dat, thu { da_chup[d] == %w[BASE-001 BASE-064] && kq(d)['ly_do'][0].include?('Dừng ở mốc "xong nhịp 2/7"') && kq(d)['ly_do'].any? { |x| x.start_with?('Console không ghi được trước khi chốt (IOError, 1 lần)') } && nha_het?(d) }
  thay(SC, :chay_sig02, ->(*a) { r = g5_chay_sig02(*a); hong.call; r }) { l, = lenh2 }; het.call; d = l.dir
  bai 'C10-06', 'Console hỏng ở SIG-02, đủ năm ca đã đạt: KHÔNG ĐẠT', d, :khong_dat, thu { kq(d)['tom_tat'] == '5/5 ca, SIG-02 9/9 bài' && kq(d)['ly_do'][0].include?('xong nhịp 6/7') && nha_het?(d) }
  thay(SC, :kiem_lai_plugin, ->(*a) { r = g5_kiem_lai_plugin(*a); hong.call; r }) { l, = lenh2 }; het.call; d = l.dir
  bai 'C10-07', 'Console hỏng ở nhịp cuối, mọi phép đo đều đạt: KHÔNG ĐẠT chỉ vì Console', d, :khong_dat, thu { kq(d)['tom_tat'] == '5/5 ca, SIG-02 9/9 bài' && kq(d)['plugin_con_nguyen'] && kq(d)['ly_do'].all? { |x| x.include?('Console không ghi được') } }
  # Lập kết luận
  d = ban; hong.call; chot(d); het.call; bai 'C10-08', 'Console hỏng KHI LẬP KẾT LUẬN: số đo, bảng và file kết luận vẫn được ghi, KHÔNG ĐẠT; CHUP_THU cũng không ghi đạt', d, :khong_dat, thu { kq(d)['ly_do'] == ['Console không ghi được trước khi chốt (IOError, 1 lần)'] && L::BaoCao.moi_nhat(d, 'CHUP_THU')['dat'] == false && khop_bang?(d) && nk[d].include?('LỆNH 2 KHÔNG ĐẠT') }
  d = ban; n = 0; thay(CL.singleton_class, :lech_thu_muc, ->(x, b, **q) { r = g5_lech_thu_muc(x, b, **q); if q[:nhap] && (n += 1) == 1 then hong.call; CR.console('gài'); het.call end; r }) { gai_chot.call { chot(d) } }
  bai 'C10-09', 'Console hỏng NGAY TRƯỚC điểm chốt, sau mọi phép kiểm khác: không đổi tên bản nháp ĐẠT, chốt KHÔNG ĐẠT ở đợt sau', d, :khong_dat, thu { $doi.size == 1 && $doi[0][0] != 'KET_QUA_LENH_2_NHAP_01.txt' && khop_bang?(d, kq(d)['manifest']['ten']) }
  d = ban; hong.call; hong_ghi.call(RM) { chot(d) }; het.call; bai 'C10-10', 'Console hỏng và không ghi được bảng SHA256: KHÔNG ĐẠT, nêu cả hai, lý do Console chỉ một lần', d, :khong_dat, thu { kq(d)['ly_do'].count { |x| x.start_with?('Console') } == 1 && kq(d)['ly_do'].any? { |x| x.include?('SHA256SUMS') } }
  d = ban; hong.call; hong_ghi.call(RK) { chot(d) }; het.call; bai 'C10-11', 'Console hỏng và không ghi được kết luận nào: CHƯA CHỐT', d, :chua_chot, $hop.last.include?('Console không ghi được trước khi chốt')
  # Thao tác phụ sau điểm chốt: ghi nhật ký, xuất thông báo
  giu = lambda { |x, &c| moc_kq = nil; thay(CL, :doc_lai, -> { r = g5_doc_lai; moc_kq = moi_tho(x); r }, &c); moc_kq == moi_tho(x) && Dir.children(x).grep(/NHAP|THU_HOI/).empty? }
  d = ban; nguyen = giu.call(d) { thay(L::Luot, :log, ->(*) { raise Errno::ENOSPC, 'x' }) { chot(d) } }; bai 'C10-12', 'Sau điểm chốt, không ghi được nhật ký, Console còn tốt: kết luận không đổi, hộp thoại nói rõ', d, :dat, nguyen && $hop.last.include?('LƯU Ý, sau khi đã lập kết luận: không ghi được nhật ký chung. Kết luận trên đĩa không đổi')
  d = ban; nguyen = giu.call(d) { thay(L::Luot, :log, ->(*) { hong.call; raise Errno::ENOSPC, 'x' }) { chot(d) } }; het.call; bai 'C10-13', 'Sau điểm chốt, GHI NHẬT KÝ hỏng và Console cũng hỏng: kết luận không đổi, hộp thoại nêu cả hai', d, :dat, nguyen && $hop.last.include?('không ghi được nhật ký chung, Console không ghi được (IOError)')
  thong_bao = lambda { |x, &truoc| $hop.clear; CR.quen_loi_console; $con_ghi = []; e = nil; begin; thay(SC, :bao, ->(_) { truoc&.call; raise IOError, 'hộp kẹt' }) { L.ket_lenh_2(L::Luot.new(x), false, []) }; rescue StandardError => z; e = z; ensure; het.call; r = $con_ghi.join.force_encoding('UTF-8'); $con_ghi = nil; end; [e, r] }
  dau = ->(x) { [doc_lap(x), CL.doc(x)[0], $hop.empty?] == [:dat, :dat, true] && !File.exist?(File.join(x, TH)) }
  d = ban; e, c = thong_bao.call(d); ok 'C10-14 Hộp thoại cuối hỏng, Console còn tốt: câu kết luận ra Console, nhật ký ghi rõ, kết luận không đổi', e.nil? && dau[d] && c.include?('LỆNH 2: ĐẠT') && nk[d].include?('không hiện được hộp thoại. Kết luận trên đĩa không đổi'), [e, nk[d][-200..-1]].inspect
  d = ban; e, c = thong_bao.call(d, &hong); ok 'C10-15 XUẤT THÔNG BÁO hỏng và Console cũng hỏng: nhật ký ghi cả hai, kết luận không đổi, không ném lỗi', e.nil? && dau[d] && !c.include?('LỆNH 2') && nk[d].include?('không hiện được hộp thoại, Console cũng không ghi được. Kết luận trên đĩa không đổi'), [e, nk[d][-200..-1]].inspect
  d = ban; e = nil; thay(L::Luot, :log, ->(*) { raise Errno::ENOSPC, 'x' }) { e, = thong_bao.call(d, &hong) }; ok 'C10-16 Cả nhật ký, hộp thoại và Console đều hỏng sau điểm chốt: không ném lỗi, kết luận trên đĩa không đổi', e.nil? && dau[d], e.inspect
  # Đứt và ngắt
  thay(SC, :chay_sig02, ->(*) { hong.call; raise L::LoiBangChung, 'lỗi gốc' }) { l, = lenh2 }; het.call; d = l.dir; bai 'C10-17', 'Lượt đứt vì lỗi khác trong khi Console cũng hỏng: nêu lỗi gốc trước, lỗi Console sau', d, :khong_dat, thu { kq(d)['ly_do'][0].include?('lỗi gốc') && kq(d)['ly_do'].any? { |x| x.start_with?('Console không ghi được trước khi chốt') } && L::BaoCao.moi_nhat(d, 'DUT')['loi_console']['loai'] == 'IOError' }
  d = ban; e = nil; thay(Sketchup::Console, :write, ->(*a) { a.join.include?('lập kết luận') ? raise(Interrupt) : g5_write(*a) }) { begin; chot(d); rescue Interrupt => z; e = z; end }; ok 'C10-18 Bị ngắt đúng lúc đang ghi Console trước điểm chốt: CHƯA HOÀN THÀNH, ném lại', e.is_a?(Interrupt) && doc_lap(d) == :khong_dat && CL.doc(d)[0] == :khong_dat && kq(d)['trang_thai'] == 'CHƯA HOÀN THÀNH', [e.class, kq(d)].inspect[0, 300]
  # Phiên kế tiếp và phạm vi
  l, = lenh2 { hong.call }; het.call; hong_truoc = l.dir; l, = lenh2; d = l.dir; bai 'C10-19', 'Phiên kế tiếp sau một phiên hỏng Console, Console đã bình thường: ĐẠT; lượt hỏng trước vẫn KHÔNG ĐẠT', d, :dat, kq(d)['loi_console'].nil? && doc_lap(hong_truoc) == :khong_dat
  $con_ghi = []; don; L.chup(A, chi: %w[BASE-001]); UI.chay_het; c = $con_ghi.join.force_encoding('UTF-8'); $con_ghi = nil; ok 'C10-20 Lượt không phải lệnh 2: không ghi thử Console, chạy như trước', !c.include?('lệnh 2') && $hop.last.include?('Đã chụp 1/96'), $hop.last
  # Mọi nơi gọi Console trong ma/: thêm hoặc bớt nơi nào thì phải xem lại bảng ở thiết kế, mục 8
  goi = Dir.children(File.join(CC, 'ma')).sort.map { |f| [f, File.readlines(File.join(CC, 'ma', f), encoding: 'UTF-8').count { |x| x =~ /CuaRa\.console\b/ }] }.reject { |_, k| k.zero? }.to_h
  ok 'C10-21 Danh sách nơi gọi Console đúng như bảng trong thiết kế', goi == { 'chot_lenh_2.rb' => 1, 'dieu_phoi.rb' => 8, 'vong_doi.rb' => 3 }, goi.inspect
end
File.write(File.join(RA, 'CHOT_LENH_2_BANG.json'), JSON.pretty_generate('nguon' => 'GIẢ LẬP, không phải SketchUp thật', 'bang' => $bang) + "\n")
puts "TỔNG: #{$tong}"
