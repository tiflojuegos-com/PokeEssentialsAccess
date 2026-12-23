# Jiwe Gym (map 266): slide tiles (events 13 and 15 to 32, no graphic over the arrows the tiles draw) each carry the
# player a few tiles the way they point; a pad (event 10) sends the player back to (6, 24), by the entrance. DIRS holds
# the way each arrow carries. WAY holds, for each box of tiles, the arrow (or the pad) that leads on toward Jengo (event
# 14), worked out from every tile over the map's own tiles and the arrows' move routes; from the rest he is walked to.
# Jengo's badge is switch 6.
module PokeAccess
  module BdxJiweGym
    MAP = 266
    BADGE = 6
    PAD = 10
    BACK = [6, 24]
    DIRS = { 13 => 2, 15 => 8, 16 => 2, 17 => 4, 18 => 8, 19 => 2, 20 => 2, 21 => 2, 22 => 2, 23 => 8, 24 => 8,
             25 => 2, 26 => 2, 27 => 2, 28 => 4, 29 => 8, 30 => 6, 31 => 2, 32 => 2 }
    WAY = [[[2, 2, 11, 13], 10], [[2, 5, 15, 15], 13], [[7, 7, 15, 15], 17], [[7, 10, 13, 13], 28],
           [[9, 10, 14, 18], 28], [[5, 7, 17, 18], 30], [[6, 6, 20, 20], 29], [[7, 9, 19, 20], 23],
           [[2, 2, 17, 20], 18], [[1, 11, 21, 26], 18]]

    # An arrow's spoken name: the way it points.
    def self.label(ev)
      PokeAccess::I18n.t(:bdx_arrow, :dir => PokeAccess::Puzzles.face_name(DIRS[ev.id]))
    end

    # The arrow or pad that leads on from where the player stands, as an event id, or nil where Jengo is walked to.
    def self.next_event
      x = $game_player.x
      y = $game_player.y
      box = WAY.find { |(x0, x1, y0, y1), _ev| x >= x0 && x <= x1 && y >= y0 && y <= y1 }
      box && box[1]
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  gym = PokeAccess::BdxJiweGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::DIRS.keys, lambda { |ev| gym.label(ev) }
    name gym::PAD, :bdx_warp_pad
    avoid gym::PAD, :assist => true
    sent_back :loc_teleport_back, :to => gym::BACK, :events => [gym::PAD]
    gym::WAY.map { |_box, ev| ev }.uniq.each do |ev|
      phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[gym::BADGE] && gym.next_event == ev }, :quiet => true,
            :hint => :puzzle_right_way_hint, :hidden => right_way(ev)
    end
    solved(nil, :quiet => true) { $game_switches[gym::BADGE] }
  end
end
