# Beyond DX's pause menu, Luka's Modular Pause Menu loaded from Data/Plugins/MODMN.rxdata (0218_Modular Menu.rb adds its
# entries), the release before the Modular Menu that plugins/modular_menu.rb reads: PokemonPauseMenu_Scene as a column
# of sprite panels over its entries (read through the scene's own index and entries accessors), each named by
# MenuHandlers.getName, with the Safari or Bug Contest box painted on opening.
module PokeAccess
  module BeyondPause
    @scene = nil

    # The focused entry's name as its panel paints it (refresh has put the player's name in for the trainer card's and
    # the Quit wording in for the Safari's); the trainer card's panel also names the card.
    def self.entry_name(scene)
      entries = scene.entries || []
      i = scene.index
      key = i.is_a?(Integer) ? entries[i] : nil
      return nil unless key && defined?(::MenuHandlers) && ::MenuHandlers.respond_to?(:getName)
      PokeAccess::Menus.button_label(PokeAccess.clean(::MenuHandlers.getName(key).to_s))
    end

    # Speaks the focused entry with its place when it moved; the first read of an opening is queued.
    def self.read(scene)
      @scene = scene
      entries = scene.entries || []
      i = scene.index
      return unless i.is_a?(Integer) && i >= 0 && i < entries.length
      PokeAccess::Cursor.announce(scene, :bdx_pause, [i, entries[i]], true, false) do
        name = entry_name(scene)
        name && !name.empty? ? PokeAccess::Verbosity.list_entry(name, i + 1, entries.length) : nil
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The menu's opening, again after a cancelled save: the Safari or Bug Contest box it paints, queued, and a fresh
    # cursor so the focused entry is said behind it.
    def self.opening(scene, rows)
      @scene = scene
      PokeAccess::Cursor.reset(scene, :bdx_pause)
      lines = PokeAccess::PaintCapture.lines(rows)
      PokeAccess.speak(lines.join(", "), false) unless lines.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Back from an entry's screen: the focused entry again, as nothing repaints it.
    def self.returned
      PokeAccess::Cursor.reset(@scene, :bdx_pause) if @scene
    end

    # The menu closes: no entry is said again until it reopens.
    def self.closed; @scene = nil; end
  end
end

PokeAccess::Game.define("beyonddx") do
  around("PokemonPauseMenu_Scene", :pbStartScene) do |scene, nxt, _a|
    ret = nil
    rows = PokeAccess::PaintCapture.sample { ret = PokeAccess::Hooks.guarded(:pbStartScene) { nxt.call } }
    PokeAccess::BeyondPause.opening(scene, rows)
    ret
  end
  after("PokemonPauseMenu_Scene", :update) { |scene, _r, _a| PokeAccess::BeyondPause.read(scene) }
  before("PokemonPauseMenu_Scene", :pbEndScene) { |_scene, _a| PokeAccess::BeyondPause.closed }
end
PokeAccess::MenuReturn.on_return { PokeAccess::BeyondPause.returned }
