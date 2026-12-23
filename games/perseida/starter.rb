# Perseida's choice of starter (0287_Pokemon_StarterSelection, an edited copy): three Poké Balls alike, the Pokemon inside
# shown only once one is picked, by a question that names it and its type. So the cursor says the ball's place, and once
# more when a «No» puts the balls back.
module PokeAccess
  module PerseidaStarter
    BALLS = 3

    # The ball under the cursor, when it moves or comes back; nothing once a starter is taken (@starter).
    def self.moved(scene)
      return if PokeAccess.ivar(scene, :@starter).to_i > 0
      place = PokeAccess.ivar(scene, :@select)
      PokeAccess::Cursor.announce(scene, :perseida_starter, place, true, false) do
        PokeAccess::Info.set_info(:pokemon, nil)
        PokeAccess::Verbosity.list_entry(PokeAccess::I18n.t(:if_ka_ball), place, BALLS)
      end
    end

    # The ball picked: its Pokemon comes out for the info key.
    def self.shown(scene)
      PokeAccess::Cursor.reset(scene, :perseida_starter)
      pkmn = PokeAccess.ivar(scene, :@pokemon)
      PokeAccess::Info.set_info(:pokemon, pkmn, pkmn.name.to_s) if pkmn
    end
  end
end

PokeAccess::Game.define("perseida") do
  override("PokeAccess::StarterSelection", :moved) { |_m, _original, args| PokeAccess::PerseidaStarter.moved(args[0]) }
  override("PokeAccess::StarterSelection", :shown) { |_m, _original, args| PokeAccess::PerseidaStarter.shown(args[0]) }
end
