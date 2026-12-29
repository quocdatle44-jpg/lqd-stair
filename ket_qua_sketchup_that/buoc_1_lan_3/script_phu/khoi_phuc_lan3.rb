# encoding: UTF-8
# Trả lại template và extension đúng như cau_hinh_lan3.json
require 'json'
require 'digest'

bam = lambda do
  goc = Dir.glob('C:/Program Files/SketchUp/SketchUp 2022/Resources/**/Templates/*.skp') + Dir.glob(File.join(ENV['APPDATA'].dup.force_encoding('UTF-8').tr('\\', '/'), 'SketchUp/SketchUp 2022/SketchUp/Templates/*.skp'))
  goc.sort.map { |f| [f, Digest::SHA256.file(f).hexdigest] }.to_h
end
c = JSON.parse(File.read('C:/Temp/LQD_KETQUA/cau_hinh_lan3.json', encoding: 'UTF-8'))
bat = c['extension'].select { |e| e['bat'] }.map { |e| e['ten'] }
loi = []
Sketchup.extensions.to_a.each do |e|
  next unless bat.include?(e.name.to_s) && !e.load_on_start?
  begin
    e.check
  rescue StandardError, LoadError, SyntaxError => x
    loi << [e.name.to_s, x.message]
  end
end
Sketchup.template = c['template']
nay = Sketchup.extensions.map { |e| [e.name.to_s, e.load_on_start?] }
sai = c['extension'].reject { |e| nay.include?([e['ten'], e['bat']]) }.map { |e| e['ten'] }
File.open('C:/Temp/LQD_KETQUA/khoi_phuc_lan3.json', 'wb') { |f| f.write(JSON.pretty_generate('template' => Sketchup.template.to_s, 'dung_template' => Sketchup.template.to_s == c['template'], 'extension_con_lech' => sai, 'file_template_nguyen' => bam.call == c['sha_template'], 'loi' => loi, 'dang_bat' => nay.count { |_, b| b })) }
puts "XONG. Template: #{Sketchup.template}. Con lech: #{sai.size}. Loi: #{loi.size}. File template nguyen: #{bam.call == c['sha_template']}"
