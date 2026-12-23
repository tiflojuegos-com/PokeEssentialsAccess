# The Desert Underpass (maps 841 to 844) and Mirage Tower (maps 809, 810 and 812): levers drawn with a tile, each
# showing a far passage open and bringing the player back. They transfer the player, so without a name they would be
# listed as exits. No lever reads another: checked by a search over the maps, any order the passages allow opens them
# all and the way out stays open, and the core says what each opens.
module PokeAccess
  module EmLevers
    AT = { 841 => [25], 842 => [22, 38], 843 => [5, 7], 844 => [2], 809 => [14], 810 => [3], 812 => [3] }

    # Whether event ev of the map now is one of the levers.
    def self.lever?(ev)
      (AT[$game_map.map_id] || []).include?(ev.id)
    end
  end
end

PokeAccess::Game.define("emerald") do
  event_name { |ev| PokeAccess::EmLevers.lever?(ev) ? PokeAccess::I18n.t(:em_lever) : nil }
end
