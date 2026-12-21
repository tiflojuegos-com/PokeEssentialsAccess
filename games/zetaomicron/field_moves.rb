module PokeAccess
  # Zeta's and Omicron's own rules for the field moves the route finder asks about, in place of Essentials' "a party
  # Pokemon knows it and the badge is won" (0086_PokemonHiddenMoves.rb, its Kernel.pbSurf redefined by
  # 0157_PokemonFollow.rb, the same in both games). Each move waits for a story switch or the badges, then takes a
  # Pokemon that knows it or the item that stands in: Dolly, Pickaxe, Jetpack, Scuba Gear. 0086's Surf also took the
  # Instant Lapras pack (:LAPRAS), which 0157's, the one that runs, no longer reads. The map events ask Rock Climb,
  # Wormhole and Secret Power with Kernel.pbCheckMove (0149_PokemonUtilities.rb): a party Pokemon that knows the move,
  # or the Stargate with switch 237 for Wormhole and the Skeleton Key for Secret Power; Rock Climb's Hiking Boots are
  # asked apart by the events themselves.
  module ZetaFieldMoves
    # The item each move also takes, by the move.
    ITEMS = { :STRENGTH => :DOLLY, :ROCKSMASH => :PICKAXE, :WATERFALL => :JETPACK, :DIVE => :SCUBAGEAR }
    # The moves only the map events ask for, by pbCheckMove.
    CHECKED = [:ROCKCLIMB, :WORMHOLE, :SECRETPOWER]
    STARGATE_SWITCH = 237
    # The switch each move waits for before anything else.
    STRENGTH_SWITCH = 4
    CUT_SWITCH = 6
    SURF_SWITCH = 8
    WATERFALL_SWITCH = 9
    ROCK_SWITCH = 10

    # True for a move whose rule this game rewrites.
    def self.handles?(move)
      [:CUT, :SURF].include?(move) || ITEMS.key?(move) || CHECKED.include?(move)
    end

    # true / false / nil (unreadable) for a move handles? covers, by the game's rule.
    def self.can?(move)
      case move
      when :CUT then $game_switches[CUT_SWITCH] ? PokeAccess::FieldMoves.knows?(:CUT) : false
      when :SURF then $game_switches[SURF_SWITCH] ? PokeAccess::FieldMoves.knows?(:SURF) : false
      when :ROCKSMASH then $game_switches[ROCK_SWITCH] ? item_or_move(move) : false
      when :STRENGTH
        return true if ($PokemonMap.strengthUsed rescue false)
        $game_switches[STRENGTH_SWITCH] ? item_or_move(move) : false
      when :WATERFALL
        return item_or_move(move) if $game_switches[WATERFALL_SWITCH]
        badges_reach?(:BADGEFORWATERFALL, 6, move)
      when :DIVE then badges_reach?(:BADGEFORDIVE, 8, move)
      when :ROCKCLIMB then PokeAccess::FieldMoves.knows?(move)
      when :WORMHOLE, :SECRETPOWER then stand_in(move) ? true : PokeAccess::FieldMoves.knows?(move)
      end
    end

    # The item pbCheckMove takes for Wormhole or Secret Power while it does, else nil.
    def self.stand_in(move)
      return (bag?(:SKELETONKEY) ? :SKELETONKEY : nil) if move == :SECRETPOWER
      return nil unless move == :WORMHOLE && $game_switches[STARGATE_SWITCH]
      bag?(:STARGATE) ? :STARGATE : nil
    end

    # A map event's Kernel.pbCheckMove as its Conditional Branch compares it with nil: true where the game finds a
    # Pokemon (or the item), nil where it does not, :unknown where the answer cannot be read.
    def self.check_move(name)
      can = PokeAccess::World::Flags.field_move(name.to_sym)
      can.nil? ? :unknown : (can ? true : nil)
    end

    # The move's item in the bag, or else a Pokemon that knows the move (Kernel.pbCheckMove).
    def self.item_or_move(move)
      bag?(ITEMS[move]) ? true : PokeAccess::FieldMoves.knows?(move)
    end

    # Once the badge count the game's setting asks for (a count, as HIDDENMOVESCOUNTBADGES has it) is reached, the
    # item or the move; false short of it, nil with no player to count.
    def self.badges_reach?(setting, default, move)
      n = (PokeAccess::Engine.player.numbadges rescue nil)
      return nil if n.nil?
      n >= (Object.const_get(setting) rescue default).to_i ? item_or_move(move) : false
    end

    # Whether the bag holds the item named by the symbol, nil when there is no bag or no such item.
    def self.bag?(sym)
      id = (PBItems.const_get(sym) rescue nil)
      return nil if id.nil?
      n = PokeAccess::Engine.bag_quantity(id)
      n.nil? ? nil : n > 0
    end

    # What the guide names for a move this game rewrites: its item while the bag holds it, as the game then offers it;
    # nil leaves the move's own name.
    def self.name(move)
      item = ITEMS[move] || stand_in(move)
      return nil unless item && bag?(item)
      PokeAccess::Data.item_name(PBItems.const_get(item))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  override("PokeAccess::FieldMoves", :can?) do |_mod, original, args|
    PokeAccess::ZetaFieldMoves.handles?(args[0]) ? PokeAccess::ZetaFieldMoves.can?(args[0]) : original.call
  end
  override("PokeAccess::FieldMoves", :name) do |_mod, original, args|
    n = PokeAccess::ZetaFieldMoves.name(args[0])
    n.nil? || n.to_s.empty? ? original.call : n
  end
  script_condition(/\A(?:Kernel\.)?pbCheckMove\(\s*(?:PBMoves::|:)(ROCKCLIMB|WORMHOLE|SECRETPOWER)\s*\)/) do |m, _context|
    PokeAccess::ZetaFieldMoves.check_move(m[1])
  end
end
