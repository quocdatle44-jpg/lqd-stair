# encoding: UTF-8
# Lưu kết quả lệnh 1, lần chạy thứ hai. Chỉ đọc, không đụng vào model, không thuộc bộ công cụ BASE.
m = Sketchup.active_model
td = begin
  (m.attribute_dictionaries || []).map { |d| [d.name, d.keys.map { |k| [k, d[k].class.name, d[k].to_s[0, 80]] }] }
rescue StandardError => e
  "KHONG DOC DUOC: #{e.message}"
end
File.open('C:/Temp/LQD_KETQUA/buoc1_lan2.json', 'wb') do |f|
  f.write(JSON.pretty_generate('may' => LqdBase::MoiTruong.thong_tin, 'ket_qua' => LqdBase.moi_truong_do, 'dang_chay' => LqdBase.dang_chay,
                               'model_dang_mo' => { 'path' => m.path.to_s, 'modified' => m.modified?, 'tu_dien' => td, 'xet' => LqdBase::ModelDau.xet(m) }))
end
puts 'DA LUU'
