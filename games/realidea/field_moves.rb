# Realidea clears its obstacles with no Pokemon at all: its Kernel.pbCut asks switch 142 alone, and its
# Kernel.pbRockSmash two badges. Three trees of the Jade Forest (map 164) hide a wild Pokemon while a favour runs (switch
# 221), so their page shows a message, and is cut by the common events every tree here is cut by.
module PokeAccess
  module RealideaTrees
    NAME = /\ATree\b/
    # The common events that cut a tree or a mushroom (corte, cortetemp, cortetemp seta).
    CUTS = [21, 22, 80]
    CALL = 117

    # True for a tree whose live page is cut by one of them.
    def self.cut?(ev)
      return false unless ev.name.to_s =~ NAME
      list = PokeAccess.ivar(ev, :@list)
      list.is_a?(Array) && list.any? { |c| (c.code rescue 0) == CALL && CUTS.include?(c.parameters[0]) }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end
  end
end

PokeAccess::Game.define("realidea") do
  override("PokeAccess::Locator", :fieldmove_label) do |_mod, original, args|
    original.call || (PokeAccess::RealideaTrees.cut?(args[0]) ? :loc_cut_tree : nil)
  end

  override("PokeAccess::FieldMoves", :can?) do |_mod, original, args|
    case args[0]
    when :CUT then $game_switches[142] ? true : false
    when :ROCKSMASH
      n = (PokeAccess::Engine.player.numbadges rescue nil)
      n.nil? ? nil : n >= 2
    else original.call
    end
  end

  # Its Kernel.pbSurf (0195_Following.rb) refuses while anyone walks along as a dependent event, unless the following
  # Pokemon's switch is on.
  surf_company(:dependents) { $game_switches[Following_Activated_Switch] }
end
