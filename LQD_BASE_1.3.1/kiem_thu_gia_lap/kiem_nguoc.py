# Kiểm ngược: gỡ từng lớp bảo vệ trong một bản chép, chạy nhóm bài liên quan, phải có bài HỎNG
# python3 kiem_nguoc.py <ruby> <plugin 1.30.1 đã giải nén> <thư mục tạm, SẼ GHI VÀO> [lọc theo tên]
import shutil,subprocess,sys,os
RB,PG,TMP=sys.argv[1:4]
O=os.path.dirname(os.path.abspath(__file__)); G=os.path.dirname(O)
S='so_huu.rb';D='dieu_phoi.rb';M='thu_moi_truong.rb';T='trang_thai.rb';A='model_dau.rb'
B=[
('Không kiểm model nghỉ ở đầu nhịp',S,"        kiem_nghi!\n        @da_doi_model = false","        @da_doi_model = false",'S1,S5'),
('Bỏ so trạng thái, chỉ so danh tính model nghỉ',S,"      TrangThai.mo_ta(TrangThai.so(@nghi[:tt], TrangThai.doc(Sketchup.active_model, true)))","      []",'S1,S4'),
('Coi không đọc được là không đổi',T,"      l << \"không đọc được: #{so[:khong_doc].join('; ')}\" unless so[:khong_doc].empty?\n","",'S7'),
('Không chặn khi chưa đọc được từ đầu',S,"unless kd.empty?\n","if false\n",'M7k'),
('Không kiểm quyền sở hữu trước khi đóng',S,"    def dong_tho\n      kiem_so_huu!\n","    def dong_tho\n",'S10,T10'),
('Không kiểm mốc cũ sau khi đóng',S,"bao đảm" ,"",''),
('Dùng == thay equal? cho dấu mốc',S,"o.equal?(LOAI[loai].call(model))","o == LOAI[loai].call(model)",'T3,T10'),
('Bỏ lớp sự kiện khi nhận dạng',S,"      la = (@su_kien_la || []).empty?\n","      la = true\n",'T5'),
('Môi trường: 20/20 sự kiện là đủ, không cần mốc',M,"if tin.empty? && loi.nil?","if false",'T4,T5'),
('Môi trường: không đòi sự kiện đủ 20/20',M,"if n < LAN\n","if false\n",'T6,T8'),
('Môi trường: mốc 19/20 vẫn dùng',M,"n == tong && @on_dinh","n >= tong - 1 && @on_dinh",'T8'),
('Môi trường không đạt vẫn chụp',M,"        unless @moi_truong_do['dat']\n","        if false\n",'T5'),
('Không loại mốc không ổn định',S,"      LOAI.keys.select { |k| 3.times.all? { a.cung?(k, model) } }","      LOAI.keys",'T7'),
('Bỏ xác nhận cuối nhịp',S,"        xac_nhan_nghi!\n        kq\n","        @buoc = :nghi\n        kq\n",'E3,S10'),
('Cho chạy nhịp lồng nhau',S,"      raise LoiVongDoi, 'Nhịp lồng nhau: nhịp trước chưa xong' if @trong_nhip\n","",'E3'),
('Bỏ chặn timer gọi lại',D,"          next if da #","          #",'E3'),
('Không kiểm danh tính khi đang dựng',S,"    def kiem_danh_tinh!\n      bao_mat_so_huu(lech_danh_tinh)","    def kiem_danh_tinh!\n      nil",'S10'),
('Bỏ lần kiểm cuối ngay trước khi mở file',S,"      kiem_trong! unless dang_giu? # kiểm lần cuối, ngay trước khi mở\n","",'S10'),
('Không đóng bản sao khi đọc lại bị lỗi',D,"        dong_model if dang_giu? # đọc lại bị lỗi khi bản sao còn mở\n","",'E1'),
('Lỗi dọn dẹp không được ghi',D,"          sot.each { |x| l.log(\"LỖI DỌN DẸP. #{x}\") }\n          l.kiem","          l.kiem",'E2'),
('Chỉ bắt StandardError trong nhịp',D,"          rescue Exception => e # rubocop:disable Lint/RescueException\n            loi = e","          rescue StandardError => e\n            loi = e",'E1'),
('Lỗi viết báo cáo cuối bị bỏ qua',D,"      ket_phien unless @dang_chay\n      bao_dut(e, dir, sot, nil, false)","      nil",'E2'),
('Xóa cả file của model còn mở',S," || mo.include?(chuan_path(f)) }"," }",'S10,E2'),
('Luôn báo Xong dù còn file tạm',D,"dau = sot.empty? ?","dau = true ?",'E2'),
('Để ngỏ cửa sổ nhận sự kiện sau khi đóng model',S,"      dong_cua_so_su_kien # chỉ sự kiện","      nil # chỉ sự kiện",'T5'),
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
('Quay lại cách dọn template của commit a6f5afb',S,"      kiem_so_huu!\n      kiem_that_trong!\n      Sketchup.active_model\n","      trong_luc_sua { Sketchup.active_model.tap { |m| m.entities.clear!; m.definitions.purge_unused; m.materials.purge_unused; m.layers.purge_unused } }\n",'M10'),
# Ba từ điển đặt sẵn và cảnh báo GeoReference
('Chấp nhận theo tên, không xem nội dung',A,"      sai = sai_khuon(d, t, khuon)\n","      sai = []\n",'M12B'),
('Chấp nhận cả khi không nằm ở model',A,"unless khuon && noi == 'model'\n","unless khuon\n",'M12B'),
('So tên gần đúng thay vì đúng hẳn',A,"      khuon = KHUON[ten]\n","      khuon = KHUON.find { |k, _| ten.strip.downcase.include?(k.downcase) }&.last\n",'M12B'),
('Bỏ qua khóa thừa',A,"      sai << \"thừa khóa #{(nd.keys - khuon.keys).join(', ')}\" unless (nd.keys - khuon.keys).empty?\n","",'M12B'),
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
('NamedOptions rỗng vẫn bị từ chối như cũ',T,"ten == 'NamedOptions' ? named_options(p) : tung_cap(p)","tung_cap(p)",'T1'),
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
src=open(f'{G}/ma/{S}',encoding='utf8').read()
line="      raise LoiSoHuu, \"Đã gọi đóng nhưng"
i=src.index(line); full=src[i:src.index('\n',i)+1]
B=[(t,f,full,'','T9') if a=="bao đảm" else (t,f,a,b,n) for t,f,a,b,n in B]
if len(sys.argv)>4: B=[x for x in B if any(c in x[0] for c in sys.argv[4:])]
def chay(x):
    k,(t,f,a,b,n)=x
    d=f'{TMP}/ban{k}'; shutil.rmtree(d,ignore_errors=True); shutil.copytree(G,d,ignore=shutil.ignore_patterns('kiem_thu_gia_lap','ket_qua_kiem_thu','vi_du_gia_lap'))
    p=f'{d}/ma/{f}'; s=open(p,encoding='utf8').read(); assert s.count(a)==1,(t,s.count(a)); open(p,'w',encoding='utf8').write(s.replace(a,b))
    if n is None: n='T10,S10'
    try: r=subprocess.run([RB,f'{O}/kiem5.rb',PG,f'{TMP}/chay{k}',d,n],capture_output=True,text=True,timeout=400).stdout
    except subprocess.TimeoutExpired as e: r=(e.stdout or b'').decode('utf8','replace') # chỉ tính các bài đã có kết quả
    h=[l for l in r.split('\n') if l.startswith('HỎNG')]; ok=sum(l.startswith('ĐẠT') for l in r.split('\n'))
    shutil.rmtree(d); shutil.rmtree(f'{TMP}/chay{k}',ignore_errors=True)
    return t,f,n,ok,h
from concurrent.futures import ThreadPoolExecutor
if __name__=='__main__':
    with ThreadPoolExecutor(2) as ex: R=list(ex.map(chay,enumerate(B)))
    out=[]
    for t,f,n,ok,h in R:
        out.append(f"{'BẮT ĐƯỢC' if h else 'QUÁ GIỜ' if ok==0 else 'KHÔNG BẮT'} | {t} | {f} | nhóm {n} | {len(h)} bài hỏng, {ok} bài đạt | ví dụ: {(h[0].split(' | ')[0][5:] if h else '')}")
    print('\n'.join(out))
