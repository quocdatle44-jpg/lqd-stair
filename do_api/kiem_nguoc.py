# Kiểm ngược do_api.rb: gỡ từng lớp bảo vệ trong bản chép, chạy bài thử, phải có bài HỎNG. Dừng ở bài hỏng đầu tiên cho nhanh
# Chạy trong thư mục do_api: python3 kiem_nguoc.py <lệnh ruby 2.7> <thư mục tạm, SẼ GHI VÀO> [lọc theo tên]
import sys,re
RB,TMP=sys.argv[1:3]
import subprocess,os
s=open('do_api.rb',encoding='utf8').read()
MA='phien_ban ma_mo_file file_base extension base_dang_chay khong_thu_muc khong_ghi_duoc trung_thu_muc khong_model khong_trong khong_doc'.split()
DOI_LOI='    rescue StandardError\n      raise KeyError, CAU_MA_HINH, cause: nil\n'
HINH='"hình_#{@ma_hinh[h] ||= @ma_hinh.size + 1}"'
# Mặt và cạnh nằm chung một danh sách trong chữ ký, nên muốn bỏ che đúng một loại thì phải hỏi model
CO='(m.entities.to_a + m.definitions.flat_map { |d| d.entities.to_a }).any? { |e| e.is_a?(Sketchup::LOAI) && e.attribute_dictionaries }'
B=[
# Bắt đầu
('Bỏ kiểm phiên bản',"unless Sketchup.version.to_i == 22","if false"),
('Bỏ kiểm SHA file BASE',"unless sai.empty?","if false"),
('Bỏ kiểm extension',"unless la.empty?\n      SHA","if false\n      SHA"),
('Bỏ kiểm model trống lúc đầu',"      m = Sketchup.active_model\n      kiem_trong!(m)\n","      m = Sketchup.active_model\n"),
('Bỏ hỏi xác nhận',"unless xac_nhan(m, dau)","if false"),
('Bỏ kiểm lại sau khi hỏi',"      LqdBase::ModelDau.doi_khop!(dau, 'đã đổi trong lúc hỏi xác nhận')\n",""),
# API-01
('API-01 Quay lại nhận mọi mã truthy',"unless @tra_ve.is_a?(Integer) && ma_thanh_cong.include?(@tra_ve)","unless @tra_ve"),
('API-01 Không kiểm hằng số trước khi chạy',"unless ma_thanh_cong.size == HANG_SO_MA.size","if false"),
('API-01 Không kiểm kiểu số nguyên của mã',"unless @tra_ve.is_a?(Integer) && ma","unless ma"),
('API-01 Không ghi mã gốc khi lỗi',"'tra_ve' => gon(@tra_ve), 'loi'","'tra_ve' => nil, 'loi'"),
# API-02
('API-02 Không đọc được SHA256 vẫn nhận file',"raise Dung, \"Không đọc được cỡ hoặc SHA256 của #{ten}: #{chu_loi(e)}\" if lan >= 5","return { 'co' => 1, 'sha256' => '' } if lan >= 5"),
('API-02 Không thử lại khi file bị khóa thoáng qua',"if lan >= 5","if lan >= 1"),
('API-02 Không kiểm file giữa hai bước',"      @ds_file.each_key { |t| kiem_file!(t) }\n",""),
('API-02 Không kiểm file trước khi mở',"      khong_doi!(chup, 'ngay trước khi mở file')\n      kiem_file!(ten)\n","      khong_doi!(chup, 'ngay trước khi mở file')\n"),
('API-02 Không kiểm file nguồn trước khi chép',"      kiem_file!(tu)\n",""),
('API-02 Không so bản chép với nguồn',"unless @ds_file[den] == @ds_file[tu]","if false"),
('API-02 Chỉ so cỡ',"unless nay == goc","unless nay['co'] == goc['co']"),
('API-02 Không để ý file bị mất',"      raise Dung, \"Mất file #{ten}\" unless File.file?(duong(ten))\n      nay","      return unless File.file?(duong(ten))\n      nay"),
# API-03
('API-03 Không kiểm thay đổi giữa hai bước',"      khong_doi!(nay, 'giữa hai bước')\n",""),
('API-03 Không kiểm model ngay trước khi đóng',"      khong_doi!(chup, 'ngay trước khi đóng')\n",""),
('API-03 Không kiểm model ngay trước khi mở',"      khong_doi!(chup, 'ngay trước khi mở file')\n",""),
('API-03 Không kiểm danh sách dự kiến của bước',"      raise Dung, \"Bước #{loai} làm đổi thứ không dự kiến: #{l.join(', ')}\" unless l.empty?\n",""),
('API-03 Giữa hai bước lại bỏ qua camera',"    'xem' => { tt: [],","    'xem' => { tt: %w[camera],"),
('API-03 Giữa hai bước lại bỏ qua modified',"    'xem' => { tt: [],","    'xem' => { tt: %w[modified],"),
('API-03 Giữa hai bước bỏ qua từ điển',"    'xem' => { tt: [], td: []","    'xem' => { tt: [], td: %w[GSU_ContributorsInfo GeoReference temp]"),
('API-03 save được đổi đơn vị',"tt: %w[duong_dan modified], td","tt: %w[duong_dan modified don_vi], td"),
('API-03 Bỏ so hình giữa hai bước',"      l << 'hình' unless d['chu_ky_doi'].empty?\n",""),
('API-03 Bỏ so vật liệu',"      l << 'vật liệu' unless d['vat_lieu_doi'].empty?\n",""),
('API-03 Bỏ so đối tượng và mốc',"      unless phep[:danh_tinh]\n","      if false\n"),
('API-03 Bỏ kiểm từ điển lạ',"      raise Dung, \"Có dữ liệu lạ trong model: #{c[:la].join('; ')}\" unless c[:la].empty?\n",""),
('API-03 Bỏ kiểm mục không đọc được',"      raise Dung, \"Có mục không đọc được: #{kd.join('; ')}\" unless kd.empty?\n",""),
('API-03 Bước vẽ không đòi đúng một group',"unless loai == 've' ? them_dung_mot_group?(@cuoi, sau) : d['chu_ky_doi'].empty?","unless loai == 've' || d['chu_ky_doi'].empty?"),
('API-03 Không kiểm giá trị modified? sau bước',"if %w[save mo].include?(loai) && sua != false || loai == 've' && sua != true","if false"),
# API-04
('API-04 Không chờ model mới',"        unless cho.empty?\n","        if false\n"),
('API-04 Chờ mãi không dừng',"if @lan_cho >= CHO_TOI_DA","if @lan_cho >= 300"),
('API-04 Bỏ kiểm model mới trống khi chờ và khi yên',"      ly_do(c[:model])\n    end\n\n    # Khi","      []\n    end\n\n    # Khi","      return kiem_model_moi!(sau) if loai == 'dong'\n","      return if loai == 'dong'\n","      if tu_trong\n        kiem_trong!(m)\n","      if tu_trong\n"),
('API-04 Coi nil của close là lỗi',"      @tra_ve = m.close(true)\n","      @tra_ve = m.close(true)\n      raise Dung, 'close trả về nil' if @tra_ve.nil?\n"),
# API-05
('API-05 Không kiểm quyền ghi',"unless File.writable?(NOI_GHI)","if false"),
('API-05 Dùng lại thư mục cũ',"      raise Dung.new(\"Đã có thư mục #{@dich}, không dùng lại\", :trung_thu_muc) if File.exist?(@dich)\n","","      Dir.mkdir(@dich)\n","      FileUtils.mkdir_p(@dich)\n"),
('API-05 Báo cáo thiếu tình trạng file',"'hien_tai' => thu { kiem_file!(t); 'khớp' }","'hien_tai' => 'khớp'"),
('API-05 Bỏ câu giới hạn ở hộp cảnh báo',"            \"#{GIOI_HAN}\\n\" \\\n",""),
# API-06, API-07
('API-06 Lại cắt ở 200 khác biệt',"      return kq if a == b\n","      return kq if a == b || kq.size >= 200\n"),
('API-07 Lại chỉ đòi một hằng số',"unless ma_thanh_cong.size == HANG_SO_MA.size","unless ma_thanh_cong.any?"),
('API-07 Chấp nhận hai mã trùng nhau',".grep(Integer).uniq",".grep(Integer)"),
('API-07 Không lọc kiểu số nguyên của hằng số',".grep(Integer).uniq",".compact.uniq"),
('API-07 Chỉ kiểm hằng số sau khi đã hỏi và tạo thư mục',"unless ma_thanh_cong.size == HANG_SO_MA.size","if false","      mo_thu_muc\n      @dang_chay","      mo_thu_muc\n      raise Dung, 'Cần đủ hai mã' unless ma_thanh_cong.size == 2\n      @dang_chay"),
('API-07 Chỉ lọc kiểu của MORE_RECENT',".grep(Integer).uniq",".each_with_index.select { |v, i| i.zero? ? !v.nil? : v.is_a?(Integer) }.map(&:first).uniq"),
('Không ghi encoding_default_internal',"'encoding_default_internal' => Encoding.default_internal&.name, ",""),
('Ghi sai encoding_default_external',"Encoding.default_external.name","Encoding::UTF_8.name"),
('Script tự đổi encoding của Ruby',"      @buoc = 'bat_dau'\n","      @buoc = 'bat_dau'\n      Encoding.default_internal = nil\n"),
('Ghi báo cáo phụ thuộc bảng mã mặc định',"File.open(p, 'wbx')","File.open(p, File::WRONLY | File::CREAT | File::EXCL | File::BINARY)"),
('Ghi đè báo cáo đã có',"File.open(p, 'wbx')","File.open(p, 'wb')"),
# API-08, API-09 (019)
('API-08 Đưa nguyên văn ngoại lệ ra hộp thoại',"#{e.class}: #{ly_do_truoc(e)}","#{e.message}"),
('API-08 Chỉ che khi có tên từ điển hoặc khóa',"#{e.class}: #{ly_do_truoc(e)}","#{e.class}: #{che_chu(e.message)}"),
('API-08 Ngoại lệ của script vẫn nêu nguyên văn',"      ma = e.ma if e.is_a?(Dung)\n","      return e.message if e.is_a?(Dung)\n      ma = nil\n"),
('API-08 Ngoại lệ không rõ mã thì nêu nguyên văn',"LY_DO_TRUOC.fetch(ma, LY_DO_KHAC)","LY_DO_TRUOC.fetch(ma) { e.message }"),
('API-08 Nêu độ dài của nội dung bị ẩn',"LY_DO_TRUOC.fetch(ma, LY_DO_KHAC)","LY_DO_TRUOC.fetch(ma) { \"#{LY_DO_KHAC} dài #{e.message.size}\" }"),
('API-09 Đưa nguyên văn lỗi gỡ observer ra Console',"(#{x.class}); chi tiết đã được ẩn.","#{x.message}"),
('API-09 Chỉ che lỗi gỡ observer khi có tên từ điển',"(#{x.class}); chi tiết đã được ẩn.","#{che_chu(x.message)}"),
('API-09 Không bắt lỗi gỡ observer',"      rescue StandardError => x\n        puts \"Không gỡ","      rescue NoMemoryError => x\n        puts \"Không gỡ"),
# API-10 (021)
('API-10 Không ẩn trong chu_loi',"#{e.class}: #{che_chu(e.message.to_s.dup.force_encoding('UTF-8').scrub('?'), CAU_LOI_GSU)}","#{e.class}: #{e.message.to_s.dup.force_encoding('UTF-8').scrub('?')}"),
('API-10 Cắt tới dấu chấm phẩy thay vì ẩn toàn bộ',"scrub('?'), CAU_LOI_GSU)}","scrub('?').sub(/(GSU_ContributorsInfo|LastModifiedByKey).*?(?=;|\\)|\\n|\\z)/, '(ẩn)'), CAU_LOI_GSU)}"),
('API-10 Nêu độ dài của nội dung đã ẩn',"scrub('?'), CAU_LOI_GSU)}","scrub('?'), \"#{CAU_LOI_GSU} dài #{e.message.size}\")}"),
('API-10 Nêu SHA256 của nội dung đã ẩn',"scrub('?'), CAU_LOI_GSU)}","scrub('?'), \"#{CAU_LOI_GSU} #{Digest::SHA256.hexdigest(e.message)[0, 12]}\")}"),
('API-10 Mất loại ngoại lệ khi ẩn',"\"#{e.class}: #{che_chu(e.m","\"#{e.class unless che_chu(e.message, nil).nil?}: #{che_chu(e.m"),
('API-10 Ẩn cả lỗi bình thường',"#{che_chu(e.message.to_s.dup.force_encoding('UTF-8').scrub('?'), CAU_LOI_GSU)}","#{CAU_LOI_GSU}"),
('API-10 Chỉ ẩn ở hộp kết thúc',"scrub('?'), CAU_LOI_GSU)}","scrub('?'), e.message.to_s)}","DỪNG ở bước #{@buoc}, xong #{@xong.size}/#{viec.size}.\\n#{loi}\\n","DỪNG ở bước #{@buoc}, xong #{@xong.size}/#{viec.size}.\\n#{che_chu(loi, CAU_LOI_GSU)}\\n"),
('API-10 Hàm thu không đi qua chu_loi',"\"LỖI #{chu_loi(e)}\"","\"LỖI #{e.class}: #{e.message}\""),
('API-10 Lỗi khi ghi phần kết không đi qua chu_loi',"Không ghi được phần kết: #{chu_loi(x)}","Không ghi được phần kết: #{x.class}: #{x.message}"),
('API-10 Lỗi đọc trạng thái model ghi nguyên văn',"v.merge(kd => che_chu(v[kd], CAU_LOI_GSU))","v"),
('API-10 Giá trị trả về dạng chuỗi ghi nguyên văn',"      return che_chu(v.inspect, CAU_LOI_GSU) if v.is_a?(String)\n","      return v.inspect if v.is_a?(String)\n"),
# API-11 (021)
('API-11 Nhật ký giữ nguyên tên khóa thừa',"h.map { |k, v| [nhan_khoa(t, k), [","h.map { |k, v| [k, ["),
('API-11 sai_gsu nêu tên khóa thừa',"thừa #{(nd.keys - KHUON_GSU.keys).size} khóa","thừa khóa #{(nd.keys - KHUON_GSU.keys).join(', ')}"),
('API-11 kieu_gsu nêu tên khóa thừa',"\"#{nhan_khoa(GSU, k)}: ","\"#{k}: "),
('API-11 Mọi khóa thừa chung một nhãn, không thấy đổi tên',"khóa_thừa_#{@ma_khoa[k] ||= @ma_khoa.size + 1}","khóa_thừa_1"),
('API-11 Bỏ hẳn khóa thừa khỏi nhật ký',"h.map { |k, v| [nhan_khoa(t, k), [v.class.name, che(t, k, v)]] }","h.select { |k, _| t != GSU || KHUON_GSU.key?(k) }.map { |k, v| [k, [v.class.name, che(t, k, v)]] }"),
('API-11 Nhãn là SHA256 của tên khóa',"khóa_thừa_#{@ma_khoa[k] ||= @ma_khoa.size + 1}","khóa_thừa_#{Digest::SHA256.hexdigest(k)[0, 12]}"),
('API-11 Hai khóa chuẩn cũng bị thay nhãn',"return k unless t == GSU && !KHUON_GSU.key?(k)","return k unless t == GSU"),
('API-11 Từ điển nằm ở group ghi nguyên văn',"nhan_hinh(che_ck(LqdBase::ChuKy.doc(m)","nhan_hinh((LqdBase::ChuKy.doc(m)"),
('API-11 Nhật ký không nói có từ điển con',"      l << 'có từ điển con' unless (d.g(t, :attribute_dictionaries) || []).to_a.empty?\n",""),
# API-12 (021)
*[(f'API-12 {a} gắn nhầm mã {b}',f", :{a})",f", :{b})") for a,b in zip(MA,MA[1:]+MA[:1])],
('API-12 LoiSoHuu gắn nhầm mã',"ma = :da_doi if","ma = :khong_doc if"),
('API-12 Bỏ ánh xạ LoiSoHuu',"      ma = :da_doi if","      ma = ma if"),
('API-12 Hai câu trong bảng đổi chỗ cho nhau',"khong_thu_muc: '","tam_doi: '","khong_ghi_duoc: '","khong_thu_muc: '","tam_doi: '","khong_ghi_duoc: '"),
('API-12 Sửa chữ một câu trong bảng',"base_dang_chay: 'Công cụ BASE đang chạy.'","base_dang_chay: 'BASE đang chạy.'"),
('API-12 Mã lạ dùng câu của mã khác',"LY_DO_TRUOC.fetch(ma, LY_DO_KHAC)","LY_DO_TRUOC.fetch(ma, LY_DO_TRUOC[:khong_doc])"),
# API-13 (023)
('API-13 Bỏ bước chuẩn hóa mã hinh',"nhan_hinh(che_ck(","(che_ck("),
('API-13 Che nội dung nhưng giữ khóa SHA256 cũ',HINH,"ma"),
('API-13 Chỉ đổi khóa hinh, không đổi tham chiếu trong node',"'doi_tuong' => ck['doi_tuong'].map(&doi))","'doi_tuong' => ck['doi_tuong'])"),
('API-13 Chỉ đổi tham chiếu, không đổi khóa hinh',"[nhan.fetch(ma), h]","[ma, h]"),
('API-13 Không đổi tham chiếu của group con',", 'con' => n['con'].map(&doi))",")"),
('API-13 Bỏ che thuộc tính Face',"nhan_hinh(che_ck(","nhan_hinh((%s ? ->(x) { x } : method(:che_ck)).call("%CO.replace('LOAI','Face')),
('API-13 Bỏ che thuộc tính Edge',"nhan_hinh(che_ck(","nhan_hinh((%s ? ->(x) { x } : method(:che_ck)).call("%CO.replace('LOAI','Edge')),
('API-13 Bỏ phát hiện đổi khóa và giá trị thừa sau khi chuẩn hóa',"v.map { |a, b| [nhan_khoa(k, a), che(k, a, b)] }.to_h : k ==","v.map { |a, b| KHUON_GSU.key?(a) ? [a, che(k, a, b)] : ['khóa_thừa_1', '(đã che, giá trị thứ 1)'] }.to_h : k =="),
('API-13 Bỏ phát hiện đổi LastModifiedByKey sau khi chuẩn hóa',"v.map { |a, b| [nhan_khoa(k, a), che(k, a, b)] }.to_h : k ==","v.map { |a, b| [nhan_khoa(k, a), a == NGUOI_SUA ? '(đã che, rỗng)' : che(k, a, b)] }.to_h : k =="),
('API-13 Mọi hình chung một nhãn',HINH,'"hình_1"'),
('API-13 Nhãn mới vẫn mang mã SHA256 cũ',HINH,'"hình_#{ma}"'),
('API-13 Node trỏ tới mã lạ thì bỏ qua',"nhan.fetch(n['hinh'])","nhan[n['hinh']]"),
('API-13 Trạng thái giữ mã SHA256 của definition',"[ten, mo_ta, so.(ma)]","[ten, mo_ta, ma]"),
('API-13 Trạng thái giữ mã SHA256 của cả model',"k == 'noi_dung' && v.is_a?(String) ? so.(v) : v","v"),
('API-13 Mã trong trạng thái chung một nhãn',"nội_dung_#{(@ma_nd ||= {})[ma] ||= @ma_nd.size + 1}","nội_dung_1"),
('API-13 LastModifiedByKey trong từ điển khác không được che',"k == NGUOI_SUA ? che(nil, k, v) : che_ck(v)","che_ck(v)"),
# API-14 (025)
('API-14 Bỏ bước chuyển KeyError thành lỗi an toàn',DOI_LOI,""),
('API-14 Cho KeyError.message đi qua chu_loi',DOI_LOI,"    rescue StandardError => e\n      raise KeyError, e.message, cause: nil\n"),
('API-14 Ghi KeyError.key ra nhật ký',DOI_LOI,"    rescue KeyError => e\n      ghi('ma_hinh', e.key) if @dir\n      raise KeyError, CAU_MA_HINH, cause: nil\n    rescue StandardError\n      raise KeyError, CAU_MA_HINH, cause: nil\n"),
('API-14 Ghi KeyError.inspect ra báo cáo',DOI_LOI,"    rescue StandardError => e\n      @loi_hinh = e.inspect\n      raise KeyError, CAU_MA_HINH, cause: nil\n","'ket_qua' => loi ? 'DUNG' : 'XONG', ","'ket_qua' => loi ? 'DUNG' : 'XONG', 'loi_hinh' => @loi_hinh, "),
('API-14 In lỗi gốc ra Console',DOI_LOI,"    rescue StandardError => e\n      puts e.message\n      raise KeyError, CAU_MA_HINH, cause: nil\n"),
('API-14 Giữ lỗi gốc ở cause',"raise KeyError, CAU_MA_HINH, cause: nil","raise KeyError, CAU_MA_HINH"),
('API-14 Bắt lỗi nhưng bỏ qua node không hợp lệ',"'doi_tuong' => ck['doi_tuong'].map(&doi))","'doi_tuong' => ck['doi_tuong'].map { |n| doi.(n) rescue nil }.compact)"),
('API-14 Gán nhãn mặc định cho node không có mã',"nhan.fetch(n['hinh'])","nhan.fetch(n['hinh'], 'hình_0')"),
('API-14 Chỉ che ở hộp thoại, không che nhật ký',DOI_LOI,"","      UI.messagebox(t)\n","      UI.messagebox(t.gsub(/\\h{20}/, CAU_MA_HINH))\n","        moi(\"#{@dir}/bao_cao.json\", JSON.pretty_generate(bc))","        moi(\"#{@dir}/bao_cao.json\", JSON.pretty_generate(bc).gsub(/(?<!\\h)\\h{20}(?!\\h)/, CAU_MA_HINH))"),
('API-14 Chỉ che ở nhật ký, không che báo cáo',DOI_LOI,"","      UI.messagebox(t)\n","      UI.messagebox(t.gsub(/\\h{20}/, CAU_MA_HINH))\n","'loai' => loai, 'du_lieu' => data)\n","'loai' => loai, 'du_lieu' => data).gsub(/(?<!\\h)\\h{20}(?!\\h)/, CAU_MA_HINH)\n"),
('API-14 nhan_hinh đúng nhưng chu_ky bỏ qua lỗi của nó',"'thuoc_tinh_model' }))\n","'thuoc_tinh_model' }))\n    rescue KeyError\n      che_ck(LqdBase::ChuKy.doc(m).reject { |k, _| k == 'thuoc_tinh_model' })\n"),
('API-14 chup coi chữ ký lỗi là chữ ký rỗng',"ck: thu { chu_ky(m) }","ck: (chu_ky(m) rescue {})"),
('API-14 doc_duoc! không xét chữ ký lỗi',"[c[:td], c[:ck], c[:vl]","[c[:td], c[:vl]"),
('API-14 Không kiểm chữ ký lúc save_copy',"if @luc_sao[ten][:ck].is_a?(String)","if false"),
# Chung
('Không kiểm quyền trước khi đóng',"      raise Dung, 'Model đang mở không phải file tạm của script, không đóng' unless cua_script?(m)\n","","      raise Dung, 'Đang mở một file không phải của script' if c[:ngoai]\n","      return if c[:ngoai]\n"),
('Bỏ kiểm giá trị trả về của save',"unless @tra_ve == true\n      nhan_file!(ten)\n    end\n\n    def sao","unless true\n      nhan_file!(ten)\n    end\n\n    def sao"),
('Ghi nội dung bản vẽ của người dùng',"      return { model: m, ngoai: true } if file_ngoai?(m.path.to_s)\n","","      raise Dung, 'Đang mở một file không phải của script' if c[:ngoai]\n",""),
('Bỏ che LastModifiedByKey',"unless k == NGUOI_SUA || (t == GSU && !(k == 'VersionKey' && v.is_a?(Integer)))\n","if true\n"),
# GSU_ContributorsInfo (015, mục 2)
('GSU Quay lại khuôn của BASE, tên rỗng bị từ chối',"d.can(t, :name) == GSU ? sai_gsu(d, t) : che_chu","false ? nil : che_chu"),
('GSU Không kiểm khuôn gì cả',"d.can(t, :name) == GSU ? sai_gsu(d, t) : che_chu","d.can(t, :name) == GSU ? nil : che_chu"),
('GSU Khuôn riêng áp dụng cho mọi từ điển',"d.can(t, :name) == GSU ? sai_gsu(d, t) : che_chu","d.can(t, :name) != 'temp' && d.can(t, :name) != 'GeoReference' && d.can(t, :name) != GSU ? nil : d.can(t, :name) == GSU ? sai_gsu(d, t) : che_chu"),
('GSU Không kiểm kiểu của LastModifiedByKey',"NGUOI_SUA => ->(v) { v.is_a?(String) }","NGUOI_SUA => ->(_) { true }"),
('GSU Lại đòi LastModifiedByKey không rỗng',"NGUOI_SUA => ->(v) { v.is_a?(String) }","NGUOI_SUA => ->(v) { v.is_a?(String) && !v.empty? }"),
('GSU Nhận mọi VersionKey số nguyên',"v.is_a?(Integer) && v == 1000","v.is_a?(Integer)"),
('GSU Không kiểm kiểu của VersionKey',"v.is_a?(Integer) && v == 1000","v == 1000"),
('GSU Bỏ qua khóa thừa',"unless (nd.keys - KHUON_GSU.keys).empty?","if false"),
('GSU Bỏ qua khóa thiếu',"unless (KHUON_GSU.keys - nd.keys).empty?","if false"),
('GSU Bỏ qua từ điển con',"      sai << 'có từ điển con' unless (d.g(t, :attribute_dictionaries) || []).to_a.empty?\n",""),
('GSU Lộ giá trị trong thông báo sai khuôn',"\"#{k} có kiểu #{nd[k].class}\"","\"#{k} có kiểu #{nd[k].class} #{nd[k].inspect}\""),
('GSU Không che câu báo của BASE', '(s.include?(GSU) || s.include?(NGUOI_SUA))', 'false'),
('Che Quay lại biểu thức cắt chuỗi của bản 9b8e737', '? cau : s', '? s.gsub(/#{NGUOI_SUA} = .*?(?=; |\\)\\z|\\n|\\z)/m, "#{NGUOI_SUA} = (đã che)") : s'),
('Che Chỉ nhận ra tên từ điển, không nhận ra tên khóa', '(s.include?(GSU) || s.include?(NGUOI_SUA))', 's.include?(GSU)'),
('Che Bỏ luôn dòng bị che, mất việc dừng', 'ly_do(m).map { |x| (y = che_chu(x)).equal?(x) ? x : "#{y} (#{kieu_gsu(m)})" }', 'ly_do(m).select { |x| che_chu(x).equal?(x) }'),
('Che Kèm giá trị vào phần kiểu', '#{v.class}#{\' rỗng\' if v == \'\'}"', '#{v.class} #{v}"'),
('Che Hộp báo model trống dùng thẳng câu của BASE', '      l = ly_do(m)\n', '      l = LqdBase::ModelDau.ly_do(m)\n'),
('Che Nhật ký dùng thẳng câu của BASE', "'xet_model_trong' => ly_do(m) }", "'xet_model_trong' => LqdBase::ModelDau.ly_do(m) }"),
('Che Chờ model mới dùng thẳng câu của BASE', '      ly_do(c[:model])\n    end', '      LqdBase::ModelDau.ly_do(c[:model])\n    end'),
('Che Không che khóa thừa và VersionKey sai kiểu', "|| (t == GSU && !(k == 'VersionKey' && v.is_a?(Integer)))", ''),
('Che Nêu giá trị VersionKey sai kiểu', 'sai << (k != NGUOI_SUA && nd[k].is_a?(Integer) ?', 'sai << (k != NGUOI_SUA ?'),
('GSU Ghi SHA256 của giá trị',"giá trị thứ #{@ma_che[v] ||= @ma_che.size + 1})","giá trị thứ #{Digest::SHA256.hexdigest(v.to_s)[0, 12]})"),
('GSU Được đổi giữa hai bước',"'xem' => { tt: [], td: [],","'xem' => { tt: [], td: [GSU],"),
('GSU Được đổi ở bước vẽ',"tt: %w[modified definition], td: []","tt: %w[modified definition], td: [GSU]"),
('GSU Được đổi ở bước chép',"'chep' => { tt: [], td: []","'chep' => { tt: [], td: [GSU]"),
('GSU Được đổi sau khi open_file trả về',"'mo' => { tt: %w[camera], td: []","'mo' => { tt: %w[camera], td: [GSU]"),
('GSU Không được đổi ở save_copy',"'save_copy' => { tt: %w[modified], td: [GSU]","'save_copy' => { tt: %w[modified], td: []"),
('GSU Không được đổi ở save',"td: [GSU], danh_tinh: true","td: [], danh_tinh: true"),
('GSU Bỏ so từ điển của model mới với lúc đầu',"      raise Dung, \"Bước dong: model mới có từ điển khác","      _ = \"Bước dong: model mới có từ điển khác"),
('GSU Bước mở file luôn báo giống nhau',"'giong_nhau' => g[:td][GSU] == c[:td][GSU]","'giong_nhau' => true"),
('Lỗi không phải UTF-8 làm hỏng nhật ký',".dup.force_encoding('UTF-8').scrub('?')",""),
('Lỗi vẫn làm bước sau',"      raise loi if loi\n",""),
('Bỏ chặn timer gọi lại',"next if da || !@dang_chay","next if !@dang_chay"),
('Không ghi trước khi làm',"      ghi('bat_dau', nil)","      nil"),
('Không gỡ quan sát',"Sketchup.remove_observer(@quan_sat) if @quan_sat","nil"),
]
if len(sys.argv)>3: B=[x for x in B if any(c in x[0] for c in sys.argv[3:])]
# Mỗi lớp có bản bài thử riêng: nhóm đã bắt được nó lần trước (hoặc nhóm viết cho nó) chạy đầu tiên, nhóm 4 rất lâu nên
# xuống cuối. Chỉ đổi thứ tự, vẫn đủ mọi bài.
os.makedirs(TMP,exist_ok=True)
P=re.split(r'(?m)^(?=# ---- \d+\. )',open('kiem_thu.rb',encoding='utf8').read()); cuoi=P[-1].rindex('puts "TỔNG'); tong=P[-1][cuoi:]; P[-1]=P[-1][:cuoi]
so=lambda p: int(re.match(r'# ---- (\d+)',p)[1])
truoc={l.split(' | ')[1]: int(l.split(' | ')[2].split()[0]) for l in open('ket_qua_kiem_thu/kiem_nguoc.txt',encoding='utf8') if l.startswith('BẮT ĐƯỢC')}
def xep(t):
    n=next((v for k,v in {'API-10':12,'API-11':13,'API-12':14,'API-13':15,'API-14':16}.items() if t.startswith(k)),truoc.get(t,1))
    q=sorted(P[2:],key=lambda p:(so(p)!=n,so(p)==4,so(p))); return ''.join(P[:2]+q)+tong
