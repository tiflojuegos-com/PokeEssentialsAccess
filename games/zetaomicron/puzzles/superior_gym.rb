# Superior Gym (map 76): the player walks in unseen and Devon (event 1) fights only once the four flowers are found,
# variable 22 at 4, which the game counts aloud. The flowers are events 9, 10, 11 and 15, read with the action button,
# each found one with its temporary switch A on (Game_Event#setTempSwitchOn, kept in @tempSwitches until the map is
# left). The badge is switch 4.
module PokeAccess
  module ZOSuperiorGym
    MAP = 76
    FLOWERS = [9, 10, 11, 15]
    FOUND = 22
    ALL = 4
    BADGE = 4

    # True while a flower has not been found yet.
    def self.hidden?(ev)
      found = PokeAccess.ivar(ev, :@tempSwitches)
      !(found.is_a?(Hash) && found["A"] == true)
    end

    # True once the four flowers are found or Devon is beaten.
    def self.done?
      $game_variables[FOUND].to_i >= ALL || $game_switches[BADGE]
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  gym = PokeAccess::ZOSuperiorGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::FLOWERS, :zo_superior_flower, :when => lambda { |ev| gym.hidden?(ev) }
    count :zo_superior_flowers, :var => gym::FOUND, :of => gym::ALL, :announce => false
    arrival_hint :zo_superior_rule
    solved(nil, :quiet => true) { gym.done? }
  end
end
