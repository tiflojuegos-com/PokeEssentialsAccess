# Valladolid Gym (maps 122 and 123, the Catholic Monarchs in map 124 with badge switch 177): rooms joined by doors, every
# one leading a row closer to them, so no door is wrong. Four hidden Pokemon wait on tiles some doors land on: walked
# onto, Magnemite paralyses the party's first Pokemon, Drowzee puts it to sleep and Slugma or Litwick burn it. With the
# puzzle assist they are named and the routes keep off them.
module PokeAccess
  module IberiaValladolidGym
    BADGE = 177
    # Map => the hidden Pokemon's events.
    TRAPS = { 122 => [8], 123 => [7, 9, 10] }
  end
end

PokeAccess::Game.define("iberia") do
  gym = PokeAccess::IberiaValladolidGym
  gym::TRAPS.each do |map, traps|
    mechanic(:state, map) do
      auto
      name traps, :ib_valladolid_trap, :assist => true
      avoid traps, :assist => true
      arrival_hint :ib_valladolid_rule
      hint :ib_valladolid_hint
      active { PokeAccess::Puzzles.assist? && !$game_switches[gym::BADGE] }
      solved { $game_switches[gym::BADGE] }
    end
  end
end
