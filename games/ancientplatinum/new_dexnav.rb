# Ancient Platinum's copy of the New DexNav plugin (NewDexNav, from the pause menu), edited for the game: the area and
# how many species it has, then its encounters as icons, seven to a row, the one under the arrow named in a window
# beside them (navMon, renamed on each arrow, @navChoice its place), kept on the info key while it is open; and the
# panel a search leaves on the map with the species, its ability (coloured when hidden), its egg move and the icon of the
# item it may hold. Its quick search is never called here.
module PokeAccess
  module APDexNav
    # The area as its window paints it, "Route 201. Total encounters for area: 7", without the rule under it.
    def self.area(scene)
      raw = (PokeAccess.sprite(scene, "locwindow").text rescue nil).to_s
      PokeAccess.sentences(raw.split(/<\/a[lcr]>/i).map { |s| PokeAccess.clean(s).gsub(/-{3,}/, "").strip })
    end

    # Runs the DexNav's loop with its species followed each frame, the area said first, queued; closing it forgets the
    # species on the info key.
    def self.browsing(scene)
      @scene = scene
      t = area(scene)
      PokeAccess.speak(t, false) unless t.empty?
      yield
    ensure
      @scene = nil
      PokeAccess::Info.clear_text
    end

    # The species under the arrow as its window names it, seen or caught as the Pokedex reading marks it, with its
    # place among the area's encounters; the info key keeps it.
    def self.cell(scene)
      win = PokeAccess.sprite(scene, "navMon")
      return nil if win.nil? || (win.disposed? rescue true)
      list = PokeAccess.ivar(scene, :@encarray) || []
      idx = PokeAccess.ivar_i(scene, :@navChoice)
      t = PokeAccess::Verbosity.list_entry(label(PokeAccess.clean(win.text), list[idx]), idx + 1, list.length)
      PokeAccess::Info.set_info(:text, t, t)
      t
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A species' name with its Pokedex mark while the Pokedex reading says marks (medium and up).
    def self.label(name, species)
      return name if species.nil? || !PokeAccess::Verbosity.keep?(:dex_entry, :medium)
      return "#{name}, #{PokeAccess::I18n.t(:dex_caught)}" if PokeAccess::Util.dex_owned?(species)
      PokeAccess::Util.dex_seen?(species) ? "#{name}, #{PokeAccess::I18n.t(:dex_seen)}" : name
    end

    # A frame while the DexNav is open: the species under the arrow when it changed, the first one queued.
    def self.poll
      s = @scene
      return if s.nil?
      PokeAccess::Cursor.announce(s, :ap_dexnav, PokeAccess.ivar_i(s, :@navChoice), true, false) { cell(s) }
    rescue StandardError => e
      PokeAccess.swallowed(e)
    end

    # The panel a search leaves on the map, its lines as painted, queued: the ability said hidden where its line is
    # coloured, the dash it paints for no egg move left out, and the item its icon shows by the game's name for it.
    def self.panel(sprites)
      win = sprites.is_a?(Hash) ? sprites["search"] : nil
      return if win.nil?
      lines = []
      win.text.to_s.split("\n").each_with_index do |raw, i|
        l = PokeAccess.clean(raw)
        next if l =~ /\A-+\z/
        lines.push(i == 1 && raw =~ /<c2=/i ? PokeAccess::I18n.t(:dexnav_hidden, :ability => l) : l)
      end
      item = (sprites["item"].item rescue nil)
      name = item ? (GameData::Item.get(item).name rescue nil) : nil
      lines.push(PokeAccess::I18n.t(:dexnav_item, :item => name)) if name
      t = PokeAccess.sentences(lines)
      PokeAccess.speak(t, false) unless t.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
    end
  end
end

PokeAccess::Game.define("ancientplatinum") do
  around("NewDexNav", :main) { |scene, nxt, _a| PokeAccess::APDexNav.browsing(scene) { nxt.call } }
  poll_each_frame { PokeAccess::APDexNav.poll }
  after("NewDexNav", :main2, :hook_container => true) do |scene, _r, _a|
    PokeAccess::APDexNav.panel(PokeAccess.ivar(scene, :@sprites))
  end
end
