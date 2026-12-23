module PokeAccess
  # On-disk layout inside the game's accessibility folder.
  # The loader scripts (boot.rb, preload_access.rb) stay at the root and use literal paths.
  module Paths
    ROOT   = "accessibility"
    CORE   = "accessibility/core"
    GAME   = "accessibility/game"
    SOUNDS = "accessibility/sounds"
    LIB    = "accessibility/lib"
    LANG   = "accessibility/lang"

    # True under Ruby 1.8, whose file calls hand the path's bytes to Windows' codepage calls: a path in UTF-8 with an
    # accent names another one there.
    def self.ansi_files?
      RUBY_VERSION < "1.9"
    end

    # A folder as mkxp-z names it, in UTF-8, in the bytes this Ruby's file calls take: Windows' codepage under 1.8, where
    # a letter outside it becomes "?", which no folder holds.
    def self.native(path)
      return path unless path && ansi_files?
      @native ||= {}
      @native[path] ||= in_codepage(path)
    end

    # A UTF-8 path in Windows' codepage; the path itself where Windows cannot convert it.
    def self.in_codepage(path)
      wide = "\0" * (path.size * 2)
      n = Win32API.new("kernel32", "MultiByteToWideChar", "llplpl", "l").call(65001, 0, path, path.size, wide, path.size)
      ansi = "\0" * (n * 2)
      m = Win32API.new("kernel32", "WideCharToMultiByte", "llplplll", "l").call(0, 0x400, wide, n, ansi, ansi.size, 0, 0)
      m > 0 ? ansi[0, m] : path
    rescue StandardError => e
      PokeAccess.swallowed(e)
      path
    end

    # The first folder it can write in for runtime files: accessibility/data (or POKEACCESS_DATA_DIR, which the test
    # harness sets), else mkxp-z's per-game data directory; accessibility/data when there is none.
    def self.choose
      override = (ENV["POKEACCESS_DATA_DIR"] rescue nil)
      candidates = (override && !override.to_s.empty?) ? [override] : ["accessibility/data"]
      named = (System.data_directory rescue nil).to_s
      own = named.empty? ? nil : "#{native(named)}/accessibility"
      candidates << own if own
      pick = candidates.detect { |d| writable?(d) }
      bring_over("#{named}/accessibility", own) if own && pick == own
      pick || "accessibility/data"
    end

    # Whether a folder, made if it is not there, takes a file.
    def self.writable?(folder)
      Dir.mkdir(folder) unless (File.directory?(folder) rescue false)
      probe = "#{folder}/.wtest"
      File.open(probe, "w") { |f| f.write("1") }
      (File.delete(probe) rescue nil)
      true
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # The note bring_over leaves once it is done.
    BROUGHT = "brought_over.txt"

    # Copies into folder, once, the files it lacks of old: up to 0.11.0, a data directory with an accent was written to
    # under 1.8 by the name its UTF-8 bytes make there. The old ones stay.
    def self.bring_over(old, folder)
      done = "#{folder}/#{BROUGHT}"
      return if old == folder || !File.directory?(old) || File.exist?(done)
      Dir.entries(old).sort.each do |name|
        from = "#{old}/#{name}"
        copy(from, "#{folder}/#{name}") if File.file?(from) && !File.exist?("#{folder}/#{name}")
      end
      File.open(done, "w") { |f| f.write("#{old}\n") }
    rescue StandardError => e
      PokeAccess.swallowed(e)
    end

    # Copies a file byte for byte, in its place only once whole.
    def self.copy(from, to)
      part = "#{to}.tmp"
      File.open(part, "wb") { |f| f.write(File.open(from, "rb") { |src| src.read }) }
      File.rename(part, to)
    end

    # The writable folder for runtime files, chosen once.
    DATA = choose
  end
end
