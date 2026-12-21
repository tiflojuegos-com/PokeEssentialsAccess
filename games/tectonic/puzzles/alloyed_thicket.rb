# Alloyed Thicket (map 20), the way to Registeel's chamber (AlloyedInteractions.rb). Alloyed lumps, dropped by its
# avatars and found in bags, are sharpened into blades at a whetsteel; a blade cuts a sapling or fells a tree, whose
# log then bridges a gap, each turning its self switch A on. Vines give an alloyed wire, laid across a path as a trip
# wire for the patrolling Muk and Reavor. CHAIN is the shortest way to Registeel's door, measured on the map: the
# saplings 10 and 25, then the trees 92 and 94. The bells: 12 calls the two Sensibelle (their self switch B) and 59
# sends them off; 13, 14 and 15 move the Bronzong from 63 to 60, 61 and 62, a step each (B on where it stands); 29
# sets Reavor patrolling. The hidden Meltan show once the cave-in scene sets switch 110, and each found adds to
# variable 33, nine in all for the quest.
module PokeAccess
  module TecAlloyed
    MAP = 20
    CHAIN = [10, 25, 92, 94]
    WHETSTEELS = [11, 17, 18, 19, 20, 21, 22, 23]
    BELLS = { 12 => :tec_alloy_bell_call, 59 => :tec_alloy_bell_send, 13 => :tec_alloy_bell_bronzong,
              14 => :tec_alloy_bell_bronzong, 15 => :tec_alloy_bell_bronzong, 29 => :tec_alloy_bell_patrol }
    BRONZONG = [[63, 13], [60, 14], [61, 15]]
    WIRE_SPOTS = [73, 102]
    MELTAN_FOUND = 33
    MELTAN = 9

    # True when the bag holds the item.
    def self.has?(item)
      $PokemonBag.pbQuantity(item).to_i > 0
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # The next sapling or tree of the chain still standing, or nil.
    def self.next_cut
      CHAIN.find { |id| !$game_self_switches[[MAP, id, "A"]] }
    end

    # A bell's name: the bell and, with the puzzle assist, what it does.
    def self.bell_label(ev)
      PokeAccess::Puzzles.assist? ? BELLS[ev.id] : :tec_alloy_bell
    end

    # True while the puzzle assist is on and the Bronzong stands at spot, not yet beaten: the first spot of the way
    # stands with neither of its switches on, the others with B.
    def self.bronzong_at?(spot)
      return false unless PokeAccess::Puzzles.assist?
      return false if $game_self_switches[[MAP, spot, "A"]]
      b = $game_self_switches[[MAP, spot, "B"]] ? true : false
      spot == BRONZONG[0][0] ? !b : b
    end

    # True while the puzzle assist is on and the chain's next cut is id.
    def self.cut?(id)
      PokeAccess::Puzzles.assist? && next_cut == id
    end
  end
end

PokeAccess::Game.define("tectonic") do
  al = PokeAccess::TecAlloyed
  mechanic(:state, al::MAP) do
    auto
    name al::WHETSTEELS, :tec_alloy_whetsteel
    name [10, 25, 27, 28, 30], :tec_alloy_sapling
    name [92, 94, 96, 98], :tec_alloy_tree
    name [93, 95, 97, 99], :tec_alloy_log
    name [54, 55], :tec_alloy_vines
    name al::BELLS.keys, lambda { |ev| al.bell_label(ev) }
    al::CHAIN.each do |id|
      phase lambda { al.cut?(id) && al.has?(:ALLOYEDBLADE) }, :quiet => true, :hint => :tec_alloy_cut_hint,
            :hidden => right_way(id)
      phase lambda { al.cut?(id) && al.has?(:ALLOYEDLUMP) }, :quiet => true, :hint => :tec_alloy_sharpen_hint,
            :hidden => right_way(*al::WHETSTEELS)
      phase lambda { al.cut?(id) }, :quiet => true, :hint => :tec_alloy_lump_hint
    end
    solved { al.next_cut.nil? }
  end
  mechanic(:state, al::MAP, :part => :bronzong) do
    auto
    al::BRONZONG.each do |spot, bell|
      phase lambda { al.bronzong_at?(spot) }, :quiet => true, :hint => :tec_alloy_bronzong_hint,
            :hidden => right_way(bell)
    end
  end
  mechanic(:state, al::MAP, :part => :extras) do
    auto
    name al::WIRE_SPOTS, :tec_alloy_wire_spot, :assist => true,
         :when => lambda { |ev| !$game_self_switches[[al::MAP, ev.id, "A"]] }
    name(/Hiding meltan/, :tec_alloy_meltan)
    count :tec_alloy_meltan_count, :var => al::MELTAN_FOUND, :of => al::MELTAN, :assist => true
    hint :tec_alloy_extras_hint
    active { PokeAccess::Puzzles.assist? }
  end
end
