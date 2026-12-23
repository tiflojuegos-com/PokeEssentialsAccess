module PokeAccess
  # Switch Map (a region switch for the town map and the Pokedex area page; consonancia): on the area page the action
  # button repaints it for the next region with no drawPage, which core reads by; the town map's switch goes through
  # the bar's location and region name, which core reads, over the squares and the places to jump to of the new region.
  module SwitchMap
    # The area page repainted for the next region, read as core reads it after drawPage.
    def self.area_switched(scene, pairs)
      PokeAccess::PokedexInfoV21.painted = PokeAccess::PaintCapture.text(pairs.map { |r| r[0] })
      PokeAccess::PokedexInfoV21.painted_rows = PokeAccess::PaintCapture.laid_out(pairs)
      PokeAccess::PokedexInfoV21.read(scene, PokeAccess.ivar(scene, :@page))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Keeps the key that switches the town map's region as the map paints it on opening, where there is another region.
    def self.legend_painted(scene, rows)
      scene.instance_variable_set(:@access_switch_legend, PokeAccess::PaintCapture.text(rows.map { |r| r[0] }))
    end

    # That key, as the player has it now, once the map is up; nothing while key hints are left out.
    def self.say_legend(scene)
      legend = PokeAccess.ivar(scene, :@access_switch_legend)
      scene.instance_variable_set(:@access_switch_legend, nil)
      PokeAccess.speak(PokeAccess::KeyHints.localize(legend), false) if legend && PokeAccess::Verbosity.hints?
    end
  end
end

PokeAccess::Hooks.before_hook("PokemonPokedexInfo_Scene", :toggle_area_region, :optional => true) do |_s, _a|
  PokeAccess::PaintCapture.arm(:pdx_page)
end
PokeAccess::Hooks.after_hook("PokemonPokedexInfo_Scene", :toggle_area_region, :optional => true) do |s, _r, _a|
  PokeAccess::SwitchMap.area_switched(s, PokeAccess::PaintCapture.take_pairs(:pdx_page))
end

# The switch asks for the square under the cursor again, whose reader says it, and keeps its description, only if it counts
# as new; the places to jump to are the new region's.
PokeAccess::Hooks.before_hook("PokemonRegionMap_Scene", :__switch_to_next_region, :optional => true) do |scene, _a|
  PokeAccess::Cursor.reset(scene, :region_map)
  PokeAccess::TownMap.opened(scene)
end

# The map that can switch draws the player's head on their own region alone, and takes it off the others.
PokeAccess::Hooks.override(PokeAccess::RegionMap, :player_square?, :tag => "switch_map") do |_mod, original, args|
  scene = args[0]
  original.call && !(scene.respond_to?(:__switch_to_next_region, true) && PokeAccess.sprite(scene, "player").nil?)
end

PokeAccess::Hooks.on_paint("PokemonRegionMap_Scene", :draw_switch_legend, :optional => true) do |scene, rows, _a|
  PokeAccess::SwitchMap.legend_painted(scene, rows)
end
PokeAccess::Hooks.override(PokeAccess::RegionMap, :opened, :tag => "switch_map") do |_mod, original, args|
  original.call
  PokeAccess::SwitchMap.say_legend(args[0])
end
