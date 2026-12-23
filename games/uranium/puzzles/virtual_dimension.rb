# The Virtual Dimension memory game (map 62): four tiles (events 3 to 6, left to right, sounding higher each) and a button
# (event 8) that starts a random sequence kept by the game's $Simon handler. Four rounds won (variable 129) open the
# corridor to the north (events 7 and 19 to 22).
module PokeAccess
  module UraniumSimon
    # The event id of the tile the player must press next, or nil while no sequence waits for the player.
    def self.next_tile
      game = $Simon
      return nil unless game && game.instance_variable_get(:@simonRunning)
      answer = game.instance_variable_get(:@simonAnswer)
      played = game.instance_variable_get(:@simonPlayer)
      return nil unless answer && played
      color = answer[played.length]
      color ? [3, 4, 5, 6][color] : nil
    end

    # Whether the player stands on the tile to press, which only counts when it is stepped on anew.
    def self.again?
      ev = next_tile && $game_map.events[next_tile]
      ev ? ev.x == $game_player.x && ev.y == $game_player.y : false
    end

    # The next tile in the list, told apart when it is the one under the player.
    def self.label; again? ? :ura_po_simon_again : :ura_po_simon_next; end

    # The next tile for the info key, or nothing while no sequence waits.
    def self.hint
      ev = next_tile && $game_map.events[next_tile]
      return "" unless ev
      again? ? :ura_po_simon_again : [:ura_po_simon_hint, { :x => ev.x, :y => ev.y }]
    end

    # Whether an event is a tile a walk keeps off, as any but the next one loses the round.
    def self.tile?(event); event.id.between?(3, 6) && !next_tile.nil?; end
  end
end

PokeAccess::Game.define("uranium") do
  mechanic(:state, 62) do
    auto
    arrival_hint :ura_po_simon_rule, :once => true
    solved(nil, :quiet => true) { $game_variables[129].to_i >= 4 }
    count :ura_po_simon_rounds, :value => lambda { [$game_variables[129].to_i, 4].min }, :of => 4
    name 3..6, :ura_po_simon_tile, :numbered => true
    name 8, :ura_po_simon_button
    avoid lambda { |ev| PokeAccess::UraniumSimon.tile?(ev) }
    hint lambda { PokeAccess::UraniumSimon.hint }
    (3..6).each do |id|
      spot :event => id, :label => lambda { PokeAccess::UraniumSimon.label }, :assist => true,
           :when => lambda { PokeAccess::UraniumSimon.next_tile == id }
    end
  end
end
