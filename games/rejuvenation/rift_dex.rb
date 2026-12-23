module PokeAccess
  # Rejuvenation's Rift Dex pages (Scene_RiftDex_Info, and Scene_BossDex_Battle in battle). The game's own reader, which
  # own_voice.rb relays, says an entry's position and its written pages as they are turned to, and leaves the first page
  # (species, code, shields, types, stats and abilities, most of it painted in the picture) and another entry's text to
  # Ctrl with the arrows. Here the page that came up is said behind it, and whole on the info key.
  module RejuvRiftDex
    # The lines the game's reader words for a page: the entry and its abilities, then its stats; or the page's text.
    def self.lines(scene, page)
      parts = page == 0 ? [0, 2, 1] : [2]
      parts.map { |i| PokeAccess.clean(PokeAccess::OwnVoiceRV.heard { scene.ttsRift(i) }.join(" ")) }
    end

    # Says the page that has just come up, queued behind the position (cutting in when only the page was turned, which
    # says no position), but for a written page the game has said itself as the player turned to it. The first page's
    # stats are left to the info key and Ctrl with the arrows.
    def self.follow(scene)
      index = PokeAccess.ivar(scene, :@index)
      page = PokeAccess.ivar(scene, :@page).to_i
      was = PokeAccess::Cursor.current(scene, :rj_rift_page)
      return unless PokeAccess::Cursor.changed?(scene, :rj_rift_page, [index, page])
      turned = was.is_a?(Array) && was[0] == index
      said = lines(scene, page)
      said[0] = typed(scene, said[0]) if page == 0
      PokeAccess::Info.set_info(:text, PokeAccess.sentences(said))
      PokeAccess.speak(PokeAccess.sentences(said[0, 2]), turned) unless turned && page != 0
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The entry's line with its types, which the game's reader spells as symbols, by their names.
    def self.typed(scene, line)
      rift = PokeAccess.ivar(scene, :@riftData) || {}
      mon = $cache.pkmn[rift[:species], rift[:form]]
      [mon.Type1, mon.Type2, :QMARKS].compact.uniq.inject(line) do |text, type|
        text.gsub(/\b#{type}\b/) { PokeAccess::DexEntry.unknown_marks(getTypeName(type)) }
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      line
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  %w[Scene_RiftDex_Info Scene_BossDex_Battle].each do |cname|
    before(cname, :update, :optional => true) { |scene, _a| PokeAccess::RejuvRiftDex.follow(scene) }
  end

  after("Scene_RiftDex_Info", :main, :optional => true, :hook_container => true) { |_s, _r, _a| PokeAccess::Info.clear_text }

  clear_info_on("Scene_BossDex_Battle", :pbEndScene)
end
