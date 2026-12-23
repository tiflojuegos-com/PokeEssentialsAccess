# Rifo City's gym (map 231): a farm of three pens, each shutting the way to the next part. The hay heaped in a pen
# (switches 133 to 135 while the player carries it) makes its animal walk toward the player; once the animal stands on
# the pen's middle tile (its event's self switch A) the hay goes back on its heap, and leaving by the pen's lower door
# shuts it (the door's self switch A) and takes the bales off the next part's way. Mudbray first, then Lechonk and
# Wooloo; Hela waits past the last pen, her badge is switch 8. The animal's place is said as it follows. It only ever
# walks toward the player, so in a dead end one tile wide it stops at the way out and never leaves it while the hay is
# carried: the assist warns before one, and the player shut in one is told what is left.
module PokeAccess
  module CNRifo
    BADGE = 8
    LEADER = 38
    # Per pen: the animal's species and event, its hay heap and switch, the tile by the heap the player leads it from,
    # which leaves it behind on the pen's middle one, the door that shuts it, and the pen's own narrow stretches, as TURNS.
    PENS = [
      { :species => :MUDBRAY, :animal => 2, :hay => 3, :carry => 133, :spot => [19, 44], :door => 1,
        :turns => { [19, 46] => [[19, 44, "D"], [19, 44, "L"], [19, 44, "R"]],
                    [19, 50] => [[19, 46, "DDD"], [19, 46, "DDL"], [19, 46, "DDR"]] } },
      { :species => :LECHONK, :animal => 11, :hay => 12, :carry => 134, :spot => [42, 44], :door => 16,
        :turns => { [42, 46] => [[42, 44, "D"], [42, 44, "L"], [42, 44, "R"]],
                    [42, 50] => [[42, 46, "DDD"], [42, 46, "DDL"], [42, 46, "DDR"]] } },
      { :species => :WOOLOO, :animal => 20, :hay => 21, :carry => 135, :spot => [43, 9], :door => 28,
        :turns => { [43, 11] => [[43, 9, "D"], [43, 9, "L"], [43, 9, "R"]],
                    [42, 14] => [[43, 11, "DDD"], [43, 11, "DDL"], [43, 11, "DDR"]] } }
    ]

    # The gym's dead ends one tile wide, each as the last tile before it and the steps in: with the player further in than
    # the animal, nothing on the map lets them out.
    CORNERS = [
      [3, 49, "L"], [5, 52, "LL"], [15, 52, "RRRR"], [17, 55, "L"], [18, 59, "RRR"], [4, 57, "LLU"], [10, 67, "L"],
      [12, 67, "R"], [17, 62, "RD"], [17, 62, "RRRR"], [36, 49, "D"], [36, 49, "L"], [48, 49, "R"], [46, 52, "RR"],
      [42, 57, "LL"], [36, 59, "LD"], [38, 61, "LL"], [53, 56, "RR"], [55, 53, "R"], [55, 63, "R"], [52, 37, "LLLL"],
      [55, 37, "RRR"], [42, 14, "D"], [42, 14, "L"], [64, 14, "R"], [42, 22, "L"], [48, 28, "LL"], [54, 28, "RRRD"],
      [54, 28, "RRRRRR"]
    ]
    # The narrow stretches with room past them, as CORNERS has them, by the tile there that draws the animal out of the way.
    TURNS = {
      [4, 50] => [[8, 49, "LLLL"], [8, 49, "LLLU"], [8, 49, "LLLD"]],
      [36, 49] => [[39, 49, "LL"], [39, 49, "LU"]],
      [27, 55] => [[28, 54, "L"], [28, 54, "D"]],
      [50, 64] => [[49, 63, "R"], [49, 63, "D"]],
      [46, 15] => [[44, 14, "RR"], [44, 14, "RD"]],
      [58, 15] => [[55, 14, "RRR"], [55, 14, "RRU"]],
      [42, 20] => [[46, 18, "LLLLL"], [46, 18, "LLLLD"]],
      [48, 29] => [[52, 28, "LLLL"], [52, 28, "LLLD"]]
    }
    MOVES = { "U" => [0, -1], "D" => [0, 1], "L" => [-1, 0], "R" => [1, 0] }
    SIDES = { "U" => :side_up, "D" => :side_down, "L" => :side_left, "R" => :side_right }
    # How far the animal can stand, in columns and rows, and still walk: events off the screen are not updated.
    IN_SIGHT = [11, 9]

    # The tiles of a stretch, from the one before it to its end.
    def self.tiles(run)
      @tiles ||= {}
      @tiles[run] ||= run[2].split("").inject([[run[0], run[1]]]) do |out, move|
        out.push([out[-1][0] + MOVES[move][0], out[-1][1] + MOVES[move][1]])
      end
    end

    # True with the player further into a stretch than the animal.
    def self.behind?(run, me, animal)
      i = tiles(run).index(me)
      j = tiles(run).index(animal)
      i && j && j < i ? true : false
    end

    # Where the player and the animal of pen p stand, as [x, y] each; nil without the animal.
    def self.stand(p)
      ev = $game_map.events[p[:animal]]
      ev && [[$game_player.x, $game_player.y], [ev.x, ev.y]]
    end

    # What the animal of pen p does to the player where both stand: :stuck in a dead end for good, before one at its
    # :corner, :shut off from the pen with room to draw it out, :inside a dead end still open, or nil.
    def self.plight(p)
      me, animal = stand(p)
      return nil unless me
      return :stuck if CORNERS.any? { |run| behind?(run, me, animal) }
      near = (me[0] - animal[0]).abs <= IN_SIGHT[0] && (me[1] - animal[1]).abs <= IN_SIGHT[1]
      return :corner if near && CORNERS.any? { |run| tiles(run)[0] == me }
      return :shut if turn(p)
      near && CORNERS.any? { |run| tiles(run).include?(me) } ? :inside : nil
    end

    # The tile that draws the animal of pen p out of the player's way; nil while it does not shut it.
    def self.turn(p)
      me, animal = stand(p)
      return nil unless me
      [p[:turns], TURNS].each do |turns|
        tile = turns.keys.find { |t| turns[t].any? { |run| behind?(run, me, animal) } }
        return tile if tile
      end
      nil
    end

    # On which sides of the player a dead end starts.
    def self.corner_sides
      me = [$game_player.x, $game_player.y]
      CORNERS.select { |run| tiles(run)[0] == me }.map { |run| PokeAccess::I18n.t(SIDES[run[2][0, 1]]) }.uniq.join(", ")
    end

    # True when Dig or an Escape Rope would take the player out of the gym: the game has a cave's entrance kept.
    def self.rope?
      point = ($PokemonGlobal.escapePoint rescue nil)
      return false if point.nil? || point.empty?
      PokeAccess::FieldMoves.bag_has?(:ESCAPEROPE) || PokeAccess::FieldMoves.knows?(:DIG) ? true : false
    end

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

    # True while the hay of pen p is carried to its animal, still out.
    def self.leading?(p)
      !$game_switches[BADGE] && pen == p && step == :lead
    end

    # True while pen p's hay is carried and its animal does that to the player (plight).
    def self.held?(p, what)
      leading?(p) && plight(p) == what
    end

    # What the player shut in a dead end is told, without the assist too: the game goes no further from there.
    def self.stuck_line
      [rope? ? :cons_rifo_stuck_rope : :cons_rifo_stuck, { :animal => animal }]
    end

    # The assist's line for an animal in the player's way, with where to draw it out listed; nil while it is not.
    def self.shut_line(p)
      turn(p) && PokeAccess::CNWays.hint(*hint(:shut))
    end

    # The assist's line at the corner of a dead end, with the animal in the way or not.
    def self.corner_line(p)
      corner = PokeAccess::I18n.t(:cons_rifo_corner, :animal => animal, :side => corner_sides)
      PokeAccess.sentences([corner, shut_line(p)].compact)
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
           :when => lambda { rifo.leading?(p) && rifo.plight(p) != :stuck && !rifo.turn(p) }
      spot :at => lambda { rifo.turn(p) }, :label => :puzzle_right_way, :onto => true, :assist => true,
           :when => lambda { rifo.leading?(p) }
      phase lambda { rifo.pen == p && rifo.now?(:take) }, :quiet => true, :hint => lambda { rifo.hint(:take) },
                                                          :hidden => right_way(p[:hay])
      follows = { :event => p[:animal], :label => lambda { rifo.animal } }
      phase lambda { rifo.held?(p, :stuck) }, :title => lambda { rifo.stuck_line }, :entry_title => true, :track => follows
      phase lambda { rifo.held?(p, :corner) }, :hint => lambda { rifo.corner_line(p) }, :track => follows
      phase lambda { rifo.held?(p, :shut) }, :hint => lambda { rifo.shut_line(p) }, :track => follows
      phase lambda { rifo.held?(p, :inside) }, :hint => lambda { rifo.hint(:inside) }, :track => follows
      phase lambda { rifo.leading?(p) }, :quiet => true, :hint => lambda { rifo.hint(:lead) }, :track => follows
      phase lambda { rifo.pen == p && rifo.now?(:return) }, :quiet => true, :hint => lambda { rifo.hint(:return) },
                                                            :hidden => right_way(p[:hay])
      phase lambda { rifo.pen == p && rifo.now?(:leave) }, :quiet => true, :hint => lambda { rifo.hint(:leave) },
                                                           :hidden => right_way(p[:door])
    end
    phase lambda { rifo.now?(:leader) }, :quiet => true, :hint => :cons_rifo_leader, :hidden => right_way(rifo::LEADER)
    solved(nil, :quiet => true) { $game_switches[rifo::BADGE] }
  end
end
