# Victory Road's volcano (map 184): six boulders (events 1, 2, 5, 6, 7 and 8) fill six holes (events 34 to 39, their self
# switch A on once filled) and each filled pair raises one bridge over the lava. The west bridge (holes 34 and 35) leads to
# the south, whose holes 38 and 39 raise the central bridge, and that one to the east, whose holes 36 and 37 raise the
# north-east bridge, the only way to the apex. A boulder falls into the holes of its own pair alone; coming into the map
# again, or going out of a bridge's room by its door, puts back those still out.
module PokeAccess
  module UraniumVictoryRoad
    # The rooms of the three bridges in the order they are reached, each with the door it is left by; the last one from the
    # far end of the central bridge on, whose tiles are events of their own.
    def self.rooms
      @rooms ||= [
        [[19, 49], { :box => [18, 43, 46, 63], :entry => [19, 50], :out => [[19, 49]] },
         { 34 => [[30, 54], [6, 2]], 35 => [[30, 52], [4, 8]] }, [[1, [34, 35]], [2, [35, 34]]]],
        [[17, 81], { :box => [16, 29, 80, 91], :entry => [17, 82], :out => [[17, 81]] },
         { 38 => [[26, 81], [8, 4]], 39 => [[28, 81], [8, 6]] }, [[8, [39, 38]], [7, [38, 39]]]],
        [[51, 56], { :box => [58, 68, 46, 63], :entry => [58, 56], :out => [[58, 56]] },
         { 36 => [[59, 48], [2]], 37 => [[68, 48], [8]] }, [[5, [36]], [6, [37]]]]
      ].map { |door, room, holes, takes| [door, PokeAccess::UraniumHoles.new(184, room, holes, takes)] }
    end

    # Whether an event's self switch A is on: a hole filled, or a boulder fallen into one.
    def self.filled?(id)
      $game_self_switches[[184, id, "A"]] ? true : false
    end

    # Whether all the holes given are filled.
    def self.done?(*ids)
      ids.all? { |id| filled?(id) }
    end
  end
end

PokeAccess::Game.define("uranium") do
  mechanic(:state, 184) do
    auto
    arrival_hint :ura_po_vr_rule, :once => true
    solved(nil, :quiet => true) { PokeAccess::UraniumVictoryRoad.done?(*(34..39)) }
    name 34..39, lambda { |ev| PokeAccess::UraniumVictoryRoad.filled?(ev.id) ? nil : :ura_po_vr_hole }
    count :ura_po_vr_west, :selfs => [[34, 35], "A", 184], :of => 2
    count :ura_po_vr_center, :selfs => [[38, 39], "A", 184], :of => 2
    count :ura_po_vr_northeast, :selfs => [[36, 37], "A", 184], :of => 2
    rooms = PokeAccess::UraniumVictoryRoad.rooms
    rocks = rooms.map do |(x, y), room|
      again = [:ura_po_vr_again, { :x => x, :y => y }]
      PokeAccess::RockRoom.new(room, "", again) { (rooms.find { |_door, one| one.left? } || [])[1].equal?(room) }
    end
    rocks.each do |one|
      spot one.spot
      phase(*one.phase)
    end
    phase lambda { true }, :quiet => true
    hint lambda { PokeAccess.sentences(rocks.map { |one| one.hint.call }) }
  end
end
