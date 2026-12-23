# Hoyuelo's megaliths (map 116): five stones with no sprite, named "Papelera" in the editor, each with a type engraved.
# Read Grass (EV73), Water (EV74) and Fire (EV76) in that order, V76 counting the first two, and the last one digs up an
# Expert Belt once (its self switch A); Flying (EV72) and Dark (EV75), or any stone out of order, put V76 back to 0.
module PokeAccess
  module RoyalMegaliths
    MAP = 116
    STONES = 72..76
    ORDER = { 73 => 1, 74 => 2, 76 => 3 }
    LAST = 76
    READ = 76

    # Whether the belt has been dug up.
    def self.done?
      $game_self_switches[[MAP, LAST, "A"]] ? true : false
    end

    # A megalith's name; with the assist and the belt still there, the three of the order say their place in it.
    def self.label(ev)
      return :royal_megalith if done? || !PokeAccess::Puzzles.assist? || !ORDER[ev.id]
      [:royal_megalith_order, { :n => ORDER[ev.id] }]
    end

    # The answer: the order, and how many of it count as read, which the game never tells.
    def self.hint
      [:royal_megalith_hint, { :n => $game_variables[READ].to_i }]
    end
  end
end

PokeAccess::Game.define("royal") do
  stones = PokeAccess::RoyalMegaliths
  mechanic(:state, stones::MAP) do
    auto
    name stones::STONES, lambda { |ev| stones.label(ev) }
    hint lambda { stones.hint }
    solved(nil) { stones.done? }
  end
end
