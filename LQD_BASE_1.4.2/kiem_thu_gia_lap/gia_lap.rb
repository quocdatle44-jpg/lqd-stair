# encoding: UTF-8
# SketchUp giả lập tối giản, chỉ để thử công cụ BASE ngoài SketchUp (tầng T1).
# Không chứng minh hành vi của SketchUp thật.
require 'json'; require 'zlib'; require 'fileutils'; require 'tmpdir'; require 'delegate'
# Bản 1.4.0 khớp số đo trên SketchUp 22.0.316 thật (ket_qua_sketchup_that/do_api_lan_2): đối tượng Model không đổi khi thay
# model; save tạo thêm .skb 0 byte; save_copy đòi model đã lưu, và thêm từ điển GSU khi model đang sửa; close trả về nil;
# open_file trả về 0; file đang mở bị khóa ghi và không xóa được.
# Các chế độ để thử hành vi khác:
#   $dung_lai_doi_tuong  mặc định BẬT theo số đo. Tắt: mỗi model một đối tượng Ruby riêng
#   $nhieu_cua_so        mở model khác thì model cũ vẫn còn mở ở cửa sổ khác
#   khóa file            file đang mở thì không xóa được (mặc định bật, tắt bằng $khong_khoa_file)
LQD_GIA_LAP = true
$dung_lai_doi_tuong = true
$goi = [] # mọi lệnh API đã nhận, đếm độc lập với nhật ký của công cụ
class Length < Numeric
  def initialize(v) @v = v.to_f end
  def to_f; @v end
  def coerce(o) [o.to_f, @v] end
  %i[+ - * / ** % <=>].each { |op| define_method(op) { |o| @v.send(op, o.to_f) } }
  def ==(o) o.is_a?(Numeric) && @v == o.to_f end
  def to_l; self end
  def to_i; @v.to_i end
  def -@; -@v end
  def abs; @v.abs end
  def round(*a) @v.round(*a) end
  def floor(*a) @v.floor(*a) end
  def ceil(*a) @v.ceil(*a) end
  def to_s; "#{(@v * 25.4).round(1)} mm" end
  def to_json(*a) @v.to_json(*a) end
  def hash; @v.hash end
  def eql?(o) self == o end
end
class Numeric
  def mm; Length.new(to_f / 25.4) end
  def to_l; Length.new(to_f) end
end
module Geom
  class Vector3d
    attr_accessor :x, :y, :z
    def initialize(*a) a = a[0].to_a if a.size == 1; @x, @y, @z = a.map(&:to_f) end
    def to_a; [@x, @y, @z] end
    def [](i) to_a[i] end
    def length; Math.sqrt(@x**2 + @y**2 + @z**2).to_l end
    def length=(l) k = l.to_f / length.to_f; @x *= k; @y *= k; @z *= k end
    def valid?; length.to_f > 0.001 end
    def normalize!; self.length = 1; self end
    def *(o) Vector3d.new(@y * o.z - @z * o.y, @z * o.x - @x * o.z, @x * o.y - @y * o.x) end
    alias cross *
    def dot(o) @x * o.x + @y * o.y + @z * o.z end
    def angle_between(o) Math.atan2((self * o).length.to_f, dot(o)) end
    def parallel?(o) (a = angle_between(o)) < 0.001 || a > Math::PI - 0.001 end
    def samedirection?(o) angle_between(o) < 0.001 end
    def reverse; Vector3d.new(-@x, -@y, -@z) end
    def transform(t) Vector3d.new(*t.vec(to_a)) end
  end
  class Point3d
    attr_accessor :x, :y, :z
    def initialize(*a) a = a[0].to_a if a.size == 1; @x, @y, @z = a.map { |v| v.to_f.to_l } end
    def to_a; [@x, @y, @z] end
    def f; [@x.to_f, @y.to_f, @z.to_f] end
    def ==(o) o.respond_to?(:f) && f.zip(o.f).all? { |a, b| (a - b).abs < 0.001 } end
    def vector_to(o) Vector3d.new(*o.f.zip(f).map { |a, b| a - b }) end
    def distance(o) vector_to(o).length end
    def offset(v, l = nil) v = Vector3d.new(*v.to_a); v.length = l if l; Point3d.new(*f.zip(v.to_a).map(&:sum)) end
    def transform(t) Point3d.new(*t.pt(f)) end
  end
  class Transformation
    I = [1.0,0,0,0, 0,1.0,0,0, 0,0,1.0,0, 0,0,0,1.0].map(&:to_f)
    attr_reader :m
    def initialize(m = I) @m = m.is_a?(Transformation) ? m.m : m.map(&:to_f) end
    def to_a; @m.dup end
    def pt(p) (0..2).map { |r| (@m[r]*p[0] + @m[4+r]*p[1] + @m[8+r]*p[2] + @m[12+r]) / @m[15] } end
    def vec(p) (0..2).map { |r| @m[r]*p[0] + @m[4+r]*p[1] + @m[8+r]*p[2] } end
    def *(o)
      return Transformation.new((0..3).flat_map { |c| (0..3).map { |r| (0..3).sum { |k| @m[k*4+r] * o.m[c*4+k] } } }) if o.is_a?(Transformation)
      o.transform(self)
    end
    def origin; Point3d.new(*@m[12, 3]) end
    def inverse
      a = (0..3).map { |r| (0..3).map { |c| @m[c*4+r] } + (0..3).map { |c| c == r ? 1.0 : 0.0 } }
      4.times { |i| p = (i..3).max_by { |r| a[r][i].abs }; a[i], a[p] = a[p], a[i]; d = a[i][i]; a[i].map! { |x| x / d }
        4.times { |r| next if r == i; k = a[r][i]; a[r] = a[r].zip(a[i]).map { |x, y| x - k * y } } }
      Transformation.new((0..3).flat_map { |c| (0..3).map { |r| a[r][4+c] } })
    end
    def self.translation(p) p = p.respond_to?(:f) ? p.f : p.to_a; new(I[0, 12] + p.map(&:to_f) + [1.0]) end
    def self.about(p, t) translation(p) * t * translation(Point3d.new(*p.f.map(&:-@))) end
    def self.rotation(p, _axis, a) c, s = Math.cos(a), Math.sin(a); about(p, new([c,s,0,0, -s,c,0,0, 0,0,1,0, 0,0,0,1])) end
    def self.scaling(*a)
      p = a[0].is_a?(Numeric) ? Point3d.new(0,0,0) : a.shift
      a = [a[0]] * 3 if a.size == 1
      about(p, new([a[0],0,0,0, 0,a[1],0,0, 0,0,a[2],0, 0,0,0,1]))
    end
  end
  class BoundingBox
    def initialize; @p = [] end
    def add(*a) a.flatten.each { |x| x.is_a?(BoundingBox) ? @p.concat(x.pts) : @p << x.f }; self end
    def pts; @p end
    def lo; (0..2).map { |k| @p.map { |q| q[k] }.min || 0.0 } end
    def hi; (0..2).map { |k| @p.map { |q| q[k] }.max || 0.0 } end
    def min; Point3d.new(*lo) end
    def max; Point3d.new(*hi) end
    def center; Point3d.new(*lo.zip(hi).map { |a, b| (a + b) / 2 }) end
    def width; (hi[0] - lo[0]).to_l end
    def height; (hi[1] - lo[1]).to_l end
    def depth; (hi[2] - lo[2]).to_l end
    def diagonal; min.distance(max) end
  end
