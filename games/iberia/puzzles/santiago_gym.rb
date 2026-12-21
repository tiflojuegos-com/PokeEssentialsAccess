# Santiago Gym (map 188): a dark hall where only a circle round the player shows. A stone path winds to Rosalía's door;
# the rest of the floor is terrain tag 4 (Rock), and the game drops a player who steps on it to the basement (map 189,
# 6, 15), whatever map, though only this one has it. Three Farfetch'd walk the path ahead once the player comes beside
# them. With the puzzle assist the drop is named and the routes keep to the path. Rosalía's badge is switch 260.
module PokeAccess
  module IberiaSantiagoGym
    MAP = 188
    BASEMENT = 189
    BADGE = 260
    GUIDES = [17, 20, 22]

    # True where (x, y) of the gym is floor that drops to the basement.
    def self.drop?(x, y)
      $game_map.map_id == MAP && PokeAccess::World::Terrain.kind(x, y) == :rock
    end

    # The line for a fall from the gym onto the basement's landing, else nil.
    def self.fell(from, to)
      from[2] == MAP && to == [6, 15, BASEMENT] ? PokeAccess::I18n.t(:ib_santiago_fell) : nil
    end
  end
end

PokeAccess::Game.define("iberia") do
  gym = PokeAccess::IberiaSantiagoGym
  terrain_rule(:kinds => [:rock], :assist => true) { |x, y, _d| gym.drop?(x, y) ? false : nil }

  PokeAccess::World::Terrain.label_rule do |x, y|
    gym.drop?(x, y) ? (PokeAccess::Puzzles.assist? ? :ib_santiago_drop : false) : nil
  end

  PokeAccess::Locator.teleport_cause(:iberia_santiago_fall) { |from, to| gym.fell(from, to) }

  mechanic(:state, gym::MAP) do
    auto
    name gym::GUIDES, :ib_santiago_guide
    arrival_hint :ib_santiago_rule
    hint :ib_santiago_hint
    active { PokeAccess::Puzzles.assist? && !$game_switches[gym::BADGE] }
    solved { $game_switches[gym::BADGE] }
  end
end
