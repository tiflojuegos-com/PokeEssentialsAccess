# The Ushiromiya mansion on Rokkenjima (maps 199 to 202): past the eight-digit door, which core reads, a Poke Ball of
# map 202 at (25, 29) holds the golden ring. The poem by the entrance of map 199 asks for it to be offered to the
# witch's portrait, drawn on the wall over event 12 at (12, 29); Beatrice then fights and gives the golden key, which
# opens the lock of event 13 on map 202 at (25, 25), to the gold (event 17) and the magic chest (event 7, variable 115 once
# opened), used facing up. The portrait and the lock are named as they are seen; with the assist, room by room, the way
# to the next link of the chain, until the gold is taken and the chest opened.
module PokeAccess
  module CNRokkenjima
    RING = :GOLDENRING
    KEY = :GOLDENKEY
    PORTRAIT = [199, 12]
    LOCK = [202, 13]
    GOLD = [202, 17]
    CHEST = 115
    # The rooms round the four halls, each with its door back.
    SIDES = [[200, [55, 70, 27, 34], [5]], [200, [55, 70, 7, 13], [4]], [200, [3, 12, 27, 33], [3]],
             [200, [38, 46, 27, 35], [9]], [200, [3, 12, 6, 12], [2]], [200, [38, 46, 6, 14], [8]],
             [200, [21, 29, 6, 14], [6]], [200, [21, 29, 27, 35], [7]], [202, [38, 47, 27, 33], [11]],
             [202, [38, 47, 5, 12], [10]], [202, [3, 12, 27, 33], [9]], [202, [3, 12, 6, 12], [8]]]
    # The hall with the poem, the hall past it and the room behind its code door, and the one behind the lock.
    HALL = [21, 29, 26, 35]
    VAULT = [21, 29, 5, 14]
    # Per link, from each room, the events that go on.
    WAYS = { :ring => [[199, nil, [13, 18]], [201, nil, [2]], [202, HALL, [18]]].concat(SIDES),
             :offer => [[202, HALL, [12]], [201, nil, [7, 8]], [199, nil, [12]]].concat(SIDES),
             :lock => [[199, nil, [13, 18]], [201, nil, [2]], [202, HALL, [13]]].concat(SIDES),
             :chest => [[199, nil, [13, 18]], [201, nil, [2]], [202, HALL, [13]], [202, VAULT, [7, 17]]].concat(SIDES) }
    HINTS = { :ring => :cons_rokken_ring_hint, :offer => :cons_rokken_offer_hint, :lock => :cons_rokken_lock_hint,
              :chest => :cons_rokken_chest_hint }

    # True once an event's first self switch is on: Beatrice beaten, the lock opened, the gold taken.
    def self.done?(where)
      $game_self_switches[[where[0], where[1], "A"]] ? true : false
    end

    # The chain's next link while the assist is on: :ring, :offer, :lock or :chest; nil once the gold and the chest are.
    def self.link
      return nil unless PokeAccess::Puzzles.assist?
      return (done?(GOLD) && $game_variables[CHEST].to_i > 0 ? nil : :chest) if done?(LOCK)
      return :lock if PokeAccess::FieldMoves.bag_has?(KEY)
      return :offer if PokeAccess::FieldMoves.bag_has?(RING)
      done?(PORTRAIT) ? nil : :ring
    end

    # The events that go on from the player's room; behind the lock, what is left of the gold and the chest.
    def self.way
      here = link
      return [] unless here
      ids = PokeAccess::CNWays.on(WAYS[here])
      return ids unless ids.include?(GOLD[1])
      ids.reject { |id| id == GOLD[1] ? done?(GOLD) : $game_variables[CHEST].to_i > 0 }
    end

    # The assist's line for the link, with the items' names as the game gives them.
    def self.hint
      names = { :ring => PokeAccess::Data.item_name(RING).to_s, :key => PokeAccess::Data.item_name(KEY).to_s }
      PokeAccess::CNWays.hint(HINTS[link], names)
    end
  end
end

PokeAccess::Game.define("consonancia") do
  rk = PokeAccess::CNRokkenjima
  rows = rk::WAYS.values.inject([]) { |all, part| all.concat(part) }
  [199, 200, 201, 202].each do |map|
    mechanic(:state, map) do
      auto
      name rk::PORTRAIT[1], :cons_rokken_portrait if map == rk::PORTRAIT[0]
      name rk::LOCK[1], :cons_rokken_lock, :when => lambda { |_ev| !rk.done?(rk::LOCK) } if map == rk::LOCK[0]
      PokeAccess::CNWays.events(rows, map).each do |id|
        spot :event => id, :label => :puzzle_right_way, :assist => true, :when => lambda { rk.way.include?(id) }
      end
      phase lambda { rk.link }, :quiet => true, :hint => lambda { rk.hint }
    end
  end
end
