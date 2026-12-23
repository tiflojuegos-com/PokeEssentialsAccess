# What Africanvs' makers left on its maps, out of the lists: action events with nothing drawn that give every TM, add or
# change quests, start a battle or take the player to another part of the story, one whose text is code, and three of
# Massilia's battle that speak where soldiers stood, behind the point the player may not go back from.
module PokeAccess
  module AfricanusLeftovers
    # Their event ids by map.
    EVENTS = { 91 => [24, 27, 39], 99 => [72, 73], 102 => [35], 163 => [52], 167 => [38, 39, 40],
               171 => [7, 63, 66], 173 => [10, 11, 12, 13], 232 => [29] }

    # True for one of them, while nothing is drawn on it.
    def self.include?(event)
      return false unless event.character_name.to_s.empty? && event.tile_id.to_i == 0
      (EVENTS[$game_map.map_id] || []).include?(event.id)
    end
  end
end

PokeAccess::Game.define("africanus") do
  event_hidden { |ev| PokeAccess::AfricanusLeftovers.include?(ev) }
end
