module PokeAccess
  # Reborn's Game Corner: its slot machine's own reel pictures and the prizes its table paints, the balls and colours of
  # its roulette's table, and the Voltorb Flip board's memo on the A button.
  module RebornCorner
    # The species a reel picture shows, by the symbol's number; the fourth is Vulpix in its Alolan form.
    REELS = { 1 => :UNOWN, 2 => :VULPIX, 3 => :ABSOL, 4 => :VULPIX }

    # The roulette's table: the ball drawn down each column and the colour along each row.
    ROULETTE_BALLS = [:GLITTERBALL, :PREMIERBALL, :LUXURYBALL, :CHERISHBALL]
    ROULETTE_COLORS = [:rba_bg_red, :rba_bg_blue, :flr_purple]

    # A reel symbol as Reborn draws it, or nil for one it leaves as the stock machine's.
    def self.symbol(n)
      species = REELS[n.to_i]
      name = species ? PokeAccess::Data.species_name(species) : nil
      return name unless name && n.to_i == 4
      PokeAccess::I18n.t(:reb_slot_alolan, :name => name)
    end

    # The prize table painted under the reels.
    def self.paytable
      names = [1, 2, 3, 4].map { |n| PokeAccess::Minigames.slot_symbol(n) }
      PokeAccess::I18n.t(:reb_slot_paytable, :a => names[0], :b => names[1], :c => names[2], :d => names[3])
    end
  end
end

PokeAccess::Game.define("reborn") do
  override("PokeAccess::Minigames", :slot_symbol) do |_mod, original, args|
    PokeAccess::RebornCorner.symbol(args[0]) || original.call
  end

  override("PokeAccess::Minigames", :slot_paytable) { |_mod, _original, _args| PokeAccess::RebornCorner.paytable }

  override("PokeAccess::FLRoulette", :table) do |_mod, _original, _args|
    corner = PokeAccess::RebornCorner
    [corner::ROULETTE_BALLS.map { |id| PokeAccess::Data.item_name(id) },
     corner::ROULETTE_COLORS.map { |key| PokeAccess::I18n.t(key) }]
  end
end
