module PokeAccess
  # Switch Map (a region switch for the town map and the Pokedex area page; consonancia): on the area page the action
  # button repaints it for the next region with no drawPage, which core reads by; the town map's switch goes through
  # the bar's location and region name, which core reads.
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
  end
end

PokeAccess::Hooks.before_hook("PokemonPokedexInfo_Scene", :toggle_area_region, :optional => true) do |_s, _a|
  PokeAccess::PaintCapture.arm(:pdx_page)
end
PokeAccess::Hooks.after_hook("PokemonPokedexInfo_Scene", :toggle_area_region, :optional => true) do |s, _r, _a|
  PokeAccess::SwitchMap.area_switched(s, PokeAccess::PaintCapture.take_pairs(:pdx_page))
end
