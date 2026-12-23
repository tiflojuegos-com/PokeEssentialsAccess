# Essentials BES's region map draws an icon for each roaming Pokemon loose on it (drawRoamingPosition, its
# roaming<species> sprites), with no text: read as core reads a map's roamers.
module PokeAccess
  module BesRegionMap
    # The roamers the map draws, as RegionMap.roamers gives them, by species; an icon with no picture shows nothing.
    def self.roamers(scene)
      sprites = PokeAccess.ivar(scene, :@sprites)
      return [] unless sprites.is_a?(Hash) && sprites["map"] && scene.respond_to?(:drawRoamingPosition)
      out = []
      sprites.each do |key, icon|
        next unless icon && key.to_s =~ /\Aroaming(\d+)\z/ && icon.bitmap
        species = $1.to_i
        out.push([species, PokeAccess::RegionMap.roaming_square(scene, icon)])
      end
      out.sort.map { |species, at| [PokeAccess::Data.species_name(species), at[0], at[1]] }.select { |name, _x, _y| name }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end
  end
end

PokeAccess::Hooks.override(PokeAccess::RegionMap, :roamers, :tag => "bes_region_map") do |_mod, original, args|
  original.call.dup.concat(PokeAccess::BesRegionMap.roamers(args[0]))
end
