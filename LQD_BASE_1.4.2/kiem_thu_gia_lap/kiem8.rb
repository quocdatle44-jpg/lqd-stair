# encoding: UTF-8
# Bài thử của bản 1.4.2: kết luận có thẩm quyền của lệnh 2 (trao_doi/044 câu 2, trao_doi/046). TẤT CẢ LÀ GIẢ LẬP.
# kiem8.rb <thư mục plugin gốc> <thư mục làm việc> <LQD_BASE> [nhóm, ví dụ C1,C3]
require_relative 'khung'
CR = L::CuaRa; CL = L::ChotLenh2; KQ = CL::KQ; DD = CL::DO_DANG; MF = 'SHA256SUMS_01.txt'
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
# Người đọc độc lập với công cụ: tự đọc file theo quy tắc trong thiết kế, không gọi ChotLenh2
def doc_lap(d)
  f = File.join(d, KQ); return :chua_chot unless File.exist?(f)
  k = JSON.parse(File.read(f, encoding: 'UTF-8')) rescue (return :khong_dat)
  return :khong_dat unless k['dat'] == true && k['trang_thai'] == 'ĐẠT' && k['lenh'] == 2 && k['luot'] == File.basename(d)
  m = File.join(d, k['manifest']['ten']); return :khong_dat unless File.exist?(m)
  ds = File.read(m, encoding: 'UTF-8').lines.map { |x| x.chomp.split('  ', 2) }
  ds.count { |_, x| x == KQ } == 1 && ds.all? { |h, x| File.file?(p = File.join(d, x)) && Digest::SHA256.file(p).hexdigest == h } ? :dat : :khong_dat
end
def kq(d) JSON.parse(File.read(File.join(d, KQ), encoding: 'UTF-8')) rescue nil end
def moi_tho(d) File.binread(File.join(d, KQ)).force_encoding('UTF-8') rescue '' end
# Đĩa, hộp thoại, cách đọc của công cụ và người đọc độc lập phải nói cùng một điều
def nhat_quan?(d, mong)
  h = $hop.last.to_s
  doc_lap(d) == mong && CL.doc(d)[0] == mong && (mong == :dat ? h.include?('LỆNH 2: ĐẠT') : h.include?('LỆNH 2: KHÔNG ĐẠT') && !h.include?('LỆNH 2: ĐẠT') && moi_tho(d) !~ /^  "dat": true/)
end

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
def chot(d, dung = false, sot = []) $hop.clear; $nem = nil; begin; L.ket_lenh_2(L::Luot.new(d), dung, sot); rescue StandardError => e; $nem = e; end; d end
# Điều kiện đọc phải file không có thì là không đạt
def thu; yield; rescue StandardError; false end
$bang = []
def bai(ma, ten, d, mong, dk, them = nil)
  k = kq(d)
  $bang << { 'bai' => ma, 'tinh_huong' => ten, KQ => k ? { 'dat' => k['dat'], 'trang_thai' => k['trang_thai'], 'ly_do' => k['ly_do'], 'manifest' => k['manifest'] } : 'không có', 'co_file_do_dang' => File.exist?(File.join(d, DD)), 'doc_tu_dia' => doc_lap(d).to_s, 'hop_thoai' => $hop.last.to_s.lines.first(2).join.strip.gsub(RA, '<thư mục>') }
  ok "#{ma} #{ten}", dk && $nem.nil? && nhat_quan?(d, mong), [$nem, CL.doc(d), k && k['ly_do'], $hop.last, them].inspect[0, 800]
end
def quyen(d, ten) f = File.join(d, ten); File.chmod(0o644, f); f end
hong_ghi = ->(ten, loai = Errno::ENOSPC, lan = nil, &c) { n = 0; thay(CR.singleton_class, :file_moi, ->(p, *a, **q) { File.basename(p) =~ ten && (lan.nil? || (n += 1) <= lan) ? raise(loai, 'x') : g5_file_moi(p, *a, **q) }, &c) }
ghi_do = ->(ten, lan = nil, &c) { n = 0; thay(CR.singleton_class, :file_moi, ->(p, t, **q) { if File.basename(p) =~ ten && (lan.nil? || (n += 1) <= lan) then File.binwrite(p, t.b[0, t.bytesize - 12]); raise(Errno::ENOSPC, 'x') else g5_file_moi(p, t, **q) end }, &c) }
sau_ghi = ->(ten, viec, &c) { thay(CR.singleton_class, :file_moi, ->(p, *a, **q) { r = g5_file_moi(p, *a, **q); viec.call(p) if File.basename(p) =~ ten; r }, &c) }
RK = /\AKET_QUA_LENH_2\.json\z/; RM = /\ASHA256SUMS_/

