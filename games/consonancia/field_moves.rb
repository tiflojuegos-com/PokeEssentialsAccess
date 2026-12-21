module PokeAccess
  # Consonancia's obstacles are cleared by gym leaders' Pokemon, not by field moves: a bush (Object tree 1) once Erika
  # is beaten (switch 4, the Medalla Calma: her Vileplume cuts it as the action button is pressed and the event erases
  # itself), a boulder (Object boulder) once Norman is (switch 6, the Medalla Temple: the action button has his Slaking
  # wake the boulders around, which then move on being walked into). Neither asks for a Pokemon or the move. The page
  # that tests the switch makes its event the move's obstacle, and the switch alone decides it.
  module ConsonanciaFieldMoves
    # By the leader's switch: the move it stands for, the obstacle's locator label, the sheet the obstacle wears and
    # the index in FancyBadges::NAMES of the badge the game hands over as it sets the switch.
    GATES = { 4 => [:CUT, :loc_cut_tree, "Object tree 1", 0],
              6 => [:STRENGTH, :loc_strength_boulder, "Object boulder", 2] }

    # The switch a move waits for, or nil for a move no leader stands in for.
    def self.switch_of(move)
      GATES.keys.find { |k| GATES[k][0] == move }
    end

    # True for a move a leader stands in for.
    def self.handles?(move)
      !switch_of(move).nil?
    end

    # true / false for a move handles? covers: its leader's switch; nil with no switches to read.
    def self.can?(move)
      return nil unless $game_switches
      $game_switches[switch_of(move)] ? true : false
    end

    # What the obstacle of a move handles? covers asks for, as the game names it in FancyBadges::NAMES: its leader's
    # badge, or nil without that table.
    def self.badge(move)
      names = PokeAccess.const_at("FancyBadges::NAMES")
      names.is_a?(Array) ? names[GATES[switch_of(move)][3]] : nil
    end

    # The obstacle label of an event whose live page, on the obstacle's sheet, tests its leader's switch; or nil.
    def self.label(ev)
      gate = gate_of(ev)
      gate ? gate[1] : nil
    end

    # The GATES entry whose switch the event's live page tests on its sheet, or nil.
    def self.gate_of(ev)
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array)
      g = ev.character_name.to_s
      list.each do |c|
        pr = (c.parameters rescue nil) || []
        next unless c.code == 111 && pr[0] == 0 && pr[2] == 0
        gate = GATES[pr[1]]
        return gate if gate && gate[2] == g
      end
      nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The push of a boulder whose page tests Norman's switch: with it on, by the action button and no move (the first
    # press wakes it, the next ones are walks); with it off, the move, which asks for his badge. nil for any other.
    def self.push_move(ev)
      gate = gate_of(ev)
      return nil unless gate && gate[0] == :STRENGTH
      can?(:STRENGTH) ? [nil] : [:STRENGTH]
    end
  end
end

PokeAccess::Game.define("consonancia") do
  fm = PokeAccess::ConsonanciaFieldMoves
  override("PokeAccess::FieldMoves", :can?) do |_mod, original, args|
    fm.handles?(args[0]) ? fm.can?(args[0]) : original.call
  end
  override("PokeAccess::FieldMoves", :clearer) do |_mod, original, args|
    (fm.handles?(args[0][:move]) && fm.badge(args[0][:move])) || original.call
  end
  override("PokeAccess::FieldMoves", :by_action?) do |_mod, original, args|
    fm.handles?(args[0][:move]) || original.call
  end
  override("PokeAccess::Locator", :fieldmove_label) do |_mod, original, args|
    fm.label(args[0]) || original.call
  end
  override("PokeAccess::Routes::Effects", :push_move) do |_mod, original, args|
    fm.push_move(args[0]) || original.call
  end
end
