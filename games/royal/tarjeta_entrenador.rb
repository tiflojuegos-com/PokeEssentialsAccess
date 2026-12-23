# Royal's League Card (TarjetaEntrenador_Scene), painted once in pbStartScene and read by the core card reader; back from
# the cards list it opens, which repaints nothing, its title says where the player is.
module PokeAccess
  module RoyalLeagueCard
    @open = false

    # Runs the card's own loop, the list it opens included.
    def self.reading
      @open = true
      yield
    ensure
      @open = false
    end

    # The cards list closed: the card's title, when the list was opened from it.
    def self.back
      PokeAccess.speak_clean(_INTL("TARJETA DE LIGA"), true) if @open
    end
  end
end

PokeAccess::Game.define("royal") do
  around("TarjetaEntrenador_Scene", :pbStartScene) do |scene, nxt, _a|
    PokeAccess::TrainerCard.read_face(scene, false) { nxt.call }
  end
  around("TarjetaEntrenador_Scene", :pbStartActions, :optional => true) do |_scene, nxt, _a|
    PokeAccess::RoyalLeagueCard.reading { nxt.call }
  end
  after("TarjetasLiga_Scene", :pbEndScene, :optional => true) { |_scene, _r, _a| PokeAccess::RoyalLeagueCard.back }
end
