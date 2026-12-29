# encoding: UTF-8
# Chỉ đọc: các nhóm tùy chọn của model và số mục trong từng nhóm
m = Sketchup.active_model
r = m.options.map { |p| [p.name, { 'size' => (p.size rescue 'loi'), 'keys' => (p.keys rescue 'loi'), 'each_pair' => (a = []; p.each_pair { |k, v| a << [k.to_s, v.class.name, v.to_s[0, 60]] }; a) }] }.to_h
r = { 'nhom' => r, 'so_nhom' => m.options.count, 'modified' => m.modified? }
File.open('C:/Temp/LQD_KETQUA/soi_don_vi.json', 'wb') { |f| f.write(JSON.pretty_generate(r)) }
puts 'XONG'
