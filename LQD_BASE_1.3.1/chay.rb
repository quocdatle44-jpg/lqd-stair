# encoding: UTF-8
# LQD BASE: công cụ chụp chuẩn cho LQD_Stair 1.30.1 nguyên gốc.
# Chạy trong Ruby Console: load 'C:/LQD_BASE/chay.rb'
# Không phải extension. Không chép vào thư mục Plugins.
if defined?(LQD_Stair) && LQD_Stair.respond_to?(:build_stair)
  unless defined?(LqdBase) && LqdBase.respond_to?(:bang_lenh)
    ma = File.join(File.dirname(__FILE__.dup.force_encoding('UTF-8').tr('\\', '/')), 'ma')
    %w[ghi moi_truong mat_bang danh_sach giao_dien chu_ky trang_thai model_dau so_huu thu_moi_truong thuc_hien sig02 bao_cao dieu_phoi].each { |f| require File.join(ma, "#{f}.rb") }
  end
  LqdBase.bang_lenh unless defined?(LQD_GIA_LAP)
else
  UI.messagebox('Chưa thấy plugin LQD_Stair. Hãy cài bản 1.30.1 gốc, khởi động lại SketchUp rồi chạy lại.')
end
