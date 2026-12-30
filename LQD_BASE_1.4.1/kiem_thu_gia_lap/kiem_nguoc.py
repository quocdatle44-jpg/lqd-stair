# Kiểm ngược: gỡ từng lớp bảo vệ trong một bản chép, chạy nhóm bài liên quan, phải có bài HỎNG.
# Bài SẬP (cả nhóm dừng vì lỗi mã) KHÔNG được tính là bắt được.
# python3 kiem_nguoc.py <lệnh ruby> <plugin 1.30.1 đã giải nén> <thư mục tạm, SẼ GHI VÀO> [lọc theo tên]
import shutil,subprocess,sys,os
RB,PG,TMP=sys.argv[1:4]
O=os.path.dirname(os.path.abspath(__file__)); G=os.path.dirname(O)
CT='chup_trang_thai.rb';GS='gsu.rb';CU='cua_ra.rb';TE='tep_tam.rb';AP='api_model.rb';BI='bien_plugin.rb';CK='cong_khai.rb';MO='moi_truong.rb'
# ---- Lớp bảo vệ có từ 1.3.1, chạy bằng kiem5.rb
S='vong_doi.rb';D='dieu_phoi.rb';M='thu_moi_truong.rb';T='trang_thai.rb';A='model_dau.rb'
B=[
('Không kiểm model nghỉ ở đầu nhịp',S,"        kiem_nghi!\n        @da_doi_model = false","        @da_doi_model = false",'S1,S5'),
('Bỏ so trạng thái, chỉ so danh tính model nghỉ',S,"      TrangThai.mo_ta(TrangThai.so(@nghi[:tt], TrangThai.doc(Sketchup.active_model, true)))","      []",'S1,S4'),
('Không chặn khi chưa đọc được từ đầu',S,"không an toàn để chạy: #{kd.join('; ')}\" unless kd.empty?\n","không an toàn để chạy: #{kd.join('; ')}\" if false\n",'M7k'),
('Không kiểm quyền sở hữu trước khi đóng',S,"    def dong_tho\n      kiem_so_huu!\n","    def dong_tho\n",'S10,T10'),
('Không kiểm mốc cũ sau khi đóng',S,"bao đảm" ,"",''),
('Dùng == thay equal? cho dấu mốc',S,"o.equal?(LOAI[loai].call(model))","o == LOAI[loai].call(model)",'T3,T10'),
('Bỏ lớp sự kiện khi nhận dạng',S,"cung_path && (@su_kien_la || []).empty?","cung_path",'T5'),
('Không loại mốc không ổn định',S,"      LOAI.keys.select { |k| 3.times.all? { a.cung?(k, model) } }","      LOAI.keys",'T7'),
('Bỏ xác nhận cuối nhịp',S,"        xac_nhan_nghi!\n        kq\n","        @buoc = :nghi\n        kq\n",'E3,S10'),
('Cho chạy nhịp lồng nhau',S,"      raise LoiVongDoi, 'Nhịp lồng nhau: nhịp trước chưa xong' if @trong_nhip\n","",'E3'),
('Bỏ chặn timer gọi lại',D,"          next if da #","          #",'E3'),
('Không kiểm danh tính khi đang dựng',S,"    def kiem_danh_tinh!\n      bao_mat_so_huu(lech_danh_tinh)","    def kiem_danh_tinh!\n      nil",'S10'),
('Bỏ lần kiểm cuối ngay trước khi mở file',S,"        kiem_trong! # kiểm lần cuối, ngay trước khi mở\n","        nil\n",'S10'),
('Lỗi dọn dẹp không được ghi',D,"          sot.each { |x| l.log(\"LỖI DỌN DẸP. #{x}\") }\n          l.kiem","          l.kiem",'E2'),
('Chỉ bắt StandardError trong nhịp',D,"          rescue Exception => e # rubocop:disable Lint/RescueException\n            loi = e","          rescue StandardError => e\n            loi = e",'E1'),
('Lỗi viết báo cáo cuối bị bỏ qua',D,"      ket_phien unless @dang_chay\n      bao_dut(e, dir, sot, nil, false)","      nil",'E2'),
('Xóa cả file của model còn mở','tep_tam.rb',"      return 'đang được mở' if mo.include?(c)\n","",'S10,E2'),
('Để ngỏ cửa sổ nhận sự kiện sau khi đóng model',S,"      @cua_so_cuoi = @cua_so || []\n      dong_cua_so_su_kien\n","      @cua_so_cuoi = @cua_so || []\n",'T5,C'),
('Dùng lại kết quả đo của lần chạy khác',M," && @moi_truong_pid == Process.pid"," && true",'D'),
# Model đang mở của người dùng
('Có dữ liệu vẫn đi tiếp tới bước hỏi',A,"      unless x[:co].empty?\n","      if false\n",'M3'),
('Không xét đối tượng ngoài cùng',A,"      'đối tượng' => ->(d, m) { dem(d.g(m, :entities).to_a) },\n","",'M3'),
('Không xét definition',A,"      'component và group' => ->(d, m) { ten(d, 'definition', d.g(m, :definitions).to_a) },\n","",'M4'),
('Không xét vật liệu',A,"      'vật liệu' => ->(d, m) { ten(d, 'vật liệu', d.g(m, :materials).to_a) },\n","",'M7'),
('Không xét scene',A,"      'scene' => ->(d, m) { ten(d, 'scene', d.g(m, :pages).to_a) },\n","",'M7'),
('Không xét thuộc tính',A,"'thuộc tính' => lambda do |d, m|\n","'thuộc tính' => lambda do |d, m|\n        next []\n",'M6'),
('Mục không đọc được coi như trống',A,"          kq[:khong_doc] << ","          nil && kq[:khong_doc] << ",'M7k'),
('Không hỏi người dùng',A,"      unless hoi_xac_nhan(ModelDau.khong_phan_biet(m), dau[:thuoc_tinh]) == true\n","      if false\n",'M9'),
('Bỏ bước gõ chữ, chỉ còn nút OK',A,"      r.is_a?(Array) && r[0].to_s.strip.upcase == ModelDau::CHU\n","      true\n",'M8'),
('Không kiểm lại model sau khi hỏi',A,"      ModelDau.doi_khop!(dau, 'đã đổi trong lúc hỏi xác nhận')\n","",'M9'),
('Phiên bắt đầu không cần quyền',S,"      dung_quyen_model_dau! # người dùng phải đã cho phép dùng đúng model này\n","",'M9'),
('Quyền dùng lại được nhiều lần',A,"      c = @cho_dung\n      @cho_dung = nil\n","      c = @cho_dung\n",'M9'),
('Chuyển quyền mà không kiểm model nghỉ',A,"      kiem_nghi!\n      @cho_dung = ModelDau","      @cho_dung = ModelDau",'M9'),
('Template có dữ liệu vẫn dùng',A,"      l = ModelDau.ly_do(Sketchup.active_model)\n","      l = []\n",'M10'),
('Bỏ cảnh báo hệ phân loại',A,"- Hệ phân loại (classification) đã nạp vào model\\n","",'M11'),
('Bỏ cảnh báo watermark',A,"- Hình watermark trong style\\n","",'M11'),
# Ba từ điển đặt sẵn và cảnh báo GeoReference
('Chấp nhận theo tên, không xem nội dung',A,"      sai = sai_khuon(d, t, khuon)\n","      sai = []\n",'M12B'),
('Chấp nhận cả khi không nằm ở model',A,"unless khuon && noi == 'model'\n","unless khuon\n",'M12B'),
('So tên gần đúng thay vì đúng hẳn',A,"      khuon = KHUON[ten]\n","      khuon = KHUON.find { |k, _| ten.strip.downcase.include?(k.downcase) }&.last\n",'M12B'),
('Bỏ qua khóa thừa',A,"      sai << (gsu ? \"thừa #{thua.size} khóa\" : \"thừa khóa #{thua.join(', ')}\") unless thua.empty?\n","",'M12B'),
('Bỏ qua khóa thiếu',A,"      sai << \"thiếu khóa #{(khuon.keys - nd.keys).join(', ')}\" unless (khuon.keys - nd.keys).empty?\n","",'M12B'),
('Không kiểm georeferenced?',A,"      sai << 'georeferenced? không phải false' if ten == GEO && d.g(m, :georeferenced?) != false\n","",'M12B'),
('Không kiểm UsesGeoReferencing',A,"->(v) { v == false }","->(_) { true }",'M12B'),
('Nhận NaN và Infinity',A,"(v.is_a?(Float) && v.finite?)","v.is_a?(Float)",'M12B'),
('Nhận temp khác 0',A,"v.is_a?(Integer) && v.zero?","v.is_a?(Integer)",'M12B'),
('Bỏ qua từ điển con',A,"      sai << 'có từ điển con' unless (d.g(t, :attribute_dictionaries) || []).to_a.empty?\n","",'M12B'),
('Bỏ cảnh báo GeoReference',A,"            \"#{ModelDau.canh_bao_geo(thuoc_tinh)}\" \\\n","",'M12A'),
('Hiện tọa độ mẫu thay vì tọa độ thật',A,"\"- #{k}: #{nd[k]}\"","\"- #{k}: #{k == 'Latitude' ? 40.018309 : nd[k]}\"",'M12A'),
('Đếm VRayInfo là từ điển đặt sẵn',A,"      'temp' => { 'temp' => ->(v)","      'VRayInfo' => { 'version' => ->(_) { true } },\n      'temp' => { 'temp' => ->(v)",'M12B'),
# Nhóm tùy chọn và thông báo đã đổi / không đọc được
('Mọi nhóm rỗng đều được nhận',T,"ten == 'NamedOptions' ? named_options(p) : tung_cap(p)","named_options(p)",'M13'),
('NamedOptions rỗng vẫn bị từ chối như cũ',T,"ten == 'NamedOptions' ? named_options(p) : tung_cap(p)","tung_cap(p)",'S2'),
('Không so size với số mục đã duyệt',T,'unless n == kq.size',"unless true",'M13'),
('Không kiểm kiểu của size',T,'unless n.is_a?(Integer)\n        raise LoiDoc, "size là #{n} nhưng duyệt được #{kq.size} mục" unless n == kq.size','unless true\n        raise LoiDoc, "size là #{n} nhưng duyệt được #{kq.size} mục" unless n.to_i == kq.size','M13'),
('Lỗi khi duyệt NamedOptions thành danh sách rỗng',T,"        p.each_pair { |k, v| kq << [k.to_s, tho(v)] }\n        n = g(p, :size)","        (p.each_pair { |k, v| kq << [k.to_s, tho(v)] } rescue nil)\n        n = g(p, :size)",'M13'),
('Bỏ NamedOptions rỗng khỏi ảnh chụp',T,"        raise LoiDoc, 'không có nhóm tùy chọn nào' if kq.empty?\n        kq.sort_by(&:first)","        raise LoiDoc, 'không có nhóm tùy chọn nào' if kq.empty?\n        kq.reject { |t, _| t == 'NamedOptions' }.sort_by(&:first)",'M13'),
('RenderingOptions và ShadowInfo rỗng cũng được nhận',T,"      raise LoiDoc, 'danh sách rỗng' if kq.empty?\n","",'M13'),
('Có mục không đọc được vẫn cho đi tiếp',A,"unless x[:doi].empty? && x[:khong_doc].empty?","unless x[:doi].empty?",'M13'),
('Có mục đã đổi vẫn cho đi tiếp',A,"unless x[:doi].empty? && x[:khong_doc].empty?","unless x[:khong_doc].empty?",'M13'),
('Gộp không đọc được vào đã thay đổi',A,"      kq[:khong_doc] = [c[:tt], nay].flat_map { |t| muc_khong_doc(t) }.uniq\n","      kq[:doi] += [c[:tt], nay].flat_map { |t| muc_khong_doc(t) }.uniq\n",'M13'),
('Bỏ so từ điển thuộc tính khi kiểm lại',A,"      kq[:doi] += doi_thuoc_tinh(c[:thuoc_tinh], thuoc_tinh_model(m))\n","",'M12,M13'),
('Nhãn ô gõ quay lại bản dài',A,"ĐÓNG, KHÔNG LƯU model này","để cho phép đóng model này mà không lưu",'M13'),
]

