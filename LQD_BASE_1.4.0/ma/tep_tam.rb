# encoding: UTF-8
# Sổ tệp tạm của phiên. Tên được ghi vào sổ TRƯỚC khi tạo tệp. Chỉ xóa tệp có trong sổ và nằm trong thư mục tạm
# do chính phiên này tạo. Tệp lạ thì để nguyên và báo.
module LqdBase
  class << self
    def tam
      unless @tam
        d = File.join(Sketchup.temp_dir.dup.force_encoding('UTF-8').tr('\\', '/'), "LQD_BASE_#{Process.pid}_#{Time.now.to_i}_#{rand(16**6).to_s(16)}")
        Dir.mkdir(d) # đã có thì báo lỗi, không dùng chung
        @tam = d
        @so_tep = []
      end
      @tam
    end

    def trong_tam?(path)
      @tam && chuan_path(path).start_with?(MoiTruong.chuan(@tam) + '/') ? true : false
    end

    def so_tep
      @so_tep ||= []
    end

    # cap: tệp do save tạo, SketchUp tự tạo thêm .skb cùng tên
    def dang_ky(path, cap: false)
      raise LoiSoHuu, "Từ chối ghi sổ tệp ngoài thư mục tạm: #{File.basename(path)}" unless trong_tam?(path)
      raise LoiSoHuu, "Tệp tạm đã tồn tại trước khi tạo: #{File.basename(path)}" if File.exist?(path)
      so_tep << path unless so_tep.include?(path)
      so_tep << skb(path) if cap && !so_tep.include?(skb(path))
      path
    end

    def skb(path)
      path.sub(/\.skp\z/i, '.skb')
    end

    def ten_tam(dau, duoi = '.skp')
      File.join(tam, "#{dau}_#{rand(16**8).to_s(16).rjust(8, '0')}#{duoi}")
    end

    # Trả về các tệp còn lại. Tệp ngoài sổ, ngoài thư mục tạm, hoặc của model tạm còn mở thì không động tới.
    # Thử lại vì Windows có thể nhả tệp chậm
    def xoa_tam(files)
      mo = (@model_tam || []).select(&:con_mo?).flat_map { |t| [chuan_path(t.path), chuan_path(skb(t.path))] }
      dang = tep_dang_mo
      return files.compact.uniq.select { |f| File.exist?(f) } unless dang # không biết tệp nào đang mở thì không xóa gì
      mo += dang
      so = so_tep.map { |f| chuan_path(f) }
      giu, con = files.compact.uniq.select { |f| File.exist?(f) }
                      .partition { |f| !trong_tam?(f) || !so.include?(chuan_path(f)) || mo.include?(chuan_path(f)) || (@giu_tep || []).include?(f) }
      5.times do |i|
        break if con.empty?
        sleep(0.1 * i) if i > 0
        con = con.select do |f|
          begin
            File.chmod(0o666, f) # tệp thử có thể đang chỉ đọc
            File.delete(f)
          rescue SystemCallError
            nil
          end
          File.exist?(f)
        end
      end
      giu + con
    end

    # Tệp của model đang mở thì không ai được xóa, dù không còn là model của công cụ. nil: không đọc được
    def tep_dang_mo
      m = Sketchup.active_model
      p = m ? m.path.to_s : ''
      p.empty? ? [] : [chuan_path(p), chuan_path(skb(p))]
    rescue StandardError, NotImplementedError
      nil
    end

    def tep_trong_tam
      @tam && File.directory?(@tam) ? Ghi.liet_ke(@tam).map { |f| File.join(@tam, f) } : []
    end

    # Tệp không do công cụ ghi sổ
    def tep_la
      so = so_tep.map { |f| chuan_path(f) }
      tep_trong_tam.reject { |f| so.include?(chuan_path(f)) }
    end

    # Dọn cả thư mục tạm. Trả về những gì còn lại, không giả định là đã sạch
    def don_tam
      return [] unless @tam && File.directory?(@tam)
      con = xoa_tam(tep_trong_tam)
      if con.empty?
        begin
          Dir.rmdir(@tam)
        rescue SystemCallError
          con = [@tam] if File.exist?(@tam)
        end
      end
      if con.empty?
        @tam = nil
        @so_tep = []
      end
      con
    rescue StandardError, NotImplementedError => e
      ["#{@tam} (#{CuaRa.loi(e)})"]
    end
  end
end
