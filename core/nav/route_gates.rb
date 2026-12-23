module PokeAccess
  # Pathfinder, what assisted routes share (Routes::Planner.assisted and Routes::Pushes): the cost of an assisted step,
  # whether anything could assist on the map, the search frame with the obstacles set aside, and the cut at the first
  # assisted step. Each assisted step carries a gate:
  #   { :kind => :field, :label, :move, :x, :y }  an obstacle at (x,y), cleared with a field move (nil: pushed, by
  #                                               walking into it, or with :act by holding the way toward it and
  #                                               pressing the action button; with :bump, bumped into for the battle
  #                                               it starts before it erases itself; with :use, gone once used with
  #                                               the action button, Routes::Uses); a pushed one carries its event
  #                                               (:ev), named as the locator names it, and so does one with :use
  #   { :kind => :pull, :label, :ev, :face, :x, :y } a pushable at (x,y), pulled with the action button facing :face,
  #                                               with :tap faced first by a short press, as a held one would push it
  #   { :kind => :act, :face, :x, :y }            the action button, pressed at (x,y) facing :face
  #   { :kind => :dismount, :face, :x, :y }       off the bike at (x,y), then on toward :face
  #   { :kind => :control, :label, :ev, :step, :x, :y } a puzzle's control at (x,y), stepped onto (:step) or faced
  #                                               and pressed with the action button (Routes::Controls)
  #   { :kind => :lens, :label, :ev, :x, :y, :show } the Lens of Truth used before the event at (x,y): a HIDE one to
  #                                               cross, or with :show the SHOW one the route ends at (World::Lens)
  module Pathfinder
    # What an assisted step costs a route beyond its own press, in steps: a detour this long is preferred to
    # stopping to clear something, and one obstacle to two.
    GATE_COST = 8

    # True when anything could open a route walking cannot: an obstacle to clear, a boulder to push, an event to act
    # at, a registered assist that counts on this map (Routes::Moves.assist_here?: on every map but where its owner
    # names :maps), the Lens of Truth to use, something in the way until it is used (Routes::Uses.opening?), a waterfall
    # while surfing or the bike to get off.
    def self.assist_possible?
      fx = Routes::Effects
      return true unless fx.gate_index.empty? && fx.boulder_index.empty? && fx.act_index.empty?
      return true if Routes::Moves.assist_here? || PokeAccess::World::Lens.assisting? || Routes::Uses.opening?
      (($PokemonGlobal.surfing rescue false) || ($PokemonGlobal.bicycle rescue false)) ? true : false
    end

    # The part of a route walkable now, up to (not into) its first assisted step, with a copy of that step's gate (the
    # gate is shared by the plans kept).
    def self.cut_at_gate(path)
      pts = with_gates_open { Routes::Moves.trace($game_player.x, $game_player.y, bridge_level, path, replay_mode) }
      pts.each_with_index { |p, i| return [head_of(path, i), p.gate.dup] if p.gate }
      nil
    end

    # The first n presses of a route as a Route with the transfers and the menu choices among them: a slice is a plain
    # Array from Ruby 3 on, and in 1.8.7 it keeps the class but not the transfers.
    def self.head_of(path, n)
      head = Route.new.concat(path[0, n])
      kept = (path.respond_to?(:warps) ? path.warps : []).select { |w| w < n }
      head.warps = kept
      head.rooms = kept.length
      picks = {}
      Routes::Moves.picks_of(path).each { |i, k| picks[i] = k if i < n }
      head.choices = picks
      head
    end

    # Runs a block as an assisted search: assisted steps allowed and each cuttable or smashable obstacle lent through
    # (World::Probe.lend), with what goes away once used (Routes::Uses) and the Lens of Truth's events as it in use
    # leaves them (World::Lens.lent), put back afterwards whatever happens. The action events are read first, from the
    # world as it stands, since nothing read while events are lent is kept; a plain walk's indexes read themselves
    # (Effects.read_ahead).
    def self.with_gates_open
      in_context do |c|
        was = c.assisting
        begin
          c.assisting = true
          fx = Routes::Effects
          fx.act_index
          Routes::Uses.set_aside do |used|
            lent = (fx.gate_index.values.map { |g| g[2] } | used).map { |ev| [ev, true] }
            PokeAccess::World::Probe.lend(lent.concat(PokeAccess::World::Lens.lent)) { yield }
          end
        ensure
          c.assisting = was
        end
      end
    end
  end
end