# ---- Lớp bảo vệ mới của 1.4.0. Mỗi dòng: tên, file, đoạn gốc, đoạn thay, nhóm bài trong kiem6.rb
C6=[
('Coi không đọc được là không đổi',T,"      l << \"không đọc được: #{so[:khong_doc].join('; ')}\" unless so[:khong_doc].empty?\n","",'N1'),
('Luôn báo Xong dù còn file tạm',D,"dau = sot.empty? ?","dau = true ?",'N9'),
('Môi trường không đạt vẫn chụp',M,"        next bao(cau_hong.call) unless t.kq['dat']\n","",'N14'),
('N1 Không kiểm save trả về true',S,"      l << \"save trả về #{gon_tra_ve(kq.tra_ve).inspect}, cần true\" unless kq.tra_ve == true\n","",'N1'),
('N1 Không kiểm tệp nháp có thật',S,"      l << 'save không tạo được tệp nháp' unless File.size?(f)\n","",'N1'),
('N1 Không kiểm save chỉ đổi đường dẫn',S,"        l << \"save làm đổi thêm #{doi.size} chỗ: #{doi.map { |d| d['cho'] }.uniq.join('; ')}\" unless doi.empty?\n","",'N1'),
('N1 Không kiểm mốc sau save',S,"      l << 'mốc nhận dạng đổi sau save' unless kq.moc_con.values == [true, true, true]\n","",'N1'),
('N1 Không kiểm sự kiện sau save',S,"      l = loi_su_kien(kq)\n","      l = []\n",'N1'),
('N1 Nhận save_copy trả về khác true',D,"unless kq.tra_ve == true && File.size?(path)","unless File.size?(path)",'N1'),
('N1 Không kiểm file của save_copy',D,"unless kq.tra_ve == true && File.size?(path)","unless kq.tra_ve == true",'N1'),
('N1 Không kiểm sự kiện của save_copy',D,"      raise LoiSoHuu, l.join('; ') unless l.empty?\n","",'N1'),
('N1 Không kiểm close trả về nil',S,"unless kq.tra_ve.nil?\n","if false\n",'N1'),
('N1 Không kiểm sự kiện sau close',S,"      raise LoiSoHuu, \"Sau khi đóng: #{l.join('; ')}\" unless l.empty?\n","",'N1'),
('N1 Không so từ điển với model trống đầu phiên',S,"unless @tu_dien_dau.nil? || ChupTrangThai.tu_dien(m) == @tu_dien_dau","if false",'N1'),
('N1 Nhận mọi giá trị trả về của open_file',S,"unless kq.tra_ve.is_a?(Integer) && ma_mo.include?(kq.tra_ve)","if false",'N1'),
('N1 Không đòi open_file trả về Integer',S,"kq.tra_ve.is_a?(Integer) && ma_mo.include?(kq.tra_ve)","ma_mo.include?(kq.tra_ve)",'N1'),
('N1 Không kiểm mốc cũ sau open_file',S,"      raise LoiSoHuu, \"Đã mở file nhưng mốc của model trước vẫn còn khớp (#{con.join(', ')})\" unless con.empty?\n","",'N1'),
('N1 Không kiểm sự kiện sau open_file',S,"      raise LoiSoHuu, \"Sau khi mở: #{l.join('; ')}\" unless l.empty?\n","",'N1'),
('N1 Đọc lại lần ba khi hai lần đọc khác nhau',CT,"      return b if l.empty?\n","      return b if l.empty?\n      return chup(m) # đọc tiếp cho tới khi khớp\n",'N1'),
('N1 Không ổn định vẫn đóng model',D,"ly = if loi.is_a?(LoiSoHuu) || (loi && LqdBase.loai_dut(loi) == 'L3') then","ly = if false then",'N1'),
('N1 Không so model với B trước thao tác sửa',D,"      unless kb.empty?\n        e = LoiBangChung.new(\"Trước thao tác sửa","      if false\n        e = LoiBangChung.new(\"Trước thao tác sửa",'N1'),
('N1 Không kiểm GSU sau thao tác sửa',D,"      l << 'GSU đổi trong lúc sửa' unless Gsu.giong?(b['gsu']['model'], gsu['model'])\n","",'N1'),
('N1 Không kiểm trục, đơn vị, scene sau thao tác sửa',D,"      KHONG_DUOC_DOI.each { |k| l <<","      [].each { |k| l <<",'N1'),
('N1 Không kiểm thân thang ở ca DOILC',D,"      l << 'thân thang đổi trong khi chỉ được đổi lan can' if","      nil if",'N1'),
('N1 Bỏ phép so trong bộ nhớ S4',D,"        l << \"S4: sai chữ ký trong bộ nhớ (#{dem['khac_biet_bo_nho'].inspect} khác biệt)\" unless dem['khac_biet_bo_nho'] == 0\n","",'N1,N13'),
('N1 Bỏ dữ liệu bổ sung S7',D,"        l << \"S7: dữ liệu bổ sung khác lúc lưu (#{dem['khac_biet_bo_sung'].inspect} chỗ)\" unless dem['khac_biet_bo_sung'] == 0\n","",'N1'),
('N1 Không đòi đủ hai mã thành công',S,"unless ma_mo.size == 2\n","if false\n",'N1'),
('N1 Cho chuyển trạng thái tùy ý',S,"      raise LoiVongDoi, \"Sai trình tự: #{buoc} sang #{moi}\" unless VONG_DOI[buoc].include?(moi)\n","",'N1'),
('N2 Chỉ cần một mốc khớp',S,"return :dung if cung.all? &&","return :dung if cung.any? &&",'N2'),
('N2 Không cần đúng đường dẫn',S,"return :dung if cung.all? && cung_path &&","return :dung if cung.all? &&",'N2'),
('N2 Mốc lẫn lộn vẫn kết luận',S,"      return :khong_ro unless cung.none?\n","      return :khong_ro if cung.all?\n",'N2'),
('N2 Dùng valid? của model',S,"      return :khong_ro unless c && m && c[:phien] == @phien\n","      return :khong_ro unless c && m && c[:phien] == @phien && Sketchup.active_model.valid?\n",'N2'),
('N3 Không xét khác biệt ngoài GSU',CT,"      ly << \"#{ngoai.size} khác biệt ngoài dự kiến","      nil && ly << \"#{ngoai.size} khác biệt ngoài dự kiến",'N3'),
('N3 Coi mọi khác biệt có chữ GSU là được phép',CT,"      d['a'] == KHONG_CO && CHO_GSU.include?(d['cho'])","      d['cho'].include?(Gsu::TEN)",'N3'),
('N3 Bỏ camera, bóng khỏi bản chụp',CT,"BO_MA_BAM = %w[noi_dung definition].freeze","BO_MA_BAM = %w[noi_dung definition camera bong].freeze",'N3'),
('N3 Bỏ qua persistent_id',CT,"'ma_doi_tuong' => ma_doi_tuong(m),","'ma_doi_tuong' => [],",'N3'),
('N3 Bỏ qua từ điển ngoài chữ ký',CT,"        'tu_dien' => tu_dien(m),","        'tu_dien' => {},",'N3'),
('N3 Bỏ qua definition chưa đặt',CT,"'dinh_nghia' => ChuKy.dinh_nghia(m),","'dinh_nghia' => ChuKy.dinh_nghia(m).merge('doi_tuong' => [], 'hinh' => {}, 'vat_lieu' => {}),",'N3'),
('N3 Mục không đọc được vẫn đạt',CT,"      kd = khong_doc(a) + khong_doc(b)\n      ly <<","      kd = []\n      ly <<",'N3'),
('N4 Chỉ xét GSU ở cấp model',GS,"          kq['loi'] << \"có từ điển #{TEN} ở #{noi}, chỉ được phép ở cấp model\"\n","          nil\n",'N4'),
('N4 GSU có sẵn trong A thì tha',GS,"      return 7 if (a['loi'] + b['loi']).any?","      return 7 if (b['loi'] - a['loi']).any?",'N4,N3'),
('N4 Không quét definition',GS,"d.moi_definition.map { |x| ['definition', x] }","[]",'N4'),
('N4 Không quét cạnh, mặt, group, component',GS,"        d.cac_bo.flat_map { |_, es| es.map { |x| [loai(x), x] } }\n","        []\n",'N4'),
('N4 Chỉ tin danh sách definition của model',T,"            co[d] = true\n            ds << d\n            cho << g(d, :entities)\n","            nil\n",'N4'),
('N4 Nhận VersionKey bất kỳ',GS,"v.is_a?(Integer) && v == 1000","v.is_a?(Integer)",'N4'),
('N4 Nhận LastModifiedByKey không phải chuỗi',GS,"NGUOI => ->(v) { v.is_a?(String) }","NGUOI => ->(_) { true }",'N4'),
('N4 Bỏ qua khóa thừa của GSU',GS,"      l << \"#{TEN} thừa #{thua.size} khóa\" unless thua.empty?\n","",'N4'),
('N4 Bỏ qua khóa thiếu của GSU',GS,"      (KHUON.keys - nd.keys).each {","      [].each {",'N4'),
('N4 Bỏ qua từ điển con của GSU',GS,"      l << \"#{TEN} có từ điển con\" if co_con\n","",'N4'),
('N4 Không so GSU khi mở lại',D,"        l << 'S5: GSU khác lúc lưu' unless g['giong'] == true\n","",'N13'),
('N4 Nới khuôn model trống cho GSU rỗng',A,"v.is_a?(String) && !v.empty?","v.is_a?(String)",'N4'),
('N5 Không che giá trị trong khác biệt',CU,"          return che_khac_biet(v) if v.key?('khoa') && khoa_mat?(v['khoa'])\n","",'N5,N4'),
('N5 Không che từ điển GSU',CU,"if k.to_s == GSU then x.is_a?(Hash) ? che_gsu(x) : kieu(x) elsif","if false then nil elsif",'N4,N5'),
('N5 Che kèm độ dài',CU,"else \"(đã che, #{v.class})\"","else \"(đã che, #{v.class}, sha #{Digest::SHA256.hexdigest(v.to_s)[0, 12]})\"",'N5'),
('N5 Không ẩn thông báo lỗi có nhắc GSU, không thay giá trị',CU,"        m =~ /#{GSU}|#{NGUOI}/i ? CAU_AN : chu(m)\n","        m\n",'N5'),
('N5 Ghi chữ ký chưa che',CU,"        c = sach(ck)\n","        c = ck\n",'N5'),
('N5 Che trên chuỗi JSON thay vì trên dữ liệu',CU,"        s = (da_che ? text.dup : chu(text)).force_encoding('BINARY')\n","        s = chu(text).force_encoding('BINARY')\n",'N4'),
('N5 Có đường ghi tắt ra Console',D,"    def bao(text)\n","    def bao(text)\n      puts text\n",'N5'),
('N6 Mã hình tính trên nội dung chưa che',CU,"          m = Digest::SHA256.hexdigest(JSON.generate(h))[0, 20]\n","          m = Digest::SHA256.hexdigest(JSON.generate(ck['hinh'][ma]))[0, 20]\n",'N6'),
('N6 Mã hình là số thứ tự',CU,"          m = Digest::SHA256.hexdigest(JSON.generate(h))[0, 20]\n","          m = \"hinh_#{doi.size + 1}\"\n",'N6'),
('N7 Không ghi và đọc lại bằng chứng L1',D,"        Ghi.doc_json(tt[:file]['loi'])['loi'] == CuaRa.chu(tt[:loi]) && NhatKyApi","        NhatKyApi",'N7'),
('N7 Không kiểm chín điều kiện sau L1',D,"      sai = tt[:co_lap] + (tt[:dieu_kien_l1] || {}).reject { |_, v| v }.keys\n","      sai = []\n",'N7,N9'),
('N7 L2 không dừng lượt',D,"          ket_l2(luot, tt, e)\n          raise\n","          ket_l2(luot, tt, e)\n",'N3'),
('N7 L2 được ghi là đã chụp',D,"tt[:khong_dat] ? 'KHÔNG ĐẠT' :","tt[:khong_dat] ? 'ĐÃ CHỤP' :",'N3'),
('N7 Lỗi không rõ loại vẫn coi là L1',CU,"    l == 'L1' ? 'L3' : l\n","    l\n",'N7'),
('N7 Không chụp lại model nghỉ hai lần',S,"      kiem_hai_lan!(tt, TrangThai.doc(m, true), 'của model nghỉ')\n","",'N7'),
('N8 Cắt danh sách khác biệt ở 50',D,"'khac_biet' => ChuKy.so(ck_file, CuaRa.che_ck(r2), id),","'khac_biet' => ChuKy.so(ck_file, CuaRa.che_ck(r2), id).first(50),",'N8'),
('N8 Cắt danh sách delta ở 500',CT,"'khac_biet' => kb + kd,","'khac_biet' => (kb + kd).first(500),",'N8'),
('N9 Không kiểm tệp lạ',TE,"      tep_trong_tam.reject { |f| so.include?(chuan_path(f)) }\n","      []\n",'N9,N7'),
('N9 Xóa cả tệp không có trong sổ',TE,"      return 'không có trong sổ tệp của công cụ' unless so.include?(c)\n","",'N7'),
('N9 Không kiểm công cụ Ruby',D,"      l << 'còn công cụ Ruby đang bật' if cong_cu_ruby?\n","",'N9'),
('N9 Không kiểm hộp thoại đã trả',D,"      l << 'hộp thoại của plugin chưa được trả lại' unless GiaoDien.da_tra_lai?\n","",'N9'),
('N9 Không kiểm vùng chọn',D,"      l << 'vùng chọn không trống' unless","      nil unless",'N9'),
('N9 Hai ca dùng chung thư viện mẫu',D,"      d = File.join(@dir, 'thu_vien_rieng', id)\n      doi_ten_cu(d)\n","      d = File.join(@dir, 'thu_vien_rieng')\n",'N9'),
('N9 Không kiểm extension trước mỗi ca',D,"unless n == 0\n","if false\n",'N9'),
('N11 Vẫn gọi API khi dòng trước không ghi được',AP,"      NhatKyApi.truoc(lenh, doi_so)\n","      (NhatKyApi.truoc(lenh, doi_so) rescue nil)\n",'N11'),
('N11 Bỏ qua lỗi ghi dòng sau',AP,"        raise LoiNhatKy, \"#{@hong[0].upcase}","        return if dong == 'sau'\n        raise LoiNhatKy, \"#{@hong[0].upcase}",'N11'),
('N11 Nhật ký hỏng vẫn gọi tiếp API',AP,"        raise LoiNhatKy, \"Không gọi #{lenh}: nhật ký API đã hỏng từ trước\" if @hong\n","",'N11'),
('N11 Không kiểm cỡ file tăng đúng',CU,"        raise IOError, \"Ghi thiếu một phần: cỡ tăng #{sau - truoc}, cần #{s.bytesize}\" unless sau - truoc == s.bytesize\n","",'N11'),
('N11 Không đòi có chỗ ghi',AP,"        raise LoiNhatKy, \"Không gọi #{lenh}: chưa có chỗ ghi nhật ký API\" unless file\n","        return @so = (@so || 0) + 1 unless file\n",'N11'),
('N11 Không kiểm số thứ tự liên tục',AP,"        l << 'số thứ tự không liên tục' unless","        nil unless",'N11'),
('N11 Không kiểm cặp dòng',AP,"        l = nhom.reject { |_, x| x.map { |d| d['dong'] } == %w[truoc sau] }","        l = {}",'N11'),
('N12 Để lại @@last là nil khi trước đó chưa có',BI,"            pt.send(:remove_class_variable, :@@last) if pt.class_variable_defined?(:@@last)\n","            pt.class_variable_set(:@@last, nil)\n",'N12'),
('N12 Gán lại tham chiếu @rail_stair như cũ, không từ chối',BI,"        l << 'LQD_Stair.@rail_stair đang giữ một đối tượng' unless [CHUA_CO, nil].include?(doc_rail)\n","",'N12'),
('N12 Không xét phần tử của @@last',BI,"        l << \"PickTool.@@last chứa kiểu #{la.uniq.join(', ')}\" unless la.empty?\n","",'N12'),
('N12 Không xét cửa sổ của plugin',BI,"        cua_so_mo.each { |t| l << \"#{t} đang giữ một cửa sổ\" }\n        l << 'LQD","        l << 'LQD",'N12'),
('N12 Tin rằng đã gán là xong, không đọc lại',BI,"        lech\n      end\n\n      # So hiện tại","        []\n      end\n\n      # So hiện tại",'N9,N12'),
('N12 So giá trị mà không so kiểu',BI,"        return false unless a.class == b.class\n","",'N12'),
('N12 Không trả biến khi bị ngắt',D,"        BienPlugin.tra.each { |x| sot <<","        [].each { |x| sot <<",'N12'),
('N13 Mở file khi hồ sơ còn thiếu',D,"      unless thieu.empty?\n        luot.kiem('BAK-03'","      if false\n        luot.kiem('BAK-03'",'N13'),
('N13 Không so SHA256 trước khi mở cặp',D,"unless sha == [f['sha256']] * 2\n","if false\n",'N13'),
('N13 Không kiểm SHA256 bản chép',S,"unless qh['sha256_ban_chep'] == goc\n","if false\n",'N13'),
('N13 Lỗi một cặp vẫn mở cặp sau',D,"        raise LoiBangChung, \"#{id}, #{k}, #{ten}: #{l.join('; ')}\" unless l.empty?\n","        return unless l.empty?\n",'N13'),
('N13 Không mở bản gốc, chỉ mở bản sao lưu',D,"{ 'bản gốc' => [goc, luot.dir, nil], 'bản sao lưu' => [sao, ban_sao, :goc] }.each","{ 'bản sao lưu' => [sao, ban_sao, nil] }.each",'N13'),
('N13 BAK-01 tin số lượng trong hồ sơ',D,"        tinh_lai_delta(delta[k]).each {","        [].each {",'N13'),
('N13 BAK-01 không xem nhật ký API',D,"        thieu.concat(NhatKyApi.kiem([nk], c[:truoc] ? 8 : 5).map","        thieu.concat([].map",'N13'),
('N13 Bản công khai không quét lại',CK,"          sot = quet(ra)\n","          sot = []\n",'N13'),
('N14 Sai một lần vẫn đo tiếp',M,"        r['loi'] = CuaRa.loi(e)\n        raise\n","        r['loi'] = CuaRa.loi(e)\n        LqdBase.dong_model if LqdBase.dang_giu?\n",'N14'),
('N14 Không kiểm ba mốc trong bảng 80 lần',M,"r['dat'] = r['moc_doi'].values == [true, true, true] && r['path_dung']","r['dat'] = r['path_dung']",'N14'),
('N14 Không kiểm nội dung file thử',M,"      raise LoiBangChung, \"#{File.basename(path)}: nội dung khác lúc tạo ở #{lech.size} chỗ\" unless lech.empty?\n","",'N14'),
('N14 Bỏ chu trình đầy đủ',M,"      v << -> { chu_trinh_day_du }\n","",'N14'),
('N14 Không đòi đủ 252 lệnh',M,"ly.empty? ? TONG_API : nil","nil",'N14'),
('N14 Extension khác vẫn chạy',MO,"la == 0, la == 0 ? 'Đúng'","true, la == 0 ? 'Đúng'",'N14'),
('N14 Nêu tên extension',MO,"\"Có #{la} extension khác đang nạp.","\"Có #{la} extension khác đang nạp: #{Sketchup.extensions.map(&:name)}.",'N14'),
('N14 Kết quả dùng được ở lần mở khác',M," && @moi_truong_pid == Process.pid"," && true",'N14'),
('N14 Tệp thử lạ không bị thấy',M,"      l << \"tệp lạ trong thư mục tạm: #{la.map { |f| File.basename(f) }.join(', ')}\" unless la.empty?\n","",'N14'),
# Lệnh 2 có BASE-082 và SIG-02 (trao_doi/036, FIX-02)
('N14 Lệnh 2 thiếu BASE-082',D,"BASE-087 BASE-082].freeze","BASE-087].freeze",'N14'),
('N14 BASE-082 không đứng cuối',D,"      ds = ds.sort_by { |c| chi.index(c[:id]) } if chi # đúng thứ tự danh sách được giao\n","",'N14'),
('N14 Lệnh 2 không gọi SIG-02',D,"      viec << -> { chay_sig02(luot, thu) }\n","",'N14'),
('N14 Không có model BASE-082 thì chỉ ghi nhật ký',D," if bat_buoc\n"," if false\n",'N14'),
('N14 Không đòi đủ chín bài',D,"unless bai.map { |r| r['loi_gai'].to_s[0] } == CHIN_BAI\n","if false\n",'N14'),
('N14 Lệnh 2 bỏ qua kết quả SIG-02',D,"unless s['dat'] == true && dat == 9\n","if false\n",'N14'),
('N14 Lượt đứt không có kết luận lệnh 2',D,"      hong = thu ? ->(e, sot) { xet_chup_thu(luot, false, sot, e) } : nil\n","      hong = nil\n",'N14'),
('N14 Bị dừng vẫn không nêu',D,"      l << 'bị dừng giữa chừng' if bi_dung\n","",'N14'),
]
src=open(f'{G}/ma/{S}',encoding='utf8').read()
line="      raise LoiSoHuu, \"Đã gọi đóng nhưng"
i=src.index(line); full=src[i:src.index('\n',i)+1]
B=[(t,f,full,'','T9') if a=="bao đảm" else (t,f,a,b,n) for t,f,a,b,n in B]
# ---- Lớp bảo vệ mới của 1.4.1 (trao_doi/040), chạy bằng kiem7.rb
C7=[
('S1 Trừ danh sách giữ bằng chuỗi nguyên văn khi đóng model',S,"[duong, skb(duong)].reject { |f| giu_tep?(f) }","([duong, skb(duong)] - (@giu_tep || []))",'S1'),
('S1 xoa_tam không xét danh sách giữ',TE,"      return 'được yêu cầu giữ lại' if giu_tep?(f)\n","",'S1'),
('S1 giu_tep? so nguyên văn như 1.4.0',TE,"(@giu_tep || []).any? { |x| chuan_path(x) == chuan_path(f) }","(@giu_tep || []).include?(f)",'S1'),
('S1 giu_tep? chỉ so tên tệp',TE,"any? { |x| chuan_path(x) == chuan_path(f) }","any? { |x| File.basename(chuan_path(x)) == File.basename(chuan_path(f)) }",'S1'),
('S1 giu_tep? lỗi thì coi là không phải giữ',TE,"    rescue StandardError\n      true\n    end\n\n    # nil: được phép xóa","    rescue StandardError\n      false\n    end\n\n    # nil: được phép xóa",'S1'),
('S1 Xóa cả tệp ngoài thư mục tạm',TE,"      return 'nằm ngoài thư mục tạm của phiên' unless trong_tam?(f)\n","",'S1'),
('S2 Ghi Console bằng puts như 1.4.0',CU,"$stdout.write(t.end_with?(\"\\n\") ? t : \"#{t}\\n\")","$stdout.puts(t)",'S2'),
('S2 Lỗi Console được ném ra ngoài',CU,"            @loi_console = e.class.to_s\n","            raise\n",'S2'),
('S2 Không che trước khi ghi Console',CU,"            t = chu(x)\n","            t = x.to_s.dup.force_encoding('UTF-8').scrub('?')\n",'S2'),
('S2 Không xuống dòng',CU,"t.end_with?(\"\\n\") ? t : \"#{t}\\n\"","t",'S2'),
('S3 Không ghi sổ từng lần dọn',TE,"      ghi_lan_don(luc, ds - lai,","      ghi_lan_don(luc, [],",'S1,S3'),
('S3 Bỏ kết quả dọn dẹp khỏi kết luận',M,"unless d['dat']\n      begin","if false\n      begin",'S3'),
('S3 Không báo kết quả dọn dẹp ở hộp thoại',M,"#{t.tom_tat}\\n#{t.kq['cau_don']}\\n","#{t.tom_tat}\\n",'S3'),
('S3 Lượt đứt không truyền kết quả dọn dẹp',D,"khi_loi.call(loi, sot) if khi_loi","khi_loi.call(loi, []) if khi_loi",'S3'),
('S3 Không ghi được DON_DEP.json vẫn cho đạt',M,".merge('dat' => false, 'bang_chung' => nil,",".merge('bang_chung' => nil,",'S3'),
('S3 Không ghi được KET_QUA.json mà không báo',M,"        khong_dat(\"KHÔNG GHI ĐƯỢC KET_QUA.json (#{e.class})\")\n","        nil\n",'S3'),
('S3 Chưa dọn tới nơi mà coi là sạch',TE,"@don_cuoi || { tt: DON_KHONG_RO, con: [], loi: 'chưa chạy tới bước dọn thư mục tạm' }","@don_cuoi || { tt: DON_SACH, con: [] }",'S3'),
('S3 Có lỗi khi dọn vẫn báo sạch',TE,"tt = c[:tt] == DON_SACH && !loi.empty? ? DON_KHONG_RO : c[:tt]","tt = c[:con].empty? ? DON_SACH : DON_CON",'S3'),
('S3 Lộ thư mục máy trong bằng chứng dọn dẹp',TE,"t = t.gsub(d, '<tạm>')","t",'S3'),
('S3 Người dùng dừng: không ghi kết quả dọn dẹp',M,"\\n#{t.cau_don(t.ghi_don(sot))}","",'S3'),
('S3 BAK-03 đứt không nêu tệp chưa dọn',D,"#{\"\\nCHƯA dọn sạch:\\n#{sot.join(\"\\n\")}\" unless sot.empty?}","",'S3'),
('S4 Không xét SHA256',M,"Ghi.sha(f) == sha ? nil :","Ghi.sha(f) ? nil :",'S4'),
('S4 Mất lúc đang đọc bị gọi là không đọc được',M,"e.is_a?(Errno::ENOENT) ? \"#{ten} không tồn tại\" : ","",'S4'),
('S4 Không đọc được bị gọi là đã đổi',M,"\"#{ten} không đọc được để tính SHA256 (#{e.class})\"","\"#{ten} còn nhưng SHA256 đã đổi\"",'S4'),
]
TAT=[('kiem5.rb',)+x for x in B]+[('kiem6.rb',)+x for x in C6]+[('kiem7.rb',)+x for x in C7]
if len(sys.argv)>4: TAT=[x for x in TAT if (sys.argv[4]=='CU' and x[0]=='kiem5.rb') or any(c in x[1] for c in sys.argv[4:])] # "CU": chỉ các lớp có từ 1.3.1
def chay(x):
    k,(bai,t,f,a,b,n)=x
    d=f'{TMP}/ban{k}'; shutil.rmtree(d,ignore_errors=True); shutil.copytree(G,d,ignore=shutil.ignore_patterns('kiem_thu_gia_lap','ket_qua_kiem_thu'))
    p=f'{d}/ma/{f}'; s=open(p,encoding='utf8').read()
    if s.count(a)!=1: return bai,t,f,n,0,[],[f'KHÔNG ÁP ĐƯỢC ({s.count(a)} chỗ)']
    open(p,'w',encoding='utf8').write(s.replace(a,b))
    try: r=subprocess.run([RB,f'{O}/{bai}',PG,f'{TMP}/chay{k}',d,n],capture_output=True,text=True,timeout=900).stdout
    except subprocess.TimeoutExpired as e: r=(e.stdout or b'').decode('utf8','replace') # chỉ tính các bài đã có kết quả
    ds=[l for l in r.split('\n') if l.startswith('HỎNG')]; sap=[l for l in ds if 'chạy hết nhóm' in l]; h=[l for l in ds if l not in sap]
    ok=sum(l.startswith('ĐẠT') for l in r.split('\n'))
    shutil.rmtree(d); shutil.rmtree(f'{TMP}/chay{k}',ignore_errors=True)
    kq=bai,t,f,n,ok,h,sap
    print(viet(kq),flush=True)
    return kq
