# The Praula Fortress (maps 457 to 460): barriers of six tiles that the electronic card, in a Poke Ball of map 457 at
# (22, 9), opens when one of their three lower tiles is used. Those of maps 457 and 460 stand on the way to Paolo, whose
# defeat is switch 164; that of map 459 only guards a Poke Ball.
module PokeAccess
  module CNPraula
    CARD = :ELECTRONICCARD
    DONE = 164
    # Per map: the barrier's six events and the three lower ones the card is used on.
    BARRIERS = { 457 => [(23..28).to_a, [23, 25, 27]], 459 => [(17..22).to_a, [17, 19, 21]],
                 460 => [(12..17).to_a, [12, 14, 16]] }

    # True when the bag holds the electronic card.
    def self.card?
      bag = $bag || $PokemonBag
      bag && bag.respond_to?(:has?) && bag.has?(CARD) ? true : false
    end

    # The assist's line key, with the card's name as the game gives it.
    def self.hint(key)
      [key, { :item => PokeAccess::Data.item_name(CARD).to_s }]
    end

    # True while the assist is on, Paolo is not beaten and the barrier of map, by one of its lower events, stands.
    def self.shut?(map, id)
      PokeAccess::Puzzles.assist? && !$game_switches[DONE] && !$game_self_switches[[map, id, "A"]]
    end
  end
end

PokeAccess::Game.define("consonancia") do
  pr = PokeAccess::CNPraula
  pr::BARRIERS.each do |map, pair|
    all, lower = pair
    mechanic(:state, map) do
      auto
      name all, :cons_barrier, :grouped => true
      phase lambda { pr.shut?(map, lower[0]) && !pr.card? }, :quiet => true,
                                                              :hint => lambda { pr.hint(:cons_praula_card_hint) }
      phase lambda { pr.shut?(map, lower[0]) }, :quiet => true, :hint => lambda { pr.hint(:cons_praula_open_hint) },
                                                :hidden => right_way(*lower)
      solved(nil, :quiet => true) { $game_self_switches[[map, lower[0], "A"]] || $game_switches[pr::DONE] }
    end
  end
end
