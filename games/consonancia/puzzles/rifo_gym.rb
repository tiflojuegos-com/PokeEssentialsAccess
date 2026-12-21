# Rifo City's gym (map 231): a farm of three pens, each shutting the way to the next part. The hay heaped in a pen
# (switches 133 to 135 while the player carries it) makes its animal walk toward the player; once the animal stands on
# the pen's middle tile (its event's self switch A) the hay goes back on its heap, and leaving by the pen's lower door
# shuts it (the door's self switch A) and takes the bales off the next part's way. Mudbray first, then Lechonk and
# Wooloo; Hela waits past the last pen, her badge is switch 8.
module PokeAccess
  module CNRifo
    BADGE = 8
    LEADER = 38
    # Per pen: the animal's species and event, its hay heap and switch, the tile it is led to and the door that shuts it.
    PENS = [
      { :species => :MUDBRAY, :animal => 2, :hay => 3, :carry => 133, :spot => [19, 45], :door => 1 },
      { :species => :LECHONK, :animal => 11, :hay => 12, :carry => 134, :spot => [42, 45], :door => 16 },
      { :species => :WOOLOO, :animal => 20, :hay => 21, :carry => 135, :spot => [43, 10], :door => 28 }
    ]

    # The pen being worked on: the first not shut; nil once all three are.
    def self.pen
      PENS.find { |p| !$game_self_switches[[231, p[:door], "A"]] }
    end

    # The step left in the pen: :take, :lead, :return or :leave; :leader once all are shut.
    def self.step
      p = pen
      return :leader unless p
      carrying = $game_switches[p[:carry]]
      if $game_self_switches[[231, p[:animal], "A"]]
        carrying ? :return : :leave
      else
        carrying ? :lead : :take
      end
    end

    # True while the assist is on, Hela is not beaten and the step left is s.
    def self.now?(s)
      PokeAccess::Puzzles.assist? && !$game_switches[BADGE] && step == s
    end

    # The animal of the pen being worked on, as the game names it.
    def self.animal
      p = pen
      p ? PokeAccess::Data.species_name(p[:species]).to_s : ""
    end

    # The assist's line for step s, with the animal's name.
    def self.hint(s)
      [:"cons_rifo_#{s}", { :animal => animal }]
    end
  end
end

PokeAccess::Game.define("consonancia") do
  rifo = PokeAccess::CNRifo
  mechanic(:state, 231) do
    auto
    rifo::PENS.each do |p|
      name p[:hay], :cons_rifo_hay, :when => lambda { |_ev| !$game_self_switches[[231, p[:door], "A"]] }
      spot :at => p[:spot], :label => :cons_rifo_pen_spot, :onto => true, :assist => true,
           :when => lambda { rifo.pen == p && rifo.step == :lead }
      phase lambda { rifo.pen == p && rifo.now?(:take) }, :quiet => true, :hint => lambda { rifo.hint(:take) },
                                                          :hidden => right_way(p[:hay])
      phase lambda { rifo.pen == p && rifo.now?(:lead) }, :quiet => true, :hint => lambda { rifo.hint(:lead) }
      phase lambda { rifo.pen == p && rifo.now?(:return) }, :quiet => true, :hint => lambda { rifo.hint(:return) },
                                                            :hidden => right_way(p[:hay])
      phase lambda { rifo.pen == p && rifo.now?(:leave) }, :quiet => true, :hint => lambda { rifo.hint(:leave) },
                                                           :hidden => right_way(p[:door])
    end
    phase lambda { rifo.now?(:leader) }, :quiet => true, :hint => :cons_rifo_leader, :hidden => right_way(rifo::LEADER)
    solved(nil, :quiet => true) { $game_switches[rifo::BADGE] }
  end
end
