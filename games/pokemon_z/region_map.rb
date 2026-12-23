# Pokemon Z's town map while the three legendaries are sought: its picture is then one with each of them drawn over the
# place it hides in, told as the map opens and on every square the drawing covers.
module PokeAccess
  module ZRegionMap
    # The picture the screen swaps in for the plain one.
    PICTURE = "mapaLegendarios0.png"

    # Each legendary drawn on it and the squares it covers, as ranges of columns and of rows.
    DRAWN = [[:XERNEAS, [[26..28, 7..8], [27..28, 9..10]]],
             [:YVELTAL, [[6..7, 15..15], [4..7, 16..17]]],
             [:ZYGARDE, [[13..15, 0..3]]]]

    # Whether the open map shows that picture.
    def self.marked?(scene)
      map = PokeAccess.ivar(scene, :@map)
      map.is_a?(Array) && map[1].to_s == PICTURE
    end

    # The legendaries drawn on a square, by their species' names.
    def self.marks(scene, x, y)
      return [] unless marked?(scene)
      here = DRAWN.select { |_sp, areas| areas.any? { |cols, rows| cols.include?(x) && rows.include?(y) } }
      here.map { |sp, _areas| PokeAccess::I18n.t(:z_map_legendary, :name => PokeAccess::Data.species_name(sp)) }
    end
  end
end

PokeAccess::Game.define("pokemon_z") do
  override("PokeAccess::RegionMap", :square_marks) do |_mod, original, args|
    original.call.concat(PokeAccess::ZRegionMap.marks(args[0], args[1], args[2]))
  end
  override("PokeAccess::RegionMap", :opened) do |_mod, original, args|
    result = original.call
    if PokeAccess::ZRegionMap.marked?(args[0]) && PokeAccess::Verbosity.descriptions?
      PokeAccess.speak(PokeAccess::ZPictureTitles.text(PokeAccess::ZPictureTitles::LEGEND_MAP), false)
    end
    result
  end
end
