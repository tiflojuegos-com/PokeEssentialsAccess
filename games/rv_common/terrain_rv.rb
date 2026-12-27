module PokeAccess
  # The grounds with wild Pokemon that the engine Reborn, Rejuvenation and Desolation share adds to the stock ones, named
  # where the map has them: its water to wade in (PokePuddle, which elsewhere only gives a floor its reflections) and its
  # sand (PokeSand).
  module TerrainRV
    NAMES = [[:PokePuddle, :surf_shallows], [:PokeSand, :surf_sand]]

    # The labels of the tags the engine names, by number.
    def self.named_labels
      return {} unless defined?(::PBTerrain)
      NAMES.inject({}) do |out, (name, label)|
        out[::PBTerrain.const_get(name)] = label if ::PBTerrain.const_defined?(name)
        out
      end
    end

    # Registers the labels.
    def self.bind
      labels = named_labels
      return if labels.empty?
      terrain = PokeAccess::World::Terrain
      terrain.label_rule { |x, y| terrain.rolls?(x, y) ? labels[terrain.number(x, y, true)] : nil }
    end
  end
end

PokeAccess::TerrainRV.bind if PokeAccess::DataRV.engine?
