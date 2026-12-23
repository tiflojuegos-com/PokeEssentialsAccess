# The gym of Amberino Town (maps 252 and 253): the door to Dhara opens once the three Flygon raising the sandstorm are
# beaten (variable 117). Nine quicksands of the upper room, drawn by its tiles, drop the player into the sand room below;
# three of them, where the floor sounds of Flygon (terrain 36), land by a Flygon. The teleporters below and the Cacturne
# send the player back to the upper room's entrance (16, 42).
module PokeAccess
  module RealideaAmberino
    UPPER = 252
    LOWER = 253
    BEATEN = 117
    SANDS = 3..11
    # The sands that land by a Flygon, each with that Flygon's event below.
    FLYGON_SANDS = { 3 => 11, 5 => 10, 6 => 12 }
    ENTRANCE = [16, 42]

    # The name of a quicksand: with the assist, one that lands by a Flygon is told apart until that one is beaten (its self
    # switch A, then B).
    def self.sand(ev)
      flygon = FLYGON_SANDS[ev.id]
      return :rea_amberino_sand unless flygon && PokeAccess::Puzzles.assist?
      beaten = %w[A B].any? { |letter| $game_self_switches[[LOWER, flygon, letter]] }
      beaten ? :rea_amberino_sand : :rea_amberino_flygon_sand
    end
  end
end

PokeAccess::Game.define("realidea") do
  gym = PokeAccess::RealideaAmberino
  mechanic(:state, gym::UPPER) do
    auto
    count :rea_amberino_flygons, :var => gym::BEATEN, :of => 3, :announce => false
    name gym::SANDS, lambda { |ev| gym.sand(ev) }
    sent_back :rea_amberino_back, :maps => [gym::LOWER], :to => gym::ENTRANCE
    solved(nil, :quiet => true) { $game_variables[gym::BEATEN] >= 3 }
    hint :rea_amberino_hint
  end
  mechanic(:state, gym::LOWER) do
    auto
    count :rea_amberino_flygons, :var => gym::BEATEN, :of => 3, :announce => false
    solved(nil, :quiet => true) { $game_variables[gym::BEATEN] >= 3 }
  end
end
