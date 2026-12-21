# The Ushiromiya mansion on Rokkenjima (maps 199 to 202): past the eight-digit door, which core reads, a Poke Ball of
# map 202 at (25, 29) holds the golden ring. The poem by the entrance of map 199 asks for it to be offered to the
# witch's portrait, drawn on the wall over event 12 at (12, 29); Beatrice then fights and gives the golden key, which
# opens the lock of event 13 on map 202 at (25, 25), to the gold and the magic chest (event 7), opened facing up.
# The portrait and the lock are named as they are seen; with the assist, the next link of the chain is the way on.
module PokeAccess
  module CNRokkenjima
    RING = :GOLDENRING
    KEY = :GOLDENKEY
    BALL = [202, 18]
    PORTRAIT = [199, 12]
    LOCK = [202, 13]

    # True when the bag holds item.
    def self.has?(item)
      bag = $bag || $PokemonBag
      bag && bag.respond_to?(:has?) && bag.has?(item) ? true : false
    end

    # True once the event's first self switch is on: the ball taken, Beatrice beaten, the lock opened.
    def self.done?(where)
      $game_self_switches[[where[0], where[1], "A"]] ? true : false
    end

    # The chain's next link while the assist is on: :ring, :offer, :lock or :chest.
    def self.link
      return nil unless PokeAccess::Puzzles.assist?
      return :chest if done?(LOCK)
      return :lock if has?(KEY)
      return :offer if has?(RING)
      done?(PORTRAIT) ? nil : :ring
    end

    # The assist's line for link, with the items' names as the game gives them.
    def self.hint(link)
      key = { :ring => :cons_rokken_ring_hint, :offer => :cons_rokken_offer_hint, :lock => :cons_rokken_lock_hint,
              :chest => :cons_rokken_chest_hint }[link]
      [key, { :ring => PokeAccess::Data.item_name(RING).to_s, :key => PokeAccess::Data.item_name(KEY).to_s }]
    end
  end
end

PokeAccess::Game.define("consonancia") do
  rk = PokeAccess::CNRokkenjima
  { 199 => { :offer => [rk::PORTRAIT[1]] }, 200 => {}, 201 => {},
    202 => { :ring => [rk::BALL[1]], :lock => [rk::LOCK[1]], :chest => [7] } }.each do |map, ways|
    mechanic(:state, map) do
      auto
      name rk::PORTRAIT[1], :cons_rokken_portrait if map == rk::PORTRAIT[0]
      name rk::LOCK[1], :cons_rokken_lock, :when => lambda { |_ev| !rk.done?(rk::LOCK) } if map == rk::LOCK[0]
      [:ring, :offer, :lock, :chest].each do |link|
        way = ways[link] ? { :hidden => right_way(*ways[link]) } : {}
        phase lambda { rk.link == link }, { :quiet => true, :hint => lambda { rk.hint(link) } }.merge!(way)
      end
    end
  end
end
