# encoding: UTF-8
# Đọc file, tính SHA256, chép file. Mọi việc ghi nội dung đi qua CuaRa.
module LqdBase
  module Ghi
    def self.moi(path, text)
      CuaRa.file_moi(path, text)
    end

    def self.json(path, data)
      CuaRa.json(path, data)
    end

    def self.doc_json(path)
      JSON.parse(File.read(path, mode: 'rb').force_encoding('UTF-8'))
    end

    def self.chu_ky(path, ck)
      CuaRa.file_chu_ky(path, ck)
    end

    # Mỗi dòng một JSON
    def self.doc_jsonl(path)
      File.read(path, mode: 'rb').force_encoding('UTF-8').lines.map { |l| JSON.parse(l) }
    end

    def self.sha(path)
      Digest::SHA256.file(path).hexdigest
    end

    # Bản chỉ đọc: chặn vô tình lưu đè
    def self.khoa(path)
      File.chmod(0o444, path)
    end

    def self.chep(from, to)
      raise Errno::EEXIST, to if File.exist?(to)
      FileUtils.mkdir_p(File.dirname(to))
      FileUtils.cp(from, to)
      to
    end

    # Mọi file dưới thư mục, đường dẫn tương đối, đã sắp xếp
    def self.liet_ke(dir)
      list = []
      di = lambda do |rel|
        here = rel.empty? ? dir : File.join(dir, rel)
        Dir.entries(here, encoding: 'UTF-8').sort.each do |name|
          next if name == '.' || name == '..'
          r = rel.empty? ? name : File.join(rel, name)
          File.directory?(File.join(dir, r)) ? di.call(r) : list << r
        end
      end
      di.call('')
      list
    end
  end
end
