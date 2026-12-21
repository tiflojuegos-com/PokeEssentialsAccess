# Jiwe Gym (map 266): slide tiles (events 13 and 15 to 32, no graphic over the arrows the tiles draw) each carry the
# player a few tiles the way they point; a pad (event 10) sends the player back to (6, 24), by the entrance. From the
# entrance the way to Jengo (event 14) rides the arrows at (6, 21), (8, 17) and (6, 13), worked out over the map's own
# tiles and the arrows' move routes; DIRS holds the way each arrow carries. Jengo's badge is switch 6.
module PokeAccess
  module BdxJiweGym
    MAP = 266
    BADGE = 6
    PAD = 10
    BACK = [6, 24]
    DIRS = { 13 => 2, 15 => 8, 16 => 2, 17 => 4, 18 => 8, 19 => 2, 20 => 2, 21 => 2, 22 => 2, 23 => 8, 24 => 8,
             25 => 2, 26 => 2, 27 => 2, 28 => 4, 29 => 8, 30 => 6, 31 => 2, 32 => 2 }
    WAY = [18, 30, 28]

    # An arrow's spoken name: the way it points.
    def self.label(ev)
      PokeAccess::I18n.t(:bdx_arrow, :dir => PokeAccess::Puzzles.face_name(DIRS[ev.id]))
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
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[gym::BADGE] }, :quiet => true,
          :hint => :puzzle_right_way_hint, :hidden => right_way(*gym::WAY)
    solved(nil, :quiet => true) { $game_switches[gym::BADGE] }
  end
end
