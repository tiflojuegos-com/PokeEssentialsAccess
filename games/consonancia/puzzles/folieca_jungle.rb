# The Folieca Jungle (maps 265 to 267): its way out, on map 267, waits until Lulu has the four ingredients she asks for
# (variable 119, raised to 5 by her once she takes them). She stands on map 266, where meeting her gives the forage bag
# without which the sparkles that hide them give nothing: two on map 265, one on 266 and one on 267. With the assist, the
# count and, map by map, the way to her, to the ingredients left and back to her.
module PokeAccess
  module CNJungle
    BAG = :FORAGEBAG
    LULU = [266, 101]
    ALL = 4
    INGREDIENTS = { 265 => [58, 59], 266 => [107], 267 => [39] }
    # Between each map and its neighbour, the middle one of the three events of the edge they share.
    EDGES = { [265, 266] => 56, [266, 265] => 8, [266, 267] => 99, [267, 266] => 3 }

    # The ingredients gathered, at most the four.
    def self.gathered
      [$game_variables[119].to_i, ALL].min
    end

    # What the assist sends to: :lulu for the bag, :gather, or :back with the four; nil without it and once she has them.
    def self.leg
      return nil if !PokeAccess::Puzzles.assist? || $game_variables[119].to_i > ALL
      return :back if gathered >= ALL
      PokeAccess::FieldMoves.bag_has?(BAG) || gathered > 0 ? :gather : :lulu
    end

    # The sparkles of a map not gathered yet.
    def self.left(map)
      INGREDIENTS[map].reject { |id| $game_self_switches[[map, id, "A"]] }
    end

    # The map the leg is on: Lulu's, or the nearest with ingredients left.
    def self.goal_map
      return LULU[0] unless leg == :gather
      here = $game_map.map_id
      INGREDIENTS.keys.reject { |m| left(m).empty? }.min_by { |m| [(m - here).abs, m] }
    end

    # The events that go on: what the leg is after on its map, else the edge toward it.
    def self.way
      here = $game_map.map_id
      goal = leg && goal_map
      return [] unless goal
      return leg == :gather ? left(here) : [LULU[1]] if goal == here
      [EDGES[[here, goal > here ? here + 1 : here - 1]]]
    end

    # The assist's line for the leg.
    def self.hint
      key = { :lulu => :cons_jungle_bag, :gather => :cons_jungle_hint, :back => :cons_jungle_back }[leg]
      PokeAccess::CNWays.hint(key)
    end
  end
end

PokeAccess::Game.define("consonancia") do
  jungle = PokeAccess::CNJungle
  jungle::INGREDIENTS.each do |map, ids|
    mechanic(:state, map) do
      auto
      count :cons_jungle_ingredients, :value => lambda { jungle.gathered }, :of => jungle::ALL, :assist => true
      edges = jungle::EDGES.select { |pair, _id| pair[0] == map }.map { |_pair, id| id }
      ids.dup.concat(edges).concat(map == jungle::LULU[0] ? [jungle::LULU[1]] : []).each do |id|
        spot :event => id, :label => :puzzle_right_way, :assist => true, :when => lambda { jungle.way.include?(id) }
      end
      phase lambda { jungle.leg }, :quiet => true, :hint => lambda { jungle.hint }
      solved(nil, :quiet => true) { $game_variables[119].to_i > jungle::ALL }
    end
  end
end
