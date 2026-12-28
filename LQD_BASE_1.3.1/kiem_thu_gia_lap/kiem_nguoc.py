# Kiểm ngược: gỡ từng lớp bảo vệ trong một bản chép, chạy nhóm bài liên quan, phải có bài HỎNG
# python3 kiem_nguoc.py <ruby> <plugin 1.30.1 đã giải nén> <thư mục tạm, SẼ GHI VÀO> [lọc theo tên]
import shutil,subprocess,sys,os
RB,PG,TMP=sys.argv[1:4]
O=os.path.dirname(os.path.abspath(__file__)); G=os.path.dirname(O)
S='so_huu.rb';D='dieu_phoi.rb';M='thu_moi_truong.rb';T='trang_thai.rb'
B=[
('Không kiểm model nghỉ ở đầu nhịp',S,"        kiem_nghi!\n        @da_doi_model = false","        @da_doi_model = false",'S1,S5'),
('Bỏ so trạng thái, chỉ so danh tính model nghỉ',S,"      TrangThai.mo_ta(TrangThai.so(@nghi[:tt], TrangThai.doc(Sketchup.active_model, true)))","      []",'S1,S4'),
('Coi không đọc được là không đổi',T,"      l << \"không đọc được: #{so[:khong_doc].join('; ')}\" unless so[:khong_doc].empty?\n","",'S7'),
('Không chặn khi chưa đọc được từ đầu',S,"unless kd.empty?\n","if false\n",'S7'),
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
    except subprocess.TimeoutExpired: r='HỎNG quá giờ'
    h=[l for l in r.split('\n') if l.startswith('HỎNG')]; ok=r.count('ĐẠT  ')
    shutil.rmtree(d); shutil.rmtree(f'{TMP}/chay{k}',ignore_errors=True)
    return t,f,n,ok,h
from concurrent.futures import ThreadPoolExecutor
if __name__=='__main__':
    with ThreadPoolExecutor(2) as ex: R=list(ex.map(chay,enumerate(B)))
    out=[]
    for t,f,n,ok,h in R:
        out.append(f"{'BẮT ĐƯỢC' if h else 'KHÔNG BẮT'} | {t} | {f} | nhóm {n} | {len(h)} bài hỏng, {ok} bài đạt | ví dụ: {(h[0].split(' | ')[0][5:] if h else '')}")
    print('\n'.join(out))
