# Barcelona Gym (map 121): six Quagsire statues, each turning to its next page's facing at every use. A parallel event
# opens the first row (switch 156) once the entrance pair face each other, (13, 29) east and (30, 29) west; another
# opens the second (switch 157) once the back four face round their square one after another, either way round:
# (18, 19) south, (18, 23) east, (25, 23) north and (25, 19) west, or (18, 19) east, (25, 19) south, (25, 23) west and
# (18, 23) north. The assist's goals for the back four follow the way round fewer turns away. Gaudi's badge is switch 155.
module PokeAccess
  module IberiaBarcelonaGym
    MAP = 121
    BADGE = 155
    FRONT_OPEN = 156
    BACK_OPEN = 157
    # Each statue's tile => its facings page by page, each use turning it to the next.
    TURNS = { [13, 29] => [2, 6, 8, 4], [30, 29] => [2, 6, 8, 4], [18, 19] => [4, 2, 6, 8], [18, 23] => [2, 6, 8, 4],
              [25, 23] => [4, 2, 6, 8], [25, 19] => [6, 8, 4, 2] }
    FRONT = { [13, 29] => 6, [30, 29] => 4 }
    BACK = [{ [18, 19] => 2, [18, 23] => 6, [25, 23] => 8, [25, 19] => 4 },
            { [18, 19] => 6, [25, 19] => 2, [25, 23] => 4, [18, 23] => 8 }]

    # The facing each statue still owes, as the game checks it now.
    def self.goals
      out = {}
      out.merge!(FRONT) unless $game_switches[FRONT_OPEN]
      out.merge!(BACK.min_by { |set| turns(set) }) unless $game_switches[BACK_OPEN]
      out
    end

    # The uses that turn the statues of a set of goals to them from where they face.
    def self.turns(set)
      set.inject(0) do |sum, (pos, dir)|
        ev = statue(pos)
        cycle = TURNS[pos]
        now = ev ? cycle.index(ev.direction) : nil
        sum + (now ? (cycle.index(dir) - now) % 4 : 0)
      end
    end

    # The statue standing on pos, or nil.
    def self.statue(pos)
      ($game_map.events || {}).values.find { |ev| ev.x == pos[0] && ev.y == pos[1] }
    end
  end
end

PokeAccess::Game.define("iberia") do
  gym = PokeAccess::IberiaBarcelonaGym
  mechanic(:facing, gym::MAP) do
    statues(/\Aquagsirestatua\z/, :ib_barcelona_statue)
    goals lambda { gym.goals }
    solved { $game_switches[gym::FRONT_OPEN] && $game_switches[gym::BACK_OPEN] }
  end

  mechanic(:state, gym::MAP, :part => :rule) do
    auto
    watch :switch => gym::FRONT_OPEN, :say => :ib_barcelona_opened
    watch :switch => gym::BACK_OPEN, :say => :ib_barcelona_opened
    arrival_hint :ib_barcelona_rule
    hint :ib_barcelona_hint
    solved { $game_switches[gym::BACK_OPEN] || $game_switches[gym::BADGE] }
  end
end
