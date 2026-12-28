# encoding: UTF-8
# Ghi file: không bao giờ ghi đè. Tính SHA256.
require 'json'
require 'digest'
require 'fileutils'

module LqdBase
  module Ghi
    MO = File::WRONLY | File::CREAT | File::EXCL | File::BINARY

    # File đã có thì báo lỗi Errno::EEXIST, không ghi đè
    def self.moi(path, text)
      File.open(path, MO) { |f| f.write(text.dup.force_encoding('BINARY')) }
      path
    end

    def self.json(path, data)
      moi(path, JSON.pretty_generate(data) + "\n")
    end

    def self.doc_json(path)
      JSON.parse(File.read(path, mode: 'rb').force_encoding('UTF-8'))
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
