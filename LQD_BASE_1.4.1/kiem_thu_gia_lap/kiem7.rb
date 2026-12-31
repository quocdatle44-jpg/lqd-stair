# encoding: UTF-8
# Bài thử của bản 1.4.1, nhóm S1 đến S6 (trao_doi/040). TẤT CẢ LÀ GIẢ LẬP, không phải SketchUp thật.
# kiem7.rb <thư mục plugin gốc> <thư mục làm việc> <LQD_BASE> [nhóm, ví dụ S1,S3]
require_relative 'khung'
CR = L::CuaRa; TM = L::ThuMoiTruong
def nhoms(n) return if CHON && !CHON.include?(n); don; quen; yield; rescue Exception => e; ok "#{n} chạy hết nhóm", false, "#{e.class}: #{e.message} #{(e.backtrace || []).first(4).join(' < ')}" end
def ghi_bang(ten, x) File.write(File.join(RA, ten), JSON.pretty_generate('nguon' => 'GIẢ LẬP, không phải SketchUp thật', 'bang' => x) + "\n") end
def an(p) gach(p) == p ? p.to_s.sub(L.tam, '<tạm>') : p.to_s.sub(L.tam.tr('/', '\\'), '<tạm>') end
# Tệp tạm có ghi sổ
def tep(ten, nd = 'x') p = File.join(L.tam, ten); L.dang_ky(p); File.write(p, nd); p end
BS = "\\"
nguoc = ->(p) { p.tr('/', BS) }
# Gài: xóa không báo lỗi nhưng tệp vẫn còn
File.singleton_class.prepend(Module.new { def delete(*ds) $xoa_gia && ds.any? { |f| $xoa_gia.call(gach(f)) } ? ds.size : super end })

# Lệnh 1 đi đúng đường người dùng: bảng lệnh, chọn lệnh 1, chọn thư mục. Trả về [kết quả trong bộ nhớ, thư mục, KET_QUA, DON_DEP, hộp cuối]
def lenh1(&b)
  don; quen; truoc = Dir.children(A)
  UI.define_singleton_method(:select_directory) { |*| A }; UI.define_singleton_method(:inputbox) { |*| [SC::LENH[0]] }
  L.bang_lenh; b&.call; begin; UI.chay_het; rescue Interrupt; nil; end
  d = (Dir.children(A) - truoc).grep(/KIEM/).map { |x| File.join(A, x) }[0]; j = ->(t) { f = File.join(d.to_s, t); File.exist?(f) ? (G.doc_json(f) rescue nil) : nil }
  [L.moi_truong_do, d, j['KET_QUA.json'], j['DON_DEP.json'], $hop.last.to_s]
ensure
  $cam_xoa = $xoa_gia = $ma_mo = $console_hong = nil
end
# [042] Manifest đủ và khớp mọi file, kể cả KET_QUA.json; KET_QUA.json ghi sau cùng
def mf_khop?(d)
  l = File.read(File.join(d, 'SHA256SUMS.txt')).lines.map { |x| x.chomp.split('  ', 2) }
  l.map { |_, f| f }.sort == (G.liet_ke(d) - ['SHA256SUMS.txt']).sort && l.all? { |h, f| G.sha(File.join(d, f)) == h }
rescue SystemCallError
  false
end
# Đọc theo đúng quy tắc của thiết kế: chỉ là ĐẠT khi file đủ, dat true và SHA256 khớp manifest
def doc_ket_luan(d)
  f = File.join(d, 'KET_QUA.json'); return :chua unless File.exist?(f)
  k = begin; G.doc_json(f); rescue StandardError; return :hong; end
  k['dat'] && File.exist?(m = File.join(d, 'SHA256SUMS.txt')) && File.read(m).lines.include?("#{G.sha(f)}  KET_QUA.json\n") ? :dat : :khong
end
# Bốn nơi: đĩa, bộ nhớ, hộp thoại, quyền chụp
def nhat_quan?(k, d, hop) dat = k['dat'] == true; dat == (doc_ket_luan(d) == :dat) && dat == L.moi_truong_da_dat? && (dat || hop.include?('KHÔNG ĐẠT')) && !(!dat && (File.binread(File.join(d, 'KET_QUA.json')) =~ /^  "dat": true/ rescue false)) end
# Ba nơi phải nói cùng một điều
def khop?(kq, dd, hop)
  return false unless kq && dd && kq['don_dep']
  c = { 'SẠCH HOÀN TOÀN' => 'Dọn dẹp: SẠCH HOÀN TOÀN', 'CÒN FILE CHƯA DỌN' => "Dọn dẹp: CÒN #{dd['file_con_lai'].size} FILE CHƯA DỌN", 'KHÔNG XÁC ĐỊNH' => 'Dọn dẹp: KHÔNG XÁC ĐỊNH ĐƯỢC' }
  %w[dat trang_thai file_con_lai loi].all? { |k| kq['don_dep'][k] == dd[k] } && hop.include?(c[dd['trang_thai']]) && (c.values - [c[dd['trang_thai']]]).none? { |x| hop.include?(x) } && dd['file_con_lai'].all? { |x| hop.include?(x['ten']) } && kq['cau_don'] == kq['cau_don'].to_s && hop.include?(kq['cau_don']) && (dd['dat'] || !kq['dat'])
end

