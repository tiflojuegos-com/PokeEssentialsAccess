module PokeAccess
  # Zeta's pause menu (PokemonMenu#pbStartPokemonMenu, opened by Scene_Map#call_menu): its Game_Temp has no in_menu
  # for the menu to set, so the menu's run is marked here and the map counts as covered while it lasts.
  module ZetaPause
    @open = false

    # Whether the pause menu, or a screen opened from it, is up.
    def self.open?
      @open ? true : false
    end

    # Runs the menu with open? true, put back however it ends.
    def self.during
      was = @open
      @open = true
      yield
    ensure
      @open = was
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  around("PokemonMenu", :pbStartPokemonMenu) { |_menu, nxt, _a| PokeAccess::ZetaPause.during { nxt.call } }
  override("PokeAccess::Control", :on_map?) do |_m, original, _a|
    original.call && !PokeAccess::ZetaPause.open?
  end
end
