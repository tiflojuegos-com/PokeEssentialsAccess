module PokeAccess
  # Both Infinite Fusion games download their custom Pokedex entries (Settings::CUSTOM_DEX_FILE_URL, which the game's
  # downloaded settings may repoint, into Data/pokedex/dex.json) on every start, before the load menu. With the
  # player's option on, the server's last commit to that file is asked instead, and the file is fetched apart only for
  # a commit not seen yet, put in place when it reads whole with at least as many entries. Offline the saved file
  # stays; where the game allows no downloads its own code runs.
  module IFCachedDex
    RECORD = "#{PokeAccess::Paths::DATA}/infinitefusion_dex.txt"
    RAW_URL = %r{\Ahttps://raw\.githubusercontent\.com/([^/]+)/([^/]+)/(?:refs/heads/)?([^/]+)/(.+)\z}

    # The file the game saves the entries to, or nil where its settings name none.
    def self.path
      setting_const(:CUSTOM_DEX_ENTRIES_PATH)
    end

    # The address the game downloads the entries from, or nil where its settings name none.
    def self.url
      setting_const(:CUSTOM_DEX_FILE_URL)
    end

    # A constant of the game's Settings, or nil where it is missing.
    def self.setting_const(name)
      return nil unless defined?(::Settings) && ::Settings.const_defined?(name)
      ::Settings.const_get(name)
    end

    # The GitHub API address answering the last commit to the entries' file, or nil for an address not on GitHub.
    def self.commits_url
      return nil unless url.to_s =~ RAW_URL
      "https://api.github.com/repos/#{$1}/#{$2}/commits?path=#{$4}&sha=#{$3}&per_page=1"
    end

    # True where the option stands in for the game's download: on, with the game's file, address and HTTP client, and
    # its downloads allowed by its own setting.
    def self.active?
      return false unless PokeAccess::Config.if_cached_dex && path && url
      return false unless defined?(::HTTPLite) && ::HTTPLite.respond_to?(:get)
      downloads_allowed?
    end

    def self.downloads_allowed?
      !respond_to?(:downloadAllowed?, true) || downloadAllowed?
    end

    def self.saved_startup_path
      return nil unless PokeAccess::Config.if_cached_dex_startup && downloads_allowed?
      file = path
      entries = file && read_entries(file)
      file if entries && entries.all? do |entry|
        entry["sprite"].is_a?(String) && entry["entry"].is_a?(String)
      end
    end

    # The kept [size, commit]: the saved file's size in bytes and the server's commit it stands for (nil when none was
    # seen yet); nil when nothing is kept.
    def self.recorded
      return nil unless File.file?(RECORD)
      size, commit = File.read(RECORD).split
      size =~ /\A\d+\z/ ? [size.to_i, commit] : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Keeps the saved file's size and the commit it stands for.
    def self.record(size, commit)
      File.open(RECORD, "w") { |f| f.write([size, commit].compact.join(" ")) }
    rescue StandardError => e
      PokeAccess.swallowed(e)
    end

    # The number of entries in a file the game reads them from (a list of entries parsed whole by the game's parser),
    # or nil for one it cannot read; the parser's MKXPError, outside StandardError, counts as unreadable.
    def self.read_entries(file)
      return nil unless File.file?(file)
      data = HTTPLite::JSON.parse(File.read(file))
      data if data.is_a?(Array) && !data.empty? && data.all? { |entry| entry.is_a?(Hash) }
    rescue StandardError, *PokeAccess.engine_errors => e
      PokeAccess.swallowed(e)
      nil
    end

    def self.entries(file)
      data = read_entries(file)
      data && data.size
    end

    # The body the server answers a GET with, or nil when it answers no 200 or cannot be reached.
    def self.fetch(address)
      response = HTTPLite.get(address)
      response.is_a?(Hash) && response[:status] == 200 ? response[:body].to_s : nil
    rescue StandardError, *PokeAccess.engine_errors => e
      PokeAccess.swallowed(e)
      nil
    end

    # The server's last commit to the entries' file, or nil when it cannot be asked or answers unreadably.
    def self.server_commit
      address = commits_url
      body = address && fetch(address)
      return nil unless body
      data = HTTPLite::JSON.parse(body)
      data.is_a?(Array) && data[0].is_a?(Hash) && data[0]["sha"].is_a?(String) ? data[0]["sha"] : nil
    rescue StandardError, *PokeAccess.engine_errors => e
      PokeAccess.swallowed(e)
      nil
    end

    # Brings the saved entries up to date in place of the game's download and answers the file, or nil when no whole
    # one is saved. A saved file of the kept size is taken as it is; one of another size is read through, and when it
    # reads whole it stays until the server's commit is one seen with it.
    def self.update
      file = path
      kept = recorded
      kept = nil unless kept && File.file?(file) && File.size(file) == kept[0]
      count = nil
      unless kept
        count = entries(file)
        kept = [File.size(file), nil] if count
      end
      commit = server_commit
      if kept && (commit.nil? || commit == kept[1])
        record(kept[0], commit || kept[1])
        return file
      end
      replace(file, kept, count, commit)
    rescue StandardError, *PokeAccess.engine_errors => e
      PokeAccess.swallowed(e)
      File.file?(file.to_s) ? file : nil
    end

    # Fetches the server's file apart and puts it in place of the saved one (kept, of count entries when known) when
    # it reads whole with at least as many entries; a whole saved file that stays is marked as standing for the commit
    # once the server has answered, so it is not fetched again. Answers the file in place, or nil when none is whole.
    def self.replace(file, kept, count, commit)
      count = entries(file) if kept && count.nil?
      body = fetch(url)
      fresh = "#{file}.download"
      if body
        File.open(fresh, "wb") { |f| f.write(body) }
        got = entries(fresh)
        if got && (count.nil? || got >= count)
          File.rename(fresh, file)
          record(File.size(file), commit)
          return file
        end
        record(kept[0], commit) if kept
      end
      kept ? file : nil
    ensure
      File.delete(fresh) if fresh && File.file?(fresh)
    end
  end
end

PokeAccess::Game.define("infinitefusion_common") do
  settings_menu(:infinitefusion, :cat_infinitefusion)
  setting(:if_cached_dex, true, :flag, :infinitefusion, :lbl_if_cached_dex, :help_if_cached_dex)
  setting(:if_cached_dex_startup, false, :flag, :infinitefusion,
          :lbl_if_cached_dex_startup, :help_if_cached_dex_startup)
  kernel("updateCustomDexFile", :around) do |_args, original|
    saved = PokeAccess::IFCachedDex.saved_startup_path
    next saved if saved
    PokeAccess::IFCachedDex.active? ? PokeAccess::IFCachedDex.update : original.call
  end
end
