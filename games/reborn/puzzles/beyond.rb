# What the game still gives past a way that never shuts behind the player: once everything there is taken and no errand
# leads back, the puzzle of the way is over and its info key is the player's again. Hidden items are not asked for.
module PokeAccess
  module RebornBeyond
    # Per place: the switches its things set, their self switches as [map, event, letter], and the test of an errand that
    # goes back there.
    PLACES = {
      :spring => [[1461, 1450], [[238, 2, "A"], [238, 24, "A"], [545, 28, "A"], [546, 14, "A"], [546, 15, "A"]].concat(
        (20..27).map { |id| [546, id, "A"] }
      ), lambda { $game_switches[1521] }],
      :railcave => [[636, 1432], [[252, 6, "A"], [252, 17, "A"]], lambda { $game_variables[616].to_i.between?(1, 3) }],
      :ruin => [[1471], [[662, 21, "B"], [662, 55, "A"], [662, 56, "A"], [662, 57, "A"]], lambda { $game_switches[1541] }],
      :mirage => [[821, 822, 1404], [[677, 22, "A"], [669, 2, "A"], [669, 13, "A"]], nil],
      :teknite => [[], [[644, 9, "A"]], nil]
    }

    # True once nothing of a place is left to go for.
    def self.done?(place)
      switches, selfs, errand = PLACES[place]
      return false if errand && errand.call
      switches.all? { |s| $game_switches[s] } && selfs.all? { |key| $game_self_switches[key] }
    end
  end
end
