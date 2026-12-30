# encoding: UTF-8
# Nơi DUY NHẤT gọi Model#save, Model#save_copy, Model#close, Sketchup.open_file (thiết kế 1.4.0, mục 3.2, 7.5).
# Mỗi lần gọi: ghi dòng "trước" xuống đĩa, gọi, ghi dòng "sau". Không ghi được dòng trước thì không gọi.
# Không ghi được dòng sau thì từ đó không gọi thêm API nào, kể cả close.
module LqdBase
  # Nhật ký API của lượt. Số thứ tự liên tục, mỗi số đúng một cặp dòng "trước", "sau"
  module NhatKyApi
    class << self
      attr_reader :file, :hong, :so

      # Mỗi ca một file, số thứ tự chạy tiếp trong cả lượt
      def vao(file)
        @file = file
      end

      def bat_dau(so = 0)
        @so = so
        @hong = nil
        @file = nil
      end

      # Mọi file nhật ký của một thư mục, kể cả của ca lỗi được giữ lại
      def cac_file(dir)
        Ghi.liet_ke(dir).select { |f| f.end_with?('_su_kien.jsonl') }.map { |f| File.join(dir, f) }
      end

      def so_cuoi(dir)
        cac_file(dir).flat_map { |f| Ghi.doc_jsonl(f).map { |d| d['so'] } }.max || 0
      end

      # Lý do nhật ký không trọn vẹn. Rỗng là đạt. can: số lệnh phải có, nil là không đòi
      def kiem(files, can = nil)
        ds = files.flat_map { |f| Ghi.doc_jsonl(f) }
        nhom = ds.group_by { |d| d['so'] }
        l = nhom.reject { |_, x| x.map { |d| d['dong'] } == %w[truoc sau] }.keys.sort.map { |s| "lệnh số #{s} thiếu hoặc thừa dòng nhật ký" }
        ks = nhom.keys.sort
        l << 'số thứ tự không liên tục' unless ks.empty? || ks == (ks.first..ks.last).to_a
        l << "có #{ks.size} lệnh, cần #{can}" if can && ks.size != can
        l
      end

      def truoc(lenh, doi_so)
        raise LoiNhatKy, "Không gọi #{lenh}: nhật ký API đã hỏng từ trước" if @hong
        raise LoiNhatKy, "Không gọi #{lenh}: chưa có chỗ ghi nhật ký API" unless file
        @so = (@so || 0) + 1
        ghi('truoc', lenh, 'doi_so' => doi_so, 'trang_thai' => LqdBase.buoc.to_s)
      end

      def ghi(dong, lenh, data)
        CuaRa.them_json(file, { 'so' => @so, 'dong' => dong, 'lenh' => lenh, 'luc' => Time.now.strftime('%F %T.%L') }.merge(data))
      rescue StandardError, NotImplementedError => e
        @hong = "không ghi được dòng \"#{dong == 'truoc' ? 'trước' : 'sau'}\" của #{lenh} số #{@so}"
        cau = dong == 'truoc' ? 'Chưa gọi lệnh này' : 'Lệnh đã chạy nhưng THIẾU BẰNG CHỨNG, không tính là xong'
        raise LoiNhatKy, "#{@hong[0].upcase}#{@hong[1..-1]} (#{e.class}). #{cau}. Từ đây công cụ không gọi thêm lệnh API nào"
      end
    end
  end

  # Kết quả một lần gọi: đủ để xét, và là bằng chứng của lệnh 1
  KetQuaApi = Struct.new(:lenh, :tra_ve, :loi, :su_kien, :moc_con, :path, :modified, :so, :giay)

  HANG_SO_MA = %i[LOAD_STATUS_SUCCESS LOAD_STATUS_SUCCESS_MORE_RECENT].freeze

  class << self
    attr_reader :api_cuoi

    # Hai mã thành công của open_file, đọc từ chính SketchUp đang chạy
    def ma_mo
      HANG_SO_MA.map { |h| Sketchup::Model.const_defined?(h) ? Sketchup::Model.const_get(h) : nil }.grep(Integer).uniq
    end

    # Đường dẫn trong nhật ký: chỉ phần tương đối, không ghi thư mục trên máy
    def duong_ngan(p)
      return '' if p.to_s.empty?
      c = p.to_s.dup.force_encoding('UTF-8').tr('\\', '/')
      { 'tạm' => @tam, 'kết quả' => @thu_muc_ra }.each do |ten, goc|
        return "<#{ten}>/#{c[(goc.size + 1)..-1]}" if goc && MoiTruong.chuan(c).start_with?(MoiTruong.chuan(goc) + '/')
      end
      "<nơi khác>/#{File.basename(c)}"
    end

    # cho: [loại sự kiện, đường dẫn] đang chờ, hoặc nil nếu lệnh này không được sinh sự kiện nào
    def goi_api(lenh, doi_so, cho)
      m = Sketchup.active_model
      moc = Moc.new(m)
      NhatKyApi.truoc(lenh, doi_so)
      kq = KetQuaApi.new(lenh)
      kq.so = NhatKyApi.so
      t = gio
      loi = nil
      begin
        kq.su_kien = trong_cua_so(cho) { kq.tra_ve = yield(m) }
      rescue Exception => e # rubocop:disable Lint/RescueException
        loi = e
        kq.su_kien = lay_su_kien_cua_so
      end
      kq.giay = (gio - t).round(4)
      kq.loi = loi && CuaRa.loi(loi)
      doc_sau_api(kq, moc)
      @api_cuoi = kq
      NhatKyApi.ghi('sau', lenh, 'tra_ve' => gon_tra_ve(kq.tra_ve), 'loi' => kq.loi, 'giay' => kq.giay, 'path' => duong_ngan(kq.path), 'modified' => kq.modified,
                                 'moc_cu_con_khop' => kq.moc_con, 'su_kien' => kq.su_kien.map { |s| { 'loai' => s[:loai], 'path' => duong_ngan(s[:goc]), 'tre_ms' => ((s[:luc] - t) * 1000).round(3) } })
      raise loi if loi
      kq
    end

    def doc_sau_api(kq, moc)
      s = Sketchup.active_model
      kq.path = s ? s.path.to_s : nil
      kq.modified = s ? s.modified? : nil
      kq.moc_con = Moc::LOAI.keys.map { |k| [k, s ? moc.cung?(k, s) : nil] }.to_h
    rescue StandardError, NotImplementedError => e
      kq.loi ||= "không đọc được trạng thái sau lệnh: #{CuaRa.loi(e)}"
      kq.moc_con ||= {}
    end

    def gon_tra_ve(v)
      [nil, true, false].include?(v) || v.is_a?(Integer) ? v : "(kiểu #{v.class})"
    end

    # ---------- Bốn lệnh ----------
    # Model trống đang mở thành tệp nháp trong thư mục tạm. Chỉ đường dẫn được đổi
    def api_save(path)
      goi_api('save', { 'path' => duong_ngan(path) }, nil) { |m| m.save(path) }
    end

    def api_save_copy(path)
      goi_api('save_copy', { 'path' => duong_ngan(path) }, nil) { |m| m.save_copy(path) }
    end

    def api_close
      goi_api('close', { 'bo_qua_thay_doi' => true }, ['tạo mới', '']) { |m| m.close(true) }
    end

    def api_open(path)
      goi_api('open_file', { 'path' => duong_ngan(path), 'with_status' => true }, ['mở file', path]) { Sketchup.open_file(path, with_status: true) }
    end
  end
end
