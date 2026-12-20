# Infinite Fusion's custom Pokedex download before the load menu (games/infinitefusion_common/cached_dex.rb), with the
# Kanto profile and its common loaded in a process of their own, over the address the game's downloaded settings name.
# A setting of three values in the game's own menu, :new by default: the file is fetched for a commit not seen yet and
# replaces the saved one only when it reads whole with at least as many entries, the saved one staying while the commit
# is one seen, offline too, and a broken saved file is replaced by any whole one; :saved keeps a whole saved file with
# no request; :always, or the game's downloads not allowed, leaves the game's code to run.
class InfiniteFusionStartupCacheGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    require "json"
    require "tmpdir"
    class MKXPError < Exception; end
    module HTTPLite
      # The game's parser, counted, failing as mkxp-z's does: with its MKXPError, outside StandardError.
      module JSON
        def self.parse(text)
          $parses += 1
          ::JSON.parse(text)
        rescue ::JSON::ParserError => e
          raise MKXPError, "Failed to parse JSON: #{e.message}"
        end
      end

      # The engine's GET over the addresses served, noted; offline, or for an address dropped, it fails as the
      # engine does.
      def self.get(address)
        $requests.push(address)
        raise MKXPError, "offline" if $offline || $server[address] == :dropped
        $server[address] || { :status => 404, :body => "" }
      end
    end

    # The game's own setting for downloads.
    def downloadAllowed?
      !$no_downloads
    end

    # The game's download, counted: nothing where downloads are not allowed.
    def updateCustomDexFile
      $game_downloads += 1
      return nil unless downloadAllowed?
      :game_download
    end

    # A dex of n entries, written as the game's file is.
    def dex(n)
      "[\n" + (1..n).map { |i| "    {\n        \"sprite\": \"#{i}.1.png\",\n        \"entry\": \"Entry #{i}\",\n        \"author\": \"A\"\n    }" }.join(",\n") + "\n]\n"
    end

    # Starts the game once over a fresh count of requests, parses and game downloads.
    def start
      $requests = []
      $parses = 0
      $game_downloads = 0
      updateCustomDexFile
    end
  RUBY

  PLAY = <<-'RUBY'
    Dir.mktmpdir("pa_if_dex") do |directory|
      raw = "https://raw.githubusercontent.com/infinitefusion/pokedex-entries/main/dex.json"
      api = "https://api.github.com/repos/infinitefusion/pokedex-entries/commits?path=dex.json&sha=main&per_page=1"
      Settings.const_set(:CUSTOM_DEX_ENTRIES_PATH, File.join(directory, "dex.json"))
      Settings.const_set(:CUSTOM_DEX_FILE_URL, raw)
      path = Settings::CUSTOM_DEX_ENTRIES_PATH
      record = PokeAccess::IFCachedDex::RECORD
      config = PokeAccess::Config
      shipped = dex(5)
      current = dex(7)
      File.delete(record) if File.file?(record)
      $server = {}
      commit = lambda { |sha| $server[api] = { :status => 200, :body => "[{\"sha\":\"#{sha}\",\"commit\":{}}]" } }
      serve = lambda { |body| $server[raw] = { :status => 200, :body => body } }

      probe(:defaults) do
        menu = config.groups_in(:top).find { |g| g.id == :infinitefusion }
        setting = config.setting(:if_dex_startup)
        names = config.values_of(setting.kind).map { |v| config.value_name(setting, v) }
        [config.if_dex_startup, setting.group, menu && menu.label, config.values_of(setting.kind), setting.kind,
         names == [:always, :new, :saved].map { |v| PokeAccess::I18n.t(:"if_dex_startup_#{v}") }]
      end

      probe(:saved_first) do
        File.binwrite(path, shipped)
        commit.call("new-server-version")
        serve.call(current)
        config.if_dex_startup = :saved
        saved = start
        untouched = [saved == path, $requests.dup, $game_downloads, File.binread(path) == shipped, File.exist?(record)]
        again = start
        untouched.push(again == path, $requests.dup, $parses)
        File.delete(path)
        refreshed = start
        missing = [refreshed == path, $requests.dup, File.binread(path) == current]
        File.binwrite(path, '{"unfinished":')
        commit.call("after-invalid-cache")
        refreshed = start
        invalid = [refreshed == path, $requests.dup, File.binread(path) == current]
        config.if_dex_startup = :new
        File.delete(path)
        File.delete(record) if File.file?(record)
        [untouched, missing, invalid]
      end

      probe(:first_start) do
        File.binwrite(path, shipped)
        commit.call("A")
        serve.call(current)
        result = start
        [result == path, $game_downloads, $requests == [api, raw], File.binread(path) == current, File.read(record)]
      end

      probe(:same) do
        old = Time.now - 90 * 24 * 60 * 60
        File.utime(old, old, path)
        result = start
        [result == path, $requests, $parses, File.mtime(path) == old]
      end

      probe(:offline) do
        $offline = true
        result = start
        $offline = false
        [result == path, $requests.size, File.binread(path) == current]
      end

      probe(:smaller) do
        commit.call("B")
        serve.call(dex(2))
        first = start
        fetched = $requests.count(raw)
        second = start
        [first == path, fetched, second == path, $requests.count(raw), File.binread(path) == current, File.read(record)]
      end

      probe(:bigger) do
        commit.call("C")
        serve.call(dex(8))
        result = start
        [result == path, File.binread(path) == dex(8), File.read(record) == "#{dex(8).size} C", File.exist?("#{path}.download")]
      end

      probe(:broken) do
        File.binwrite(path, dex(8)[0, 300])
        serve.call(dex(3))
        mended = start
        mended_whole = File.binread(path) == dex(3)
        File.binwrite(path, "")
        serve.call("<html>sign in</html>")
        page = start
        $server[raw] = { :status => 500, :body => "" }
        down = start
        $server[raw] = :dropped
        dropped = start
        [mended == path, mended_whole, page, down, dropped, File.binread(path), File.exist?("#{path}.download")]
      end

      probe(:off) do
        config.if_dex_startup = :always
        result = start
        config.if_dex_startup = :new
        [result, $game_downloads, $requests]
      end

      probe(:not_allowed) do
        $no_downloads = true
        result = start
        $no_downloads = false
        [result, $game_downloads, $requests]
      end

      probe(:elsewhere) do
        serve.call(dex(3))
        start
        Settings.send(:remove_const, :CUSTOM_DEX_FILE_URL)
        Settings.const_set(:CUSTOM_DEX_FILE_URL, "https://example.org/dex.json")
        result = start
        [result == path, $requests, $game_downloads]
      end
    end
  RUBY

  profile "infinitefusion", WORLD, PLAY, "gamedata"

  API = "https://api.github.com/repos/infinitefusion/pokedex-entries/commits?path=dex.json&sha=main&per_page=1"

  test "a setting of three values in a menu of the game's own named Infinite Fusion, only a new version by default" do
    assert_equal [:new, :infinitefusion, :cat_infinitefusion, [:always, :new, :saved], :game_if_dex_startup, true],
                 played(:defaults)
  end

  test "set to the saved one, a whole saved file is used with no request, read through once and then by its size" do
    assert_equal [true, [], 0, true, true, true, [], 0], played(:saved_first)[0]
  end

  test "set to the saved one, a missing or broken file is updated as with a new version only" do
    raw = "https://raw.githubusercontent.com/infinitefusion/pokedex-entries/main/dex.json"
    assert_equal [true, [API, raw], true], played(:saved_first)[1]
    assert_equal [true, [API, raw], true], played(:saved_first)[2]
  end

  test "the first start fetches the server's file apart and takes it for having more entries than the one shipped" do
    result, game_downloads, asked, replaced, kept = played(:first_start)
    assert_equal [true, 0, true, true], [result, game_downloads, asked, replaced]
    assert_match(/\A\d+ A\z/, kept)
  end

  test "while the server's commit is the one seen, starts ask the API alone and leave the file untouched" do
    assert_equal [true, [API], 1, true], played(:same), "one parse: the API's answer"
  end

  test "offline, the saved file is used" do
    assert_equal [true, 1, true], played(:offline)
  end

  test "a new commit whose file has fewer entries leaves the saved one and is not fetched again" do
    result, fetched, again, refetched, untouched, kept = played(:smaller)
    assert_equal [true, 1, true, 0, true], [result, fetched, again, refetched, untouched]
    assert_match(/\A\d+ B\z/, kept)
  end

  test "a new commit whose file has more entries replaces the saved one, fetched apart" do
    assert_equal [true, true, true, false], played(:bigger)
  end

  test "a broken saved file is replaced by any whole download, and stays when the server sends none or drops" do
    assert_equal [true, true, nil, nil, nil, "", false], played(:broken)
  end

  test "set to always download, the game downloads as it does" do
    assert_equal [:game_download, 1, []], played(:off)
  end

  test "where the game allows no downloads, its own code runs and nothing is asked" do
    assert_equal [nil, 1, []], played(:not_allowed)
  end

  test "an address not on GitHub cannot be asked, and the saved file is used" do
    assert_equal [true, [], 0], played(:elsewhere)
  end
end
