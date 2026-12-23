module PokeAccess
  # FL's Roulette mini-game in its multiversion release (module Roulette: Roulette::Scene, Roulette::Cursor and the
  # Roulette::Bridge layer): a table of pictures whose cursor bets on a cell, a whole column (from the header row) or a
  # whole row (from the header column), said by the Pokemon and the colour painted there, with the multiplier
  # drawMultiplier paints or that all of it has come up; the coins once their box stops counting, and the cell each
  # spin's ball falls on.
  module FLRouletteBridge
    # What the plugin's own table paints: a Pokemon down each column, a colour along each row.
    COLUMN_SPECIES = [:WYNAUT, :AZURILL, :SKITTY, :MAKUHITA]
    ROW_COLORS = [:flr_yellow, :flr_green, :flr_purple]

    # The words for what this game's table paints down its columns and along its rows, as [columns, rows], or nil where no
    # profile tells it, its cells going by their numbers: a game may draw a table of its own.
    def self.table; nil; end

    # The table of the plugin's own picture, for the profiles of the games that keep it.
    def self.stock_table
      [COLUMN_SPECIES.map { |id| PokeAccess::Data.species_name(id) }, ROW_COLORS.map { |key| PokeAccess::I18n.t(key) }]
    end

    # What the table paints down column n (side 0) or along row n (side 1), from 1, or nil.
    def self.painted(side, n)
      name = ((table || [])[side] || [])[n - 1].to_s
      name.empty? ? nil : name
    end

    # The bet under the cursor: one cell, or a whole row or column; nil before the cursor is placed.
    def self.bet(cursor)
      x = cursor.indexX.to_i
      y = cursor.indexY.to_i
      return nil if x < 0 || y < 0 || (x == 0 && y == 0)
      return line(:flr_row, y, painted(1, y)) if x == 0
      return line(:flr_column, x, painted(0, x)) if y == 0
      cell(y, x)
    end

    # A whole row or column by the name painted along it, else by its number.
    def self.line(key, n, name)
      name ? PokeAccess::I18n.t("#{key}_all".to_sym, :name => name) : PokeAccess::I18n.t(key, :n => n)
    end

    # A cell by what is painted down its column and along its row, else by their numbers.
    def self.cell(row, col)
      names = [painted(0, col), painted(1, row)]
      return PokeAccess::I18n.t(:mg_rowcol, :row => row, :col => col) if names.include?(nil)
      names.join(", ")
    end

    # The first painted figure among the rows a painter drew, or nil.
    def self.figure(painted)
      (painted || []).map { |r| PokeAccess.clean(r[0]) }.find { |t| t =~ /\A\d+\z/ }
    end

    # The bet and its painted multiplier, or that all of it has come up (drawMultiplier paints none then).
    def self.bet_text(scene, painted)
      cursor = PokeAccess.ivar(scene, :@cursor)
      b = cursor ? bet(cursor) : nil
      return nil unless b
      mult = figure(painted)
      pay = mult ? PokeAccess::I18n.t(:flr_multiplier, :n => mult) : PokeAccess::I18n.t(:flr_played)
      PokeAccess.sentences([b, pay])
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The cells a ball has come up on this board, row by row, for the info key.
    def self.played_text(scene, played)
      cells = []
      played.each_with_index do |hit, i|
        cells.push(cell_at(scene, i)) if hit
      end
      cells.empty? ? nil : PokeAccess::I18n.t(:flr_hits, :list => cells.join("; "))
    end

    # The balls left before the board is cleared, painted as a row of icons, for the info key.
    def self.balls_text(scene, played)
      PokeAccess::I18n.t(:flr_balls, :n => owner(scene)::ROUNDS.to_i - played.select { |hit| hit }.length)
    end

    # The module the scene lives in (Roulette), which holds the table's width, the balls of a board and the coin Bridge.
    def self.owner(scene)
      PokeAccess.const_at(scene.class.name.to_s.sub(/::Scene\z/, ""))
    end

    # A cell of the table by its index into the flattened table.
    def self.cell_at(scene, i)
      cols = owner(scene)::COLUMNS
      cell(i / cols + 1, i % cols + 1)
    end

    # Says the bet, cutting in, unless it is what was said last (a repaint after a spin that changed nothing), and
    # keeps it with the cells come up so far and the balls left for the info key.
    def self.read_bet(scene, painted)
      t = bet_text(scene, painted)
      return unless t
      played = PokeAccess.ivar(scene, :@playedBalls) || []
      PokeAccess::Info.set_info(:text, PokeAccess.sentences([t, played_text(scene, played), balls_text(scene, played)]))
      PokeAccess.speak(t, true) if PokeAccess::Cursor.changed?(scene, :fl_roulette_bridge_bet, t)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The coins as the credit box paints them, once it has counted up or down to the player's coins, once per change.
    def self.coins(scene, painted)
      n = figure(painted)
      return if n.nil? || n.to_i != (owner(scene)::Bridge.coins rescue n).to_i
      return unless PokeAccess::Cursor.changed?(scene, :fl_roulette_bridge_coins, n)
      PokeAccess.speak(PokeAccess::I18n.t(:mg_coins, :n => n.to_i), false)
    end

    # Where the spin's ball fell.
    def self.landing(scene)
      PokeAccess::I18n.t(:flr_landed, :cell => cell_at(scene, PokeAccess.ivar(scene, :@result).to_i))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Hooks.on_paint("Roulette::Scene", :drawMultiplier, :optional => true) do |scene, rows, _a|
  PokeAccess::FLRouletteBridge.read_bet(scene, rows)
end

# Playing on after a spin, the table repaints nothing: the bet under the cursor again.
PokeAccess::Hooks.around_hook("Roulette::Scene", :main, :optional => true) do |scene, nxt, _a|
  again = lambda do
    bet = PokeAccess::Cursor.current(scene, :fl_roulette_bridge_bet)
    PokeAccess.speak(bet, false) unless PokeAccess.ivar(scene, :@exit)
  end
  PokeAccess::MenuReturn.over(again) { nxt.call }
end

PokeAccess::Hooks.on_paint("Roulette::Scene", :drawCredits, :optional => true) do |scene, rows, _a|
  PokeAccess::FLRouletteBridge.coins(scene, rows)
end

# The ball on its cell comes before the messages that say whether the bet won.
PokeAccess::Hooks.before_hook("Roulette::Scene", :endSpin, :optional => true) do |scene, _a|
  t = PokeAccess::FLRouletteBridge.landing(scene)
  PokeAccess.speak(t, false) if t
end
PokeAccess::Hooks.clear_info_on("Roulette::Scene", :endScene)
