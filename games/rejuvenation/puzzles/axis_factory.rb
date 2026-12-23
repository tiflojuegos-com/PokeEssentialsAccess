# Saki's gym in the Axis Factory (map 111): each of four statues (events 68, 71, 72 and 73) adds one to variable 703
# when turned the right way, and the four open a chest. A statue already turned (self switch A) asks to be reset
# instead, and resetting a right one (self switch B) takes the one back; a wrong one has to be reset to turn it again.
# The way in goes by mine carts, each drawn a tile below the unseen event that is pressed to board it, one at each end
# of its rails; three floor switches (events 14 to 16) bring the last one (switch 1380).
module PokeAccess
  module RejuvAxisFactory
    # Each event that boards a cart => the one that draws it at that end of the rails.
    CARTS = { 17 => 12, 18 => 21, 32 => 34, 33 => 31, 38 => 36, 39 => 37, 43 => 35, 45 => 42, 46 => 47, 49 => 48,
              51 => 50, 53 => 52, 54 => 55, 57 => 56 }
    # The floor switches that bring the last cart, and those that open the ways a Sakitron keeps shut.
    CART_SWITCHES = [14, 15, 16]
    WAY_SWITCHES = { 20 => 1381, 41 => 1375 }

    # Whether the cart an event boards stands at its end.
    def self.cart_here?(ev)
      drawn = $game_map.events[CARTS[ev.id]]
      !(drawn.nil? || drawn.character_name.to_s.empty?)
    end

    # Whether what pressing an event does on map mid (Routes::Effects) is a cart's ride: a carry with nothing said or
    # fought. What it writes only tells the end the cart stands at.
    def self.ride?(o, mid)
      return false unless mid == 111 && o && o.changes
      o.move && o.through && !(o.unknown || o.battle || o.transfer) ? true : false
    end

    # What a statue's menu takes: variable 703 while it waits to be turned, a reset (self switch A off) if turned wrong,
    # nothing once turned right.
    def self.statue_takes
      id = PokeAccess.ivar($game_system.map_interpreter, :@event_id)
      return { :var => 703 } unless $game_self_switches[[111, id, "A"]]
      $game_self_switches[[111, id, "B"]] ? nil : { :self => "A" }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  factory = PokeAccess::RejuvAxisFactory

  override("PokeAccess::Routes::Effects", :act_effect_of) do |_mod, original, args|
    o = args[0]
    factory.ride?(o, args[1]) ? [:carry, o.move[0], o.move[1], o.jump, nil] : original.call
  end

  mechanic(:state, 111, :part => :carts) do
    auto
    name factory::CARTS.keys, :royal_mine_cart, :when => lambda { |ev| factory.cart_here?(ev) }
    hide factory::CARTS.values
    name factory::WAY_SWITCHES.keys, :rj_floor_switch, :when => lambda { |ev| !$game_switches[factory::WAY_SWITCHES[ev.id]] }
  end

  mechanic(:state, 111, :part => :cart_switches) do
    auto
    name factory::CART_SWITCHES, :rj_floor_switch, :when => lambda { |ev| !$game_self_switches[[111, ev.id, "B"]] }
    count :rj_floor_switches, :selfs => [factory::CART_SWITCHES, "B"], :hide_zero => true
    solved(nil, :quiet => true) { $game_switches[1380] }
  end

  mechanic(:state, 111, :part => :statues) do
    auto
    right_choice [68, 71, 72, 73], :takes => lambda { PokeAccess::RejuvAxisFactory.statue_takes }
    solved { $game_variables[703].to_i >= 6 }
  end
end
