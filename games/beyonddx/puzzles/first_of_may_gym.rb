# 1st of May Gym (map 276): Kalau shows for an instant beside four floor tiles with no graphic (events 10, 12, 15 and
# 17), each turning on one of switches 112 to 115 the first time; with all four on, the tile before his place (event 21,
# at (7, 9)) turns on switch 117 and he stands there to be fought (event 22). The trainers' clues tell where the tiles
# are. KEYS holds each tile's switch and the way Kalau shows from it, TILES where it is; his badge is switch 10.
module PokeAccess
  module BdxMayGym
    MAP = 276
    BADGE = 10
    HERE = 117
    CALL = 21
    KEYS = { 10 => [112, 4], 12 => [113, 4], 15 => [114, 8], 17 => [115, 2] }
    TILES = { 10 => [1, 12], 12 => [14, 17], 15 => [11, 7], 17 => [7, 2] }

    # True once Kalau has shown beside all four tiles.
    def self.all_seen?
      KEYS.values.all? { |s, _dir| $game_switches[s] }
    end

    # The assist's hint: the tiles still to step on, or with all four the one that makes him appear.
    def self.hint
      left = KEYS.keys.sort.reject { |ev| $game_switches[KEYS[ev][0]] }
      return :bdx_may_call if left.empty?
      [:bdx_may_hint, { :list => left.map { |ev| TILES[ev].join(", ") }.join("; ") }]
    end

    # What a key tile shows as it is stepped on: Kalau for an instant, the way he shows.
    def self.glimpse(ev)
      [:bdx_kalau_glimpse, { :dir => PokeAccess::Puzzles.face_name(KEYS[ev.id][1]) }]
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  gym = PokeAccess::BdxMayGym
  mechanic(:state, gym::MAP) do
    on_use gym::KEYS.keys, lambda { |ev| gym.glimpse(ev) }
    watch :switch => gym::HERE, :say => :bdx_kalau_here
    count :bdx_kalau_seen, :switches => gym::KEYS.values.map { |s, _dir| s }, :assist => true, :reset => false
    name gym::KEYS.keys, :bdx_kalau_tile, :assist => true,
         :when => lambda { |ev| !$game_switches[gym::KEYS[ev.id][0]] }
    name gym::CALL, :bdx_kalau_call, :assist => true,
         :when => lambda { |_ev| gym.all_seen? && !$game_switches[gym::HERE] }
    hint lambda { gym.hint }
    solved(nil, :quiet => true) { $game_switches[gym::HERE] || $game_switches[gym::BADGE] }
  end
end