# ================= C1: lượt đạt, thứ tự ghi =================
nhoms('C1') do
  thu = []; l = nil
  thay(CR.singleton_class, :file_moi, ->(p, *a, **q) { r = g5_file_moi(p, *a, **q); thu << [File.basename(p), File.exist?(File.join(File.dirname(p), KQ))]; r }) { l, = lenh2(do_lai: true) }
  d = l.dir; k = kq(d); ten = thu.map(&:first); m = File.read(File.join(d, MF), encoding: 'UTF-8').lines.map { |x| x.chomp.split('  ', 2) }
  bai 'C1-01', 'Trọn lệnh 2 từ bảng lệnh, phiên chưa đo môi trường: ĐẠT ở file, hộp thoại, cách đọc của công cụ và người đọc độc lập', d, :dat, k['dat'] && k['kiem_moi_truong']['dat'] && k['ca'].map { |x| x['id'] } == SC::CHUP_THU && k['ca'].all? { |x| x['sig01'] } && k['sig02']['bai'].size == 9 && k['sig02']['bai'].all? { |x| x[1] } && k['plugin_con_nguyen'] && k['ly_do'].empty?
  c = ten.last(6); ok 'C1-02 Thứ tự ghi: CHUP_THU, ba file báo cáo, bảng SHA256, rồi KET_QUA_LENH_2.json sau cùng', c == ['CHUP_THU_01.json', 'BAO_CAO_01.md', 'DANH_SACH_01.csv', 'BAO_CAO_01.html', MF, KQ], c.inspect
  ok 'C1-03 Lúc ghi bảng SHA256, trên đĩa chưa có file kết luận; bảng đã có mã của nó và khớp', thu.find { |x| x[0] == MF }[1] == false && m.count { |h, f| f == KQ && h == G.sha(File.join(d, KQ)) } == 1
  ok 'C1-04 Bảng gồm đúng mọi file của lượt, trừ nhật ký chung và chính nó; không trùng dòng, đều khớp', m.map(&:last).sort == (G.liet_ke(d) - ['nhat_ky.log', MF]).sort && m.all? { |h, f| G.sha(File.join(d, f)) == h } && k['manifest'] == { 'ten' => MF, 'trang_thai' => 'HỢP LỆ', 'khong_gom' => ['nhat_ky.log', 'các bảng SHA256SUMS'] }
  ok 'C1-05 trang_thai và dat là hai khóa cuối', k.keys.last(2) == %w[trang_thai dat]
  ct = L::BaoCao.moi_nhat(d, 'CHUP_THU'); ok 'C1-06 CHUP_THU ghi rõ là số đo, không phải kết luận, và chỉ sang file kết luận', ct['vai_tro'].to_s.include?('KHÔNG phải kết luận') && ct['vai_tro'].include?(KQ)
  bc = File.read(File.join(d, 'BAO_CAO_01.md'), encoding: 'UTF-8')[/^\| Lệnh 2: .*$/]; ok 'C1-07 Báo cáo viết trước khi chốt: ghi CHƯA CHỐT, có số đo, chỉ sang file kết luận, không ghi đạt', bc.include?('| CHƯA CHỐT |') && bc.include?('5/5 ca, SIG-02 9/9 bài') && bc.include?(KQ) && bc !~ /ĐẠT|Đạt/, bc
  L::BaoCao.viet(l); bc = File.read(File.join(d, 'BAO_CAO_02.md'), encoding: 'UTF-8')[/^\| Lệnh 2: .*$/]; ok 'C1-08 Báo cáo viết lại sau khi chốt: lấy kết luận từ file có thẩm quyền; file thêm về sau không làm hỏng kết luận', bc.include?('Đạt trong giả lập, không tính') && doc_lap(d) == :dat && CL.doc(d)[0] == :dat, bc
  Dir.mkdir(x = File.join(RA, 'ck')); r = L::CongKhai.tao(d, x); s = G.liet_ke(r).map { |f| File.binread(File.join(r, f)) }.join; ok 'C1-09 Tạo được bản công khai: có file kết luận, không có bảng SHA256, không mã SHA256, không đường dẫn máy', File.exist?(File.join(r, KQ)) && !File.exist?(File.join(r, MF)) && s !~ /(?<![0-9a-f])[0-9a-f]{64}(?![0-9a-f])/ && !s.include?(RA)
  FileUtils.cp_r(d, x2 = Dir.mktmpdir(nil, RA), preserve: true); ok 'C1-10 Bản sao nguyên vẹn của lượt ở nơi khác: vẫn đọc là đạt', CL.doc(File.join(x2, File.basename(d)))[0] == :dat
  l, = lenh2; ok 'C1-11 Lệnh 2 lần nữa trong cùng phiên: dùng lại kết quả môi trường, thư mục mới, lượt cũ không đổi', l.dir != d && doc_lap(l.dir) == :dat && doc_lap(d) == :dat && kq(l.dir)['kiem_moi_truong']['thu_muc'] == k['kiem_moi_truong']['thu_muc']
  L.chup(A, chi: %w[BASE-001]); UI.chay_het; l = L.luot; ok 'C1-12 Lượt không phải lệnh 2: không có file kết luận, báo cáo không có dòng lệnh 2, bảng SHA256 vẫn được ghi như trước', !File.exist?(File.join(l.dir, KQ)) && !File.read(File.join(l.dir, 'BAO_CAO_01.md'), encoding: 'UTF-8').include?('Lệnh 2:') && File.exist?(File.join(l.dir, MF)) && $hop.last.include?('Đã chụp 1/96') && CL.doc(l.dir)[0] == :chua_chot
  File.write(File.join(RA, 'KET_QUA_LENH_2_mau_dat.json'), JSON.pretty_generate(k) + "\n")