# ================= S1: danh sách giữ lại =================
nhoms('S1') do
  vao_tay; p = tep('thu_p.skp'); bang = []
  g = File.join(L.tam, 'con', '..', '.', 'thu_p.skp')
  { 'S1-01 Giữ bằng /, hỏi bằng \\' => [p, nguoc[p]], 'S1-02 Giữ bằng \\, hỏi bằng /' => [nguoc[p], p], 'S1-03 Khác chữ hoa, chữ thường' => [p.upcase, nguoc[p]], 'S1-04 Có . và .. ở phía giữ' => [g, nguoc[p]], 'S1-05 Có . và .. ở phía hỏi' => [p, nguoc[g]] }.each do |t, (giu, hoi)|
    L.giu_tep = [giu]; r = L.giu_tep?(hoi); File.write(p, 'x') unless File.exist?(p); con = L.xoa_tam([p]); ly = L.instance_variable_get(:@so_don).last['con_lai'][0]
    bang << { 'bai' => t[0, 5], 'duong_dan_giu' => an(giu.start_with?(L.tam.upcase) ? L.tam + giu[L.tam.size..-1] : giu), 'duong_dan_hoi' => an(hoi), 'chuan_hoa_trung' => L.chuan_path(giu) == L.chuan_path(hoi), 'giu_tep?' => r, 'bi_xoa' => !File.exist?(p) }
    ok "#{t}: nhận ra là cùng một tệp, không xóa", r && con == [p] && File.exist?(p) && ly && ly['ly_do'] == 'được yêu cầu giữ lại', [r, con, ly].inspect
  end
  L.giu_tep = [p]; Dir.mkdir(File.join(L.tam, 'con')); kh = [tep('thu_p2.skp'), tep('thu_p.skb'), tep('con/thu_p.skp')]
  ok 'S1-06 Khác tên, khác đuôi, khác thư mục: không nhận nhầm là tệp giữ, và được dọn', kh.none? { |f| L.giu_tep?(f) || L.giu_tep?(nguoc[f]) } && L.xoa_tam(kh.map(&nguoc)).empty? && kh.none? { |f| File.exist?(f) } && File.exist?(p)
  L.giu_tep = []; ok 'S1-07 Tệp của công cụ, không trong danh sách giữ: xóa được dù viết bằng \\', L.xoa_tam([nguoc[p]]).empty? && !File.exist?(p)
  la = File.join(L.tam, 'la.txt'); File.write(la, 'x'); ngoai = File.join(RA, 'ngoai.skp'); File.write(ngoai, 'x'); con = L.xoa_tam([la, nguoc[ngoai]]); ly = L.instance_variable_get(:@so_don).last['con_lai'].map { |x| [x['ten'], x['ly_do']] }
  ok 'S1-08 Tệp lạ trong thư mục tạm và tệp ngoài thư mục tạm: không xóa, nêu đúng lý do', con.size == 2 && File.exist?(la) && File.exist?(ngoai) && ly == [['la.txt', 'không có trong sổ tệp của công cụ'], ['ngoai.skp', 'nằm ngoài thư mục tạm của phiên']], ly.inspect; File.delete(la)
  p = tep('q1.skp'); L.giu_tep = ["a\0b"]; r = L.giu_tep?(p); con = L.xoa_tam([p]); ok 'S1-09 Danh sách giữ có đường dẫn không chuẩn hóa được: coi như phải giữ, không xóa', r && con == [p] && File.exist?(p)
  L.giu_tep = []; con = L.xoa_tam(["x\0y"]); ok 'S1-10 Tệp cần xóa có đường dẫn không chuẩn hóa được: không xóa, báo còn lại, không sập', con == ["x\0y"] && L.instance_variable_get(:@so_don).last['con_lai'][0]['ly_do'] == 'không xác định được đường dẫn'
  L.xoa_tam([p])
  # Tệp của model đang mở
  don; vao_tay; m0 = tep('mo.skp', Marshal.dump(Sketchup.that)); Sketchup.open_file(m0); $xoa_mo.clear; con = L.xoa_tam([m0]); ok 'S1-11 Tệp của model đang mở: không thử xóa, nêu lý do', con == [m0] && File.exist?(m0) && $xoa_mo.empty? && L.instance_variable_get(:@so_don).last['con_lai'][0]['ly_do'] == 'đang được mở'
  # Trọn lệnh 1, danh sách giữ viết theo năm cách. Ghi bảng từng lần đóng model đầu tiên của P, Q, X
  { 'dấu /' => ->(x) { x }, 'dấu \\' => nguoc, 'chữ hoa' => ->(x) { File.join(File.dirname(x), File.basename(x).upcase) }, 'có . và ..' => ->(x) { File.join(File.dirname(x), 'k', '..', '.', File.basename(x)) } }.each_with_index do |(ten, doi), i|
    don; quen; mat = []; dem = 0; thay_ = {}
    thay(SC, :giu_tep=, ->(ds) { send(:'g5_giu_tep=', ds.map(&doi)) }) do
      thay(SC, :dong_model, lambda {
        duong = Sketchup.that.path; giu = L.instance_variable_get(:@giu_tep) || []
        r = g5_dong_model
        if giu.any? && (t = File.basename(gach(duong))).start_with?('thu_')
          dem += 1; mat << t unless File.exist?(gach(duong))
          thay_[t] ||= { 'bai' => format('S1-%d', 12 + i), 'cach_viet_danh_sach_giu' => ten, 'duong_dan_ban_dau' => an(giu.find { |g1| L.chuan_path(g1) == L.chuan_path(duong) }.to_s), 'model_path' => an(duong), 'chuan_hoa_trung' => giu.any? { |g1| L.chuan_path(g1) == L.chuan_path(duong) }, 'giu_tep?' => L.giu_tep?(duong), 'vao_danh_sach_xoa' => L.instance_variable_get(:@so_don).to_a.any? { |x| (x['da_xoa'] + x['con_lai'].map { |y| y['ten'] }).include?(t) }, 'con_ton_tai_sau_dong_model' => File.exist?(gach(duong)) }
        end
        r
      }) { @d, @k = do_mt }
    end
    bang.concat(thay_.values)
    ok format('S1-%d Trọn lệnh 1, danh sách giữ viết bằng %s: 80/80, P, Q, X còn nguyên sau mọi lần đóng model', 12 + i, ten), @d && @k['dat'] && mat.empty? && dem > 80 && thay_.keys.sort == %w[thu_khac.skp thu_p.skp thu_q.skp] && thay_.values.all? { |x| x['chuan_hoa_trung'] && x['giu_tep?'] && !x['vao_danh_sach_xoa'] && x['con_ton_tai_sau_dong_model'] }, [@k['ly_do'], mat.uniq, dem, thay_.values.first].inspect[0, 500]
  end
  # Bỏ S-1: đúng hai phép so nguyên văn của 1.4.0
  don; quen; thay(SC, :giu_tep?, ->(f) { (@giu_tep || []).include?(f) }) { @d, @k = do_mt }; so = @k['so_lenh_api']
  ok 'S1-16 Bỏ S-1, so nguyên văn như 1.4.0: hỏng giống hệt lệnh 1 trên SketchUp thật (dừng ở MT-TM-01, 0/80, 20/36, 6 lệnh API)', !@d && @k['tom_tat'].start_with?('0/80 lần thay model, 20/36 lần để yên') && so == 6 && @k['ly_do'][0].include?('thu_p.skp không tồn tại') && @k['chi_tiet'].map { |x| x['id'] } == ['MT-TM-01'], [@k['tom_tat'], @k['ly_do']].inspect
  bang << { 'bai' => 'S1-16', 'ghi_chu' => 'Bỏ S-1', 'tom_tat' => @k['tom_tat'], 'ly_do' => @k['ly_do'] }
  # Nháp không nằm trong danh sách giữ phải được dọn ngay sau khi đóng model
  don; quen; do_mt; s = L.instance_variable_get(:@so_don); x = s.find { |y| y['buoc'] == 'sau khi đóng model' }; ok 'S1-17 Tệp nháp không trong danh sách giữ: được dọn ngay sau khi đóng model, cả .skp và .skb', x && x['da_xoa'].any? { |f| f =~ /\Anhap_.*\.skp\z/ } && x['da_xoa'].any? { |f| f =~ /\Anhap_.*\.skb\z/ } && x['con_lai'].empty?, x.inspect
  ma = Dir.glob("#{CC}/ma/*.rb").map { |f| [File.basename(f), File.read(f, encoding: 'UTF-8')] }
  ok 'S1-18 Quét mã: @giu_tep chỉ được so ở giu_tep?; phần dọn dẹp không dùng rm_rf hay remove_dir (cong_khai.rb có một chỗ từ 1.4.0, chỉ cho thư mục công khai do chính lệnh đó vừa tạo)', ma.flat_map { |f, t| t.lines.grep(/@giu_tep/).map { |l| [f, l.strip] } }.map(&:first) == ['tep_tam.rb'] && ma.none? { |f, t| f != 'cong_khai.rb' && t =~ /rm_r|remove_dir|remove_entry|rmtree/ }
  ghi_bang('S1_BANG.json', bang)
end

