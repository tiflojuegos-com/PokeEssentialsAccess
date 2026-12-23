# Palacio del Gran Sol: fountains with no sprite ask to look into their reflection, and each first look adds 1 to var 117
# and turns on one of its own self switches, the scene told by how far the count has gone. The ground floor's three
# (map 134) bring at 3 a chest whose opening takes var 116 to 4, which opens the way up; the first floor's chest (map
# 149) takes it to 6, which opens both ways to the second, whose two fountains (map 155), live from 3, bring another
# chest at 5, and walking up to it ends the story at 6. Their scenes set the player down beside them, on the same map.
module PokeAccess
  module RevivalPalace
    # Map => its fountains.
    FOUNTAINS = { 134 => [35, 36, 37], 155 => [4, 9] }

    # Whether the player has looked into a fountain of this map already.
    def self.looked?(ev)
      %w[A B C].any? { |letter| $game_self_switches[[$game_map.map_id, ev.id, letter]] }
    end

    # Whether an event is one of this map's fountains.
    def self.fountain?(ev)
      (FOUNTAINS[$game_map.map_id] || []).include?(ev.id)
    end
  end
end

PokeAccess::Game.define("revival") do
  palace = PokeAccess::RevivalPalace

  mechanic(:state, 134) do
    auto
    name palace::FOUNTAINS[134], :rv_palace_fountain, :when => lambda { |ev| !palace.looked?(ev) }
    hint lambda { $game_variables[117] < 3 ? :rv_palace_hint_ground : :rv_palace_hint_chest }
    solved { $game_variables[116] >= 4 }
  end

  mechanic(:state, 149) do
    auto
    hint :rv_palace_hint_first
    solved { $game_variables[116] >= 6 }
  end

  mechanic(:state, 155) do
    auto
    name palace::FOUNTAINS[155], :rv_palace_fountain, :when => lambda { |ev| !palace.looked?(ev) }
    hint lambda { $game_variables[117] < 5 ? :rv_palace_hint_top : :rv_palace_hint_near }
    solved { $game_variables[117] >= 6 }
  end

  override("PokeAccess::Locator", :transfer_event?) do |_locator, original, args|
    original.call && !palace.fountain?(args[0])
  end
end
