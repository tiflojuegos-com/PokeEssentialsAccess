module PokeAccess
  # Reads and writes the mod's key=value files (lang tables, settings.ini, the dictionaries): blank and "#" lines
  # skipped, split on the first "=", key stripped; :strip_value false keeps a value's spaces (lang tables).
  module KVFile
    # The bytes of a UTF-8 byte order mark, which Notepad's "UTF-8 with BOM" puts before the first line.
    BOM = [0xEF, 0xBB, 0xBF]

    # Where path is read from: the whole copy a cut write left of it (put), if there is one.
    def self.source(path)
      File.exist?("#{path}.new") ? "#{path}.new" : path
    end

    # Yields (key, value) for each data line of path (source); true once read to its end, or missing, false when it
    # cannot be read. Invalid bytes become "?", a leading BOM is dropped, and a line the block raises on is logged and
    # skipped alone.
    def self.each(path, opts = {})
      path = source(path)
      return true unless File.exist?(path)
      strip_value = !opts.key?(:strip_value) || opts[:strip_value]
      first = true
      File.foreach(path) do |raw|
        if raw.respond_to?(:scrub) && !raw.valid_encoding?
          raw = raw.scrub("?")
          (PokeAccess.log_once("kv_file_bytes_#{File.basename(path.to_s)}", "invalid bytes replaced") rescue nil)
        end
        raw = drop_bom(raw) if first
        first = false
        line = raw.gsub(/\r?\n\z/, "")
        s = line.strip
        next if s.empty? || s[0, 1] == "#"
        i = line.index("=")
        next unless i
        key = line[0, i].strip
        next if key.empty?
        val = line[(i + 1)..-1].to_s
        val = val.strip if strip_value
        begin
          yield(key, val)
        rescue StandardError => e
          (PokeAccess.log_once("kv_line_#{File.basename(path.to_s)}", e) rescue nil)
        end
      end
      true
    rescue StandardError => e
      (PokeAccess.log_once("kv_file_#{File.basename(path.to_s)}", e) rescue nil)
      false
    end

    # Writes path through the block, which gets the open file, so that a cut half way loses nothing: into a copy beside
    # it, which takes its place once whole. Raises, path left as it was, when it cannot be written.
    def self.write(path)
      raise Errno::EACCES, path if File.exist?(path) && !File.writable?(path)
      part = "#{path}.tmp"
      begin
        File.open(part, "w") do |f|
          yield(f)
          f.fsync
        end
        put(part, path)
      ensure
        File.delete(part) if File.exist?(part)
      end
      true
    end

    # Puts the whole copy part in path's place. Where a program holds path open, which bars that, path is written over
    # from the copy, kept meanwhile as path.new.
    def self.put(part, path)
      whole = "#{path}.new"
      begin
        File.rename(part, path)
      rescue SystemCallError => e
        PokeAccess.log_once("kv_file_held_#{File.basename(path)}", e)
        cut = File.exist?(whole)
        File.rename(part, whole)
        write_over(path, whole, cut)
      end
      File.delete(whole) if File.exist?(whole)
    end

    # Writes path over from its copy whole. The copy goes when path cannot be opened, and so keeps what it held, save
    # one an earlier cut write needs.
    # param cut whether such a write had left path without its content
    def self.write_over(path, whole, cut)
      text = File.read(whole)
      begin
        f = File.open(path, "w")
      rescue SystemCallError
        File.delete(whole) unless cut
        raise
      end
      begin
        f.write(text)
        f.fsync
      ensure
        f.close
      end
    end

    # A line without the byte order mark it may start with, cut by bytes in either Ruby.
    def self.drop_bom(raw)
      return raw unless raw.unpack("C3") == BOM
      raw.respond_to?(:byteslice) ? raw.byteslice(3..-1) : raw[3..-1]
    end
  end
end
