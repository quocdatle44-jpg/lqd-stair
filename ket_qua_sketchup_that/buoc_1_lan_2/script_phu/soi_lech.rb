# encoding: UTF-8
# Chỉ đọc: vì sao ModelDau.khop? trả về false. Lấy dấu model rồi so lại ngay, và so lại sau 3 giây. Không sửa, không đóng.
$soi = {}
D3 = LqdBase::ModelDau unless defined?(D3)
$soi_so = lambda do |ten, c|
  m = Sketchup.active_model
  r = { 'equal' => m.equal?(c[:doi_tuong]), 'object_id' => [c[:doi_tuong].object_id, m.object_id], 'loai_on_dinh' => c[:loai] }
  r['moc'] = LqdBase::Moc::LOAI.keys.map do |k|
    o = c[:moc].instance_variable_get(:@giu)[k]; n = LqdBase::Moc::LOAI[k].call(m)
    [k, { 'cung' => c[:moc].cung?(k, m), 'equal' => o.equal?(n), 'bang' => (o == n), 'valid' => (o.respond_to?(:valid?) ? o.valid? : 'khong co ham'), 'lop' => o.class.name }]
  end.to_h
  t = LqdBase::TrangThai.doc(m, true)
  s = LqdBase::TrangThai.so(c[:tt], t)
  r['doi'] = s[:doi].map { |k| [k, c[:tt][k].to_s == t[k].to_s ? 'chuoi giong nhau' : 'khac', [c[:tt][k], t[k]].map { |x| x.is_a?(Array) && x.size > 12 ? 'dai' : x.to_s[0, 400] }, (c[:tt][k].is_a?(Array) && t[k].is_a?(Array) ? c[:tt][k].zip(t[k]).reject { |a, b| a == b }.first(6).map(&:to_s) : nil)] }
  r['khong_doc'] = s[:khong_doc]
  r['thuoc_tinh'] = begin; c[:thuoc_tinh] == D3.thuoc_tinh_model(m); rescue StandardError, NotImplementedError => e; "#{e.class}: #{e.message}"; end
  r['khop'] = D3.khop?(c)
  r['modified'] = m.modified?
  $soi[ten] = r
rescue StandardError, NotImplementedError => e
  $soi[ten] = { 'LOI' => "#{e.class}: #{e.message}", 'vet' => e.backtrace.first(5) }
ensure
  File.open('C:/Temp/LQD_KETQUA/soi_lech.json', 'wb') { |f| f.write(JSON.pretty_generate($soi)) }
end
$soi_c = D3.dau(Sketchup.active_model)
$soi_so.call('so_ngay', $soi_c)
UI.start_timer(3, false) { $soi_so.call('sau_3_giay', $soi_c); $soi['hien_tai'] = D3.xet(Sketchup.active_model); $soi_so.call('lan_cuoi', $soi_c); puts 'SOI XONG' }