# ================= S2: Console =================
nhoms('S2') do
  e = begin; $stdout.puts('x'); nil; rescue NoMethodError => x; x; end
  ok 'S2-01 Console giả lập giống thật: write gọi được, $stdout.puts báo private method', e && e.message.include?("private method `puts' called for #<Sketchup::Console") && $stdout.respond_to?(:write) && !$stdout.respond_to?(:puts), e && e.message[0, 90]
  bat = ->(*a) { $con_ghi = []; begin; CR.console(*a); rescue StandardError => e1; $con_ghi << "NÉM #{e1.class}"; end; r = $con_ghi; $con_ghi = nil; r }
  ok 'S2-02 Một dòng', bat['một'] == ["một\n"]
  ok 'S2-03 Nhiều dòng, nhiều tham số, mảng: đủ và đúng thứ tự, mỗi thông báo xuống dòng đúng một lần', bat["a\nb", ['c', "d\n"], []].join == "a\nb\nc\nd\n"
  u = 'Đã dừng: tệp “nháp” ≤ 0,01 mm'; r = bat[u, u.dup.force_encoding('BINARY'), "hỏng \xFF".dup]; ok 'S2-04 Chữ UTF-8, chuỗi nhị phân, byte hỏng: ghi được, đúng chữ', r[0] == u + "\n" && r[1] == u + "\n" && r[2] == "hỏng ?\n" && r.all? { |x| x.encoding == Encoding::UTF_8 && x.valid_encoding? }, r.inspect
  CR.quen_loi_console; n = 0; thay(Sketchup::Console, :write, ->(*a) { (n += 1) == 2 ? raise(IOError, 'kẹt') : g5_write(*a) }) { @r = bat['a', 'b', 'c'] }; ok 'S2-05 Console lỗi ở dòng giữa: không ném lỗi, vẫn ghi dòng sau, có ghi nhận loại lỗi', @r == ["a\n", "c\n"] && CR.loi_console == 'IOError' && CR.bao_loi_console == { 'loai' => 'IOError', 'so_lan' => 1 }, [@r, CR.loi_console].inspect
  CR.quen_het; CR.nho('gia-tri-mat-77'); r = bat["x gia-tri-mat-77 y\nLastModifiedByKey"]; CR.quen_het; ok 'S2-06 Vẫn che trước khi ghi', !r.join.include?('gia-tri-mat-77') && r.join.include?('(đã che)'), r.inspect
  CR.loi_console = nil; k, _, kq, dd, hop = lenh1 { $ma_mo = 7; $console_hong = IOError.new('kẹt') }
  ok 'S2-07 Lệnh 1 lỗi trong khi Console cũng hỏng: lỗi gốc và kết quả dọn dẹp còn nguyên ở KET_QUA và hộp thoại', !k['dat'] && kq['ly_do'][0].include?('không phải mã thành công') && hop.include?('không phải mã thành công') && CR.loi_console == 'IOError' && (kq['loi_console'] || {})['loai'] == 'IOError' && khop?(kq, dd, hop) && !L.dang_chay, [kq && kq['ly_do'], hop].inspect[0, 400]
  ok 'S2-10 Lỗi Console của lệnh 1 có trong KET_QUA.json: loại lỗi và số lần, không có nội dung', kq['loi_console'].is_a?(Hash) && kq['loi_console']['loai'] == 'IOError' && kq['loi_console']['so_lan'] >= 1 && kq['loi_console'].keys.sort == %w[loai so_lan] && kq['ly_do'][0].include?('không phải mã thành công') && kq['loai_loi'] == 'L4', kq['loi_console'].inspect
  k, _, kq, = lenh1; ok 'S2-11 Phiên sau, Console bình thường: lỗi Console của phiên trước không được tính', k['dat'] && kq.key?('loi_console') && kq['loi_console'].nil? && CR.loi_console.nil?, kq['loi_console'].inspect
  don; quen; do_mt; l = chup_(%w[BASE-001]); thay(L::ThucHien, :dung, ->(*) { $console_hong = IOError.new('kẹt'); raise L::LoiBangChung, 'gài' }) { begin; UI.chay_het; rescue StandardError; nil; end } rescue nil; $console_hong = nil
  dut = L::BaoCao.moi_nhat(l.dir, 'DUT'); ok 'S2-12 Lượt chụp đứt trong khi Console hỏng: file DUT và nhật ký có lỗi Console, lỗi gốc còn nguyên', dut && dut['loi_console'] && dut['loi_console']['loai'] == 'IOError' && dut['loi_goc'].include?('gài') && File.read(File.join(l.dir, 'nhat_ky.log')).include?('Console không ghi được: IOError'), dut.inspect[0, 400]
  $con_ghi = []; lenh1 { $ma_mo = 7 }; c = $con_ghi.join; $con_ghi = nil; ok 'S2-08 Lệnh 1 lỗi, Console bình thường: in được lỗi gốc và vết, không có NoMethodError', c.include?('không phải mã thành công') && c.include?('thu_moi_truong.rb') && !c.include?('NoMethodError'), c[0, 200]
  ok 'S2-09 Quét mã: không còn $stdout.puts, puts, print, warn', Dir.glob("#{CC}/ma/*.rb").none? { |f| File.read(f, encoding: 'UTF-8').lines.any? { |l| l !~ /\A\s*#/ && l =~ /\$stdout\.(puts|print)|(?<![\w.])(puts|print|warn)\b\s*[("'\[]/ } }
end

# ================= S3: báo cáo dọn dẹp =================
nhoms('S3') do
  bang = []; ghi = ->(ma, kq, dd, hop) { bang << { 'bai' => ma, 'DON_DEP' => dd && dd.reject { |k, _| %w[ket_qua_xoa thoi_diem ghi_chu nguon].include?(k) }, 'KET_QUA.dat' => kq && kq['dat'], 'KET_QUA.don_dep' => kq && kq['don_dep'], 'hop_thoai' => hop[/Dọn dẹp:.*/m].to_s.lines.reject { |x| x.start_with?('Bằng chứng') || x.start_with?('Chỉ có') }.join.strip } }
  k, d, kq, dd, hop = lenh1; ghi['S3-01', kq, dd, hop]; b = dd['ket_qua_xoa'].map { |x| x['buoc'] }
  ok 'S3-01 Dọn sạch bình thường: ĐẠT, DON_DEP đủ trường, có từng lần dọn đánh số liên tục, ba nơi khớp nhau', k['dat'] && kq['dat'] && dd['dat'] && dd['trang_thai'] == 'SẠCH HOÀN TOÀN' && (%w[dat thoi_diem ket_qua_xoa file_con_lai loi nguon ghi_chu] - dd.keys).empty? && dd['ket_qua_xoa'].map { |x| x['lan'] } == (1..b.size).to_a && b.include?('sau khi đóng model') && b.include?('CT-9') && khop?(kq, dd, hop) && TAM.call.empty?, [kq['ly_do'], b.uniq, hop].inspect[0, 400]
  ok 'S3-02 KET_QUA.json và SHA256SUMS ghi sau DON_DEP.json, SHA256SUMS có cả hai', File.read(File.join(d, 'SHA256SUMS.txt')).scan(/  (\S+)$/).flatten.each_slice(1).map(&:first).then { |x| x.include?('DON_DEP.json') && x.include?('KET_QUA.json') && x.include?('MT-CT.json') } && File.read(File.join(d, 'SHA256SUMS.txt')).lines.all? { |l| h, f = l.chomp.split('  '); G.sha(File.join(d, f)) == h }
  con = lambda do |ma, ten, tep_, ly, loi_, goc = nil, &gai|
    k, _, kq, dd, hop = lenh1(&gai); ghi[ma, kq, dd, hop]; TAM.call.each { |x| FileUtils.rm_rf(x) }
    x = dd && dd['file_con_lai'].find { |y| y['ten'] =~ tep_ }
    ok "#{ma} #{ten}: KHÔNG ĐẠT, nêu tên tệp, lý do, loại lỗi, ba nơi khớp nhau", !k['dat'] && kq && !kq['dat'] && dd['trang_thai'] == 'CÒN FILE CHƯA DỌN' && x && x['ly_do'] == ly && x['loi'] == loi_ && khop?(kq, dd, hop) && hop.include?('KHÔNG ĐẠT') && (goc.nil? || (kq['ly_do'][0].include?(goc) && hop.include?(goc))) && !L.moi_truong_da_dat?, [kq && kq['ly_do'], dd && dd['file_con_lai'], hop].inspect[0, 600]
    dd
  end
  con.call('S3-03', 'Một tệp bị khóa, không xóa được', /\Athu_p\.skp\z/, 'không xóa được', 'Errno::EACCES') { $cam_xoa = ->(f) { f.include?('thu_p') } }
  con.call('S3-04', 'Lệnh xóa không báo lỗi nhưng tệp vẫn còn', /\Athu_q\.skp\z/, 'không xóa được', nil) { $xoa_gia = ->(f) { f.include?('thu_q') } }
  con.call('S3-05', 'Lỗi gốc xảy ra trước khi dọn, và có tệp không xóa được', /\Athu_khac\.skp\z/, 'không xóa được', 'Errno::EACCES', 'không phải mã thành công') { $ma_mo = 7; $cam_xoa = ->(f) { f.include?('thu_khac') } }
  dd = con.call('S3-06', 'Lỗi gốc xảy ra sau khi đã dọn một phần (CT-9)', /\Act_/, 'không xóa được', 'Errno::EACCES', 'CT-9') { $cam_xoa = ->(f) { f.include?('/ct_cuoi') } }
  c9 = dd['ket_qua_xoa'].find { |x| x['buoc'] == 'CT-9' }; ok 'S3-07 Lần dọn một phần có trong lịch sử: nêu tệp đã xóa và tệp còn', c9 && c9['da_xoa'].include?('thu_p.skp') && c9['con_lai'].size == 1 && dd['ket_qua_xoa'].last['buoc'] == 'cuối phiên', c9.inspect
  con.call('S3-08', 'Tệp lạ trong thư mục tạm lúc kết thúc: không xóa', /\Ala\.txt\z/, 'không có trong sổ tệp của công cụ', nil) { @da_la = false; $khi_mo = ->(_, p) { File.write(File.join(File.dirname(p), 'la.txt'), 'x') } }
  # Khóa tạm thời: lần đầu không xóa được, lần cuối phiên xóa được
  k, _, kq, dd, hop = lenh1 { n = 0; $cam_xoa = ->(f) { f =~ %r{/tam_\d+_ct_truoc} && (n += 1) <= 5 } }; ghi['S3-09', kq, dd, hop]
  l1 = dd['ket_qua_xoa'].find { |x| x['con_lai'].any? }; ok 'S3-09 Tệp bị giữ tạm thời rồi xóa được ở lần sau: lịch sử nêu lần chưa xóa được, kết luận theo tình trạng cuối, ba nơi khớp', l1 && l1['con_lai'][0]['ten'].start_with?('tam_') && l1['con_lai'][0]['loi'] == 'Errno::EACCES' && dd['file_con_lai'].empty? && khop?(kq, dd, hop) && TAM.call.empty?, [kq['ly_do'], l1, dd['trang_thai']].inspect[0, 500]
  thay(SC, :xoa_tam, ->(f, luc = 'khác') { luc == 'cuối phiên' ? raise(IOError, "hỏng ở #{L.instance_variable_get(:@tam)}/x") : g5_xoa_tam(f, luc) }) { @r = lenh1 { $ma_mo = 7 } }; k, _, kq, dd, hop = @r; ghi['S3-10', kq, dd, hop]
  ok 'S3-10 Lỗi phát sinh trong khi dọn: KHÔNG XÁC ĐỊNH, không đạt, giữ cả lỗi gốc, không lộ thư mục máy', !k['dat'] && dd['trang_thai'] == 'KHÔNG XÁC ĐỊNH' && dd['loi'].any? { |x| x.include?('<tạm>/x') } && kq['ly_do'][0].include?('không phải mã thành công') && khop?(kq, dd, hop), [kq['ly_do'], dd].inspect[0, 500]; TAM.call.each { |x| FileUtils.rm_rf(x) }
  thay(SC, :xoa_tam, ->(f, luc = 'khác') { luc == 'cuối phiên' ? raise(IOError, 'hỏng') : g5_xoa_tam(f, luc) }) { thay(TM, :chu_trinh_day_du, -> { @chu_trinh = { 'dat' => true } }) { @r = lenh1 } }; k, _, kq, dd, hop = @r
  ok 'S3-11 Dọn dẹp không xác định được thì không bao giờ báo ĐẠT', !k['dat'] && !kq['dat'] && dd['trang_thai'] == 'KHÔNG XÁC ĐỊNH' && !hop.include?('ĐẠT  Kiểm môi trường') && !L.moi_truong_da_dat? && khop?(kq, dd, hop); TAM.call.each { |x| FileUtils.rm_rf(x) }
  khong_ghi = ->(ten, &c) { thay(CR.singleton_class, :file_moi, ->(p, *a, **q) { File.basename(p) == ten ? raise(Errno::ENOSPC, p) : g5_file_moi(p, *a, **q) }, &c) }
  khong_ghi.call('DON_DEP.json') { @r = lenh1 }; k, d, kq, dd, hop = @r; ghi['S3-12', kq, dd, hop]
  ok 'S3-12 Không ghi được DON_DEP.json dù đo đạt và dọn sạch: KHÔNG ĐẠT, nêu ở KET_QUA và hộp thoại', !k['dat'] && dd.nil? && !kq['dat'] && kq['don_dep']['bang_chung'].nil? && !kq['don_dep']['dat'] && kq['ly_do'].include?('Thiếu bằng chứng dọn dẹp') && hop.include?('KHÔNG GHI ĐƯỢC bằng chứng dọn dẹp DON_DEP.json (Errno::ENOSPC)') && hop.include?('KHÔNG ĐẠT') && !L.moi_truong_da_dat?, [kq && kq['ly_do'], hop].inspect[0, 500]
  khong_ghi.call('DON_DEP.json') { @r = lenh1 { $ma_mo = 7 } }; k, _, kq, dd, hop = @r; ok 'S3-13 Lệnh 1 đứt và không ghi được DON_DEP.json: hộp thoại có cả lỗi gốc và lỗi ghi', !k['dat'] && hop.include?('không phải mã thành công') && hop.include?('KHÔNG GHI ĐƯỢC bằng chứng dọn dẹp')
  khong_ghi.call('KET_QUA.json') { @r = lenh1 }; k, _, kq, dd, hop = @r; ok 'S3-14 Không ghi được KET_QUA.json: KHÔNG ĐẠT, có DON_DEP.json, hộp thoại nêu rõ', !k['dat'] && kq.nil? && dd['dat'] && hop.include?('KHÔNG GHI ĐƯỢC KET_QUA.json') && hop.include?('KHÔNG ĐẠT') && !L.moi_truong_da_dat?, hop
  ngat = lambda do |&b| # chạy lệnh 1 tới lúc bị ngắt, trả thêm Interrupt nhận được và thứ tự: hộp thoại rồi mới ném
    don; quen; truoc = Dir.children(A); e = nil; thu = []
    thay(TM, :mot_lan, ->(_) { raise Interrupt, 'ngắt' }) { thay(SC, :bao, ->(x) { thu << [:hop, Dir.glob("#{A}/KIEM*/KET_QUA.json").size]; b ? b.call(x) : g5_bao(x) }) { L.xin_model_dau!; L.dam_bao_moi_truong(A) { nil }; begin; UI.chay_het; rescue Interrupt => x; e = x; thu << :nem; end } }
    d = (Dir.children(A) - truoc).grep(/KIEM/).map { |x| File.join(A, x) }[0]; [e, thu, d, L.moi_truong_do, G.doc_json(File.join(d, 'KET_QUA.json')), G.doc_json(File.join(d, 'DON_DEP.json')), $hop.last.to_s]
  end
  n0 = Dir.glob("#{A}/KIEM*/KET_QUA.json").size; e, thu, d, k, kq, dd, hop = ngat.call
  ok 'S3-15 Bị ngắt bằng Interrupt: đủ DON_DEP.json, KET_QUA.json, manifest khớp; có hộp thoại sau khi đã ghi bằng chứng; rồi Interrupt gốc được ném tiếp', e && e.message == 'ngắt' && thu == [[:hop, n0 + 1], :nem] && !k['dat'] && !kq['dat'] && kq['trang_thai'] == 'CHƯA HOÀN THÀNH' && kq['loai_loi'] == 'L5' && kq['ly_do'][0].include?('Interrupt') && dd['dat'] && mf_khop?(d) && khop?(kq, dd, hop) && nhat_quan?(k, d, hop) && hop.include?('CHƯA HOÀN THÀNH') && hop.include?('Interrupt') && TAM.call.empty? && !L.dang_chay && UI::Q.empty?, [e, thu, kq['ly_do'], hop].inspect[0, 600]
  e, thu, d, k, kq, = ngat.call { |_| raise IOError, 'hộp hỏng' }; ok 'S3-25 Hộp thoại hỏng khi đang báo Interrupt: vẫn ném đúng Interrupt gốc, bằng chứng đủ', e.is_a?(Interrupt) && e.message == 'ngắt' && mf_khop?(d) && !k['dat'] && !kq['dat'] && !L.dang_chay, [e, thu].inspect
  thay(SC, :bao, ->(_) { raise IOError, 'hộp hỏng' }) { $con_ghi = []; @r = lenh1 { $ma_mo = 7 }; @c = $con_ghi.join; $con_ghi = nil }; ok 'S3-26 Hộp thoại hỏng khi đang báo lỗi thường: không che lỗi gốc, Console có cả hai', !@r[0]['dat'] && @r[2]['ly_do'][0].include?('không phải mã thành công') && @c.include?('không phải mã thành công') && @c.include?('Không hiện được hộp thoại: IOError') && !L.dang_chay, @c[0, 300]
  k, d, kq, dd, hop = lenh1 { nhip(3); L.dung }; ghi['S3-16', kq, dd, hop]
  ok 'S3-16 Người dùng dừng giữa chừng: đủ DON_DEP.json, KET_QUA.json, manifest khớp; CHƯA HOÀN THÀNH, KHÔNG ĐẠT; có lý do dừng và số việc đã làm; không có quyền chụp', dd && dd['dat'] && kq && !kq['dat'] && !k['dat'] && kq['trang_thai'] == 'CHƯA HOÀN THÀNH' && kq['ly_do'][0] == 'Người dùng dừng giữa chừng' && kq['da_lam'] == { 'thay_model' => 0, 'de_yen' => 4, 'lenh_api' => 4 } && mf_khop?(d) && khop?(kq, dd, hop) && nhat_quan?(k, d, hop) && hop.include?('Đã dừng kiểm môi trường') && hop.include?('CHƯA HOÀN THÀNH, KHÔNG ĐẠT') && hop.include?('Đã làm 0/80 lần thay model, 4/36 lần để yên, 4/252 lệnh API') && !L.moi_truong_da_dat? && L.moc_tin.nil? && !L.dang_chay, [kq && kq['da_lam'], kq && kq['ly_do'], hop].inspect[0, 700]
  k, d, kq, dd, hop = lenh1 { nhip(13); L.dung }; ok 'S3-27 Dừng sau khi đã thay model: số liệu trong file và hộp thoại đúng số thật', kq['da_lam']['thay_model'] == 10 && kq['da_lam']['de_yen'] == 20 && hop.include?('Đã làm 10/80 lần thay model, 20/36 lần để yên') && kq['da_lam']['lenh_api'] == G.doc_jsonl(File.join(d, 'lenh_1_su_kien.jsonl')).count { |x| x['dong'] == 'sau' } && mf_khop?(d), kq['da_lam'].inspect
  don; quen; n0 = so_luot(A); L.chup(A, chi: CHI); nhip(3); L.dung; UI.chay_het; ok 'S3-28 Dừng lệnh 1 khi nó chạy kèm lệnh chụp: không chụp, không tạo lượt', so_luot(A) == n0 && $hop.last.include?('CHƯA HOÀN THÀNH') && !L.moi_truong_da_dat?
  # Đi từ lệnh 2: dọn chưa sạch thì không được chụp
  don; quen; n0 = so_luot(A); $cam_xoa = ->(f) { f.include?('thu_p') }; L.chup(A, chi: CHI); UI.chay_het; $cam_xoa = nil; ok 'S3-17 Lệnh 1 chạy kèm lệnh chụp mà dọn chưa sạch: không chụp, không tạo lượt', so_luot(A) == n0 && $hop.last.include?('CÒN 1 FILE CHƯA DỌN: thu_p.skp') && $hop.last.include?('chưa chụp gì'); TAM.call.each { |x| FileUtils.rm_rf(x) }
  # Model tạm còn mở: để nguyên, không xóa tệp của nó
  $xoa_mo.clear; k, _, kq, dd, hop = lenh1 { $khi_mo = ->(_, p) { $loi_khi_dong = IOError.new('kẹt') if p.include?('thu_p') } }; $loi_khi_dong = $khi_mo = nil; ghi['S3-18', kq, dd, hop]; x = dd['file_con_lai'].find { |y| y['ten'] == 'thu_p.skp' }
  ok 'S3-18 Không đóng được model thử: không thử xóa tệp đang mở, nêu lý do, ba nơi khớp', !k['dat'] && $xoa_mo.empty? && x && x['ly_do'] == 'đang được mở' && dd['trang_thai'] == 'CÒN FILE CHƯA DỌN' && khop?(kq, dd, hop), [dd['file_con_lai'], dd['loi']].inspect[0, 500]
  tho = Dir.glob("#{A}/KIEM*/{DON_DEP,KET_QUA}.json").map { |f| File.read(f) }.join; ok 'S3-19 Mọi DON_DEP.json và KET_QUA.json: không có thư mục tạm hay thư mục trên máy', !tho.include?(Dir.tmpdir + '/LQD') && !tho.include?(nguoc[Dir.tmpdir + '/LQD']) && !tho.include?(RA)
  # BAK-03 đứt: kết quả dọn dẹp cũng phải tới file và hộp thoại
  don; quen; do_mt; l = chup_(%w[BASE-001]); UI.chay_het; $hop.clear; L.xin_model_dau!
  thay(SC, :cap_bak03, -> { [[L::DanhSach.tat_ca[0], 'skp']] }) { thay(SC, :bak03_mot_cap, ->(*) { tep('ket.skp'); raise L::LoiBangChung, 'gài' }) { $cam_xoa = ->(f) { f.include?('ket.skp') }; L.mo_phien { L.chay_bak03(l, '/khong') }; UI.chay_het; $cam_xoa = nil } }
  b3 = L::BaoCao.moi_nhat(l.dir, 'BAK-03'); ok 'S3-20 BAK-03 đứt mà còn tệp tạm: nêu ở file và hộp thoại', b3 && b3['loi_don_dep'].any? { |x| x.include?('ket.skp') } && $hop.last.include?('ket.skp') && $hop.last.include?('CHƯA dọn sạch'), [$hop, b3 && b3['loi_don_dep']].inspect[0, 400]; TAM.call.each { |x| FileUtils.rm_rf(x) }
  # ---- 042 FIX-01: trình tự ghi
  cp = [] # bảng FIX-01
  fx = lambda do |ma, ten, k, d, hop, dk, them = nil|
    f = ->(t) { File.exist?(File.join(d, t)) }; kd = f['KET_QUA.json'] ? (G.doc_json(File.join(d, 'KET_QUA.json')) rescue nil) : nil
    cp << { 'bai' => ma, 'tinh_huong' => ten, 'KET_QUA.json' => kd ? { 'dat' => kd['dat'], 'trang_thai' => kd['trang_thai'], 'ly_do' => kd['ly_do'], 'manifest' => kd['manifest'] } : 'không có', 'SHA256SUMS.txt' => f['SHA256SUMS.txt'] ? (mf_khop?(d) ? 'khớp' : 'có, không khớp') : 'không có', 'bo_nho_dat' => k['dat'], 'hop_thoai' => hop.lines[0, 2].join.strip.sub(d, '<thư mục>'), 'doc_theo_quy_tac' => doc_ket_luan(d).to_s }
    ok "#{ma} #{ten}", dk && nhat_quan?(k, d, hop), [k['ly_do'], kd && kd['ly_do'], hop, them].inspect[0, 700]
  end
  lt = File.join(RA, 'manifest_truoc'); k, d, kq, dd, hop = lenh1; fx.call('S3-29', 'Đối chứng, mọi bước ghi được: ĐẠT ở cả bốn nơi, manifest đủ mọi file và khớp', k, d, hop, k['dat'] && kq['dat'] && kq['trang_thai'] == 'ĐẠT' && mf_khop?(d) && kq.keys.last(2) == %w[trang_thai dat] && kq['manifest']['trang_thai'] == 'HỢP LỆ')
  khong_ghi.call('SHA256SUMS.txt') { @r = lenh1 }; k, d, kq, dd, hop = @r
  fx.call('S3-22', 'Đo đạt, không ghi được SHA256SUMS.txt: KET_QUA.json trên đĩa, bộ nhớ, hộp thoại đều KHÔNG ĐẠT, nêu đúng manifest', k, d, hop, kq && !kq['dat'] && kq['trang_thai'] == 'KHÔNG ĐẠT' && kq['ly_do'] == ['KHÔNG GHI ĐƯỢC SHA256SUMS.txt (Errno::ENOSPC)'] && k['ly_do'] == kq['ly_do'] && hop.include?('KHÔNG GHI ĐƯỢC SHA256SUMS.txt') && !hop.include?('KHÔNG GHI ĐƯỢC KET_QUA') && kq['manifest']['trang_thai'].include?('không dùng') && !File.exist?(File.join(d, 'SHA256SUMS.txt')) && khop?(kq, dd, hop))
  do_dang = ->(ten, lan = nil, &c) { n = 0; thay(CR.singleton_class, :file_moi, ->(p, t, **q) { if File.basename(p) == ten && (lan.nil? || (n += 1) <= lan) then File.binwrite(p, t.b[0, t.bytesize - 12]); raise(Errno::ENOSPC, p) else g5_file_moi(p, t, **q) end }, &c) }
  do_dang.call('SHA256SUMS.txt') { @r = lenh1 }; k, d, kq, dd, hop = @r; fx.call('S3-30', 'Manifest ghi được một phần rồi lỗi: phần dở để nguyên, KET_QUA.json KHÔNG ĐẠT và nói không dùng manifest', k, d, hop, kq && !kq['dat'] && File.exist?(File.join(d, 'SHA256SUMS.txt')) && !mf_khop?(d) && kq['manifest']['trang_thai'].include?('không dùng') && kq['ly_do'].include?('KHÔNG GHI ĐƯỢC SHA256SUMS.txt (Errno::ENOSPC)'))
  thay(CR.singleton_class, :file_moi, ->(p, t, **q) { r = g5_file_moi(p, t, **q); File.binwrite(p, File.binread(p).sub(/\A./, 'x')) if File.basename(p) == 'SHA256SUMS.txt'; r }) { @r = lenh1 }; k, d, kq, dd, hop = @r; fx.call('S3-31', 'Manifest ghi không báo lỗi nhưng nội dung trên đĩa sai: đọc lại phát hiện, KHÔNG ĐẠT', k, d, hop, kq && !kq['dat'] && kq['ly_do'].include?('KHÔNG GHI ĐƯỢC SHA256SUMS.txt (IOError)'))
  khong_ghi.call('KET_QUA.json') { @r = lenh1 }; k, d, kq, dd, hop = @r; fx.call('S3-32', 'Không ghi được KET_QUA.json ngay từ đầu, cả lần ghi lại: không có file, KHÔNG ĐẠT, nêu đúng KET_QUA', k, d, hop, kq.nil? && doc_ket_luan(d) == :chua && hop.include?('KHÔNG GHI ĐƯỢC KET_QUA.json') && !hop.include?('KHÔNG GHI ĐƯỢC SHA256SUMS') && hop.include?('không dùng KET_QUA.json'))
  do_dang.call('KET_QUA.json', 1) { @r = lenh1 }; k, d, kq, dd, hop = @r; dd2 = File.join(d, 'KET_QUA_DO_DANG.txt'); fx.call('S3-33', 'KET_QUA.json ghi dở rồi lỗi, lần sau ghi được: phần dở đổi tên giữ nguyên, KET_QUA.json mới ghi KHÔNG ĐẠT', k, d, hop, kq && !kq['dat'] && kq['ly_do'].include?('KHÔNG GHI ĐƯỢC KET_QUA.json (Errno::ENOSPC)') && kq['manifest']['trang_thai'].include?('KHÔNG KHỚP') && File.exist?(dd2) && File.binread(dd2) !~ /^  "dat": true/ && File.binread(dd2).b.include?('"tom_tat"'))
  thay(CR.singleton_class, :file_moi, ->(p, t, **q) { r = g5_file_moi(p, t, **q); raise IOError, 'báo lỗi sau khi đã ghi đủ' if File.basename(p) == 'KET_QUA.json'; r }) { @r = lenh1 }; k, d, kq, dd, hop = @r; fx.call('S3-34', 'KET_QUA.json đã đủ từng byte nhưng lệnh ghi báo lỗi: đọc lại thấy đúng, coi là đã chốt, bốn nơi cùng ĐẠT', k, d, hop, k['dat'] && kq['dat'] && mf_khop?(d) && !File.exist?(File.join(d, 'KET_QUA_DO_DANG.txt')))
  thay(CR.singleton_class, :file_moi, ->(p, *a, **q) { %w[KET_QUA.json SHA256SUMS.txt].include?(File.basename(p)) ? raise(Errno::ENOSPC, p) : g5_file_moi(p, *a, **q) }) { @r = lenh1 }; k, d, kq, dd, hop = @r; fx.call('S3-35', 'Cả hai file đều không ghi được: hộp thoại nêu riêng từng lỗi', k, d, hop, kq.nil? && hop.include?('KHÔNG GHI ĐƯỢC SHA256SUMS.txt (Errno::ENOSPC)') && hop.include?('KHÔNG GHI ĐƯỢC KET_QUA.json (Errno::ENOSPC)'))
  # Không ghi đè: đặt sẵn file trùng tên trước lúc chốt
  san = ->(ten, &c) { thay(TM, :ghi_don, ->(x) { File.write(File.join(@dir, ten), 'có sẵn'); g5_ghi_don(x) }) { lenh1(&c) } }
  k, d, kq, dd, hop = san.call('SHA256SUMS.txt'); fx.call('S3-36', 'Đã có sẵn SHA256SUMS.txt: không ghi đè, KHÔNG ĐẠT', k, d, hop, File.read(File.join(d, 'SHA256SUMS.txt')) == 'có sẵn' && kq && !kq['dat'] && hop.include?('KHÔNG GHI ĐƯỢC SHA256SUMS.txt (Errno::EEXIST)'))
  @r = (san.call('KET_QUA.json') rescue [L.moi_truong_do, Dir.glob("#{A}/KIEM*").max_by { |x| File.mtime(x) }, nil, nil, $hop.last.to_s]); k, d, _, _, hop = @r; fx.call('S3-37', 'Đã có sẵn KET_QUA.json: để nguyên, không ghi đè, không đổi tên, KHÔNG ĐẠT, nói không dùng file đó', k, d, hop, File.read(File.join(d, 'KET_QUA.json')) == 'có sẵn' && !File.exist?(File.join(d, 'KET_QUA_DO_DANG.txt')) && hop.include?('Errno::EEXIST') && hop.include?('không dùng KET_QUA.json'))
  cu = Dir.glob("#{A}/KIEM*/*").select { |f| File.file?(f) }.map { |f| [f, G.sha(f)] }.to_h; lenh1; lenh1 { $ma_mo = 7 }; ok 'S3-38 Chạy thêm hai lần, một đạt một lỗi: không file bằng chứng cũ nào bị đổi', cu.size > 100 && cu.all? { |f, h| G.sha(f) == h }
  # Chưa chốt thì chưa ở đâu được coi là đạt
  thay_giua = nil; thay(SC, :don_tam, -> { thay_giua = [L.moi_truong_da_dat?, L.moi_truong_do]; g5_don_tam }) { lenh1 }; ok 'S3-39 Lúc đang dọn dẹp, trước khi chốt: chưa được coi là đã đạt', thay_giua == [false, nil], thay_giua.inspect
  FileUtils.rm_f(lt); ghi_bang('FIX01_BANG.json', cp)
  # ---- 042 FIX-03: không xác minh được
  $lstat_hong = nil
  mu = lambda do |dk, loai = Errno::EACCES, &c| # dk: đường dẫn nào thì lstat, exist?, directory? không đọc được, như Windows khi thiếu quyền
    thay(File.singleton_class, :lstat, ->(f) { dk.call(gach(f)) ? raise(loai, 'x') : g5_lstat(f) }) { thay(File.singleton_class, :exist?, ->(f) { dk.call(gach(f)) ? false : send(:'g5_exist?', f) }) { thay(File.singleton_class, :directory?, ->(f) { dk.call(gach(f)) ? false : send(:'g5_directory?', f) }, &c) } }
  end
  cuoi = ->(d) { ->(f) { f =~ %r{/LQD_BASE_\d+_\d+_\w+\z} && (!d || caller.any? { |x| x.include?('don_tam') }) } }
  kr = lambda do |ma, ten, loai, them = ->(*) { true }|
    k, d, kq, dd, hop = @r; con = TAM.call; ghi[ma, kq, dd, hop]
    ok "#{ma} #{ten}: KHÔNG XÁC ĐỊNH, KHÔNG ĐẠT, không coi là sạch, để nguyên", !k['dat'] && kq && !kq['dat'] && dd['trang_thai'] == 'KHÔNG XÁC ĐỊNH' && !dd['dat'] && !hop.include?('SẠCH HOÀN TOÀN') && (dd['loi'].join + dd['file_con_lai'].to_s).include?(loai) && khop?(kq, dd, hop) && nhat_quan?(k, d, hop) && mf_khop?(d) && them.call(con, dd, kq), [kq && kq['ly_do'], dd, con].inspect[0, 700]
    con.each { |x| FileUtils.rm_rf(x) }
  end
  mu.call(cuoi[true]) { @r = lenh1 }; kr.call('S3-23', 'Không stat được thư mục tạm lúc dọn', 'Errno::EACCES', ->(con, *) { con.size == 1 })
  liet = ->(loai, &c) { thay(G.singleton_class, :liet_ke, ->(d) { d =~ %r{/LQD_BASE_\d+_} && caller.any? { |x| x.include?('don_tam') } ? raise(loai, 'x') : g5_liet_ke(d) }, &c) }
  liet.call(Errno::EACCES) { @r = lenh1 }; kr.call('S3-24', 'Không liệt kê được thư mục tạm lúc dọn', 'Errno::EACCES', ->(con, *) { con.size == 1 })
  thay(G.singleton_class, :liet_ke, ->(d) { d =~ %r{/LQD_BASE_\d+_} ? raise(Errno::EIO, 'x') : g5_liet_ke(d) }) { @r = lenh1 }; kr.call('S3-40', 'Không liệt kê được thư mục tạm từ đầu: dừng ngay ở phép kiểm đầu tiên', 'Errno::EIO', ->(_, _, kq) { kq['loai_loi'] == 'L2' && kq['ly_do'][0].include?('Không liệt kê được thư mục tạm') && kq['da_lam']['thay_model'] == 0 })
  # Tệp tạm không xác minh được: không thử xóa
  xoa = []; $cam_xoa = nil; dk = ->(f) { f.include?('/thu_q.skp') && caller.any? { |x| x.include?('xoa_tam') } }
  mu.call(dk) { @r = lenh1 { $cam_xoa = ->(f) { xoa << f; false } } }; kr.call('S3-41', 'Một tệp tạm không xác minh được', 'thu_q.skp', ->(con, dd, _) { xoa.none? { |f| f.include?('thu_q') } && con.size == 1 && File.exist?(File.join(con[0], 'thu_q.skp')) && dd['file_con_lai'].any? { |x| x['ten'] == 'thu_q.skp' && x['ly_do'] == 'không xác minh được trạng thái' && x['loi'] == 'Errno::EACCES' } })
  # Lỗi truy cập tạm thời ngay sau khi xóa, như Windows đang chờ xóa hẳn
  n = 0; mu.call(->(f) { f.include?('/thu_q.skp') && !File.goc_exist_h(f) && caller.any? { |x| x.include?('xoa_tam') } && (n += 1) <= 2 }) { @r = lenh1 }; ok 'S3-42 Chỉ không xác minh được trong chốc lát sau khi xóa: hỏi lại, kết luận theo lần xác minh được', @r[0]['dat'] && @r[3]['dat'] && n >= 1 && TAM.call.empty?, [@r[0]['ly_do'], n].inspect
  L.dat_lai_so_don; x = L.ket_qua_don([]); ok 'S3-21 Chưa từng chạy tới bước dọn thư mục tạm: KHÔNG XÁC ĐỊNH, không đạt', x['trang_thai'] == 'KHÔNG XÁC ĐỊNH' && !x['dat'] && !x['loi'].empty?, x.inspect
  ghi_bang('S3_BANG.json', bang)
end

# ================= S4: mất, đổi, không đọc được =================
nhoms('S4') do
  vao_tay; f = %w[a b c d].map { |t| tep("#{t}.skp", t) }; t = TM.new(RA); t.instance_variable_set(:@sha, f.map { |x| [x, G.sha(x)] }.to_h)
  kiem = -> { begin; t.kiem_tep!; nil; rescue L::LoiBangChung => e; e.message; end }
  ok 'S4-01 Mọi tệp đúng SHA256: đạt', kiem.call.nil?
  File.delete(f[0]); ok 'S4-02 Xóa tệp sau khi ghi SHA256: báo không tồn tại', kiem.call == 'a.skp không tồn tại', kiem.call
  File.write(f[0], 'a'); File.write(f[1], 'khác'); ok 'S4-03 Đổi nội dung, giữ tên: báo SHA256 đã đổi', kiem.call == 'b.skp còn nhưng SHA256 đã đổi', kiem.call
  File.write(f[1], 'b'); hong = ->(p) { raise Errno::EACCES, p }
  khoa = ->(cai, &c) { thay(G.singleton_class, :sha, ->(p) { cai[File.basename(p)] ? cai[File.basename(p)].call(p) : g5_sha(p) }, &c) }
  khoa.call({ 'c.skp' => hong }) { @r = kiem.call }; ok 'S4-04 Tệp còn nhưng không đọc được: báo đúng, kèm loại lỗi, không nói là mất hay đổi', @r == 'c.skp không đọc được để tính SHA256 (Errno::EACCES)', @r
  khoa.call({ 'c.skp' => ->(p) { raise IOError, p } }) { @r = kiem.call }; ok 'S4-05 Lỗi đọc giữa chừng (IOError): cũng là không đọc được', @r == 'c.skp không đọc được để tính SHA256 (IOError)', @r
  khoa.call({ 'c.skp' => ->(p) { raise Errno::ENOENT, p } }) { @r = kiem.call }; ok 'S4-06 Tệp mất đúng lúc đang đọc: báo không tồn tại', @r == 'c.skp không tồn tại', @r
  File.delete(f[0]); File.write(f[1], 'khác'); khoa.call({ 'c.skp' => hong }) { @r = kiem.call }
  ok 'S4-07 Nhiều tệp, mỗi tệp một tình trạng: nêu riêng từng tệp, không nêu tệp còn tốt', @r == 'a.skp không tồn tại; b.skp còn nhưng SHA256 đã đổi; c.skp không đọc được để tính SHA256 (Errno::EACCES)', @r
  # 042 FIX-03. exist? trả false như Windows khi thiếu quyền; lstat mới cho biết vì sao
  mu4 = ->(ten, loai, &c) { thay(File.singleton_class, :lstat, ->(p) { File.basename(gach(p)) == ten ? raise(loai, 'x') : g5_lstat(p) }) { thay(File.singleton_class, :exist?, ->(p) { File.basename(gach(p)) == ten ? false : send(:'g5_exist?', p) }, &c) } }
  File.write(f[0], 'a'); File.write(f[1], 'b')
  mu4.call('d.skp', Errno::EACCES) { @r = kiem.call; @x = L.xoa_tam([f[3]]) }; ly = L.instance_variable_get(:@so_don).last['con_lai'][0]
  ok 'S4-11 Không xác minh được tệp còn hay mất do quyền truy cập: báo đúng loại, không nói là mất; không xóa', @r == 'd.skp không xác minh được còn hay mất (Errno::EACCES)' && @x == [f[3]] && File.read(f[3]) == 'd' && ly['ly_do'] == 'không xác minh được trạng thái' && ly['loi'] == 'Errno::EACCES', [@r, @x, ly].inspect
  mu4.call('d.skp', Errno::EIO) { @r = kiem.call; @x = L.xoa_tam([f[3]]) }; ok 'S4-13 Tệp còn, đọc được nội dung nhưng không đọc được metadata: không kết luận là mất, không xóa', @r == 'd.skp không xác minh được còn hay mất (Errno::EIO)' && @x == [f[3]] && File.read(f[3]) == 'd', [@r, @x].inspect
  File.delete(f[0]); mu4.call('d.skp', Errno::EACCES) { thay(G.singleton_class, :liet_ke, ->(_) { raise Errno::EACCES, 'x' }) { @r = kiem.call } }; ok 'S4-14 Vừa mất tệp, vừa không xác minh được, vừa không liệt kê được thư mục: nêu đủ cả ba', @r == 'a.skp không tồn tại; d.skp không xác minh được còn hay mất (Errno::EACCES); Không liệt kê được thư mục tạm (Errno::EACCES)', @r
  mu4.call('moi.skp', Errno::EACCES) { @e = begin; L.dang_ky(File.join(L.tam, 'moi.skp')); nil; rescue L::LoiSoHuu => x; x.message; end }; ok 'S4-15 Không xác minh được tệp đã có sẵn hay chưa: từ chối ghi sổ, nên về sau không thể xóa nhầm', @e.to_s.include?('Không xác minh được') && !L.so_tep.any? { |x| x.include?('moi.skp') }, @e
  { Errno::EACCES => 'KHÔNG XÁC ĐỊNH', Errno::EIO => 'KHÔNG XÁC ĐỊNH', nil => 'CÒN FILE CHƯA DỌN' }.each do |loai, tt|
    don; vao_tay; t0 = L.tam; sau = false
    thay(Dir.singleton_class, :rmdir, ->(_) { sau = true; raise Errno::EACCES, 'x' }) { thay(File.singleton_class, :lstat, ->(p) { sau && loai && gach(p) == t0 ? raise(loai, 'x') : g5_lstat(p) }) { thay(File.singleton_class, :exist?, ->(p) { sau && loai && gach(p) == t0 ? false : send(:'g5_exist?', p) }) { @x = L.don_tam; @q = L.ket_qua_don([]) } } }
    ok "S4-12 (#{loai || 'lstat đọc được'}) Dir.rmdir thất bại: #{tt}, không coi là đã xóa", @x == [t0] && @q['trang_thai'] == tt && !@q['dat'] && Dir.exist?(t0), [@x, @q].inspect[0, 300]; Dir.rmdir(t0)
  end
  don; vao_tay; Dir.rmdir(L.tam); x = L.don_tam; ok 'S4-16 Đối chứng: thư mục chắc chắn không còn (ENOENT) thì mới là sạch', x == [] && L.ket_qua_don([])['trang_thai'] == 'SẠCH HOÀN TOÀN'
  don; vao_tay; f = %w[a b c d].map { |t1| tep("#{t1}.skp", t1) }; t.instance_variable_set(:@sha, f.map { |x| [x, G.sha(x)] }.to_h)
  File.write(File.join(L.tam, 'la.txt'), 'x'); File.write(f[0], 'a'); File.write(f[1], 'b'); ok 'S4-08 Tệp lạ vẫn bị báo như cũ', kiem.call.to_s.include?('tệp lạ trong thư mục tạm: la.txt'); don
  { 'S4-09 P bị đổi nội dung' => ['đã đổi', ->(p) { File.binwrite(p, File.binread(p) + 'x') }], 'S4-10 P bị mất' => ['không tồn tại', ->(p) { File.chmod(0o666, p); File.delete(p) }] }.each do |ten, (chu, lam)|
    da = false; thay(TM, :mot_lan, ->(c) { r = g5_mot_lan(c); (da = true; lam.call(@p); kiem_tep!) unless da; r }) { @r = lenh1 }; k, _, kq, = @r
    ok "#{ten} giữa lệnh 1: dừng, L2, thông báo đúng loại", !k['dat'] && kq['ly_do'][0].include?(chu) && kq['ly_do'][0].include?('thu_p.skp') && kq['loai_loi'] == 'L2', kq['ly_do'].inspect
  end
end

# ================= S5: đường dẫn như Windows =================
nhoms('S5') do
  don; m = Sketchup.active_model; p = "#{Dir.tmpdir}/s5_#{Process.pid}_a.skp"; q = p.sub('_a', '_b'); c = p.sub('_a', '_c'); rows = []
  m.save(p); a = m.path; m.save_copy(c); a2 = m.path; Sketchup.open_file(c); b = Sketchup.active_model.path; Sketchup.active_model.close(true); d = Sketchup.active_model.path
  ok 'S5-01 save, save_copy, open_file: model.path trả dấu \\, không trả lại chuỗi đưa vào; sau close là chuỗi rỗng', a == nguoc[p] && a != p && a2 == a && b == nguoc[c] && d == '', [a, b, d].inspect
  ok 'S5-02 Cùng tệp, khác cách viết: chuẩn hóa ra bằng nhau; hai tệp khác nhau thì không', L.chuan_path(a) == L.chuan_path(p) && L.chuan_path(a) == L.chuan_path(p.upcase) && L.chuan_path(b) != L.chuan_path(a) && L.chuan_path(q) != L.chuan_path(p)
  Dir.glob(p.sub('_a.skp', '*')).each { |f| File.delete(f) }
  thay_duong = []; don; quen; thay(SC, :doc_sau_api, ->(kq, moc) { g5_doc_sau_api(kq, moc); thay_duong << [kq.lenh, kq.path] }) { @d, = do_mt; l = chup_(%w[BASE-001 BASE-064]); UI.chay_het; @l = l }
  co = thay_duong.reject { |_, x| x.empty? }; ok 'S5-03 Trọn lệnh 1 và hai ca chụp: mọi model.path mà công cụ đọc được đều là dấu \\, không có dấu /', @d && @l.ho_so.size == 2 && @l.ho_so.all? { |h| h['sig01']['dat'] } && co.size > 150 && co.all? { |_, x| x.include?(BS) && !x.include?('/') }, co.first(2).inspect
  nk = Dir.glob("#{@l.dir}/**/*_su_kien.jsonl").flat_map { |f| G.doc_jsonl(f) }.select { |x| x['dong'] == 'sau' }.map { |x| x['path'] }; ok 'S5-04 Nhật ký vẫn ghi đường dẫn rút gọn, không lộ thư mục máy', nk.any? { |x| x.start_with?('<tạm>/') } && nk.all? { |x| x == '' || x.start_with?('<tạm>/') }, nk.uniq.first(4).inspect
  ma = File.read(File.join(__dir__, 'gia_lap.rb'), encoding: 'UTF-8'); ok 'S5-05 Quy tắc nằm trong lớp Model của bộ giả lập, không có cờ tắt, nên áp cho mọi bài', ma.include?("def path; @path.tr('/', '\\\\') end") && ma !~ /LQD_WIN/ && !ma.include?(':selection, :path')
end

# ================= S6: bộ giả lập khớp số đo thật (bảng DOI_CHIEU_API_THAT.md) =================
nhoms('S6') do
  p = ->(t) { File.join(L.tam, t) }; m = Sketchup.active_model; qs = Class.new(Sketchup::AppObserver) { attr_reader :ds; def onNewModel(x) (@ds ||= []) << ['new', x.path] end; def onOpenModel(x) (@ds ||= []) << ['open', x.path] end; def onActivateModel(x) (@ds ||= []) << ['act', x.path] end }.new
  gsu = ->(x) { (x.attribute_dictionaries || []).find { |t| t.name == L::Gsu::TEN } }; Sketchup.add_observer(qs); lay = -> { r = qs.ds || []; qs.instance_variable_set(:@ds, []); r }
  e = begin; m.save_copy(p['x.skp']); nil; rescue StandardError => x; x; end; ok 'S6-01 save_copy khi model chưa lưu: báo lỗi', e && e.message.include?('must be saved')
  moc = L::Moc.new(m); r = m.save(p['a.skp']); ok 'S6-02 save: trả true, modified? false, sinh .skb 0 byte, mốc giữ nguyên, không sự kiện', r == true && !m.modified? && File.size(p['a.skb']) == 0 && L::Moc::LOAI.keys.all? { |k| moc.cung?(k, m) } && lay[].empty?
  r = m.save_copy(p['b.skp']); g0 = gsu[m]; ok 'S6-03 save_copy khi chưa sửa: trả true, đường dẫn không đổi, không thêm GSU, không sinh .skb', r == true && m.path == nguoc[p['a.skp']] && (ENV['LQD_META'] || g0.nil?) && !File.exist?(p['b.skb']) && lay[].empty?
  m.entities.add_line(P3[0, 0, 0], P3[1, 0, 0]); r = m.save_copy(p['c.skp']); g1 = gsu[m]; ok 'S6-04 save_copy khi đang sửa: trả true, vẫn modified?, có GSU đủ hai khóa, mốc giữ nguyên', r == true && m.modified? && g1 && g1.keys.sort == %w[LastModifiedByKey VersionKey] && L::Moc::LOAI.keys.all? { |k| moc.cung?(k, m) }
  oid = m.object_id; r = m.close(true); m2 = Sketchup.active_model; ev = lay[]; ok 'S6-05 close(true): trả nil, đúng một sự kiện "tạo mới" tới trước khi lệnh trả về, model mới trống, đường dẫn rỗng, chưa sửa', r.nil? && ev == [['new', '']] && m2.path == '' && !m2.modified? && m2.entities.to_a.empty?, ev.inspect
  ok 'S6-06 Đối tượng Model không đổi khi thay model (object_id, equal?), cả ba mốc cũ đều hết khớp', m2.object_id == oid && m2.equal?(m) && L::Moc::LOAI.keys.none? { |k| moc.cung?(k, m2) }
  x = begin; File.delete(p['a.skp']); true; rescue SystemCallError; false; end; ok 'S6-07 Tệp được nhả ngay khi close trả về: xóa được liền', x
  r = Sketchup.open_file(p['b.skp'], with_status: true); ev = lay[]; ok 'S6-08 open_file: trả 0, đúng một sự kiện "mở file", đường dẫn dấu \\, chưa sửa, không sinh .skb', r == 0 && ev == [['open', nguoc[p['b.skp']]]] && !Sketchup.active_model.modified? && !File.exist?(p['b.skb']), ev.inspect
  x = begin; File.delete(p['b.skp']); true; rescue SystemCallError => e2; e2.class; end; ok 'S6-09 Tệp của model đang mở: không xóa được (Errno::EACCES)', x == Errno::EACCES, x.inspect; $xoa_mo.clear # chính bài này cố ý thử xóa
  Sketchup.remove_observer(qs); Sketchup.active_model.close(true); ok 'S6-10 Kernel#puts dùng được trong khi $stdout.puts thì không', begin; $con_ghi = []; puts 'thử'; r = $con_ghi.join; $con_ghi = nil; r == "thử\n"; end
  ok 'S6-11 Phiên bản SketchUp và Ruby của bộ giả lập đúng bản đã đo', Sketchup.version == '22.0.316' && RUBY_VERSION == '2.7.2', Sketchup.version
end
ok 'CUỐI-7 Không lần nào thử xóa file của model đang mở', $xoa_mo.empty?, $xoa_mo.first(3).inspect
puts "TỔNG: #{$tong}"
