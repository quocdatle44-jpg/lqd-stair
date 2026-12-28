# encoding: UTF-8
# Chữ ký hình theo REGRESSION_TEST_PLAN.md mục 3.3. Phần "đọc" chỉ đọc model.
module LqdBase
  module ChuKy
    DON_VI = [1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0].freeze

    # ---------- Đọc từ SketchUp ----------
    class Doc
      def initialize(model)
        @model = model
        @hinh = {}
        @vat_lieu = {}
      end

      def lay
        goc = nut_hinh(@model.entities)
        con = @model.entities.select { |e| nhom?(e) }.map { |e| nut(e) }
        { 'don_vi' => 'inch', 'phien_ban' => 1, 'mat_roi' => goc, 'doi_tuong' => con,
          'hinh' => @hinh, 'vat_lieu' => @vat_lieu, 'thuoc_tinh_model' => tu_dien(@model) }
      end

      def nhom?(e)
        e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance)
      end

      def dinh_nghia(e)
        e.definition
      end

      def nut(e)
        d = dinh_nghia(e)
        component = e.is_a?(Sketchup::ComponentInstance)
        n = { 'loai' => component ? 'Component' : 'Group', 'ten' => e.name.to_s, 'tag' => e.layer.name.to_s,
              'vat_lieu' => vl(e.material), 'an' => e.hidden?, 'khoa' => e.locked?,
              'phep' => e.transformation.to_a.map(&:to_f), 'thuoc_tinh' => tu_dien(e),
              'pid' => (e.persistent_id if e.respond_to?(:persistent_id)),
              'hinh' => hinh(d.entities),
              'con' => d.entities.select { |c| nhom?(c) }.map { |c| nut(c) } }
        if component
          n['dinh_nghia'] = d.name.to_s.sub(/#\d+\z/, '')
          n['so_lan_dung'] = d.count_instances
          n['thuoc_tinh_dinh_nghia'] = tu_dien(d)
        end
        n
      end

      def vl(m)
        return nil unless m
        c = m.color
        @vat_lieu[m.name.to_s] ||= { 'mau' => [c.red, c.green, c.blue], 'do_trong' => m.alpha.to_f,
                                     'anh' => (m.texture && File.basename(m.texture.filename.to_s)) }
        m.name.to_s
      end

      # Hình giống hệt nhau (song dùng chung) chỉ ghi một lần, tra theo SHA256
      def hinh(ents)
        h = nut_hinh(ents)
        ma = Digest::SHA256.hexdigest(JSON.generate(h))[0, 20]
        @hinh[ma] ||= h
        ma
      end

      def nut_hinh(ents)
        so = {}
        dinh = []
        chi = lambda do |v|
          so[v] ||= begin
            dinh << v.position.to_a.map(&:to_f)
            dinh.size - 1
          end
        end
        canh = ents.grep(Sketchup::Edge).map do |e|
          [chi.call(e.start), chi.call(e.end), e.soft? ? 1 : 0, e.smooth? ? 1 : 0, e.hidden? ? 1 : 0, e.layer.name.to_s]
        end
        mat = ents.grep(Sketchup::Face).map do |f|
          [f.loops.map { |l| l.vertices.map { |v| chi.call(v) } }, vl(f.material), vl(f.back_material),
           f.layer.name.to_s, f.hidden? ? 1 : 0, f.normal.to_a.map(&:to_f)]
        end
        khac = ents.reject { |e| e.is_a?(Sketchup::Edge) || e.is_a?(Sketchup::Face) || nhom?(e) }
                   .map { |e| e.class.name }.sort
        rieng = ents.select { |e| e.is_a?(Sketchup::Edge) || e.is_a?(Sketchup::Face) }
                    .map { |e| tu_dien(e) }.reject(&:empty?)
        { 'dinh' => dinh, 'canh' => canh, 'mat' => mat, 'khac' => khac, 'thuoc_tinh_canh_mat' => rieng }
      end

      # Mọi từ điển, mọi khóa, nguyên văn. attribute_dictionaries không tạo từ điển mới
      def tu_dien(e)
        ds = e.attribute_dictionaries
        return {} unless ds
        ds.map { |d| [d.name.to_s, d.keys.sort.map { |k| [k.to_s, tho(d[k])] }.to_h] }.sort.to_h
      end

      def tho(v)
        case v
        when String, Integer, TrueClass, FalseClass, NilClass then v
        when Float then { 'kieu' => v.class.name, 'gia_tri' => v.to_f }
        when Array then v.map { |x| tho(x) }
        else { 'kieu' => v.class.name, 'gia_tri' => v.inspect }
        end
      end
    end

    def self.doc(model)
      Doc.new(model).lay
    end

    # ---------- Phép biến đổi 4x4, xếp theo cột như SketchUp ----------
    def self.nhan(a, b)
      (0..3).flat_map { |c| (0..3).map { |r| (0..3).sum { |k| a[k * 4 + r] * b[c * 4 + k] } } }
    end

    def self.diem(m, p)
      w = m[15]
      (0..2).map { |r| (m[r] * p[0] + m[4 + r] * p[1] + m[8 + r] * p[2] + m[12 + r]) / w }
    end

    def self.tach(m)
      w = m[15]
      truc = [0, 4, 8].map { |i| (0..2).map { |k| m[i + k] / w } }
      ti_le = truc.map { |v| Math.sqrt(v.sum { |x| x * x }) }
      [(12..14).map { |i| m[i] / w }, ti_le, truc.each_with_index.map { |v, i| ti_le[i] > 0 ? v.map { |x| x / ti_le[i] } : v }]
    end

    def self.goc(u, v)
      c = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
      Math.atan2(Math.sqrt(c.sum { |x| x * x }), (0..2).sum { |i| u[i] * v[i] }) * 180 / Math::PI
    end

    # Hộp bao của một nút (kể cả con) trong hệ trục cho trước, inch
    def self.hop(ck, n, m)
      pts = ck['hinh'][n['hinh']]['dinh'].map { |p| diem(m, p) }
      hops = n['con'].map { |c| hop(ck, c, nhan(m, c['phep'])) }.compact
      pts += hops.flat_map { |a, b| [a, b] }
      return nil if pts.empty?
      [(0..2).map { |k| pts.map { |p| p[k] }.min }, (0..2).map { |k| pts.map { |p| p[k] }.max }]
    end

    # ---------- So sánh ----------
    # Mỗi khác biệt: { 'cho' => đường dẫn, 'loai' => ..., 'khoa' => ..., 'a' => ..., 'b' => ... }
    class So
      MM = 25.4
      NG_DINH = 0.01
      NG_GOC = 0.001
      NG_TI_LE = 0.000001

      def initialize(a, b)
        @a = a
        @b = b
        @kq = []
      end

      attr_reader :kq

      def chay
        rieng('MODEL', 'Thuộc tính model', @a['thuoc_tinh_model'], @b['thuoc_tinh_model'])
        so_hinh('MODEL', @a['mat_roi'], @b['mat_roi'], DON_VI, DON_VI)
        so_con('MODEL', @a['doi_tuong'], @b['doi_tuong'], DON_VI, DON_VI, true)
        (@a['vat_lieu'].keys & @b['vat_lieu'].keys).each do |t|
          them("Vật liệu #{t}", 'Vật liệu', 'mau_do_trong', @a['vat_lieu'][t], @b['vat_lieu'][t]) if @a['vat_lieu'][t] != @b['vat_lieu'][t]
        end
        @kq
      end

      def them(cho, loai, khoa, a, b)
        @kq << { 'cho' => cho, 'loai' => loai, 'khoa' => khoa, 'a' => a, 'b' => b }
      end

      def nhan_ten(n)
        "#{n['loai']} \"#{n['ten']}\"#{" [#{n['dinh_nghia']}]" if n['dinh_nghia']}"
      end

      # goc = true: nhóm ngoài cùng (thang), hình bên trong so trong hệ trục của chính nó
      def so_con(cho, xa, xb, ma, mb, goc = false)
        khoa = ->(n) { [n['loai'], n['ten'], n['dinh_nghia']] }
        ga = xa.group_by(&khoa)
        gb = xb.group_by(&khoa)
        (ga.keys | gb.keys).each do |k|
          cap, thua_a, thua_b = ghep(ga[k] || [], gb[k] || [], ma, mb)
          cap.each_with_index do |(a, b), i|
            ten = "#{cho} > #{nhan_ten(a)}#{" ##{i + 1}" if cap.size + thua_a.size > 1}"
            so_nut(ten, a, b, ma, mb, goc)
          end
          thua_a.each { |n| them("#{cho} > #{nhan_ten(n)}", 'Thiếu đối tượng', nil, vi_tri(@a, n, ma), nil) }
          thua_b.each { |n| them("#{cho} > #{nhan_ten(n)}", 'Thừa đối tượng', nil, nil, vi_tri(@b, n, mb)) }
        end
      end

      def vi_tri(ck, n, m)
        h = ChuKy.hop(ck, n, ChuKy.nhan(m, n['phep']))
        h && h.map { |p| p.map { |x| (x * MM).round(3) } }
      end

      # Ghép các đối tượng cùng tên theo nội dung hình, không theo thứ tự tạo
      def ghep(xa, xb, ma, mb)
        return [[[xa[0], xb[0]]], [], []] if xa.size == 1 && xb.size == 1
        dau = lambda do |ck, n, m|
          h = ChuKy.hop(ck, n, ChuKy.nhan(m, n['phep']))
          h ? h.flatten : ChuKy.nhan(m, n['phep'])[12, 3] * 2
        end
        da = xa.map { |n| dau.call(@a, n, ma) }
        db = xb.map { |n| dau.call(@b, n, mb) }
        con_b = (0...xb.size).to_a
        cap = []
        doi = []
        chi_so = Hash.new { |h, k| h[k] = [] }
        db.each_with_index { |d, j| chi_so[d] << j }
        da.each_with_index do |d, i| # trùng khít thì ghép ngay
          j = chi_so[d].shift
          j ? (cap << [i, j]; con_b.delete(j)) : doi << i
        end
        xa_nhau = doi.flat_map { |i| con_b.map { |j| [(0..5).sum { |k| (da[i][k] - db[j][k])**2 }, i, j] } }.sort
        da_a = {}
        da_b = {}
        xa_nhau.each do |_, i, j|
          next if da_a[i] || da_b[j]
          da_a[i] = da_b[j] = true
          cap << [i, j]
        end
        [cap.sort.map { |i, j| [xa[i], xb[j]] }, doi.reject { |i| da_a[i] }.map { |i| xa[i] }, con_b.reject { |j| da_b[j] }.map { |j| xb[j] }]
      end

      def so_nut(cho, a, b, ma, mb, goc)
        them(cho, 'Tag', nil, a['tag'], b['tag']) if a['tag'] != b['tag']
        them(cho, 'Vật liệu', nil, a['vat_lieu'], b['vat_lieu']) if a['vat_lieu'] != b['vat_lieu']
        %w[an khoa so_lan_dung].each { |k| them(cho, 'Trạng thái', k, a[k], b[k]) if a[k] != b[k] }
        rieng(cho, 'Thuộc tính', a['thuoc_tinh'], b['thuoc_tinh'])
        rieng(cho, 'Thuộc tính definition', a['thuoc_tinh_dinh_nghia'] || {}, b['thuoc_tinh_dinh_nghia'] || {})
        so_phep(cho, goc ? 'Vị trí đặt' : 'Phép biến đổi', a['phep'], b['phep'])
        na, nb = goc ? [DON_VI, DON_VI] : [ChuKy.nhan(ma, a['phep']), ChuKy.nhan(mb, b['phep'])]
        so_hinh(cho, @a['hinh'][a['hinh']], @b['hinh'][b['hinh']], na, nb) unless a['hinh'] == b['hinh'] && na == nb
        so_con(cho, a['con'], b['con'], na, nb)
      end

      def so_phep(cho, loai, a, b)
        return if a == b
        ta, tb = ChuKy.tach(a), ChuKy.tach(b)
        d = (0..2).map { |i| (ta[0][i] - tb[0][i]).abs * MM }.max
        them(cho, loai, 'vi_tri_mm', ta[0].map { |x| x * MM }, tb[0].map { |x| x * MM }) if d > NG_DINH
        g = (0..2).map { |i| ChuKy.goc(ta[2][i], tb[2][i]) }.max
        them(cho, loai, 'goc_do', 0.0, g) if g > NG_GOC
        t = (0..2).map { |i| (ta[1][i] - tb[1][i]).abs }.max
        them(cho, loai, 'ti_le', ta[1], tb[1]) if t > NG_TI_LE
      end

      def rieng(cho, loai, a, b)
        (a.keys | b.keys).each do |tu|
          x, y = a[tu] || {}, b[tu] || {}
          (x.keys | y.keys).each { |k| them(cho, loai, "#{tu}.#{k}", x[k], y[k]) if x[k] != y[k] || x.key?(k) != y.key?(k) }
        end
      end

      def so_hinh(cho, a, b, ma, mb)
        %w[dinh canh mat].each do |k|
          them(cho, 'Số lượng', k, a[k].size, b[k].size) if a[k].size != b[k].size
        end
        them(cho, 'Đối tượng khác', nil, a['khac'], b['khac']) if a['khac'] != b['khac']
        them(cho, 'Thuộc tính cạnh, mặt', nil, a['thuoc_tinh_canh_mat'], b['thuoc_tinh_canh_mat']) if a['thuoc_tinh_canh_mat'] != b['thuoc_tinh_canh_mat']
        doi = ghep_dinh(cho, a['dinh'].map { |p| ChuKy.diem(ma, p) }, b['dinh'].map { |p| ChuKy.diem(mb, p) })
        return unless doi
        ca = a['canh'].map { |s, e, *co| [[doi[s], doi[e]].sort, co] }.sort_by(&:to_s)
        cb = b['canh'].map { |s, e, *co| [[s, e].sort, co] }.sort_by(&:to_s)
        them(cho, 'Cạnh', 'noi_mem_an_tag', (ca - cb).first(5), (cb - ca).first(5)) if ca != cb
        fa = a['mat'].map { |l, *c| [l.map { |v| v.map { |i| doi[i] }.sort }.sort, c[0, 4], huong(c[4], ma)] }
        fb = b['mat'].map { |l, *c| [l.map(&:sort).sort, c[0, 4], huong(c[4], mb)] }
        xa = fa.map { |f| f[0, 2] }.sort_by(&:to_s)
        xb = fb.map { |f| f[0, 2] }.sort_by(&:to_s)
        return them(cho, 'Mặt', 'dinh_vat_lieu_tag', (xa - xb).first(5), (xb - xa).first(5)) if xa != xb
        tra = fb.group_by { |f| f[0, 2] }
        nguoc = fa.count { |f| tra[f[0, 2]].none? { |g| (0..2).sum { |i| f[2][i] * g[2][i] } > 0 } }
        them(cho, 'Mặt', 'lat_mat', 0, nguoc) if nguoc > 0
      end

      def huong(n, m)
        # hướng pháp tuyến chỉ dùng để nhận mặt bị lật
        (0..2).map { |r| m[r] * n[0] + m[4 + r] * n[1] + m[8 + r] * n[2] }
      end

      # Ghép từng đỉnh với đỉnh gần nhất trong 0,01 mm. Trả về bảng a => b, nil nếu lệch
      def ghep_dinh(cho, pa, pb)
        ng = NG_DINH / MM
        o = 0.01 # inch, lớn hơn ngưỡng
        luoi = Hash.new { |h, k| h[k] = [] }
        pb.each_with_index { |p, j| luoi[p.map { |x| (x / o).floor }] << j }
        dung = {}
        doi = {}
        le = []
        pa.each_with_index do |p, i|
          c = p.map { |x| (x / o).floor }
          gan = nil
          [-1, 0, 1].each { |x| [-1, 0, 1].each { |y| [-1, 0, 1].each do |z|
            k = [c[0] + x, c[1] + y, c[2] + z]
            next unless luoi.key?(k)
            luoi[k].each do |j|
              next if dung[j]
              d = kc(p, pb[j])
              gan = [d, j] if d <= ng && (gan.nil? || d < gan[0])
            end
          end } }
          gan ? (dung[gan[1]] = true; doi[i] = gan[1]) : le << i
        end
        return doi if le.empty? && dung.size == pb.size
        mm = ->(p) { p && p.map { |x| (x * MM).round(4) } }
        thua = (0...pb.size).reject { |j| dung[j] }
        lech = le.first(200).map { |i| thua.first(200).map { |j| kc(pa[i], pb[j]) }.min }.compact.max
        them(cho, 'Đỉnh', 'lech', { 'so_dinh' => le.size, 'vi_du' => mm.call(le[0] && pa[le[0]]) },
             { 'so_dinh' => thua.size, 'vi_du' => mm.call(thua[0] && pb[thua[0]]), 'lech_lon_nhat_mm' => lech && (lech * MM).round(4) })
        nil
      end

      def kc(p, q)
        Math.sqrt((p[0] - q[0])**2 + (p[1] - q[1])**2 + (p[2] - q[2])**2)
      end
    end

    # phep: danh sách khác biệt được phép [{ 'truong_hop' => regex, 'cho' => regex, 'loai' =>, 'khoa' =>,
    # 'b' => giá trị mong đợi (bỏ trống nếu chỉ yêu cầu có) }]. Mặc định rỗng.
    def self.so(a, b, id = nil, phep = [])
      ds = So.new(a, b).chay
      dung = Array.new(phep.size, false)
      ds.each do |d|
        i = phep.index do |p|
          (p['truong_hop'].nil? || id.to_s =~ /#{p['truong_hop']}/) && d['cho'] =~ /#{p['cho']}/ &&
            d['loai'] == p['loai'] && d['khoa'].to_s == p['khoa'].to_s && (!p.key?('b') || d['b'] == p['b'])
        end
        dung[i] = true if i
        d['nhan'] = i ? 'CHỦ ĐÍCH' : 'NGOÀI Ý MUỐN'
      end
      phep.each_with_index do |p, i|
        next if dung[i] || (p['truong_hop'] && id.to_s !~ /#{p['truong_hop']}/)
        ds << { 'cho' => p['cho'], 'loai' => 'Thiếu khác biệt đã khai', 'khoa' => p['khoa'], 'a' => nil, 'b' => p['b'], 'nhan' => 'NGOÀI Ý MUỐN' }
      end
      ds
    end
  end
end
