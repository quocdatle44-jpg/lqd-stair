# encoding: UTF-8
# LQD BASE 1.4.2: công cụ chụp chuẩn cho LQD_Stair 1.30.1 nguyên gốc.
# Chạy trong Ruby Console: load 'C:/LQD_BASE_1.4.2/chay.rb'
# Không phải extension. Không chép vào thư mục Plugins.
if defined?(LQD_Stair) && LQD_Stair.respond_to?(:build_stair)
  unless defined?(LqdBase) && LqdBase.respond_to?(:bang_lenh)
    ma = File.join(File.dirname(__FILE__.dup.force_encoding('UTF-8').tr('\\', '/')), 'ma')
    %w[cua_ra ghi gsu trang_thai chu_ky chup_trang_thai moi_truong mat_bang danh_sach giao_dien model_dau tep_tam api_model vong_doi bien_plugin
       thu_moi_truong thuc_hien sig02 bao_cao chot_lenh_2 cong_khai dieu_phoi].each { |f| require File.join(ma, "#{f}.rb") }
  end
  LqdBase.bang_lenh unless defined?(LQD_GIA_LAP)
else
  UI.messagebox('Chưa thấy plugin LQD_Stair. Hãy cài bản 1.30.1 gốc, khởi động lại SketchUp rồi chạy lại.')
end
