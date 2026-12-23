module PokeAccess
  # The region map of the engine Reborn, Rejuvenation and Desolation share, which draws an icon for each roaming
  # Pokemon: its roaming<i> sprites, one per RoamingSpecies entry, each centred on its square of the map.
  module RegionMapRV
    # The roaming Pokemon whose icons the map draws, as RegionMap.roamers gives them.
    def self.roamers(scene)
      map = PokeAccess.sprite(scene, "map")
      return [] unless map && defined?(RoamingSpecies) && RoamingSpecies.is_a?(Array)
      w, h = PokeAccess::RegionMap.square_size(scene)
      left = ((Graphics.width rescue 512) - map.bitmap.width) / 2
      top = ((Graphics.height rescue 384) - map.bitmap.height) / 2
      out = []
      RoamingSpecies.each_with_index do |entry, i|
        s = PokeAccess.sprite(scene, "roaming#{i}")
        next unless s && entry.is_a?(Hash) && (s.visible rescue true)
        name = PokeAccess::Data.species_name(entry[:species])
        out.push([name, (s.x + s.bitmap.width / 2 - left) / w, (s.y + s.bitmap.height / 2 - top) / h]) if name
      end
      out
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end
  end
end

PokeAccess::Hooks.override(PokeAccess::RegionMap, :roamers, :tag => "rv_common") do |_mod, original, args|
  original.call.dup.concat(PokeAccess::RegionMapRV.roamers(args[0]))
end
