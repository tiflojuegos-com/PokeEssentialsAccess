# Soulstones 2's region map draws an icon for each roaming Pokemon loose in the region (RegionMapRoamer.rb), a dark
# silhouette until its species has been seen: read as core reads a map's roamers.
module PokeAccess
  module SS2RegionMap
    # The roamers the map draws, as [name, square x, square y]; one not seen yet has no name on screen.
    def self.roamers(scene)
      sprites = PokeAccess.ivar(scene, :@sprites)
      return [] unless sprites.is_a?(Hash)
      drawn = (0...::Settings::ROAMING_SPECIES.length).select { |i| sprites["roamer_#{i}"] }
      drawn.map do |i|
        species = ::Settings::ROAMING_SPECIES[i][0]
        spot = ::GameData::MapMetadata.try_get($PokemonGlobal.roamPosition[i]).town_map_position
        name = $player.seen?(species) ? PokeAccess::Data.species_name(species) : PokeAccess::I18n.t(:ss2_roamer_unseen)
        [name, spot[1], spot[2]]
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end
  end
end

PokeAccess::Game.define("soulstones2") do
  override("PokeAccess::RegionMap", :roamers) { |_mod, _original, args| PokeAccess::SS2RegionMap.roamers(args[0]) }
end