end
ORIGIN = Geom::Point3d.new(0,0,0); Z_AXIS = Geom::Vector3d.new(0,0,1)
MB_OKCANCEL = 1; MB_YESNO = 4; IDYES = 6; IDOK = 1; MK_LBUTTON = 1; COPY_MODIFIER_MASK = 8; COPY_MODIFIER_KEY = 17; CONSTRAIN_MODIFIER_KEY = 16
GL_LINES = 1; GL_LINE_LOOP = 2; MF_CHECKED = 1; MF_UNCHECKED = 0
module Sketchup
  class Uy < SimpleDelegator; end
  class Color; attr_reader :red, :green, :blue; def initialize(r, g, b) @red, @green, @blue = r, g, b end; def to_a; [@red, @green, @blue, 255] end end
  class Dict
    include Enumerable
    attr_reader :name, :h
    def initialize(n) @name = n; @h = {} end
    def keys; @h.keys end
    def [](k) @h[k] end
    attr_accessor :con # từ điển con
    def attribute_dictionaries; @con end
  end
  class Entity
    attr_accessor :model
    @@pid = 100
    def persistent_id; @pid ||= (@@pid += 1) end
    def attribute_dictionaries; @d && !@d.empty? ? @d.values : nil end
    def get_attribute(t, k, m = nil) @d && @d[t] && @d[t].h.key?(k) ? @d[t].h[k] : m end
    def set_attribute(t, k, v)
      $ghi_tt << caller_locations(1, 1)[0].path if $ghi_tt
      model&.touch; @d ||= {}; (@d[t] ||= Dict.new(t)).h[k] = v
    end
    def deleted?; !!@x end
    def valid?; !@x end
    def kill; @x = true end
  end
  class Drawing < Entity
    attr_reader :material, :layer
    attr_accessor :parent
    def layer=(l) @layer = l.is_a?(String) ? model.layers[l] : l; model.touch end
    def material=(m) @material = m.is_a?(String) ? model.materials[m] : m; model.touch end
    def hidden?; !!@hidden end
    def locked?; false end
    def erase!; parent.erase_entities([self]) end
  end
  class Vertex < Entity
    attr_accessor :position
    def initialize(p) @position = p end
  end
  class Edge < Drawing
    attr_reader :start, :end, :faces
    def initialize(a, b) @start, @end = a, b; @faces = [] end
    def vertices; [@start, @end] end
    def soft?; !!@soft end; def smooth?; !!@smooth end
    def soft=(v) @soft = v end; def smooth=(v) @smooth = v end
    def reversed_in?(f) f.loops.each { |l| v = l.vertices; v.each_index { |i| return true if v[i - 1].equal?(@end) && v[i].equal?(@start); return false if v[i - 1].equal?(@start) && v[i].equal?(@end) } }; nil end
  end
  Loop = Struct.new(:vertices)
  class Face < Drawing
    attr_accessor :loops
    attr_reader :back_material
    def outer_loop; loops[0] end
    def vertices; loops.flat_map(&:vertices) end
    def reverse!; loops.each { |l| l.vertices.reverse! }; self end
    def normal
      p = outer_loop.vertices.map { |v| v.position.f }; n = [0.0] * 3
      p.each_index { |i| a, b = p[i - 1], p[i]; n[0] += (a[1]-b[1])*(a[2]+b[2]); n[1] += (a[2]-b[2])*(a[0]+b[0]); n[2] += (a[0]-b[0])*(a[1]+b[1]) }
      l = Math.sqrt(n.sum { |x| x*x }); Geom::Vector3d.new(*n.map { |x| x / l })
    end
    def edges; loops.flat_map { |l| v = l.vertices; v.each_index.map { |i| parent.edge(v[i - 1], v[i]) } } end
    def pushpull(d)
      n = normal; v = Geom::Vector3d.new(*n.to_a.map { |x| x * d.to_f })
      old = loops.map { |l| l.vertices.map { |q| q.position } }
      up = old.map { |l| l.map { |q| q.offset(v) } }
      top = parent.add_face(up[0]); (old.size - 1).times { |i| top.loops << Loop.new(up[i + 1].map { |q| parent.vert(q) }) ; parent.link(top, top.loops.last) }
      old.each_with_index { |l, k| l.each_index { |i| parent.add_face([l[i - 1], l[i], up[k][i], up[k][i - 1]]) } }
    end
  end
  class Entities
    include Enumerable
    attr_reader :model, :list
    def initialize(m) @model = m; @list = []; @v = {}; @e = {} end
    def each(&b) @list.dup.each(&b) end
    def to_a; @list.dup end
    def length; @list.size end
    def key(p) p.f.map { |x| (x * 500).round } end
    def vert(p)
      p = Geom::Point3d.new(*p.to_a) unless p.is_a?(Geom::Point3d); k = key(p)
      [0, -1, 1].each { |a| [0, -1, 1].each { |b| [0, -1, 1].each { |c| v = @v[[k[0]+a, k[1]+b, k[2]+c]]; return v if v && v.position == p } } }
      @v[k] = Vertex.new(p)
    end
    def ek(a, b) [a.object_id, b.object_id].sort end
    def edge(a, b) @e[ek(a, b)] end
    def put(x) x.model = @model; x.parent = self; x.layer = @model.layers[0] unless x.layer; @list << x; @model.touch; x end
    def add_edge(a, b) edge(a, b) || (e = put(Edge.new(a, b)); @e[ek(a, b)] = e) end
    def link(f, l) l.vertices.each_index { |i| e = add_edge(l.vertices[i - 1], l.vertices[i]); e.faces << f unless e.faces.include?(f) } end
    def add_line(a, b) add_edge(vert(a), vert(b)) end
    def add_face(*pts)
      pts = pts[0] if pts.size == 1
      vs = pts.map { |p| vert(p) }
      raise ArgumentError, 'Duplicate points in array' if vs.uniq.size != vs.size
      f = Face.new; f.loops = [Loop.new(vs)]
      raise ArgumentError, 'Points are not planar' if vs.size < 3
      n = begin f.normal.to_a rescue [Float::NAN] end
      raise ArgumentError, 'Points are not planar' if n[0].nan?
      o = vs[0].position.f
      raise ArgumentError, 'Points are not planar' if vs.any? { |v| v.position.f.zip(o, n).sum { |a, b, c| (a - b) * c }.abs > 0.001 }
      old = grep(Face).find { |g| g.vertices.size == vs.size && (g.vertices - vs).empty? }
      return old if old
      out = grep(Face).find { |g| @hole_ok && false }
      _ = out
      put(f); link(f, f.loops[0]); f
    end
    attr_reader :active_section_plane
    def active_section_plane=(s) @active_section_plane = s; @model.doi end
    def them_phu(x) x.model = @model; x.parent = self; x.instance_variable_set(:@layer, @model.layers.first); @list << x; @model.doi; x end
    def add_cline(a, b) them_phu(ConstructionLine.new(a, b)) end
    def add_cpoint(p) them_phu(ConstructionPoint.new(p)) end
    def add_text(t, p) them_phu(Text.new(t, p)) end
    def add_dimension_linear(a, b, v) them_phu(DimensionLinear.new(a, b, v)) end
    def add_section_plane(p) them_phu(SectionPlane.new(p)) end
    def add_group; d = Definition.new(@model, "Group##{@model.next}"); g = put(Group.new(d)); d.instances << g; g end
    def add_instance(d, t) i = put(ComponentInstance.new(d, t)); d.instances << i; i end
    def erase_entities(l)
      [l].flatten.each do |x|
        next if x.deleted?
        case x
        when Edge
          if x.faces.size == 2 && x.faces[0].normal.samedirection?(x.faces[1].normal) then merge(x)
          else x.faces.dup.each { |f| drop_face(f) }; drop_edge(x) end
        when Face
          host = grep(Face).find { |g| g != x && inside?(g, x) }
          drop_face(x)
          if host then host.loops << Loop.new(x.outer_loop.vertices.dup); link(host, host.loops.last) end
        else x.definition.instances.delete(x); x.kill; @list.delete(x) end
      end
      @model.touch
    end
    def inside?(g, x) g.loops.size == 1 && g.normal.parallel?(x.normal) && (a = g.outer_loop.vertices.map { |v| v.position.f }; b = x.outer_loop.vertices.map { |v| v.position.f }; (0..2).all? { |k| a.map { |p| p[k] }.min <= b.map { |p| p[k] }.min && a.map { |p| p[k] }.max >= b.map { |p| p[k] }.max }) end
    def drop_face(f) f.edges.each { |e| e.faces.delete(f) if e }; f.kill; @list.delete_if { |q| q.equal?(f) } end
    def drop_edge(e) @e.delete(ek(e.start, e.end)); e.kill; @list.delete_if { |q| q.equal?(e) } end
    def merge(x)
      a, b = x.faces; dir = ->(f) { f.loops.flat_map { |l| v = l.vertices; v.each_index.map { |i| [v[i - 1], v[i]] } } }
      da, db = dir[a], dir[b]
      sh = da.select { |p, q| db.any? { |r, s| r.equal?(q) && s.equal?(p) } }
      rest = (da + db).reject { |p, q| sh.any? { |r, s| (r.equal?(p) && s.equal?(q)) || (r.equal?(q) && s.equal?(p)) } }
      es = sh.map { |p, q| edge(p, q) }
      drop_face(b); a.edges.each { |e| e.faces.delete(a) if e }; es.each { |e| drop_edge(e) }
      ls = []
      until rest.empty?
        s = rest.shift; l = [s[1]]; cur = s[1]
        until cur.equal?(s[0]) do i = rest.index { |p, _| p.equal?(cur) }; cur = rest.delete_at(i)[1]; l << cur end
        ls << Loop.new(l)
      end
      sz = ->(l) { q = l.vertices.map { |v| v.position.f }; (0..2).sum { |k| q.map { |p| p[k] }.max - q.map { |p| p[k] }.min } }
      a.loops = ls.sort_by { |l| -sz[l] }; a.loops.each { |l| link(a, l) }
    end
    def clear!; @list.each { |x| x.definition.instances.delete(x) if x.respond_to?(:definition); x.kill }; @list.clear; @v.clear; @e.clear; @model.touch end
    def transform_by_vectors(vs, ds) vs.each_with_index { |v, i| q = v.position.offset(ds[i]); next if $bo_qua_nho && v.position == q; v.position = q } end
  end
  class Definition < Entity
    def description; '' end
    attr_reader :entities, :instances
    attr_accessor :name, :path
    def initialize(m, n) self.model = m; @name = n; @entities = Entities.new(m); @instances = [] end
    def count_instances; @instances.size end
    def bounds; b = Geom::BoundingBox.new; pts.each { |p| b.add(p) }; b end
    def pts; @entities.list.flat_map { |e| case e when Edge then e.vertices.map(&:position) when Face, Phu then [] else e.definition.pts.map { |p| p.transform(e.transformation) } end } end
    def save_as(p) c = Marshal.load(Marshal.dump([self])); (c[0].instance_variable_get(:@d) || c[0].instance_variable_set(:@d, {}))['GSU_ContributorsInfo'] = Dict.new('GSU_ContributorsInfo').tap { |x| x.h.merge!('LastModifiedByKey' => '', 'VersionKey' => 1000) } if $gsu_save_as; File.binwrite(p, Marshal.dump(c)); @path = p; true end
  end
  class Group < Drawing
    attr_reader :definition, :transformation, :name
    def initialize(d, t = Geom::Transformation.new) @definition = d; @transformation = t; @name = '' end
    def name=(n) @name = n; model.touch end
    def entities; @definition.entities end
    def transform!(t) @transformation = t * @transformation; model.touch end
    def make_unique; self end
    def bounds; b = Geom::BoundingBox.new; @definition.pts.each { |p| b.add(p.transform(@transformation)) }; b end
    def explode
      map = {}
      entities.list.each do |e|
        case e
        when Edge then n = parent.add_line(*e.vertices.map { |v| v.position.transform(@transformation) }); n.soft = e.soft?; n.smooth = e.smooth?
        when Face
          f = parent.add_face(e.outer_loop.vertices.map { |v| v.position.transform(@transformation) }); map[e] = f
          e.loops.drop(1).each { |l| f.loops << Loop.new(l.vertices.map { |v| parent.vert(v.position) }); parent.link(f, f.loops.last) }
          f.material = e.material || material
        end
      end
      entities.list.reject { |e| e.is_a?(Edge) || e.is_a?(Face) }.each { |g| n = parent.add_instance(g.definition, @transformation * g.transformation); n.material = g.material }
      erase!; map.values
    end
  end
  class ComponentInstance < Group; end
  Group.class_eval { }
  class Material < Entity
    attr_reader :name, :color, :alpha
    def initialize(m, n) self.model = m; @name = n; @color = Color.new(0,0,0); @alpha = 1.0 end
    def color=(c) @color = c end
    def alpha=(a) @alpha = a end
    def texture; nil end
  end
  class Layer < Entity
    attr_reader :name, :color, :page_behavior, :line_style, :folder
    def initialize(m, n) self.model = m; @name = n; @color = Color.new(9, 9, 9); @page_behavior = 0; @an = false end
    def visible?; !@an end
    def visible=(v) @an = !v; model.doi end
    def color=(c) @color = c; model.doi end
    def ==(o) o.respond_to?(:name) && o.respond_to?(:page_behavior) && name == o.name end # Layer định nghĩa riêng ==
    alias eql? ==
    def hash; name.hash end
    def kill; super unless $layer_cu_con_song end
  end
  class List
    include Enumerable
    def initialize(m, k) @m, @k = m, k; @l = [] end
    def each(&b) @l.each(&b) end
    def [](i) i.is_a?(Integer) ? (@k == Layer && i.zero? ? Sketchup.moc_dung_lai(:layer, @l[0]) : @l[i]) : @l.find { |x| x.name == i } end
    def folders; [] end
    def add(n) self[n] || (@l << @k.new(@m, n); @l.last) end
    def purge_unused; end
    def load(p)
      @m.touch
      old = @l.find { |d| d.path == p }; return old if old # như bản trước 2023
      d = Marshal.load(File.binread(p))[0]; d.instances.clear; d.path = p
      gan = lambda { |df| df.model = @m; df.entities.instance_variable_set(:@model, @m); df.entities.list.each { |e| e.model = @m; e.layer = @m.layers[0]; e.material = @m.materials.add(e.material.name) if e.material; gan[e.definition] if e.respond_to?(:definition) } }
      gan[d]; @l << d; d
    end
  end
  class Selection; include Enumerable; def initialize; @s = [] end; def each(&b) @s.each(&b) end; def add(*a) @s |= a.flatten end; def clear; @s = [] end end
  class AppObserver; end
  Camera = Struct.new(:eye, :target, :up, :perspective) do
    attr_accessor :height
    attr_writer :fov, :aspect_ratio
    def perspective?; perspective != false end
    def is_2d?; false end
    def fov; @fov || 35.0 end
    def fov_is_height?; true end
    def aspect_ratio; @aspect_ratio || 0.0 end
    def image_width; 0.0 end
    def description; '' end
  end
  # ---- Trạng thái ngoài hình học ----
  # Năm nhóm tùy chọn, khóa và giá trị lấy từ SketchUp 22.0.316 thật (ket_qua_sketchup_that/buoc_1_lan_2/soi_don_vi.json)
  TUY_CHON = { 'UnitsOptions' => { 'LengthPrecision' => 0, 'LengthFormat' => 0, 'LengthUnit' => 2, 'LengthSnapEnabled' => true, 'LengthSnapLength' => 0.03937007874015748, 'AnglePrecision' => 1, 'AngleSnapEnabled' => true, 'SnapAngle' => 15.0, 'SuppressUnitsDisplay' => false, 'ForceInchDisplay' => false, 'AreaUnit' => 4, 'VolumeUnit' => 4, 'AreaPrecision' => 2, 'VolumePrecision' => 2 },
                  'PageOptions' => { 'ShowTransition' => true, 'TransitionTime' => 2.0 },
                  'SlideshowOptions' => { 'LoopSlideshow' => true, 'SlideTime' => 1.0 },
                  'NamedOptions' => {},
                  'PrintOptions' => { 'PrintWidth' => 8.5, 'PrintHeight' => 11.0, 'ComputeSizeFromScale' => false, 'SizeInPrint' => 1.0, 'SizeInModel' => 1.0, 'VectorMode' => false, 'FitToPage' => true, 'NumberOfPages' => 1, 'LineWeight' => 0.5, 'PixelsPerInch' => 150.0, 'SectionSlice' => false, 'ModelExtents' => true, 'PrintQuality' => 0, 'ScaleAdjustment' => 1.0, 'QualityAdjustment' => 1.0 } }.freeze
  class Bang # rendering options, shadow info, một nhóm đơn vị
    include Enumerable
    attr_reader :name, :h
    def initialize(m, n, h) @m, @name, @h = m, n, h end
    # @loi_duyet, @loi_size, @sz: cố ý làm API hỏng hoặc trả sai
    def each_pair(&b) raise @loi_duyet, 'each_pair hỏng' if @loi_duyet; @h.each_pair(&b) end
    def each(&b) each_pair(&b) end
    def [](k) @h[k] end
    def size; raise @loi_size, 'size hỏng' if @loi_size; @sz.nil? ? @h.size : (@sz == :nil ? nil : @sz) end
    def []=(k, v) @h[k] = v; @m.doi end
  end
  class Style < Entity; attr_accessor :name, :description; def initialize(m, n) self.model = m; @name = n; @description = '' end end
  class Styles
    include Enumerable
    attr_accessor :active_style_changed
    def initialize(m) @m = m; @l = [Style.new(m, 'Mặc định')]; @chon = 0; @active_style_changed = false end
    def each(&b) @l.each(&b) end
    def selected_style; Sketchup.moc_dung_lai(:style, @l[@chon]) end
    def selected_style=(s) @chon = @l.index(s); @m.doi end
    def them(n) @l << Style.new(@m, n); @m.doi end
  end
  class Axes; attr_accessor :to_a; def initialize; @to_a = [Geom::Point3d.new(0,0,0), Geom::Vector3d.new(1,0,0), Geom::Vector3d.new(0,1,0), Geom::Vector3d.new(0,0,1)] end end
  class Page < Entity
    attr_accessor :name, :description, :camera, :delay_time, :transition_time, :style, :layers, :hidden_entities
    def initialize(m, n) self.model = m; @name = n; @description = ''; @delay_time = @transition_time = -1.0; @camera = m.active_view.camera.dup; @style = m.styles.selected_style; @layers = [] end
    def include_in_animation?; true end
    def layer_folders; [] end
    def rendering_options; model.rendering_options end
    def shadow_info; model.shadow_info end
    def axes; model.axes end
    TrangThaiCo = %i[use_axes? use_camera? use_hidden_geometry? use_hidden_objects? use_hidden_layers? use_rendering_options? use_section_planes? use_shadow_info? use_style?].freeze
    TrangThaiCo.each { |k| define_method(k) { true } }
  end
  class Pages
    include Enumerable
    attr_reader :selected_page
    def initialize(m) @m = m; @l = [] end
    def each(&b) @l.each(&b) end
    def size; @l.size end
    def add(n) @l << Page.new(@m, n); @selected_page ||= @l.last; @m.doi; @l.last end
    def erase(p) @l.delete(p); @selected_page = nil if @selected_page == p; @m.doi end
    def selected_page=(p) @selected_page = p; @m.doi end
  end
  # Đối tượng phụ
  class Phu < Drawing; def bounds; Geom::BoundingBox.new.add(Geom::Point3d.new(0,0,0)) end end
  class ConstructionLine < Phu; attr_accessor :start, :end, :stipple; def initialize(a, b) @start, @end, @stipple = a, b, '-' end; def position; @start end; def direction; @start.vector_to(@end) end end
  class ConstructionPoint < Phu; attr_accessor :position; def initialize(p) @position = p end end
  class Text < Phu; attr_accessor :text, :point, :vector, :leader_type, :arrow_type, :line_weight; def initialize(t, p) @text, @point = t, p; @vector = Geom::Vector3d.new(1,0,0); @leader_type = @arrow_type = @line_weight = 1 end; def display_leader?; true end end
  class Dimension < Phu; attr_accessor :text, :arrow_type end
  class DimensionLinear < Dimension; attr_accessor :start, :end, :offset_vector, :text_position; def initialize(a, b, v) @start, @end, @offset_vector = [nil, a], [nil, b], v; @text = ''; @arrow_type = 1; @text_position = 0 end end
  class DimensionRadial < Dimension; attr_accessor :leader_break_point, :leader_points end
  class Image < Phu; attr_accessor :path, :transformation, :width, :height end
  class SectionPlane < Phu; attr_accessor :get_plane, :name, :symbol; def initialize(p) @get_plane = p; @name = ''; @symbol = '' end; def active?; parent.active_section_plane.equal?(self) end end
  class View
    attr_accessor :camera, :model
    def invalidate; self end
    def write_image(o) Anh.ve(model, camera, o[:filename]); true end
  end
  class Model < Entity
    attr_reader :materials, :layers, :definitions, :selection, :active_view, :styles, :pages, :rendering_options, :shadow_info, :options, :axes, :name, :description
    # [1.4.1, S-5] SketchUp thật trên Windows trả đường dẫn bằng dấu \, dù được đưa vào bằng dấu / (dò API lần 2, lệnh 1).
    # Không bao giờ trả lại nguyên chuỗi đầu vào
    def path; @path.tr('/', '\\') end
    def entities; Sketchup.moc_dung_lai(:entities, @entities) end
    def active_layer; @layers.first end
    def georeferenced?; @geo || false end
    attr_writer :geo
    def name=(v) @name = v; doi end
    def description=(v) @description = v; doi end
    # Đổi trạng thái: SketchUp thật có bật modified? hay không thì chưa biết, nên thử cả hai
    def doi; @mod = true unless $khong_bat_co end
    def initialize
      @path = ''; @n = 0; @layers = List.new(self, Layer); @layers.add('Layer0'); @materials = List.new(self, Material); @definitions = List.new(self, Definition)
      @entities = Entities.new(self); @selection = Selection.new; @active_view = View.new; @active_view.model = self
      @active_view.camera = Camera.new(Geom::Point3d.new(-9, -9, 9), Geom::Point3d.new(0, 0, 0), Geom::Vector3d.new(0, 0, 1), true)
      @name = @description = ''; @styles = Styles.new(self); @pages = Pages.new(self); @axes = Axes.new
      @rendering_options = Bang.new(self, 'ro', 'RenderMode' => 2, 'DisplayFog' => false, 'BackgroundColor' => Color.new(255, 255, 255), 'EdgeType' => 0)
      @shadow_info = Bang.new(self, 'si', 'DisplayShadows' => false, 'Latitude' => 10.8, 'ShadowTime' => Time.at(1_000_000))
      @options = TUY_CHON.map { |t, h| Bang.new(self, t, h.dup) }
      Sketchup.dat_san(self) if ENV['LQD_META'] # chạy lại bài cũ với model giống template gốc hơn
      @mod = false
    end
    def next; @n += 1 end
    def touch; @mod = true end
    def modified?; @mod end
    def active_entities; @entities end
    def select_tool(_) end
    def bounds; b = Geom::BoundingBox.new; @entities.each { |e| case e when Edge then e.vertices.each { |v| b.add(v.position) } when Group then b.add(e.bounds) end }; b end
    def valid?; !@x end
    def active_path; $dang_sua_group ? [1] : nil end
    # Model bị thay hoặc đóng: mọi tham chiếu cũ hết hiệu lực, file được nhả
    def huy; @x = true; @layers.each(&:kill); @styles.each(&:kill); @entities.list.each(&:kill) end
    def close(_) $goi << :close; raise $loi_khi_dong if $loi_khi_dong; ($da_dong ||= []) << self; huy; mm = Model.new; ($template.call(mm); mm.instance_variable_set(:@mod, false)) if $template; Sketchup.dat(mm, 'onNewModel'); $tra_ve_close end
    LOAD_STATUS_SUCCESS = 0
    LOAD_STATUS_SUCCESS_MORE_RECENT = 1
    # $loi_save: nhận đường dẫn, trả về giá trị thay cho true
    def save(p)
      $goi << :save
      return $loi_save.call(p) if $loi_save
      raise 'ghi de' if File.exist?(p)
      @path = p; @mod = false; File.binwrite(p, Marshal.dump(self)); File.binwrite(p.sub(/\.skp\z/i, '.skb'), ''); true
    end
    def tools; Struct.new(:active_tool_name).new($cong_cu || 'SelectionTool') end
    # Đang sửa mà chưa có từ điển này thì SketchUp thêm vào, không bật cờ sửa. $gsu_moi: đổi nội dung thêm vào
    def them_gsu
      return unless @mod && !(@d && @d['GSU_ContributorsInfo'])
      (@d ||= {})['GSU_ContributorsInfo'] = Dict.new('GSU_ContributorsInfo').tap { |x| x.h.merge!($gsu_moi || { 'LastModifiedByKey' => '', 'VersionKey' => 1000 }) }
    end
    def save_copy(p) $goi << :save_copy; raise 'Model must be saved before copying.' if @path.empty?; return false if $save_copy_hong && $save_copy_hong.call(p); them_gsu unless $khong_them_gsu; $khi_luu.call(self, p) if $khi_luu; if $ghi_rac && $ghi_rac.call(p) then File.binwrite(p, 'rac' * 99); return true end; raise 'ghi de' if File.exist?(p) && !File.writable?(p); s = @snap; @snap = nil; File.binwrite(p, Marshal.dump(self)); @snap = s; true end
    def mo(p) @path = p; @mod = false; @selection = Selection.new end
    # Hoàn tác: chụp trạng thái biến của mọi đối tượng, giữ nguyên danh tính Ruby
    def start_operation(*)
      raise 'thao tác lồng nhau' if @snap
      s = {}.compare_by_identity
      go = lambda do |o|
        next if s.key?(o) || o.is_a?(Model)
        case o
        when Array then s[o] = o.dup; o.each(&go)
        when Hash then s[o] = o.dup; o.each { |k, v| go[k]; go[v] }
        when Entity, Entities, List, Dict, Loop, Selection
          s[o] = o.is_a?(Loop) ? o.vertices.dup : o.instance_variables.map { |i| [i, o.instance_variable_get(i)] }
          o.is_a?(Loop) ? go[o.vertices] : s[o].each { |_, v| go[v] }
        end
      end
      [@entities, @materials, @layers, @definitions].each(&go); @snap = s
    end
    def commit_operation; @snap = nil; true end
    def abort_operation
      @snap.each { |o, v| case o when Array then o.replace(v) when Hash then o.replace(v) when Loop then nil else (o.instance_variables - v.map(&:first)).each { |i| o.remove_instance_variable(i) }; v.each { |i, x| o.instance_variable_set(i, x) } end }
      @snap = nil; true
    end
    def raytest(a)
      o, d = a[0].f, a[1].to_a; best = nil
      go = lambda do |ents, t, path|
        ents.list.each do |e|
          if e.is_a?(Group) then go[e.entities, t * e.transformation, path + [e]]
          elsif e.is_a?(Face)
            p = e.outer_loop.vertices.map { |v| t.pt(v.position.f) }; n = t.vec(e.normal.to_a); dn = n.zip(d).sum { |x, y| x * y }
            next if dn.abs < 1e-9
            k = n.zip(p[0], o).sum { |x, y, z| x * (y - z) } / dn; next if k < 1e-6 || (best && best[0] <= k)
            q = (0..2).map { |i| o[i] + d[i] * k }; ax = (0..2).max_by { |i| n[i].abs }; u, w = [0, 1, 2] - [ax]
            hit = p.each_index.count { |i| s, r = p[i - 1], p[i]; (s[w] > q[w]) != (r[w] > q[w]) && q[u] < s[u] + (r[u]-s[u])*(q[w]-s[w])/(r[w]-s[w]) }.odd?
            best = [k, q, path + [e]] if hit
          end
        end
      end
      go[@entities, Geom::Transformation.new, []]
      best && [Geom::Point3d.new(*best[1]), best[2]]
    end
  end
  class InputPoint; def valid?; false end end
  class SketchupExtension2; end
  class << self
    attr_accessor :status_text, :vcb_label, :vcb_value
    def that; @m ||= Model.new end # model thật, không qua lớp dùng chung
    def active_model; that; $dung_lai_doi_tuong ? (@uy ||= Uy.new(@m)).tap { |u| u.__setobj__(@m) } : @m end
    # Ba từ điển SketchUp đặt sẵn. Khóa và kiểu lấy từ template gốc của SketchUp 2022
    def dat_san(m)
      { 'temp' => { 'temp' => 0 }, 'GSU_ContributorsInfo' => { 'LastModifiedByKey' => '95561946-a27c-4be6-8d08-2d6cbb36ab23', 'VersionKey' => 1000 },
        'GeoReference' => { 'GeoReferenceNorthAngle' => 0.1557307335588798, 'Latitude' => 40.018309, 'LocationSource' => 'Manual', 'Longitude' => -105.242139,
                            'ModelTranslationX' => -18871519.616960514, 'ModelTranslationY' => -174402260.58333763, 'UsesGeoReferencing' => false } }.each { |t, h| (m.instance_variable_get(:@d) || m.instance_variable_set(:@d, {}))[t] = Dict.new(t).tap { |x| x.h.merge!(h) } }
    end
    # $dung_lai_moc: các loại mốc mà SketchUp giả lập dùng lại cho mọi model, vẫn còn hiệu lực
    def moc_dung_lai(k, that)
      return that unless $dung_lai_moc && $dung_lai_moc.include?(k)
      ((@uy_moc ||= {})[k] ||= Uy.new(that)).tap { |u| u.__setobj__(that) }
    end
    # Đối tượng dùng lại trỏ ngay sang model mới, nên không lúc nào hết hiệu lực
    def cap_nhat_moc(m)
      return unless $dung_lai_moc && @uy_moc
      m.layers[0]; m.styles.selected_style; m.entities
    end
    # $su_kien: :khong (không báo), :doi (báo hai lần), Integer n (đến trễ n nhịp)
    def bao_su_kien(sk)
      m = active_model
      gui = -> { (@qs || []).dup.each { |o| o.send(sk, m) } }
      case $su_kien
      when :khong then nil
      when :doi then 2.times { gui.call }
      when Integer then UI::Q.insert([$su_kien, UI::Q.size].min, gui)
      else gui.call
      end
    end
    def dat(m, sk) (@mo = (@mo || []).select(&:valid?)) << m; @m = m; cap_nhat_moc(m); bao_su_kien(sk); active_model end
    # Người dùng tạo model mới hoặc mở model (đường dẫn p)
    def moi(p = nil)
      @m.huy if @m && !$nhieu_cua_so
      m = Model.new; m.instance_variable_set(:@path, p) if p
      dat(m, p && !p.empty? ? 'onOpenModel' : 'onNewModel')
    end
    def open_file(p, **_) $goi << :open_file; m = Marshal.load(File.binread(p)); @m.huy if @m; m.mo(p); $khi_mo.call(m, p) if $khi_mo; dat(m, 'onOpenModel'); $ma_mo.nil? ? 0 : $ma_mo end
    def dang_mo; (@mo = (@mo || []).select(&:valid?)).map { |m| m.instance_variable_get(:@path) } end
    def add_observer(o) (@qs ||= []) << o; true end
    def remove_observer(o) (@qs || []).delete(o); true end
    def quan_sat; @qs || [] end
    def version; '22.0.316' end
    def temp_dir; Dir.tmpdir end
    def find_support_file(_) $thu_muc_plugins end
    def read_default(_, _, d = nil) d end
    def write_default(*) raise 'Không được ghi registry' end
    def save_thumbnail(*) false end
    def register_extension(e, _) (@x ||= []) << e end
    def extensions; @x || [] end
  end
