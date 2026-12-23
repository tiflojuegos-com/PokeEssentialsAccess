# Alloyed Thicket (map 20), the way to Registeel's chamber (AlloyedInteractions.rb). Alloyed lumps, dropped by its
# avatars and found in bags, are sharpened into blades at a whetsteel; a blade cuts a sapling or fells a tree, whose
# log then bridges a gap, each turning its self switch A on. Vines give an alloyed wire, laid across a path as a trip
# wire for the patrolling Muk and Reavor. CHAIN is the only way to Registeel's door: the saplings 10 and 25, then the
# trees 92 and 94; the last Meltan is past the tree 96. SUPPLIES holds, for each, the lumps and the whetsteels that can
# be got to by then. The bells: 12 calls the two Sensibelle (their self switch B) and 59 sends them off; 13, 14 and 15
# move the Bronzong (B on where it goes), and only 15 rung first takes it to EV16, the one spot where beating it gives
# a Shell Bell; 29 sets Reavor patrolling. The hidden Meltan show once the cave-in scene (EV103) sets switch 110, and
# each found adds to variable 33, nine in all for the quest.
module PokeAccess
  module TecAlloyed
    MAP = 20
    CHAIN = [10, 25, 92, 94]
    MELTAN_TREE = 96
    WHETSTEELS = [11, 17, 18, 19, 20, 21, 22, 23]
    SUPPLIES = { 10 => [[1, 4], [11]], 25 => [[1, 4], [11, 17]], 92 => [[1, 4, 71], [11, 17, 18]],
                 94 => [[1, 4, 71, 48, 51], [11, 17, 18, 23]], 96 => [[1, 4, 71, 32, 40, 48, 50, 51], WHETSTEELS] }
    BELLS = { 12 => :tec_alloy_bell_call, 59 => :tec_alloy_bell_send, 13 => :tec_alloy_bell_bronzong,
              14 => :tec_alloy_bell_bronzong, 15 => :tec_alloy_bell_bronzong, 29 => :tec_alloy_bell_patrol }
    BRONZONG = 63
    SHELL_BELL = 16
    SHELL_BELL_RING = 15
    WIRE_SPOTS = [73, 102]
    MELTAN = [66, 67, 83, 84, 85, 86, 87, 89, 90]
    MELTAN_FOUND = 33
    LAST_MELTAN = 67
    CAVE_IN = 103
    CAVED_IN = 110

    # True when the bag holds the item.
    def self.has?(item)
      $PokemonBag.pbQuantity(item).to_i > 0
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # A self switch of an event of the thicket.
    def self.on?(id, letter = "A")
      $game_self_switches[[MAP, id, letter]] ? true : false
    end

    # The next sapling or tree still standing in the way, or nil: the chain's, then the last Meltan's while it hides.
    def self.next_cut
      id = CHAIN.find { |cut| !on?(cut) }
      return id if id
      $game_switches[CAVED_IN] && !on?(LAST_MELTAN) && !on?(MELTAN_TREE) ? MELTAN_TREE : nil
    end

    # True while the bells can be got to and none has moved the Bronzong, nor has it been beaten.
    def self.bronzong_waits?
      on?(CHAIN[2]) && !on?(BRONZONG) && !on?(BRONZONG, "B")
    end

    # A bell's name: the bell and, with the puzzle assist, what it does.
    def self.bell_label(ev)
      PokeAccess::Puzzles.assist? ? BELLS[ev.id] : :tec_alloy_bell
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
    al::SUPPLIES.each do |id, (lumps, whetsteels)|
      phase lambda { al.cut?(id) && al.has?(:ALLOYEDBLADE) }, :quiet => true, :hint => :tec_alloy_cut_hint,
            :hidden => right_way(id)
      phase lambda { al.cut?(id) && al.has?(:ALLOYEDLUMP) }, :quiet => true, :hint => :tec_alloy_sharpen_hint,
            :hidden => right_way(*whetsteels)
      phase lambda { al.cut?(id) }, :quiet => true, :hint => :tec_alloy_lump_hint, :hidden => right_way(*lumps)
    end
    solved { al.next_cut.nil? }
  end
  mechanic(:state, al::MAP, :part => :bronzong) do
    auto
    phase lambda { PokeAccess::Puzzles.assist? && al.bronzong_waits? }, :quiet => true, :hint => :tec_alloy_bronzong_hint,
          :hidden => right_way(al::SHELL_BELL_RING)
    phase lambda { PokeAccess::Puzzles.assist? && al.on?(al::SHELL_BELL, "B") && !al.on?(al::SHELL_BELL) },
          :quiet => true, :hint => :tec_alloy_shell_bell_hint, :hidden => right_way(al::SHELL_BELL)
    solved { al.on?(al::SHELL_BELL) }
  end
  mechanic(:state, al::MAP, :part => :meltan) do
    auto
    name al::WIRE_SPOTS, :tec_alloy_wire_spot, :assist => true, :when => lambda { |ev| !al.on?(ev.id) }
    name al::MELTAN, :tec_alloy_meltan
    phase lambda { PokeAccess::Puzzles.assist? && $game_switches[al::CAVED_IN] }, :quiet => true,
          :hint => :tec_alloy_meltan_hint, :hidden => right_way(*al::MELTAN)
    phase lambda { PokeAccess::Puzzles.assist? && al.next_cut.nil? }, :quiet => true, :hint => :tec_alloy_cave_in_hint,
          :hidden => right_way(al::CAVE_IN)
    count :tec_alloy_meltan_count, :var => al::MELTAN_FOUND, :of => al::MELTAN.length, :assist => true
    solved { $game_variables[al::MELTAN_FOUND].to_i >= al::MELTAN.length }
  end
end
