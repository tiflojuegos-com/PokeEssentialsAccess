# Armonía's battles, what only their drawing tells: its hail is the snow of its own words (Paisaje Nevado), and a Dodrio with the
# ability Camuflado, guarded every other round, buries its heads as one round ends and pulls them out as the next does, its sprite
# changed with no message. The change is said after the round's lines, and the battle keys say the heads that are down.
module PokeAccess
  module ArmoniaBattle
    # The form a Dodrio is drawn in with its heads underground.
    BURIED = 1

    # Whether a Pokémon is a Dodrio, the one drawn both ways.
    def self.dodrio?(pk)
      pk && pk.species == PokeAccess.const_at("PBSpecies::DODRIO") ? true : false
    end

    # A battler's sprite drawn again as itself: what its Dodrio does with its heads; another's sprite on it (Transform) says nothing.
    def self.redrawn(battler, pokemon)
      return unless pokemon.equal?(battler.pokemon) && dodrio?(pokemon)
      key = pokemon.form == BURIED ? :arm_bt_heads_in : :arm_bt_heads_out
      PokeAccess.speak(PokeAccess::I18n.t(key, :name => battler.pbThis), false)
    end

    # The marks of a battler with that of the heads underground, while they are.
    def self.marks(battler, marks)
      pk = battler.pokemon
      dodrio?(pk) && pk.form == BURIED ? marks.dup.push(PokeAccess::I18n.t(:arm_bt_heads_down)) : marks
    end
  end
end

PokeAccess::Game.define("armonia") do
  names :weather_names, 4 => :w_snow
  after("PokeBattle_Scene", :pbChangePokemon) { |_scene, _result, args| PokeAccess::ArmoniaBattle.redrawn(args[0], args[1]) }
  override("PokeAccess::Battle", :shown_marks) { |_mod, original, args| PokeAccess::ArmoniaBattle.marks(args[0], original.call) }
end