end
class SketchupExtension; attr_reader :name; attr_accessor :version, :description; def initialize(n, p) @name, @p = n, p end; def loaded?; true end end
module UI
  Q = []
  class HtmlDialog; STYLE_DIALOG = 0 end
  class Command; attr_accessor :tooltip, :status_bar_text, :small_icon, :large_icon; def initialize(*) end end
  class Toolbar; def initialize(*) end; def add_item(*) end; def restore; end; def show; end end
  class << self
    def messagebox(t, *) puts "[HỘP] #{t}"; 1 end
    def inputbox(*) raise 'inputbox thật bị gọi' end
    def beep; end
    def menu(*) @mn ||= Class.new { def add_item(*) end }.new end
    def start_timer(_, _ = false, &b) Q << b; Q.size end
    def chay_het; Q.shift.call until Q.empty? end
  end
end
def file_loaded?(*) false end
def file_loaded(*) end
# Vẽ khung dây ra PNG thật để kiểm liên kết ảnh
module Anh
  W, H = 800, 550
  def self.ve(m, c, f)
    buf = Array.new(H) { "\xFF".b * W }
    t, z = c.target.f, c.eye.vector_to(c.target).normalize!
    x = (z * c.up).normalize!; y = x * z; k = H / c.height.to_f
    pr = ->(p) { d = p.zip(t).map { |a, b| a - b }; [(W / 2 + d.zip(x.to_a).sum { |a, b| a * b } * k).round, (H / 2 - d.zip(y.to_a).sum { |a, b| a * b } * k).round] }
    go = lambda do |ents, tr|
      ents.list.each do |e|
        if e.is_a?(Sketchup::Group) then go[e.entities, tr * e.transformation]
        elsif e.is_a?(Sketchup::Edge) && !e.soft?
          (x0, y0), (x1, y1) = e.vertices.map { |v| pr[tr.pt(v.position.f)] }
          n = [(x1 - x0).abs, (y1 - y0).abs, 1].max
          (0..n).each { |i| a = x0 + (x1 - x0) * i / n; b = y0 + (y1 - y0) * i / n; buf[b].setbyte(a, 40) if a.between?(0, W - 1) && b.between?(0, H - 1) }
        end
      end
    end
    go[m.entities, Geom::Transformation.new]
    ch = ->(n, d) { [d.bytesize].pack('N') + n + d + [Zlib.crc32(n + d)].pack('N') }
    File.binwrite(f, "\x89PNG\r\n\x1A\n".b + ch['IHDR', [W, H, 8, 0, 0, 0, 0].pack('NNCCCCC')] + ch['IDAT', Zlib.deflate(buf.map { |r| "\0".b + r }.join)] + ch['IEND', ''.b])
  end
