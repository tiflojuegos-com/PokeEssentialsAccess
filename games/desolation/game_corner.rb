module PokeAccess
  # Desolation's Game Corner: the pictures its slot machine's reels draw in place of the stock ones, and the balls and
  # colours of its roulette's table.
  module DesolationCorner
    # What a reel picture shows, by the symbol's number: a word of the mod's, or a species.
    REELS = { 1 => :deso_slot_mask, 2 => :deso_slot_moon, 3 => "AIPOM", 4 => "ZORUA" }

    # The roulette's table: the ball drawn down each column, the two that are no item of the game's by their look, and the
    # colour along each row.
    ROULETTE_BALLS = [:MOONBALL, :deso_ball_yellow, :deso_ball_pink, :PREMIERBALL]
    ROULETTE_COLORS = [:rba_bg_red, :flr_green, :deso_flr_brown]

    # The words for that table, as [columns, rows].
    def self.roulette
      balls = ROULETTE_BALLS.map { |id| id.to_s =~ /\Adeso_/ ? PokeAccess::I18n.t(id) : PokeAccess::Data.item_name(id) }
      [balls, ROULETTE_COLORS.map { |key| PokeAccess::I18n.t(key) }]
    end

    # A reel symbol as Desolation draws it, or nil for one it leaves as the stock machine's.
    def self.symbol(n)
      shown = REELS[n.to_i]
      return shown && PokeAccess::I18n.t(shown) if shown.nil? || shown.is_a?(Symbol)
      PokeAccess::Data.species_name(shown.to_sym)
    end
  end
end

PokeAccess::Game.define("desolation") do
  override("PokeAccess::Minigames", :slot_symbol) do |_mod, original, args|
    PokeAccess::DesolationCorner.symbol(args[0]) || original.call
  end

  override("PokeAccess::FLRoulette", :table) { |_mod, _original, _args| PokeAccess::DesolationCorner.roulette }
end