def viet(x):
    bai,t,f,n,ok,h,sap=x
    return f"{'BẮT ĐƯỢC' if h else 'SẬP' if sap else 'KHÔNG BẮT'} | {t} | {f} | {bai} nhóm {n} | {len(h)} bài hỏng, {ok} bài đạt | ví dụ: {(h or sap or [''])[0].split(' | ')[0][5:]}"
from concurrent.futures import ThreadPoolExecutor
if __name__=='__main__':
    if any(x[0]=='kiem5.rb' and x[5].startswith('M') for x in TAT): # một lượt đủ 96 dựng bằng mã nguyên, dùng chung cho nhóm M
        os.makedirs(TMP,exist_ok=True); mau=f'{TMP}/mau'
        subprocess.run([RB,f'{O}/kiem6.rb',PG,mau,G,'MAU'],check=True,capture_output=True)
        os.environ['LQD_LUOT96']=next(f'{mau}/a/{x}' for x in os.listdir(f'{mau}/a') if x.startswith('BASE_'))
    with ThreadPoolExecutor(int(os.environ.get('SO_LUONG','2'))) as ex: R=list(ex.map(chay,enumerate(TAT)))
    print(f"TỔNG: {sum(1 for x in R if x[5])}/{len(R)} bắt được; sập {sum(1 for x in R if not x[5] and x[6])}; không bắt {sum(1 for x in R if not x[5] and not x[6])}")
