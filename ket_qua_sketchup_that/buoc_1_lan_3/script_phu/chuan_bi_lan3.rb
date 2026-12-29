# encoding: UTF-8
# Chuẩn bị chạy lại lệnh 1: ghi lại cấu hình cũ, chọn template gốc (Millimeters), tắt mọi extension trừ LQD_Stair.
# Không sửa file template, không đổi thư mục Plugins. Có hiệu lực ở lần mở SketchUp sau. Trả lại bằng khoi_phuc_lan3.rb
require 'json'
require 'digest'

bam = lambda do
  goc = Dir.glob('C:/Program Files/SketchUp/SketchUp 2022/Resources/**/Templates/*.skp') + Dir.glob(File.join(ENV['APPDATA'].dup.force_encoding('UTF-8').tr('\\', '/'), 'SketchUp/SketchUp 2022/SketchUp/Templates/*.skp'))
  goc.sort.map { |f| [f, Digest::SHA256.file(f).hexdigest] }.to_h
end
cu = 'C:/Temp/LQD_KETQUA/cau_hinh_lan3.json'
moi = Dir.glob('C:/Program Files/SketchUp/SketchUp 2022/Resources/**/Templates/Temp03b - AEC.skp').first
if File.exist?(cu)
  puts 'DUNG: da co cau_hinh_lan3.json, khong ghi de'
elsif moi.nil?
  puts 'DUNG: khong thay template goc'
else
  ds = Sketchup.extensions.map { |e| { 'ten' => e.name.to_s, 'ban' => e.version.to_s, 'bat' => e.load_on_start?, 'da_nap' => e.loaded? } }
  File.open(cu, 'wb') { |f| f.write(JSON.pretty_generate('template' => Sketchup.template.to_s, 'extension' => ds, 'sha_template' => bam.call, 'luc' => Time.now.to_s)) }
  if JSON.parse(File.read(cu, encoding: 'UTF-8'))['extension'].size == ds.size && !ds.empty?
    kq = Sketchup.extensions.select { |e| e.load_on_start? && e.name.to_s != 'LQD_Stair' }.map { |e| begin; [e.name.to_s, e.uncheck]; rescue StandardError => x; [e.name.to_s, x.message]; end }
    Sketchup.template = moi
    con = Sketchup.extensions.select(&:load_on_start?).map { |e| e.name.to_s }
    File.open('C:/Temp/LQD_KETQUA/chuan_bi_lan3.json', 'wb') { |f| f.write(JSON.pretty_generate('template' => Sketchup.template.to_s, 'tat' => kq, 'con_bat' => con)) }
    puts "XONG. Da tat #{kq.size}, con bat: #{con.join(', ')}. Template: #{Sketchup.template}"
  else
    puts 'DUNG: ghi cau hinh cu khong dat'
  end
end
