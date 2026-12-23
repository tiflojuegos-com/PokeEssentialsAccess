# The Blacksteeple Playroom's room of four doors (map 461): the door with a potted plant on each side goes on (variable 223
# counts the doors passed; at 4 two have them, and the upper one is right), into the same room with its plants moved; any
# other leads back to the start. Past the seventh a servant (event 62) guards the way out (variable 456 to 65).
module PokeAccess
  module RejuvPlayroom
    # The door that goes on from each count of doors passed, and each door's two plants.
    WAY = [56, 55, 55, 57, 55, 56, 58, 62]
    PLANTS = { 56 => [41, 43], 55 => [47, 54], 57 => [46, 52], 58 => [48, 49] }

    # How many plants stand beside a door.
    def self.plants(door)
      PLANTS[door].select { |id| (ev = $game_map.events[id]) && ev.tile_id.to_i > 0 }.length
    end

    # The door to take now, or nil out of the round.
    def self.way
      return nil if $game_variables[456].to_i >= 66
      return 58 if $game_variables[456].to_i == 65
      WAY[$game_variables[223].to_i]
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  playroom = PokeAccess::RejuvPlayroom

  mechanic(:state, 461, :part => :four_doors) do
    auto
    active { $game_player.x.between?(5, 17) && $game_player.y.between?(82, 93) }
    name playroom::PLANTS.keys, lambda { |ev| ["rj_playroom_door_#{playroom.plants(ev.id)}".to_sym, {}] }
    playroom::WAY.uniq.each do |id|
      phase lambda { PokeAccess::Puzzles.assist? && playroom.way == id }, :quiet => true, :hint => :puzzle_right_way_hint,
            :hidden => right_way(id)
    end
  end
end
