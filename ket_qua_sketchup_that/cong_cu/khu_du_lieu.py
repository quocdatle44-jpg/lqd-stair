# Tạo bản công khai từ kết quả một lần chạy do_api.rb (027, mục 2). Chỉ đọc bản đầy đủ, không sửa nó.
# python3 khu_du_lieu.py <thư mục có nhat_ky.jsonl và bao_cao.json> <thư mục ra, phải chưa có>
# Bỏ: cỡ và SHA256 của file thử, mã hình, giá trị GeoReference, tên template, đường dẫn trên máy. Mỗi giá trị bỏ được thay
# bằng nhãn có số thứ tự: cùng giá trị thì cùng nhãn, nên vẫn thấy được có đổi hay không. Cỡ và SHA256 của file thử thì
# bỏ hẳn mục đó. Cuối cùng tự quét lại bản ra; còn sót bất cứ giá trị nào đã bỏ thì xóa bản ra và báo lỗi.
import sys, json, re, os, shutil, collections
VAO, RA = sys.argv[1:3]
GEO = 'GeoReference'
GIU_SHA = {'sha_script', 'sha_base'}  # SHA256 của mã nguồn, vốn công khai trên repo
bo = collections.OrderedDict()  # loại -> { giá trị gốc: nhãn }
dem = collections.Counter()

def nhan(loai, v):
    d = bo.setdefault(loai, {}); k = json.dumps(v, ensure_ascii=False, sort_keys=True); dem[loai] += 1
    return d.setdefault(k, f'(đã bỏ {loai}, giá trị {len(d) + 1})')

def chu(s):
    s = re.sub(r'\(đã che, dài 0, sha [0-9a-f]+\)', '(đã che, rỗng)', s)
    s = re.sub(r'\(đã che, dài \d+, sha [0-9a-f]+\)', lambda m: nhan('giá trị đã che kiểu cũ', m[0]), s)
    s = re.sub(r'cỡ \d+ thành \d+, SHA256 [0-9a-f]+ thành [0-9a-f]+', lambda m: nhan('cỡ và SHA256 file thử', m[0]), s)
    if THU_MUC: s = re.sub(re.escape(THU_MUC).replace('/', r'[\\/]+'), '<thư mục chạy>', s, flags=re.I)
    s = re.sub(r'(?<![A-Za-z])[A-Za-z]:[\\/]+[^"\'\n;|]*', lambda m: nhan('đường dẫn', m[0]), s)
    return re.sub(r'(?<![0-9a-f])[0-9a-f]{12,64}(?![0-9a-f])', lambda m: nhan('mã hình hoặc SHA256', m[0]), s)

def geo(v):  # giữ tên khóa và kiểu dữ liệu, bỏ giá trị; true, false không phải tọa độ nên giữ
    if isinstance(v, dict): return {k: geo(x) for k, x in v.items()}
    if isinstance(v, list) and len(v) == 2 and isinstance(v[0], str) and not isinstance(v[1], (list, dict)):
        return v if isinstance(v[1], bool) else [v[0], nhan('GeoReference', v[1])]
    return v if v is None or v == '(không có)' else nhan('GeoReference', v)

def sach(v):
    if isinstance(v, str): return chu(v)
    if isinstance(v, list):
        if len(v) == 3 and isinstance(v[0], str) and v[0].startswith(f'/{GEO}'): return [v[0], geo(v[1]), geo(v[2])]
        return [sach(x) for x in v]
    if not isinstance(v, dict): return v
    r = {}
    file_thu = 'co' in v and 'sha256' in v
    for k, x in v.items():
        if file_thu and k in ('co', 'sha256'):
            if x not in (0, None): bo.setdefault('cỡ và SHA256 file thử', {})[json.dumps(x, ensure_ascii=False)] = '(bỏ hẳn mục)'
            dem['cỡ và SHA256 file thử'] += 1; continue
        r[chu(k)] = x if k in GIU_SHA else geo(x) if k == GEO else nhan('tên template', x) if k == 'template' else sach(x)
    return r

goc = [json.loads(l) for l in open(f'{VAO}/nhat_ky.jsonl', encoding='utf8')]
THU_MUC = goc[0]['du_lieu'].get('thu_muc') or ''
bc = json.load(open(f'{VAO}/bao_cao.json', encoding='utf8'))
moi = [sach(d) for d in goc]; bc2 = sach(bc)

