# New World Helix (map 887), Kyurem's quest: two boards of nine crystals, one for each of the two characters played by turns.
# Using a crystal changes its colour and that of the ones beside it, above and below; every crystal of a board has to end
# as the opposite of its ground (switches 1841 to 1849 on the light one, 1832 to 1840 on the dark one). With the assist,
# the fewest crystals to use from where the board stands.
module PokeAccess
  module RebornHelix
    MAP = 887
    QUEST = 664
    # Each board: its first crystal's event, its first switch, and a crystal's colour with its switch off and on.
    BOARDS = {
      :light => [173, 1841, :white, :black], :dark => [182, 1832, :black, :white]
    }

    # True while both characters work the boards.
    def self.live?; $game_variables[QUEST].to_i == 3; end

    # The board an event belongs to and its place there, from 0 in reading order; nil for another event.
    def self.place(id)
      name, spec = BOARDS.find { |_n, b| id.between?(b[0], b[0] + 8) }
      name && [name, id - spec[0]]
    end

    # Whether the crystals of a board stand changed, in reading order.
    def self.state(board)
      first = BOARDS[board][1]
      (0..8).map { |i| $game_switches[first + i] ? true : false }
    end

    # The places a crystal changes: its own and the ones that touch its sides.
    def self.changes(place)
      row, col = place.divmod(3)
      (0..8).select { |i| ((i / 3) - row).abs + ((i % 3) - col).abs <= 1 }
    end

    # The fewest crystals to use so all nine of a board stand changed, in reading order, kept while each board stands.
    def self.plan(board)
      now = state(board)
      kept = (@plans ||= {})[board]
      return kept[1] if kept && kept[0] == now
      fits = (0..511).map { |mask| (0..8).select { |i| mask[i] == 1 } }.select do |uses|
        after = now.dup
        uses.each { |u| changes(u).each { |i| after[i] = !after[i] } }
        after.all?
      end
      best = fits.sort_by { |uses| uses.length }.first || []
      @plans[board] = [now, best]
      best
    end

    # The crystal at a place of a board, by its colour, row and column.
    def self.crystal(board, place)
      colour = BOARDS[board][state(board)[place] ? 3 : 2]
      [colour == :black ? :rbn_hx_black : :rbn_hx_white, { :row => place / 3 + 1, :col => place % 3 + 1 }]
    end

    # An event's crystal, with the assist also whether it is one to use.
    def self.label(ev)
      board, place = place(ev.id)
      key, vars = crystal(board, place)
      return [key, vars] unless live? && PokeAccess::Puzzles.assist? && plan(board).include?(place)
      [:rbn_hx_to_use, { :name => PokeAccess::I18n.t(key, vars) }]
    end

    # The board whose middle crystal the player is nearest to.
    def self.nearest
      BOARDS.keys.min_by do |board|
        ev = $game_map.events[BOARDS[board][0] + 4]
        ev ? (ev.x - $game_player.x).abs + (ev.y - $game_player.y).abs : 9999
      end
    end

    # The nearest board's colours, row by row.
    def self.info
      board = nearest
      words = state(board).map { |on| PokeAccess::I18n.t("rbn_hx_#{BOARDS[board][on ? 3 : 2]}_word") }
      rows = [0, 3, 6].map { |i| words[i, 3].join(", ") }
      [board == :light ? :rbn_hx_board_light : :rbn_hx_board_dark, { :first => rows[0], :second => rows[1], :third => rows[2] }]
    end

    # With the assist, the rule and the crystals to use on the nearest board, or that the other one is left.
    def self.hint
      board = nearest
      left = plan(board)
      return :rbn_hx_other if left.empty?
      list = left.map { |i| PokeAccess::I18n.t(:rbn_hx_at, :row => i / 3 + 1, :col => i % 3 + 1) }
      [:rbn_hx_plan, { :list => list.join("; ") }]
    end
  end
end

PokeAccess::Game.define("reborn") do
  helix = PokeAccess::RebornHelix
  mechanic(:state, helix::MAP, :part => :crystals) do
    auto
    helix::BOARDS.each do |board, spec|
      name (spec[0]..spec[0] + 8), lambda { |ev| helix.label(ev) }
      count board == :light ? :rbn_hx_count_light : :rbn_hx_count_dark, :switches => (spec[1]..spec[1] + 8).to_a, :reset => false
    end
    info { helix.info }
    hint lambda { helix.hint }
    active { helix.live? }
    solved(nil, :quiet => true) { $game_variables[helix::QUEST].to_i > 3 }
  end
end
