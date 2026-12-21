# Connor's Yard (map 107): Rafael's gym door (event 1) has a combination lock that opens with four digit slips in the
# bag (its self switch A). Eight slips lie around Velenz: item balls that set their self switch A, the haunted
# psychic of the Rearranged Building who gives one after the nightmare (C) and an avatar that drops one when beaten (A).
module PokeAccess
  module TecDigitSlips
    MAP = 107
    DOOR = 1
    NEEDED = 4
    SLIPS = [[8, 24, "A"], [9, 4, "A"], [100, 1, "C"], [105, 2, "A"], [109, 2, "A"], [111, 3, "A"], [112, 4, "A"],
             [114, 12, "A"]]

    # How many slips the bag holds.
    def self.held
      $PokemonBag.pbQuantity(:DIGITSLIP).to_i
    rescue StandardError => e
      PokeAccess.swallowed(e)
      0
    end

    # True once the lock is open.
    def self.open?
      $game_self_switches[[MAP, DOOR, "A"]] ? true : false
    end

    # The assist's hint: the maps whose slip is still to be found, or the door itself once enough are held.
    def self.hint
      return :tec_slips_hint_door if held >= NEEDED
      left = SLIPS.reject { |m, e, s| $game_self_switches[[m, e, s]] }
      names = left.map { |m, _e, _s| PokeAccess::Locator.map_name(m) }.reject { |n| n.to_s.empty? }
      [:tec_slips_hint, { :places => names.uniq.join(", ") }]
    end
  end
end

PokeAccess::Game.define("tectonic") do
  slips = PokeAccess::TecDigitSlips
  mechanic(:state, slips::MAP) do
    auto
    name slips::DOOR, :tec_slips_door, :when => lambda { |_ev| !slips.open? }
    count :tec_slips_count, :value => lambda { [slips.held, slips::NEEDED].min }, :of => slips::NEEDED
    hint lambda { slips.hint }
    solved { slips.open? }
  end
end
