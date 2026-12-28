# encoding: UTF-8
require 'json'; require 'digest'
require File.join(ARGV[0], 'ma/chu_ky.rb')
include LqdBase
U = 1 / 25.4
def h(d, c, m = []) { 'dinh' => d.map { |p| p.map { |x| x * U } }, 'canh' => c.map { |s, e| [s, e, 0, 0, 0, 'L'] }, 'mat' => m.map { |l| [[l], nil, nil, 'L', 0, [0, 0, 1.0]] }, 'khac' => [], 'thuoc_tinh_canh_mat' => [] } end
def ck(h, con = [], hinh = {}) { 'mat_roi' => h, 'doi_tuong' => con, 'hinh' => hinh, 'vat_lieu' => {}, 'thuoc_tinh_model' => {} } end
def tron(h, r) o = (0...h['dinh'].size).to_a.shuffle(random: r); v = o.each_with_index.to_h
  h.merge('dinh' => o.map { |i| h['dinh'][i] }, 'canh' => h['canh'].map { |s, e, *c| (r.rand < 0.5 ? [v[s], v[e]] : [v[e], v[s]]) + c }.shuffle(random: r), 'mat' => h['mat'].map { |l, *c| [l.map { |x| x.map { |i| v[i] } }, *c] }.shuffle(random: r)) end
def ok(t, d) puts "#{d ? 'ĐẠT ' : 'HỎNG'} #{t}" end
r = Random.new(7)
# chuỗi: ghép tham lam bắt nhầm. a0=0, a1=0.009; b0=0.005, b1=-0.004
a = h([[0, 0, 0], [0.009, 0, 0]], []); b = h([[0.005, 0, 0], [-0.004, 0, 0]], [])
ok 'Hai đỉnh cách nhau 0,009 mm, mọi thứ tự: ghép đủ', [0, 1].permutation.all? { |o| [0, 1].permutation.all? { |q| ChuKy.so(ck(a.merge('dinh' => o.map { |i| a['dinh'][i] })), ck(b.merge('dinh' => q.map { |i| b['dinh'][i] }))).empty? } }
# cụm đỉnh sát nhau, có cạnh; dịch ngẫu nhiên dưới ngưỡng; đảo thứ tự 300 lần
hong = 0
300.times do
  n = 4 + r.rand(4); tam = 5.times.map { |i| [i * 50.0, 0, 0] }
  d = tam.flat_map { |c| n.times.map { c.map { |x| x + r.rand * 0.004 } } }
  c = (0...d.size).to_a.combination(2).select { r.rand < 0.25 }
  g = h(d, c); s = tron(h(d.map { |p| p.map { |x| x + (r.rand - 0.5) * 0.004 } }, c), r)
  hong += 1 unless ChuKy.so(ck(g), ck(s)).empty?
end
ok "Cụm 4 đến 7 đỉnh trong 0,004 mm, đảo thứ tự 300 lần: không báo nhầm (sai #{hong})", hong.zero?
# đổi thật một cạnh trong cụm phải bị bắt
sot = 0
200.times do
  d = 6.times.map { |i| [i * 0.0005, 0, 0] } + [[50.0, 0, 0], [0, 50.0, 0]]
  c = [[0, 6], [1, 6], [1, 7], [2, 7]]; g = h(d, c); s = tron(h(d, [[0, 6], [1, 6], [2, 7], [3, 7]]), r)
  sot += 1 if ChuKy.so(ck(g), ck(s)).empty?
end
ok "Đổi nối cạnh trong cụm đỉnh sát nhau: luôn phát hiện (sót #{sot})", sot.zero?
sot = 0
200.times { d = 40.times.map { [r.rand * 100, r.rand * 100, 0] }; k = r.rand(40); d2 = d.map(&:dup); d2[k][0] += 0.0101; sot += 1 if ChuKy.so(ck(h(d, [])), ck(tron(h(d2, []), r))).empty? }
ok "Dời một đỉnh 0,0101 mm: luôn phát hiện, ngưỡng 0,01 giữ nguyên (sót #{sot})", sot.zero?
nhieu = h(3000.times.map { |i| [i * 1e-7, 0, 0] }, 2999.times.map { |i| [i, i + 1] })
t = Time.now; q = ChuKy.so(ck(nhieu), ck(tron(nhieu, r).merge('canh' => nhieu['canh']))); ok "Cụm quá lớn: không báo khớp bừa (#{q.map { |x| x['loai'] }.uniq.join}, #{(Time.now - t).round(1)} s)", !q.empty?
# hai group cùng tên, cùng hộp bao, khác nội dung, đảo thứ tự
kh = { 'A' => h([[0, 0, 0], [10, 10, 0]], [[0, 1]]), 'B' => h([[0, 10, 0], [10, 0, 0]], [[0, 1]]) }
n = ->(x) { { 'loai' => 'Group', 'ten' => 'g', 'tag' => 'L', 'vat_lieu' => nil, 'an' => false, 'khoa' => false, 'phep' => ChuKy::DON_VI, 'thuoc_tinh' => {}, 'hinh' => x, 'con' => [] } }
v = h([], [])
ok 'Hai group trùng tên, trùng hộp bao, đảo thứ tự: ghép đúng', ChuKy.so(ck(v, [n['A'], n['B']], kh), ck(v, [n['B'], n['A']], kh)).empty?
ok 'Như trên nhưng một group bị thay: phát hiện', !ChuKy.so(ck(v, [n['A'], n['B']], kh), ck(v, [n['B'], n['B']], kh)).empty?