end
$LOADED_FEATURES << 'sketchup.rb' << 'extensions.rb'
module Kernel
  alias req_goc require
  def require(f) %w[sketchup.rb extensions.rb].include?(f) ? true : req_goc(f) end
end

# [1.4.1, S-5] Trên Windows, mọi hàm file nhận cả hai kiểu dấu. Máy chạy giả lập là Linux nên phải đổi trước khi gọi.
# Định nghĩa đè thẳng, không prepend, để bài thử vẫn thay được từng hàm
def gach(p) p.to_s.tr('\\', '/') end # cho bài thử: đọc đường dẫn mà không phụ thuộc kiểu dấu
class << File
  %i[lstat exist? file? directory? size size? readable? writable? stat delete unlink chmod open binread read basename dirname].each do |t|
    g = :"goc_#{t.to_s.delete('?')}#{'_h' if t.to_s.end_with?('?')}"
    alias_method g, t
    define_method(t) do |*a, **k, &b|
      a = a.map { |x| x.is_a?(String) && x.include?('\\') ? x.tr('\\', '/') : x }
      k.empty? ? send(g, *a, &b) : send(g, *a, **k, &b)
    end
  end
end

# Windows: không xóa được file đang mở
module KhoaFile
  def self.kiem(ds) ds.map { |f| gach(f) }.each { |f| raise Errno::EACCES, f if $cam_xoa && $cam_xoa.call(f.to_s); raise Errno::EACCES, f if !$khong_khoa_file && Sketchup.dang_mo.include?(f.to_s) } end
  def delete(*f) KhoaFile.kiem(f); super end
  def unlink(*f) KhoaFile.kiem(f); super end
  # File đang mở bị khóa ghi
  def open(f, m = 'r', *a, **k, &b) raise Errno::EACCES, f.to_s if (m.is_a?(String) ? m =~ /[wa+]/ : (m & 3) != 0) && Sketchup.dang_mo.include?(gach(f)); k.empty? ? super(f, m, *a, &b) : super(f, m, *a, **k, &b) end
end
File.singleton_class.prepend(KhoaFile)
# [1.4.1, S-2, S-6] Console như trong SketchUp thật: write gọi được, puts là hàm riêng (NoMethodError khi gọi $stdout.puts).
# Kernel#puts vẫn dùng được, như đã thấy ở Ruby Console thật
module Sketchup
  class Console
    def initialize(io) @io = io end
    def write(*a) raise $console_hong if $console_hong; ($con_ghi ||= []) << a.join if $con_ghi; @io.write(*a) end
    def flush; @io.flush; self end
    def sync; true end
    def sync=(_) end
    def tty?; false end
    private

    def puts(*a) a = [''] if a.empty?; a.flatten.each { |x| write(x.to_s.end_with?("\n") ? x.to_s : "#{x}\n") }; nil end
    def print(*a) write(*a); nil end
  end
end
$stdout = Sketchup::Console.new(STDOUT)
