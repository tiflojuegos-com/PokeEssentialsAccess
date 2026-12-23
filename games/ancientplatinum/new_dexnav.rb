# Ancient Platinum's copy of the New DexNav plugin (NewDexNav, from the pause menu), edited for the game: the area and
# how many species it has, then its encounters as icons, seven to a row, the one under the arrow named in a window
# beside them (navMon, renamed on each arrow, @navChoice its place), kept on the info key while it is open; and the
# panel a search leaves on the map with the species, its ability (coloured when hidden), its egg move and the icon of the
# item it may hold, which the menu key closes in place of opening the menu, with a sound alone. Its quick search is
# never called here.
module PokeAccess
  module APDexNav
    # The area as its window paints it, "Route 201. Total encounters for area: 7", without the rule under it.
    def self.area(scene)
      raw = (PokeAccess.sprite(scene, "locwindow").text rescue nil).to_s
      PokeAccess.sentences(raw.split(/<\/a[lcr]>/i).map { |s| PokeAccess.clean(s).gsub(/-{3,}/, "").strip })
    end

    # Runs what builds and browses the DexNav, its area said once its window is up: with no encounters it stays on
    # screen a while before anything else.
    def self.opening(scene)
      @opening = scene
      yield
    ensure
      @opening = nil
    end

    # The area, queued, the first time its window has it while the DexNav opens.
    def self.say_area
      t = area(@opening)
      return if t.empty?
      @opening = nil
      PokeAccess.speak(t, false)
    end

    # Runs the DexNav's loop with its species followed each frame; closing it forgets the species on the info key.
    def self.browsing(scene)
      say_area if @opening
      @scene = scene
      yield
    ensure
      @scene = nil
      PokeAccess::Info.clear_text
    end

    # The species under the arrow as its window names it, with its place among the area's encounters; the info key keeps
    # it. Every icon is drawn in colour, seen or not, so nothing is said of the Pokedex.
    def self.cell(scene)
      win = PokeAccess.sprite(scene, "navMon")
      return nil if win.nil? || (win.disposed? rescue true)
      list = PokeAccess.ivar(scene, :@encarray) || []
      idx = PokeAccess.ivar_i(scene, :@navChoice)
      t = PokeAccess::Verbosity.list_entry(PokeAccess.clean(win.text), idx + 1, list.length)
      PokeAccess::Info.set_info(:text, t, t)
      t
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A frame while the DexNav is open: its area as it opens, then the species under the arrow when it changed, the
    # first one queued.
    def self.poll
      say_area if @opening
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
  around("NewDexNav", :initialize) { |scene, nxt, _a| PokeAccess::APDexNav.opening(scene) { nxt.call } }
  around("NewDexNav", :main) { |scene, nxt, _a| PokeAccess::APDexNav.browsing(scene) { nxt.call } }
  poll_each_frame { PokeAccess::APDexNav.poll }
  after("NewDexNav", :main2, :hook_container => true) do |scene, _r, _a|
    PokeAccess::APDexNav.panel(PokeAccess.ivar(scene, :@sprites))
  end
  before("PokemonPauseMenu_Scene", :pbStartScene) do |_scene, _a|
    closing = defined?(::NavNums) && $game_switches[::NavNums::Dispose]
    PokeAccess.speak(PokeAccess::I18n.t(:ap_dexnav_closed), true) if closing
  end
end
