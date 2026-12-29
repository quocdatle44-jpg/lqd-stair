# encoding: UTF-8
# Chỉ đọc. Lưu trạng thái model và, nếu có, kết quả lệnh 1. Không thuộc bộ công cụ BASE.
# Lần gọi đầu ghi buoc1_lan3_truoc.json, các lần sau ghi buoc1_lan3_sau.json, sau2...
require 'json'
require 'digest'
x = lambda { |&b| begin; b.call; rescue StandardError, NotImplementedError => e; "KHONG DOC DUOC: #{e.class}: #{e.message}"; end }
m = Sketchup.active_model
co = defined?(LqdBase) && LqdBase.respond_to?(:moi_truong_do)
d = 'C:/Temp/LQD_KETQUA/'
ten = %w[truoc sau sau2 sau3 sau4].map { |t| "#{d}buoc1_lan3_#{t}.json" }.find { |f| !File.exist?(f) }
cc = 'C:/Temp/LQD_BASE_1.3.1/'
nd = { 'luc' => Time.now.to_s, 'sketchup' => Sketchup.version, 'ruby' => RUBY_VERSION, 'he_dieu_hanh' => x.call { Sketchup.platform.to_s }, 'pid' => Process.pid,
       'object_id_model' => m.object_id, 'path' => m.path.to_s, 'modified' => m.modified?, 'so_doi_tuong' => m.entities.size,
       'tu_dien' => x.call { (m.attribute_dictionaries || []).map { |t| [t.name, t.keys.map { |k| [k, t[k].class.name, t[k].to_s[0, 80]] }] } },
       'nhom_tuy_chon' => x.call { m.options.map { |p| [p.name, p.size] } },
       'extension_da_nap' => x.call { Sketchup.extensions.select(&:loaded?).map { |e| e.name.to_s } },
       'sha_cong_cu' => Dir.glob("#{cc}{chay.rb,ma/*.rb,goc/*}").sort.map { |f| [f.sub(cc, ''), Digest::SHA256.file(f).hexdigest] }.to_h,
       'dang_chay' => co ? LqdBase.dang_chay : nil, 'ket_qua' => co ? LqdBase.moi_truong_do : nil,
       'xet' => co ? x.call { LqdBase::ModelDau.xet(m) } : nil }
File.open(ten, 'wb') { |f| f.write(JSON.pretty_generate(nd)) }
puts "DA LUU #{ten}"
