# Africanvs' climbing walls: a patch drawn on the rock, with an event at its foot and another at its top, whose page
# asks for the climbing gloves (ESCALADA) in a script and takes the player across with Through on. Core presses the
# wall once the gloves are in the bag; without them the page does nothing, so the assisted route takes the wall as a
# gate that asks for them.
module PokeAccess
  module AfricanusClimbing
    GEAR = :ESCALADA
    MAPS = [43, 50, 72, 80, 86, 129, 234, 236, 241, 264, 300]
    # The check a wall's page opens with.
    CHECK = /pbQuantity\(\s*PBItems::ESCALADA\s*\)\s*>\s*0/
    WALLS = PokeAccess::Routes::ClimbWalls.new(:af_n_climb_wall, GEAR) { |ev| climb_of(ev) }

    # Where an event's climb takes the player, as a shift, or nil for an event that is no wall.
    def self.climb_of(ev)
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array) && list.any? { |c| c.code == 111 && c.parameters[1].to_s =~ CHECK }
      shift = PokeAccess::Routes::ClimbWalls.shift(list)
      shift == [0, 0] ? nil : shift
    end

    # The assisted step up or down the wall in front of (x,y) facing dir ([dx, dy, d]), the way its climb goes, as a
    # gate on the gloves; nil off a wall and once they are in the bag (core's press).
    def self.step(x, y, dir, lvl)
      return nil if PokeAccess::FieldMoves.bag_has?(GEAR)
      WALLS.step(x, y, dir, lvl) { |_ev, shift| PokeAccess::Routes::ClimbWalls.along?(shift, dir) ? shift : nil }
    end
  end
end

PokeAccess::Game.define("africanus") do
  climbing = PokeAccess::AfricanusClimbing
  event_name { |ev| climbing.climb_of(ev) ? PokeAccess::I18n.t(:af_n_climb_wall) : nil }
  assisted_step(:maps => climbing::MAPS, :front_tiles => lambda { |x, y| climbing::WALLS.at?(x, y) }) do |x, y, dir, lvl|
    climbing.step(x, y, dir, lvl)
  end
end
