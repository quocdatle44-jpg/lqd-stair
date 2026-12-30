# encoding: UTF-8
# Báo cáo của một lượt chụp: Markdown, CSV và trang HTML để xem ảnh theo ID
require 'cgi'

module LqdBase
  module BaoCao
    def self.giai_doan(b)
      b ? 'ĐẠT' : 'KHÔNG ĐẠT'
    end

    def self.nhan_nguon
      defined?(::LQD_GIA_LAP) ? 'GIẢ LẬP. Không phải kết quả trong SketchUp thật: CHƯA XÁC MINH' : 'SketchUp thật'
    end

    def self.moi_truong_that?(mt)
      !defined?(::LQD_GIA_LAP) && !mt['cho_phep_khac'] && mt['sketchup'].to_s.start_with?('22.') &&
        mt['ruby'] == '2.7.2' && mt['nen_tang'].to_s =~ /mswin|mingw/ ? true : false
    end

    def self.o_cong(d)
      return 'CHƯA CHẠY' if d.nil?
      d && defined?(::LQD_GIA_LAP) ? 'Đạt trong giả lập, không tính' : giai_doan(d)
    end

    def self.moi_nhat(dir, ten)
      f = Dir.entries(File.join(dir, 'kiem_cong_cu'), encoding: 'UTF-8').select { |x| x =~ /\A#{Regexp.escape(ten)}_\d+\.json\z/ }.max
      f && Ghi.doc_json(File.join(dir, 'kiem_cong_cu', f))
    end

    # Tổng hợp: { hồ sơ, từng cổng }
    def self.tong(luot)
      hs = luot.ho_so
      xong = hs.select { |h| h['trang_thai'] == 'ĐÃ CHỤP' }
      sig2 = moi_nhat(luot.dir, 'SIG-02')
      { hs: hs, xong: xong,
        cong: [
          ['Môi trường SketchUp 2022 thật trên Windows', moi_truong_that?(luot.moi_truong), "SketchUp #{luot.moi_truong['sketchup']}, #{luot.moi_truong['nen_tang']}, #{nhan_nguon}"],
          ['Plugin còn nguyên sau khi chụp', (r = moi_nhat(luot.dir, 'PLUGIN_SAU_KHI_CHUP')) && r['dat'], r ? r['kiem'].reject { |x| x[1] }.map { |x| "#{x[0]}: #{x[2]}" }.join('; ') : 'Chưa chạy'],
          ['BASE đủ 96 trường hợp', xong.size == 96, "#{xong.size}/96"],
          ['Nhật ký API đủ cặp dòng', (nk = NhatKyApi.kiem(NhatKyApi.cac_file(luot.dir))).empty?, nk.empty? ? 'Đủ' : nk.first(5).join('; ') + (nk.size > 5 ? "; còn #{nk.size - 5} dòng" : '')],
          ['SIG-01', xong.size == 96 && xong.all? { |h| h['sig01']['dat'] }, "#{xong.count { |h| h['sig01']['dat'] }}/96 không có khác biệt"],
          *((ct = moi_nhat(luot.dir, 'CHUP_THU')) ? [['Lệnh 2: năm ca và SIG-02', ct['dat'], ([ct['tom_tat']] + ct['ly_do']).join('; ')]] : []),
          ['SIG-02', sig2 && sig2['dat'], sig2 ? "#{sig2['ket_qua'].count { |r| r['dat'] && !r['tham_khao'] }}/#{sig2['ket_qua'].count { |r| !r['tham_khao'] }} bài đạt" : 'Chưa chạy'],
          *%w[BAK-01 BAK-02 BAK-03].map { |b| r = moi_nhat(luot.dir, b); [b, r && r['dat'], r ? r['tom_tat'] : 'Chưa chạy'] }
        ] }
    end

    def self.viet(luot)
      t = tong(luot)
      ten = luot.ten_moi('', 'BAO_CAO', '.md')
      Ghi.moi(File.join(luot.dir, ten), md(luot, t))
      Ghi.moi(File.join(luot.dir, ten.sub('BAO_CAO', 'DANH_SACH').sub('.md', '.csv')), csv(t))
      Ghi.moi(File.join(luot.dir, ten.sub('.md', '.html')), html(luot, t))
      ten
    end

    def self.md(luot, t)
      mt = luot.moi_truong
      l = [defined?(::LQD_GIA_LAP) ? "# VÍ DỤ GIẢ LẬP, KHÔNG PHẢI KẾT QUẢ BASE: #{luot.id}" : "# Báo cáo BASE #{luot.id}", '', "Nguồn: **#{nhan_nguon}**", '',
           "SketchUp #{mt['sketchup']}, Ruby #{mt['ruby']}, #{mt['he_dieu_hanh']}, plugin #{mt['plugin']}. Bắt đầu #{mt['thoi_diem']}.", '']
      l << '**THAM KHẢO: đã bỏ qua kiểm phiên bản SketchUp hoặc Ruby, không dùng làm chuẩn BASE.**' << '' if mt['cho_phep_khac']
      dut = moi_nhat(luot.dir, 'DUT')
      l << "**LƯỢT CHƯA HOÀN THÀNH: #{t[:xong].size}/96 ca.#{" Lần đứt gần nhất: #{dut['loi_goc']}" if dut}**" << '' if t[:xong].size < 96
      l << "Kết quả chỉ dùng cho môi trường chỉ nạp LQD_Stair, không suy rộng sang máy có extension khác. File .rb rời ở thư mục Plugins: #{mt['so_file_roi_o_plugins']}." << ''
      l += ['## Cổng kiểm soát', '', '| Mục | Kết quả | Chi tiết |', '|---|---|---|']
      t[:cong].each { |n, d, c| l << "| #{n} | #{o_cong(d)} | #{c} |" }
      l += ['', 'Bảng này chỉ báo số đo. Việc nghiệm thu do bạn quyết định.', '', '## Cần giải thích trước khi nghiệm thu', '']
      van_de = []
      (1..96).each do |i|
        id = format('BASE-%03d', i)
        h = t[:hs].find { |x| x['id'] == id }
        if h.nil? then van_de << "#{id}: chưa chụp"
        elsif h['trang_thai'] != 'ĐÃ CHỤP' then van_de << "#{id}: #{h['trang_thai']} (#{h['loai_loi']}): #{h['loi']}"
        else
          van_de << "#{id}: SIG-01 không đạt: #{h['sig01']['ly_do'].join('; ')}" unless h['sig01']['dat']
          van_de << "#{id}: #{h['ma']} KHÔNG tái hiện như báo cáo GĐ0" if h['bang_chung']['tai_hien'] == false
        end
      end
      l += van_de.empty? ? ['Không có.'] : van_de.map { |x| "- #{x}" }
      l += ['', '## Lỗi của bản gốc 1.30.1', '', '| ID | Lỗi | Tái hiện | Số liệu |', '|---|---|---|---|']
      t[:xong].select { |h| h['nhom'] == 'LOI' }.each do |h|
        b = h['bang_chung'].reject { |k, _| k == 'tai_hien' }
        l << "| #{h['id']} | #{h['ma'].sub('LOI-', '')} | #{h['bang_chung']['tai_hien'] ? 'Có' : 'Không'} | `#{JSON.generate(b).gsub('|', '/')}` |"
      end
      l += ['', '## Các trường hợp', '', '| ID | Mã | Mô tả | Trạng thái | SIG-01 |', '|---|---|---|---|---|']
      t[:hs].each { |h| l << "| #{h['id']} | #{h['ma']} | #{h['mo_ta']} | #{h['trang_thai']} | #{h['sig01'] ? giai_doan(h['sig01']['dat']) : ''} |" }
      l.join("\n") + "\n"
    end

    def self.csv(t)
      o = ->(v) { "\"#{v.to_s.gsub('"', '""')}\"" }
      dau = %w[ID Ma Mo_ta Trang_thai SIG-01 File_SKP SHA256_SKP File_SKP_truoc SHA256_SKP_truoc Anh_1 Anh_2 Log Chu_ky Du_lieu]
      dong = t[:hs].map do |h|
        f = h['file'] || {}
        ten = ->(k) { f[k] && f[k]['ten'] }
        [h['id'], h['ma'], h['mo_ta'], h['trang_thai'], h['sig01'] && giai_doan(h['sig01']['dat']), ten['skp'], f['skp'] && f['skp']['sha256'],
         ten['skp_truoc'], f['skp_truoc'] && f['skp_truoc']['sha256'],
         ten['anh_iso'], ten['anh_tren'], ten['log'], ten['chu_ky'], ten['du_lieu']].map(&o).join(',')
      end
      "\uFEFF" + ([dau.join(',')] + dong).join("\r\n") + "\r\n"
    end

    def self.html(luot, t)
      e = ->(s) { CGI.escapeHTML(s.to_s) }
      the = t[:hs].map do |h|
        f = h['file'] || {}
        d = "truong_hop/#{h['id']}/"
        lk = { 'skp' => 'SKP', 'skp_truoc' => 'SKP trước khi sửa', 'log' => 'Log', 'thong_so' => 'Thông số', 'du_lieu' => 'Dữ liệu', 'chu_ky' => 'Chữ ký', 'delta' => 'Delta', 'mo_lai' => 'Mở lại', 'su_kien' => 'Nhật ký API' }
             .select { |k, _| f[k] }.map { |k, n| "<a href=\"#{d}#{f[k]['ten']}\">#{n}</a>" }.join(' ')
        anh = %w[anh_iso anh_tren].select { |k| f[k] }.map { |k| "<a href=\"#{d}#{f[k]['ten']}\"><img loading=\"lazy\" src=\"#{d}#{f[k]['ten']}\" alt=\"#{h['id']}\"></a>" }.join
        "<article class=\"#{h['trang_thai'] == 'ĐÃ CHỤP' ? 'ok' : 'loi'}\"><h2>#{h['id']} <small>#{e[h['ma']]}</small></h2><p>#{e[h['mo_ta']]}</p>#{anh}" \
        "<p>#{e[h['trang_thai']]}#{h['loi'] ? ": #{e[h['loi']]}" : ''}</p><p>#{lk}</p></article>"
      end.join("\n")
      cong = t[:cong].map { |n, d, c| "<tr><td>#{e[n]}</td><td>#{o_cong(d)}</td><td>#{e[c]}</td></tr>" }.join
      <<~H
        <!DOCTYPE html><html lang="vi"><head><meta charset="utf-8"><title>BASE #{e[luot.id]}</title><style>
        body{font:15px/1.5 "Segoe UI",sans-serif;margin:24px;color:#1d2329;background:#fff}
        table{border-collapse:collapse;margin:12px 0 24px}td{border:1px solid #cfd6dc;padding:5px 12px}
        main{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:16px}
        article{border:1px solid #cfd6dc;border-radius:6px;padding:12px}article.loi{border:2px solid #b3261e}
        h2{font-size:16px;margin:0}small{font-weight:400;color:#55606b}img{width:49%;border:1px solid #e3e7ea}
        p{margin:6px 0}a{margin-right:6px}</style></head><body>
        <h1>#{defined?(::LQD_GIA_LAP) ? 'VÍ DỤ GIẢ LẬP, KHÔNG PHẢI KẾT QUẢ BASE' : 'BASE'} #{e[luot.id]}</h1><p><b>Nguồn: #{e[nhan_nguon]}</b></p><table>#{cong}</table><main>
        #{the}
        </main></body></html>
      H
    end
  end
end
