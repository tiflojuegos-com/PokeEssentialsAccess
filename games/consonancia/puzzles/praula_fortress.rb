# The Praula Fortress (maps 457 to 460): rooms joined by teleporters and stairs, and barriers of six tiles that the
# electronic card opens when one of their three lower tiles is used. The card lies in a Poke Ball of map 457 at (22, 9),
# five rooms past the first barrier's; that barrier and the one of map 460 stand on the way to Paolo, whose defeat is
# switch 164, and that of map 459 only guards a Poke Ball. With the assist, room by room, the way to the card, back with
# it to the barrier, and on to Paolo.
module PokeAccess
  module CNPraula
    CARD = :ELECTRONICCARD
    DONE = 164
    # The scene across the way back from the card (event 43 of map 457, from its self switch A until switch 163), which
    # leads there and back by itself.
    SCENE = 43
    SCENE_SEEN = 163
    # Per map: the barrier's six events, the three lower ones the card is used on and the ground it is used from.
    BARRIERS = { 457 => [(23..28).to_a, [23, 25, 27], [17, 52, 28, 47]], 459 => [(17..22).to_a, [17, 19, 21], [6, 40, 6, 24]],
                 460 => [(12..17).to_a, [12, 14, 16], [3, 12, 17, 22]] }
    # The rooms that lead nowhere, and the way back out of each.
    ASTRAY = [[457, [77, 82, 30, 37], [15]], [458, [5, 22, 42, 45], [11]], [458, [5, 8, 25, 28], [9]],
              [458, [84, 89, 39, 48], [13]], [459, [67, 73, 31, 33], [9]], [459, [75, 87, 25, 33], [11]]]
    # From each room, the event that goes on: to the card, back to the first barrier with it, and on past it.
    TO_CARD = [[457, [17, 52, 28, 47], [10]], [457, [69, 83, 8, 16], [14]], [457, [54, 58, 9, 14], [17]],
               [457, [6, 10, 9, 14], [20]], [458, [5, 18, 7, 11], [17]], [458, [29, 37, 7, 11], [19]],
               [457, [22, 43, 9, 14], [29]], [459, [6, 40, 6, 24], [16]]].concat(ASTRAY)
    BACK = [[457, [22, 43, 9, 14], [22]], [458, [29, 37, 7, 11], [18]], [458, [5, 18, 7, 11], [16]],
            [457, [6, 10, 9, 14], [18]], [457, [54, 58, 9, 14], [16]], [457, [69, 83, 8, 16], [12]],
            [459, [6, 40, 6, 24], [16]]].concat(ASTRAY)
    ON = [[457, [17, 52, 28, 47], [8]], [458, [33, 71, 15, 32], [6]], [458, [80, 94, 7, 11], [15]],
          [459, [52, 87, 6, 17], [12]], [459, [45, 49, 30, 33], [15]], [457, [69, 74, 30, 36], [9]],
          [460, [3, 30, 7, 22], [7]], [460, [2, 29, 33, 44], [10]], [460, [47, 49, 34, 39], [38]]].concat(BACK)

    # True when the bag holds the electronic card.
    def self.card?
      PokeAccess::FieldMoves.bag_has?(CARD)
    end

    # The assist's line key, with the card's name as the game gives it.
    def self.hint(key)
      [key, { :item => PokeAccess::Data.item_name(CARD).to_s }]
    end

    # True once the barrier of a map, by one of its lower events, is open.
    def self.open?(map)
      $game_self_switches[[map, BARRIERS[map][1][0], "A"]] ? true : false
    end

    # The way the assist is on: :card, :back or :on; nil without it and once Paolo is beaten.
    def self.leg
      return nil if $game_switches[DONE] || !PokeAccess::Puzzles.assist?
      return :on if open?(457)
      card? ? :back : :card
    end

    # True with the card in the bag, beside a barrier still shut.
    def self.at_barrier?(map)
      !leg.nil? && card? && !open?(map) && !PokeAccess::CNWays.on([[map, BARRIERS[map][2], [0]]]).empty?
    end

    # The events that go on from the player's room: a shut barrier's lower tiles by it, with the card, else the leg's.
    def self.way
      here = leg
      return [] unless here
      map = $game_map.map_id
      return BARRIERS[map][1] if BARRIERS[map] && at_barrier?(map)
      return [SCENE] if map == 457 && $game_self_switches[[457, SCENE, "A"]] && !$game_switches[SCENE_SEEN]
      PokeAccess::CNWays.on({ :card => TO_CARD, :back => BACK, :on => ON }[here])
    end
  end
end

PokeAccess::Game.define("consonancia") do
  pr = PokeAccess::CNPraula
  ways = PokeAccess::CNWays
  [457, 458, 459, 460].each do |map|
    all, lower = pr::BARRIERS[map]
    mechanic(:state, map) do
      auto
      name all, :cons_barrier, :grouped => true if all
      ids = ways.events(pr::TO_CARD.dup.concat(pr::ON), map).concat(lower || [])
      ids.push(pr::SCENE) if map == 457
      ids.uniq.each do |id|
        spot :event => id, :label => :puzzle_right_way, :assist => true, :when => lambda { pr.way.include?(id) }
      end
      if all
        phase lambda { pr.at_barrier?(map) }, :quiet => true, :hint => lambda { pr.hint(:cons_praula_open_hint) }
      end
      phase lambda { pr.leg == :card }, :quiet => true, :hint => lambda { ways.hint(*pr.hint(:cons_praula_card_hint)) }
      phase lambda { pr.leg == :back }, :quiet => true, :hint => lambda { ways.hint(*pr.hint(:cons_praula_back_hint)) }
      phase lambda { pr.leg == :on }, :quiet => true, :hint => lambda { ways.hint(:cons_praula_on_hint) }
    end
  end
end
