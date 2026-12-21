# The Folieca Jungle (maps 265 to 267): its way out, on map 267, waits until Lulu has the four ingredients she asks for
# (variable 119, raised to 5 by her once she takes them). Each lies behind a sparkle that gives it with the forage bag,
# two on map 265, one on 266 and one on 267; Lulu stands on map 266. With the assist, the count and the way to each.
module PokeAccess
  module CNJungle
    INGREDIENTS = { 265 => [58, 59], 266 => [107], 267 => [39] }
    LULU = [266, 101]
    ALL = 4

    # The ingredients gathered, at most the four.
    def self.gathered
      [$game_variables[119].to_i, ALL].min
    end

    # True while the assist is on and Lulu has not taken them.
    def self.open?
      PokeAccess::Puzzles.assist? && $game_variables[119].to_i <= ALL
    end
  end
end

PokeAccess::Game.define("consonancia") do
  jungle = PokeAccess::CNJungle
  jungle::INGREDIENTS.each do |map, ids|
    mechanic(:state, map) do
      auto
      count :cons_jungle_ingredients, :value => lambda { jungle.gathered }, :of => jungle::ALL, :assist => true
      phase lambda { jungle.open? && jungle.gathered < jungle::ALL }, :quiet => true, :hint => :cons_jungle_hint,
                                                                      :hidden => right_way(*ids)
      lulu = map == jungle::LULU[0] ? { :hidden => right_way(jungle::LULU[1]) } : {}
      phase lambda { jungle.open? }, { :quiet => true, :hint => :cons_jungle_back }.merge!(lulu)
      solved(nil, :quiet => true) { $game_variables[119].to_i > jungle::ALL }
    end
  end
end
