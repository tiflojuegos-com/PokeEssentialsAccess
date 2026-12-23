# The entry of Vitro's Pokedex (0156_PScreen_Pokedex, 0157_PScreen_PokedexNestForm). Its info page draws the types of a species only
# seen too. On its nest page the A key gives left and right to the map, which is wider than the screen, instead of the pages,
# and only a small Poke Ball tells it.
module PokeAccess
  module VitroNestMap
    # Says that left and right have been given to the map, or back to the pages, once the page has been seen another way.
    def self.watch(scene)
      moving = PokeAccess.ivar(scene, :@movemap) ? true : false
      was = PokeAccess.ivar(scene, :@access_movemap)
      scene.instance_variable_set(:@access_movemap, moving)
      return if was.nil? || was == moving
      PokeAccess.speak(PokeAccess::I18n.t(moving ? :vitro_nest_map_on : :vitro_nest_map_off), true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("vitro") do
  override("PokeAccess::DexEntry", :gen6_types) do |_mod, original, args|
    args[2] = true
    original.call
  end
  after("PokemonNestMapScene", :pbUpdate, :optional => true, :hook_container => true) do |scene, _r, _a|
    PokeAccess::VitroNestMap.watch(scene)
  end
end
