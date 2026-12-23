# Mt. Aoraki, chamber 3 (map 362): eight Strength boulders and eleven tiles a parallel event checks for them. A boulder
# on its tile turns a switch on: 155, 157, 158, 159 and 161 break ice blocks for good; 151 to 154, 156 and 160 lower
# spikes (151 and 160 also break blocks) and raise them again once the boulder leaves. The four spikes of column 21
# (switches 151 to 154) close the way to Frigometri (21, 9), who ends the chamber (switch 146). The engine keeps a
# pushed event off ice, so boulders only move over rock. The order of the boulders is given with the assist alone. The
# switch tiles are drawn with the caves' tile 439, here, in chamber 2 (map 361) and on the way in (map 358), and the free
# camera names each.
module PokeAccess
  module HeroLegacySwitchChamber
    SWITCH_TILE = 439
    SWITCH_MAPS = [358, 361, 362]

    # True where the map draws a switch tile on any layer.
    def self.switch_tile?(x, y)
      (0...3).any? { |z| $game_map.data[x, y, z] == SWITCH_TILE }
    end

    # Each boulder's step (HeroLegacyBoulders), in an order that gets there from the entrance (21, 24) whichever ice an
    # earlier visit left broken; three boulders serve two tiles in turn.
    STEPS = [[3, [21, 17], 151, [[[21, 19], "U2"]]], [13, [12, 20], 155, [[[16, 21], "D1 L5 U2 R1"]]],
             [13, [10, 17], 156, [[[12, 20], "L1 U3 L1"], [[16, 21], "D1 L5 U5 L1"]]],
             [23, [8, 10], 157, [[[8, 11], "U1"]]], [23, [13, 13], 152, [[[8, 11], "U1 R2 D4 R3 U1"]]],
             [31, [12, 5], 158, [[[15, 15], "U10 L3"]]], [24, [30, 9], 159, [[[24, 5], "R4 D1 R3 D3 L1"]]],
             [49, [28, 15], 160, [[[33, 18], "L2 U3 L3"]]], [51, [27, 15], 161, [[[26, 19], "U3 R1 U1"]]],
             [58, [27, 10], 154, [[[28, 13], "R2 U2 L3 U1"]]], [31, [21, 5], 153, [[[12, 5], "R9"], [[15, 15], "U10 R6"]]]]
    # The boulder that shuts the way on from its start, where each visit puts it back, though its ice stays broken, and
    # from most tiles of its way.
    PLUG = 24

    # Whether a step is still to be done: its switch off, or the plug short of its tile on its way there.
    def self.pending?(step)
      return true unless $game_switches[step[2]]
      rock = step[0] == PLUG ? $game_map.events[PLUG] : nil
      rock && PokeAccess::HeroLegacyBoulders.left(step[3], rock.x, rock.y) ? true : false
    end
  end
end

PokeAccess::Game.define("herolegacy") do
  switches = PokeAccess::HeroLegacySwitchChamber
  mechanic(:state, 362) do
    auto
    name(/\ASpikes\z/, :hl_spikes)
    name(/\AEisblock/, :hl_ice_block)
    switches::STEPS.each do |step|
      phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[146] && switches.pending?(step) },
            PokeAccess::HeroLegacyBoulders.phase(switches::STEPS, step, :hl_boulder_to, :hl_switch_tile)
    end
    arrival_hint :hl_q3_rule
    solved { $game_switches[146] }
  end
  camera_tile(:maps => switches::SWITCH_MAPS, :tiles => lambda { |x, y| switches.switch_tile?(x, y) }) do |_x, _y|
    PokeAccess::I18n.t(:hl_switch_tile)
  end
end
