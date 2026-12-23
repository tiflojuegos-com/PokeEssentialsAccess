# Dark Horizon's world map (35_DH_WorldMap.rb), opened from the piers and the motorbikes to travel: it draws its icon on
# every place it lets the player go to, visited or not, a question mark over one the story has told of and the player has
# not reached, and the picture of each place already reached.
module PokeAccess
  module DarkHorizonMap
    # The picture of a place not reached yet, one square wide and three high.
    UNREACHED = "Location_Unclear"
    HEIGHT = 3

    # Whether the question mark of a place not reached yet covers a square, among the map's extra pictures shown.
    def self.unreached?(scene, x, y)
      (PokeAccess.const_at("Settings::REGION_MAP_EXTRAS") || []).any? do |e|
        e[4] == UNREACHED && e[2] == x && y >= e[3] && y < e[3] + HEIGHT && (scene.location_shown?(e) rescue false)
      end
    end

    # The words for what a square draws: the question mark, else on a square with no name the picture of a place near it.
    def self.marks(scene, x, y, drawn)
      return [PokeAccess::I18n.t(:dh_map_unreached)] if unreached?(scene, x, y)
      points = (PokeAccess.ivar(scene, :@map).point rescue nil) || []
      points.any? { |p| p[0] == x && p[1] == y } ? [] : drawn
    end
  end
end

PokeAccess::Game.define("darkhorizon") do
  override("PokeAccess::TownMap", :visited?) { |_mod, _original, _args| true }
  override("PokeAccess::RegionMap", :square_marks) do |_mod, original, args|
    PokeAccess::DarkHorizonMap.marks(args[0], args[1], args[2], original.call)
  end
end
