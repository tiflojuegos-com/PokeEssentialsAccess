# FL's Roaming Icon (1.1.2 on) draws an icon on the stock region map for each roaming Pokemon loose on it, its roaming<i>
# sprites, with no text: read as core reads a map's roamers. One whose species has no icon of its own is drawn as the
# default one, 000, which does not tell it.
module PokeAccess
  module FLRoamingIcon
    DEFAULT_ICON = /(?:\A|[\/\\])000(?:\.\w+)?\z/

    # The icons of a map start to be drawn: keeps the map they go on, as a map swapped in leaves the other's behind.
    def self.start(scene)
      scene.instance_variable_set(:@access_roaming, [PokeAccess.sprite(scene, "map"), []])
    end

    # Keeps the name the next icon tells: its species', or that it is unknown on the default icon; nil for no picture.
    def self.picked(scene, species, path)
      kept = PokeAccess.ivar(scene, :@access_roaming)
      return unless kept
      known = path && path.to_s !~ DEFAULT_ICON
      kept[1].push(path && (known ? PokeAccess::Data.species_name(species) : PokeAccess::I18n.t(:pk_unknown)))
    end

    # The roamers drawn on the map in sight, as RegionMap.roamers gives them.
    def self.roamers(scene)
      map, names = PokeAccess.ivar(scene, :@access_roaming)
      return [] unless map && map.equal?(PokeAccess.sprite(scene, "map"))
      out = []
      names.each_with_index do |name, i|
        icon = PokeAccess.sprite(scene, "roaming#{i}")
        out.push([name].concat(PokeAccess::RegionMap.roaming_square(scene, icon))) if name && icon
      end
      out
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end
  end
end

PokeAccess::Hooks.before_hook("PokemonRegionMap_Scene", :draw_roaming_position, :optional => true) do |scene, _a|
  PokeAccess::FLRoamingIcon.start(scene)
end
PokeAccess::Hooks.after_hook("PokemonRegionMap_Scene", :get_roaming_icon, :optional => true) do |scene, path, args|
  PokeAccess::FLRoamingIcon.picked(scene, args[0], path)
end
PokeAccess::Hooks.override(PokeAccess::RegionMap, :roamers, :tag => "fl_roaming_icon") do |_mod, original, args|
  original.call.dup.concat(PokeAccess::FLRoamingIcon.roamers(args[0]))
end
