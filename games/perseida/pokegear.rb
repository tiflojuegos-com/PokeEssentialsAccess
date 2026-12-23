# Perseida's Pokegear (PokemonMenu2 in 0218_Menu_Pokedex II, opened by openPokedexII from the map and the pause menu): Luka's
# Neo PauseMenu under another name, rows of sprites with no command window. The row under the cursor is said by its
# MenuHandlers name, again after what it opened; what the screen also paints, the trainer's name and ID, is the info key's.
# It opens and closes with no fade: a return of its own for the pause menu it may have opened from.
module PokeAccess
  module PerseidaPokegear
    # The row under the cursor with its place in the list, when it changes or is due again; the first one queued.
    def self.poll(scene)
      entries = PokeAccess.ivar(scene, :@entries)
      idx = PokeAccess.ivar(scene, :@index)
      return unless entries.is_a?(Array) && idx.is_a?(Integer) && entries[idx]
      PokeAccess::Info.set_info(:trainer, nil)
      PokeAccess::Cursor.announce(scene, :perseida_gear, idx, true, false) do
        PokeAccess::Verbosity.list_entry(MenuHandlers.getName(entries[idx]), idx + 1, entries.length)
      end
    end
  end
end

# The return goes around the loop held, which counts from itself.
PokeAccess::MenuReturn.bare("PokemonMenu2", :pbStartPokemonMenu2, :optional => true)

PokeAccess::Game.define("perseida") do
  after("PokemonMenu2_Scene", :update, :optional => true) { |scene, _r, _a| PokeAccess::PerseidaPokegear.poll(scene) }
  around("PokemonMenu2", :pbStartPokemonMenu2, :optional => true) do |screen, nxt, _a|
    again = lambda { PokeAccess::Cursor.again(PokeAccess.ivar(screen, :@scene), :perseida_gear) }
    PokeAccess::PerseidaPause.painting(false) { PokeAccess::MenuReturn.over(again) { nxt.call } }
  end
end