end

# ================= C2: không ghi được =================
nhoms('C2') do
  d = chot(ban); bai 'C2-01', 'Đối chứng: chốt trên bản chép, không gài lỗi: ĐẠT', d, :dat, true
  d = ban; hong_ghi.call(RM) { chot(d) }; bai 'C2-02', 'Không ghi được bảng SHA256: KHÔNG ĐẠT, nêu đúng file', d, :khong_dat, kq(d)['ly_do'].size == 1 && kq(d)['ly_do'][0].include?(MF) && !File.exist?(File.join(d, MF)) && kq(d)['manifest']['trang_thai'].include?('không dùng')
  d = ban; ghi_do.call(RM) { chot(d) }; bai 'C2-03', 'Bảng SHA256 ghi được một phần: để nguyên phần dở, KHÔNG ĐẠT', d, :khong_dat, File.exist?(File.join(d, MF)) && kq(d)['manifest']['trang_thai'].include?('không dùng')
  d = ban; sau_ghi.call(RM, ->(p) { File.binwrite(p, File.binread(p).sub(/\A./, 'x')) }) { chot(d) }; bai 'C2-04', 'Bảng SHA256 ghi không báo lỗi nhưng sai trên đĩa: đọc lại thấy, KHÔNG ĐẠT', d, :khong_dat, kq(d)['ly_do'][0].include?('khác nội dung đã ghi')
  d = ban; hong_ghi.call(RK) { chot(d) }; bai 'C2-05', 'Không ghi được file kết luận, cả lần ghi lại: không có file, hộp thoại KHÔNG ĐẠT và nói không dùng', d, :chua_chot, kq(d).nil? && $hop.last.include?("không dùng #{KQ}")
  d = ban; ghi_do.call(RK, 1) { chot(d) }; bai 'C2-06', 'File kết luận ghi dở rồi lỗi: đổi tên phần dở, ghi lại KHÔNG ĐẠT', d, :khong_dat, File.exist?(File.join(d, DD)) && File.binread(File.join(d, DD)) !~ /^  "dat": true/ && kq(d)['manifest']['trang_thai'].include?('KHÔNG KHỚP')
  d = ban; ghi_do.call(RK) { chot(d) }; ok 'C2-07 File kết luận ghi dở cả hai lần: phần còn trên đĩa không đọc được thành đạt, hộp thoại KHÔNG ĐẠT', doc_lap(d) == :khong_dat && CL.doc(d)[0] == :khong_dat && moi_tho(d) !~ /^  "dat": true/ && $hop.last.include?('LỆNH 2: KHÔNG ĐẠT') && $hop.last.include?("không dùng #{KQ}"), $hop.last
  d = ban; sau_ghi.call(RK, ->(_) { raise IOError, 'báo lỗi sau khi đã ghi đủ' }) { chot(d) }; bai 'C2-08', 'Lệnh ghi báo lỗi nhưng file kết luận đã đủ từng byte: đọc lại đúng, ĐẠT', d, :dat, !File.exist?(File.join(d, DD))
  d = ban(->(x) { File.write(File.join(x, KQ), 'có sẵn') }); chot(d); bai 'C2-09', 'Đã có sẵn file kết luận: để nguyên từng byte, không đổi tên, KHÔNG ĐẠT', d, :khong_dat, moi_tho(d) == 'có sẵn' && !File.exist?(File.join(d, DD)) && $hop.last.include?("không dùng #{KQ}")
  gia = { 'lenh' => 2, 'luot' => File.basename(mau), 'manifest' => { 'ten' => MF }, 'trang_thai' => 'ĐẠT', 'dat' => true }
  d = ban(->(x) { File.write(File.join(x, KQ), JSON.pretty_generate(gia)) }); chot(d); ok 'C2-10 File có sẵn tự ghi là ĐẠT: vẫn không đọc thành đạt vì bảng SHA256 không nhận nó', doc_lap(d) != :dat && CL.doc(d)[0] == :khong_dat && $hop.last.include?('LỆNH 2: KHÔNG ĐẠT') && JSON.parse(moi_tho(d)) == gia, CL.doc(d).inspect
  d = ban(->(x) { File.write(File.join(x, DD), 'cũ') }); ghi_do.call(RK, 1) { chot(d) }; ok 'C2-11 Đã có file dở dang cũ: không ghi đè, không đọc thành đạt', File.read(File.join(d, DD)) == 'cũ' && CL.doc(d)[0] == :khong_dat && doc_lap(d) == :khong_dat && $hop.last.include?('LỆNH 2: KHÔNG ĐẠT')
  d = ban; hong_ghi.call(/\ACHUP_THU_/) { chot(d) }; bai 'C2-12', 'Không ghi được số đo CHUP_THU: KHÔNG ĐẠT, vẫn có kết luận và hộp thoại', d, :khong_dat, kq(d)['ly_do'] == ['KHÔNG GHI ĐƯỢC số đo CHUP_THU (Errno::ENOSPC)']
  d = ban; hong_ghi.call(/\ADANH_SACH_/) { chot(d) }; bai 'C2-13', 'Không ghi được báo cáo: KHÔNG ĐẠT, vẫn có kết luận và hộp thoại', d, :khong_dat, kq(d)['ly_do'] == ['KHÔNG GHI ĐƯỢC báo cáo (Errno::ENOSPC)']
  d = ban; hong_ghi.call(/./) { chot(d) }; bai 'C2-14', 'Đĩa đầy từ đầu, không ghi được file nào: không có file kết luận, hộp thoại nêu từng lỗi', d, :chua_chot, ['CHUP_THU', 'báo cáo', MF, KQ].all? { |x| $hop.last.include?(x) }
  d = ban; sau_ghi.call(RK, ->(p) { File.binwrite(p, File.binread(p).sub('5/5', '4/5')) }) { chot(d) }; bai 'C2-15', 'File kết luận ghi không báo lỗi nhưng nội dung trên đĩa khác: đổi tên, ghi lại KHÔNG ĐẠT', d, :khong_dat, File.exist?(File.join(d, DD))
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
  d = ban; sau_ghi.call(RM, ->(_) { File.binwrite(quyen(d, skp), 'khác') }) { chot(d) }; bai 'C3-05', 'SKP bị đổi ngay sau khi ghi bảng SHA256: phát hiện trước khi ghi file kết luận', d, :khong_dat, !File.exist?(File.join(d, DD)) && kq(d)['ly_do'][0].include?('BASE-001.skp sai SHA256')
  d = ban; sau_ghi.call(RK, ->(p) { File.binwrite(quyen(d, skp), 'khác') if File.binread(p) =~ /^  "dat": true/ }) { chot(d) }; bai 'C3-06', 'SKP bị đổi ngay sau khi ghi file kết luận: đọc lại thấy, đổi tên file ĐẠT, ghi lại KHÔNG ĐẠT', d, :khong_dat, thu { File.binread(File.join(d, DD)) =~ /^  "dat": true/ && kq(d)['ly_do'][0].include?('Đọc lại xác minh không đạt') }
  d = ban; sau_ghi.call(RK, ->(p) { File.write(File.join(d, 'la.txt'), 'x') if File.binread(p) =~ /^  "dat": true/ }) { chot(d) }; bai 'C3-07', 'Xuất hiện file lạ ngoài bảng trước khi xác minh xong: KHÔNG ĐẠT, nêu tên file', d, :khong_dat, thu { kq(d)['ly_do'][0].include?('la.txt không có trong') }
  d = ban; thay(G.singleton_class, :liet_ke, ->(x) { x == d && caller.any? { |y| y.include?("ngoai_bang'") } ? raise(Errno::EIO, 'x') : g5_liet_ke(x) }) { chot(d) }; bai 'C3-08', 'Không liệt kê lại được thư mục khi xác minh: KHÔNG ĐẠT', d, :khong_dat, thu { kq(d)['ly_do'][0].include?('không liệt kê lại được') }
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
  sau.call('C3-17', 'dat true nhưng trang_thai không phải ĐẠT, mã đã khớp', 'không ghi là đạt') { |x| sua_kq.call(x) { |k| k['trang_thai'] = 'KHÔNG ĐẠT' }; dong_lai.call(x) }
  sau.call('C3-18', 'dat là chuỗi "true", mã đã khớp', 'không ghi là đạt') { |x| sua_kq.call(x) { |k| k['dat'] = 'true' }; dong_lai.call(x) }
  sau.call('C3-19', 'Tên bảng SHA256 trỏ ra ngoài lượt', 'không rõ tên bảng') { |x| sua_kq.call(x) { |k| k['manifest']['ten'] = '../SHA256SUMS_01.txt' }; FileUtils.cp(File.join(x, MF), File.dirname(x)); dong_lai.call(x) }
  x = chot(ban); r = thay(File.singleton_class, :lstat, ->(f) { File.basename(f) == KQ ? raise(Errno::EACCES, 'x') : g5_lstat(f) }) { CL.doc(x) }; ok 'C3-20 Không xác minh được file kết luận còn hay mất: không đạt, không gọi là chưa chốt', r[0] == :khong_dat && r[1][0].include?('Errno::EACCES'), r.inspect
