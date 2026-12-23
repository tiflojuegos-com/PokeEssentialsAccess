module PokeAccess
  # FL's Roulette mini-game (RouletteScene): a table of pictures whose cursor bets on a cell, a whole column (from the
  # header row) or a whole row (from the header column), said by the Pokemon and the colour painted there, with its
  # painted multiplier or that all of it has come up; the coins and where each spin's ball falls are said too.
  module FLRoulette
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

    # What the table paints down column n, or nil.
    # param n the column, from 1
    def self.column_name(n); painted(0, n); end

    # What the table paints along row n, or nil.
    # param n the row, from 1
    def self.row_name(n); painted(1, n); end

    def self.painted(side, n)
      name = ((table || [])[side] || [])[n - 1].to_s
      name.empty? ? nil : name
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A cell by what is painted down its column and along its row, else by their numbers.
    def self.cell(row, col)
      names = [column_name(col), row_name(row)]
      return PokeAccess::I18n.t(:mg_rowcol, :row => row, :col => col) if names.include?(nil)
      names.join(", ")
    end

    # A cell by its index into the board, row by row.
    def self.cell_at(scene, i)
      cols = scene.class::COLUMNS
      cell(i / cols + 1, i % cols + 1)
    end

    # The bet under the cursor: one cell, or a whole row or column.
    def self.bet(cursor)
      x = cursor.indexX
      y = cursor.indexY
      return line(:flr_row, y, row_name(y)) if x == 0
      return line(:flr_column, x, column_name(x)) if y == 0
      cell(y, x)
    end

    # A whole row or column by the name painted along it, else by its number.
    def self.line(key, n, name)
      name ? PokeAccess::I18n.t("#{key}_all".to_sym, :name => name) : PokeAccess::I18n.t(key, :n => n)
    end

    # The bet and its painted multiplier, or that all of it has come up.
    # param painted the rows pbDrawMultiplier painted
    def self.bet_text(scene, painted)
      cursor = PokeAccess.ivar(scene, :@cursor)
      return nil unless cursor
      mult = painted.map { |r| PokeAccess.clean(r[0]) }.find { |t| t =~ /\A\d+\z/ }
      pay = mult ? PokeAccess::I18n.t(:flr_multiplier, :n => mult) : PokeAccess::I18n.t(:flr_played)
      PokeAccess.sentences([bet(cursor), pay])
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The cells a ball has come up on this board, row by row, for the info key.
    def self.played_text(scene)
      cells = []
      played(scene).each_with_index { |hit, i| cells.push(cell_at(scene, i)) if hit }
      cells.empty? ? nil : PokeAccess::I18n.t(:flr_hits, :list => cells.join("; "))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The board's cells, true where a ball has come up.
    def self.played(scene); PokeAccess.ivar(scene, :@playedBalls) || []; end

    # The balls left before the board is cleared, painted as a row of icons, for the info key.
    def self.balls_text(scene)
      rounds = PokeAccess.const_at("#{scene.class.name}::ROUNDS")
      rounds ? PokeAccess::I18n.t(:flr_balls, :n => rounds.to_i - played(scene).select { |hit| hit }.length) : nil
    end

    # Where the spin's ball fell.
    def self.landing(scene)
      PokeAccess::I18n.t(:flr_landed, :cell => cell_at(scene, PokeAccess.ivar(scene, :@result).to_i))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The coins as the credit box paints them, once per change.
    def self.coins(scene, painted)
      n = painted.map { |r| PokeAccess.clean(r[0]) }.find { |t| t =~ /\A\d+\z/ }
      return if n.nil? || !PokeAccess::Cursor.changed?(scene, :fl_roulette_coins, n)
      PokeAccess.speak(PokeAccess::I18n.t(:mg_coins, :n => n.to_i), false)
    end
  end
end

PokeAccess::Hooks.on_paint("RouletteScene", :pbDrawMultiplier, :optional => true) do |scene, pairs, _a|
  t = PokeAccess::FLRoulette.bet_text(scene, pairs)
  if t
    whole = [t, PokeAccess::FLRoulette.played_text(scene), PokeAccess::FLRoulette.balls_text(scene)]
    PokeAccess::Info.set_info(:text, PokeAccess.sentences(whole))
    PokeAccess.speak(t, true)
    scene.instance_variable_set(:@access_bet, t)
  end
end

# Playing on after a spin, the table repaints nothing: the bet under the cursor again.
PokeAccess::Hooks.around_hook("RouletteScene", :pbMain, :optional => true) do |scene, nxt, _a|
  again = lambda { PokeAccess.speak(PokeAccess.ivar(scene, :@access_bet), false) unless PokeAccess.ivar(scene, :@exit) }
  PokeAccess::MenuReturn.over(again) { nxt.call }
end

PokeAccess::Hooks.on_paint("RouletteScene", :pbDrawCredits, :optional => true) do |scene, pairs, _a|
  PokeAccess::FLRoulette.coins(scene, pairs)
end

# The ball on its cell comes before the messages that say whether the bet won.
PokeAccess::Hooks.before_hook("RouletteScene", :pbEndSpin, :optional => true) do |scene, _a|
  t = PokeAccess::FLRoulette.landing(scene)
  PokeAccess.speak(t, false) if t
end
PokeAccess::Hooks.clear_info_on("RouletteScene", :pbEndScene)
