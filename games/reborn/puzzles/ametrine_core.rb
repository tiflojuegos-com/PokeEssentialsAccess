# Ametrine Core (maps 870 and 872), Heatran's quest: each cavern stands twice on its map, hot to the east with Cal and cold
# to the west with Blake, who swap it by its entrance. A red crystal, on the hot side, clears on both the crystals in the way;
# a blue one, on the cold side, raises on both the lava rocks to hop across. Variable 631 is the quest's.
module PokeAccess
  module RebornHeatran
    QUEST = 631
    # The quest's value while each map is worked, and its crystals' events with the switch each turns on, by colour.
    MAPS = {
      870 => [4, { 29 => 1694, 21 => 1697, 60 => 1698, 61 => 1699 },
              { 8 => 1700, 103 => 1701, 120 => 1702, 121 => 1703, 122 => 1704, 123 => 1705, 124 => 1706 }],
      872 => [5, { 32 => 1709, 33 => 1710, 34 => 1711 }, { 53 => 1712, 54 => 1713, 55 => 1714, 56 => 1715 }]
    }

    # True while map id waits for its crystals.
    def self.live?(id); $game_variables[QUEST].to_i == MAPS[id][0]; end

    # A crystal's name by its colour, and whether it has been used.
    def self.label(switch, colour)
      "rbn_he_#{colour}#{'_used' if $game_switches[switch]}".to_sym
    end

    # What a crystal did, with the nearest place it changed: the closest event a page of which waits for its switch.
    def self.change(switch, colour, crystal)
      links = PokeAccess::World::Mechanics::Links
      waits = lambda { |page| page.condition.switch1_valid && page.condition.switch1_id == switch }
      spots = ($game_map.events || {}).values.select { |ev| ev.id != crystal && links.pages(ev).any?(&waits) }
      near = spots.map { |ev| [ev.x - $game_player.x, ev.y - $game_player.y] }.min_by { |dx, dy| dx.abs + dy.abs }
      near && ["rbn_he_#{colour}_done".to_sym, { :where => PokeAccess::Locator.dir_phrase(near[0], near[1]) }]
    end

    # With the assist, how many crystals of each colour are left.
    def self.hint(id)
      red, blue = MAPS[id][1, 2].map { |list| list.values.reject { |s| $game_switches[s] }.length }
      [:rbn_he_hint, { :red => red, :blue => blue }]
    end
  end
end

PokeAccess::Game.define("reborn") do
  core = PokeAccess::RebornHeatran
  core::MAPS.each do |map, (_at, red, blue)|
    mechanic(:state, map) do
      auto
      [[red, :red], [blue, :blue]].each do |list, colour|
        list.each do |id, switch|
          name id, lambda { |_ev| core.label(switch, colour) }
          watch :switch => switch, :label => "rbn_he_#{colour}".to_sym, :say => lambda { core.change(switch, colour, id) }
        end
      end
      count :rbn_he_count, :switches => red.values.dup.concat(blue.values), :reset => false
      arrival_hint lambda { core.live?(map) ? :rbn_he_rule : nil }
      hint lambda { core.hint(map) }
      active { core.live?(map) }
      solved(nil, :quiet => true) { !core.live?(map) }
    end
  end
end
