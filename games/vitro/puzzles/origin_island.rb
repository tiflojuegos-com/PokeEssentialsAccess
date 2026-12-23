# Vitro's Origin Island (map 152): a triangle (event 3) that moves to another spot and turns a shade redder each time it is
# touched, counted in variable 48, with a sound and no text. After ten moves the next touch brings Deoxys out; leaving it
# uncaught starts the count again, and catching it sets the variable to 11. Where the triangle goes is said as it moves.
module PokeAccess
  module VitroOrigin
    TRIANGLE = 3
    COUNT = 48
    MOVES = 10

    # Where the triangle has gone, from the player; nil once Deoxys is out, or the count back to none, as it leaves.
    def self.moved
      ev = $game_map.events[TRIANGLE]
      return nil unless ev && $game_variables[COUNT].between?(1, MOVES)
      dx = ev.x - $game_player.x
      dy = ev.y - $game_player.y
      moves = [dy < 0 ? 8 : 2] * dy.abs + [dx < 0 ? 4 : 6] * dx.abs
      [:vitro_origin_moved, { :at => PokeAccess::Routes::Text.steps(moves) }]
    end

    # How many touches are left before Deoxys comes out.
    def self.left
      [:vitro_origin_hint, { :n => MOVES + 1 - $game_variables[COUNT] }]
    end
  end
end

PokeAccess::Game.define("vitro") do
  mechanic(:state, 152) do
    name PokeAccess::VitroOrigin::TRIANGLE, :vitro_n_triangle
    watch :var => PokeAccess::VitroOrigin::COUNT, :say => lambda { PokeAccess::VitroOrigin.moved }
    solved { $game_variables[PokeAccess::VitroOrigin::COUNT] > PokeAccess::VitroOrigin::MOVES }
    hint lambda { PokeAccess::VitroOrigin.left }
  end
end
