# Kiểm ngược do_api.rb: gỡ từng lớp bảo vệ trong bản chép, chạy bài thử, phải có bài HỎNG
# Chạy trong thư mục do_api: python3 kiem_nguoc.py <lệnh ruby 2.7> <thư mục tạm, SẼ GHI VÀO>
import sys
RB,TMP=sys.argv[1:3]
import subprocess,os
s=open('do_api.rb',encoding='utf8').read()
B=[('Không kiểm quyền trước khi đóng',"        raise Dung, 'Model đang mở không phải file tạm của script, không đóng' unless cua_script?(m)\n".replace('        ','      ',1),""),
('Không kiểm thay đổi giữa hai bước',"      kiem_yen!\n      @buoc = ten","      @buoc = ten"),
('Bỏ so hình',"      nang << 'hình' unless d['chu_ky_doi'].empty?\n",""),
('Bỏ kiểm mục không đọc được',"unless kd.empty?\n      nang","if false\n      nang"),
('Bỏ kiểm model trống lúc đầu',"      m = Sketchup.active_model\n      kiem_trong!(m)\n","      m = Sketchup.active_model\n"),
('Bỏ kiểm model trống trước khi mở',"      if tu_trong\n        kiem_trong!(m)\n","      if tu_trong\n"),
('Bỏ hỏi xác nhận',"unless xac_nhan(m, dau)","if false"),
('Bỏ kiểm lại sau khi hỏi',"      LqdBase::ModelDau.doi_khop!(dau, 'đã đổi trong lúc hỏi xác nhận')\n",""),
('Bỏ kiểm cờ modified trước khi mở đè',"if m.modified?\n","if false\n"),
('Bỏ kiểm giá trị trả về của save',"unless kq == true && File.size?(p)\n      kq","unless true\n      kq"),
('Bỏ kiểm extension',"unless la.empty?","if false"),
('Bỏ kiểm SHA file BASE',"unless sai.empty?","if false"),
('Bỏ che LastModifiedByKey',"unless k == 'LastModifiedByKey'","if true"),
('Lỗi vẫn làm bước sau',"      raise kq[1] if kq[1]\n",""),
('Bỏ chặn timer gọi lại',"next if da || !@dang_chay","next if !@dang_chay"),
('Không ghi trước khi làm',"      ghi('bat_dau', nil)","      nil"),
('Mục nhẹ gồm cả tên model',"%w[modified camera","%w[ten_mo_ta modified camera"),
('Không gỡ quan sát',"Sketchup.remove_observer(@quan_sat) if @quan_sat","nil"),
('Bỏ kiểm phiên bản',"unless Sketchup.version.to_i == 22","if false")]
os.makedirs(f'{TMP}/ban',exist_ok=True); n=0
for t,a,b in B:
    assert s.count(a)==1,(t,s.count(a)); f=f'{TMP}/ban/do_api.rb'; open(f,'w',encoding='utf8').write(s.replace(a,b))
    try: r=subprocess.run([RB,'kiem_thu.rb','../LQD_BASE_1.3.1',f'{TMP}/chay',f],capture_output=True,text=True,timeout=120); o=r.stdout
    except subprocess.TimeoutExpired as e: o=(e.stdout or b'').decode()
    h=[l for l in o.split('\n') if l.startswith('HỎNG')]; du='TỔNG' in o; n+=bool(h)
    print('BẮT ĐƯỢC' if h else ('DỪNG GIỮA CHỪNG' if not du else 'KHÔNG BẮT'),'|',t,'|',len(h),'bài hỏng |',(h[0][5:].split(' | ')[0] if h else r.stderr[:200]))
print(n,'/',len(B))