end

# ================= C4: dừng, đứt, bị ngắt =================
nhoms('C4') do
  l, = lenh2 { nhip(1); L.dung }; d = l.dir; k = kq(d)
  bai 'C4-01', 'Người dùng dừng sau ca đầu: CHƯA HOÀN THÀNH, KHÔNG ĐẠT, có số liệu tiến độ, bảng SHA256 khớp', d, :khong_dat, k['trang_thai'] == 'CHƯA HOÀN THÀNH' && k['chua_xong'] && k['ly_do'].include?('bị dừng giữa chừng') && k['ca'].count { |x| x['trang_thai'] == 'CHƯA CHỤP' }.between?(1, 4) && CL.lech_bang(d, k['manifest']['ten']).empty?
  File.write(File.join(RA, 'KET_QUA_LENH_2_mau_dung.json'), JSON.pretty_generate(k) + "\n")
  # Chạy nốt bằng lệnh 4: kết luận của lệnh 2 không tự đổi thành đạt
  cu = moi_tho(d); $hop.clear; L.xin_model_dau!; thay(L::DanhSach.singleton_class, :tat_ca, -> { x = g5_tat_ca; caller.any? { |y| y.include?("chay_tiep'") } ? x.select { |c| SC::CHUP_THU.include?(c[:id]) } : x }) { L.tiep_tuc(d); UI.chay_het }
  ok 'C4-02 Chạy nốt lượt đó bằng lệnh 4, đủ năm ca đạt: file kết luận của lệnh 2 giữ nguyên từng byte, vẫn KHÔNG ĐẠT', L::Luot.new(d).ho_so.count { |h| h['sig01']['dat'] } == 5 && moi_tho(d) == cu && CL.doc(d)[0] == :khong_dat && doc_lap(d) == :khong_dat && !$hop.last.include?('LỆNH 2')
  $gsu_save_as = nil; l, = lenh2 { $gsu_save_as = true }; d = l.dir; k = kq(d); bai 'C4-03', 'Lượt đứt giữa chừng: có file kết luận KHÔNG ĐẠT, có DUT trong bảng SHA256, hộp thoại nêu lỗi', d, :khong_dat, k['ly_do'][0].start_with?('lượt bị đứt') && k['loai_loi'] == 'L2' && !k['chua_xong'] && File.read(File.join(d, MF)).include?('DUT_01.json') && CL.lech_bang(d, MF).empty? && nha_het?(d)
  e = nil; thay(SC, :chay_sig02, ->(*) { raise Interrupt }) { l, e = lenh2 }; d = l.dir; k = kq(d)
  ok 'C4-04 Bị ngắt (Interrupt) khi đang chạy: ghi CHƯA HOÀN THÀNH, KHÔNG ĐẠT, bảng khớp, Interrupt được ném lại, không hiện hộp thoại', e.is_a?(Interrupt) && k['trang_thai'] == 'CHƯA HOÀN THÀNH' && !k['dat'] && k['loai_loi'] == 'L5' && CL.lech_bang(d, MF).empty? && doc_lap(d) == :khong_dat && $hop.empty? && nha_het?(d), [e.class, k && k['ly_do'], $hop].inspect
  File.write(File.join(RA, 'KET_QUA_LENH_2_mau_ngat.json'), JSON.pretty_generate(k) + "\n")
  ngat = lambda { |ma, ten, mau_ten, truoc, mong, &dk| x = ban; y = begin; thay(CR.singleton_class, :file_moi, ->(p, *a, **q) { trung = File.basename(p) =~ mau_ten && !@da_ngat; if trung && truoc then @da_ngat = true; raise Interrupt end; r = g5_file_moi(p, *a, **q); if trung then @da_ngat = true; raise Interrupt end; r }) { chot(x) }; nil; rescue Interrupt => z; z; ensure; CR.instance_variable_set(:@da_ngat, nil); end
    ok "#{ma} #{ten}", y.is_a?(Interrupt) && doc_lap(x) == mong && CL.doc(x)[0] == mong && moi_tho(x) !~ /^  "dat": true/ && dk.call(x, kq(x)), [y.class, CL.doc(x), kq(x)].inspect[0, 600] }
  chua = ->(_, q) { q['trang_thai'] == 'CHƯA HOÀN THÀNH' && q['ly_do'].last.include?('Bị ngắt khi đang chốt') }
  ngat.call('C4-05', 'Bị ngắt khi đang viết báo cáo: ghi CHƯA HOÀN THÀNH, ném lại', /\ABAO_CAO_/, true, :khong_dat, &chua)
  ngat.call('C4-06', 'Bị ngắt ngay sau khi ghi bảng SHA256, trước file kết luận: không có file ĐẠT, ném lại', RM, false, :khong_dat, &chua)
  ngat.call('C4-07', 'Bị ngắt ngay sau khi ghi file kết luận ĐẠT, trước khi xác minh: đổi tên file ĐẠT, ghi lại CHƯA HOÀN THÀNH, ném lại', RK, false, :khong_dat) { |x, q| chua.call(x, q) && File.exist?(File.join(x, DD)) }
  d = ban; y = begin; m0 = UI.method(:messagebox); UI.define_singleton_method(:messagebox) { |*| raise Interrupt }; L.ket_lenh_2(L::Luot.new(d), false, []); nil; rescue Interrupt => z; z; ensure; UI.define_singleton_method(:messagebox, m0); end
  ok 'C4-08 Bị ngắt ở hộp thoại, sau khi đã xác minh xong: kết luận đã chốt không đổi, ném lại', y.is_a?(Interrupt) && doc_lap(d) == :dat && CL.doc(d)[0] == :dat && !File.exist?(File.join(d, DD))
  d = chot(ban, false, ['Còn file tạm: x.skp']); bai 'C4-09', 'Dọn dẹp chưa sạch: KHÔNG ĐẠT, nêu ở file và hộp thoại', d, :khong_dat, kq(d)['ly_do'] == ['chưa dọn sạch'] && kq(d)['chua_don'] == ['Còn file tạm: x.skp'] && $hop.last.include?('Còn file tạm: x.skp')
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
  t = File.read(File.join(CC, 'ma', 'chot_lenh_2.rb'), encoding: 'UTF-8'); ok 'C5-04 chot_lenh_2.rb không gọi API của SketchUp, không xóa file nào', t !~ /Sketchup\.|UI\.|active_model|File\.delete|unlink|rm_/
end
File.write(File.join(RA, 'CHOT_LENH_2_BANG.json'), JSON.pretty_generate('nguon' => 'GIẢ LẬP, không phải SketchUp thật', 'bang' => $bang) + "\n")
puts "TỔNG: #{$tong}"
