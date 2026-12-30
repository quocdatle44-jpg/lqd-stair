# encoding: UTF-8
# Phần dùng chung để chạy các bài cũ của 1.3.1 trên 1.4.0. Mỗi chỗ đổi kỳ vọng trong bài cũ có dấu [1.4.0] và lý do.
# Bài cũ gọi thẳng hàm mở, đóng mà không qua lượt chụp, nên cần một chỗ ghi nhật ký API; không có thì công cụ từ chối gọi.
$nk_thu = File.join(RA, 'nhat_ky_cua_bai_thu_su_kien.jsonl')
class << LqdBase::NhatKyApi; alias file_that file; def file; file_that || $nk_thu end end
# [1.4.0] Lệnh 1 luôn ghi thư mục bằng chứng KIEM_MOI_TRUONG_*, kể cả khi từ chối. "Không tạo thư mục" nay là không tạo LƯỢT
def so_luot(d) Dir.children(d).count { |x| x.start_with?('BASE_') } end
# [1.4.0] Mở, đóng model chỉ được trong một phiên có bộ quan sát, vì mỗi lần phải có đúng một sự kiện. Vào phiên và nhịp bằng tay
def vao_tay
  l = LqdBase
  l.ket_phien; Sketchup.moi; Sketchup.that.instance_variable_set(:@mod, false)
  l.xin_model_dau!; l.bat_dau_phien!; l.sang(:kiem); l.kiem_nghi!; l.instance_variable_set(:@trong, l.instance_variable_get(:@nghi)); l.sang(:trong)
end
# [1.4.0] Danh sách khác biệt đầy đủ nằm ở _mo_lai.json, hồ sơ chỉ ghi số lượng
def khac_biet_file(luot, id, k) LqdBase::Ghi.doc_json(File.join(luot.thu_muc(id), "#{id}_mo_lai.json"))['file'][k]['khac_biet'] end
def dut_moi_nhat(luot) LqdBase::BaoCao.moi_nhat(luot.dir, 'DUT') end