# ---- Tự kiểm ----
loi = []
if [(d['luc'], d['buoc'], d['loai']) for d in goc] != [(d['luc'], d['buoc'], d['loai']) for d in moi]: loi.append('thứ tự sự kiện bị đổi')
for a, b in zip(goc, moi):
    x, y = a['du_lieu'] or {}, b['du_lieu'] or {}
    if x.get('tra_ve') != y.get('tra_ve') and str(x.get('tra_ve')).lower() in ('true', 'false', 'nil', '0', '1'): loi.append('giá trị API bị đổi')
    for k in ('so_voi_truoc_buoc', 'doi', 'so_voi_ngay_sau_khi_goi', 'so_voi_luc_save_copy'):
        p, q = x.get(k), y.get(k)
        if isinstance(p, dict) and {m: len(n) if isinstance(n, list) else n for m, n in p.items() if m != 'ghi_chu'} != {m: len(n) if isinstance(n, list) else n for m, n in q.items() if m != 'ghi_chu'}: loi.append(f'kết luận so sánh bị đổi: {k}')
ra = '\n'.join(json.dumps(d, ensure_ascii=False) for d in moi) + '\n'; rb = json.dumps(bc2, ensure_ascii=False, indent=2) + '\n'
for loai, d in bo.items():
    for k in d:
        g = json.loads(k)
        for s in {k.strip('"'), str(g)}:
            if len(s) >= 4 and s not in ('true', 'false') and re.search(r'(?<![\w.])' + re.escape(s) + r'(?!\w)', ra + rb): loi.append(f'còn sót: {loai}')
kq = ra + rb
for g in [json.dumps(goc[0]['du_lieu'].get(k)) for k in GIU_SHA]: kq = kq.replace(g.strip('"'), '')
for s in goc[0]['du_lieu'].get('sha_base', {}).values(): kq = kq.replace(s, '')
for ten, mau in {'mã hex dài': r'(?<![0-9a-f])[0-9a-f]{12,}(?![0-9a-f])', 'ổ đĩa': r'(?<![A-Za-z])[A-Za-z]:[\\/]', 'thư mục người dùng': r'(?i)users[\\/]|appdata', 'mục sha256': r'"sha256"', 'mục co': r'"co":', 'email': r'[\w.]+@\w+\.\w+'}.items():
    if re.search(mau, kq): loi.append(f'mẫu cấm còn trong bản ra: {ten}')
if loi: sys.exit('KHÔNG TẠO BẢN CÔNG KHAI:\n' + '\n'.join(sorted(set(loi))))

os.mkdir(RA)
def ghi(ten, s): open(f'{RA}/{ten}', 'x', encoding='utf8', newline='\n').write(s)
ghi('nhat_ky_cong_khai.jsonl', ra); ghi('bao_cao_cong_khai.json', rb)
ghi('BANG_KE_FILE.md', '# File thử\n\n| File | Trạng thái tạo | Lúc kết thúc |\n|---|---|---|\n' +
    ''.join(f"| `{t}` | script đã tạo và nhận | {sach(v['hien_tai'])} |\n" for t, v in bc.get('file_da_tao', {}).items()) +
    ''.join(f'| `{t}` | có trong thư mục, không phải file script nhận | |\n' for t in bc.get('file_khac_trong_thu_muc', []) if isinstance(t, str) and t.endswith(('.skb', '.skp'))) +
    '\nCỡ và SHA256 không nêu ở đây. "khớp" là script đã tự so với lúc tạo trên máy.\n')
ghi('DA_LOAI_BO.md', '# Nội dung đã loại bỏ khỏi bản công khai\n\n| Loại | Số chỗ | Số giá trị khác nhau |\n|---|---|---|\n' +
    ''.join(f'| {k} | {n} | {len(bo.get(k, {}))} |\n' for k, n in sorted(dem.items())) +
    f'\nThư mục chạy trên máy được thay bằng `<thư mục chạy>`. Giữ nguyên: thứ tự {len(goc)} sự kiện, giờ, tên bước, giá trị API trả về, thời gian chạy, trạng thái model, kết luận so sánh, lỗi, SHA256 của `do_api.rb` và 5 file BASE.\n\n' +
    'Cùng một giá trị bị bỏ thì mang cùng một nhãn trong cả hai file. Đã tự quét lại: không còn giá trị nào đã bỏ.\n')
print(dict(dem), {k: len(v) for k, v in bo.items()})
