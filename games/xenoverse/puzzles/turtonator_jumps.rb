# The Turtonator of Vulcano Pulsar (maps 119 to 125) and of its nest (map 533): standing in the lava they are stepping
# stones, crossed by the action button on the unseen events named "Salto", each of which jumps the player over them. Each is
# listed with the way it goes; the one whose Turtonator refuses until after the League (map 125, switch 576), by its Pokemon.
module PokeAccess
  module XenoTurtonatorJumps
    MAPS = [119, 120, 121, 123, 124, 125, 533]
    SPOT = /\ASalto\z/
    SET_ROUTE = 209
    JUMP = 14
    TEXT = 101

    # How far an event's live page jumps the player, as [dx, dy], or nil for one that does not.
    def self.leap(ev)
      moves = commands(ev, SET_ROUTE).select { |c| c.parameters[0] == -1 }.map { |c| c.parameters[1].list }
      jumps = moves.flatten.select { |m| m.code == JUMP }.map { |m| m.parameters }
      return nil if jumps.empty?
      [0, 1].map { |axis| jumps.inject(0) { |sum, by| sum + by[axis].to_i } }
    end

    # The commands of a code in an event's live page.
    def self.commands(ev, code)
      list = PokeAccess.ivar(ev, :@list)
      list.is_a?(Array) ? list.select { |c| (c.code rescue 0) == code } : []
    end

    # A spot's name: the jump and the way it goes, the Pokemon that lets nobody past, or nil for one that does nothing.
    def self.label(ev)
      pokemon = PokeAccess::Data.species_name(:TURTONATOR).to_s
      by = leap(ev)
      return commands(ev, TEXT).empty? ? nil : pokemon unless by
      side = if by[1] < 0 then :dir_up
             elsif by[1] > 0 then :dir_down
             else by[0] < 0 ? :dir_left : :dir_right
             end
      [:xv_jump_spot, { :pokemon => pokemon, :dir => PokeAccess::I18n.t(side) }]
    end
  end
end

PokeAccess::Game.define("xenoverse") do
  jumps = PokeAccess::XenoTurtonatorJumps
  mechanic(:state, jumps::MAPS, :part => :jumps) do
    auto
    name jumps::SPOT, lambda { |ev| jumps.label(ev) }, :when => lambda { |ev| !jumps.label(ev).nil? }
  end
end