assert so(P[1])==0
from concurrent.futures import ThreadPoolExecutor
def chay(x):
    k,(t,*doi)=x; d=f'{TMP}/ban{k}'; os.makedirs(d,exist_ok=True); f=f'{d}/do_api.rb'; m=s
    for a,b in zip(doi[::2],doi[1::2]): # mỗi lớp là một hay nhiều cặp (cũ, mới)
        assert m.count(a)==1,(t,m.count(a),a); m=m.replace(a,b)
    open(f,'w',encoding='utf8').write(m); THU=f'{d}/kiem_thu.rb'; open(THU,'w',encoding='utf8').write(xep(t))
    try: r=subprocess.run([RB,THU,'../LQD_BASE_1.3.1',f'{TMP}/chay{k}',f],capture_output=True,text=True,timeout=900,env={**os.environ,'DUNG_SOM':'1'}); o,e=r.stdout,r.stderr
    except subprocess.TimeoutExpired as q: o,e=(q.stdout or b'').decode('utf8','replace'),'quá 900 giây'
    h=[l for l in o.split('\n') if l.startswith('HỎNG')]
    return bool(h),f"{'BẮT ĐƯỢC' if h else 'KHÔNG BẮT' if 'TỔNG' in o else 'DỪNG GIỮA CHỪNG'} | {t} | {h[0][5:].split(' | ')[0] if h else e[:200]}"
with ThreadPoolExecutor(2) as ex:
    n=0
    for h,l in ex.map(chay,enumerate(B)): n+=h; print(l,flush=True)
print(n,'/',len(B))
