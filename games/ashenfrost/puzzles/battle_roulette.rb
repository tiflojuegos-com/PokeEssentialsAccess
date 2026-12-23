# Ashen Frost's Battle Roulette (map 488, and its scene on map 784): a light runs over a board of twelve pictures, each an
# effect on the next battle, until the player stops it. Tiles light up red for the dealer's side, blue for the player's and
# grey for both, as switch 421 sets the board; variable 401 is the lit tile, moved by EV20 with a sound a step. Its first
# seven wins it goes in order at 0.4 seconds a step, up to the fourteenth twice as fast, and from there at random.
module PokeAccess
  module AshenBattleRoulette
    MAPS = [488, 784]
    LIT = 401
    FLIPPED = 421
    CONTROL = 20
    # The first tile's event; the other eleven follow it.
    FIRST = 8
    # Each tile's picture and whom it lights up for while the board is not flipped.
    TILES = [[:ashen_rou_dots, nil], [:ashen_rou_snow, :foe], [:ashen_rou_skull, :you], [:ashen_rou_flame, :foe],
             [:ashen_rou_arrows, nil], [:ashen_rou_hand, :you], [:ashen_rou_bolt, :foe], [:ashen_rou_note, nil],
             [:ashen_rou_stone, :you], [:ashen_rou_sprout, :foe], [:ashen_rou_twice, nil], [:ashen_rou_voltorb, :foe]]
    # The colour a tile lights up in, by whom it is for.
    COLOURS = { nil => :ashen_rou_grey, :foe => :ashen_rou_red, :you => :ashen_rou_blue }
    # The self switches EV20 runs the light in order on: slowly and fast.
    SLOW = "A"
    FAST = "B"

    @steps = 0
    @last = nil

    # A tile by its place, 0 to 11: its picture, or the words given for it, and its colour.
    def self.tile(i, words = TILES[i][0])
      side = TILES[i][1]
      side = side == :foe ? :you : :foe if side && $game_switches[FLIPPED]
      picture = PokeAccess::I18n.t(words, :ability => PokeAccess::Data.ability_name(:TRUANT))
      PokeAccess::I18n.t(:ashen_rou_tile, :picture => picture, :colour => PokeAccess::I18n.t(COLOURS[side]))
    end

    # The twelve tiles in the light's order, numbered, with the assist by what they do in place of their pictures.
    def self.board
      rows = []
      TILES.each_index { |i| rows.push("#{i + 1}, #{PokeAccess::Puzzles.assist? ? tile(i, "ashen_rou_effect_#{i + 1}") : tile(i)}") }
      PokeAccess::I18n.t(:ashen_rou_board, :list => rows.join("; "))
    end

    # Drops the light's count, as when the player is off its map.
    def self.forget
      @steps = 0
      @last = nil
    end

    # One pulse: as the light goes in order, says the number of the tile it steps on, or while fast the first one's alone,
    # from its second turn on, once the game's own line has been heard.
    def self.tick
      return forget unless $game_map && $game_map.map_id == MAPS[0]
      pace = [SLOW, FAST].find { |ch| $game_self_switches[[MAPS[0], CONTROL, ch]] }
      lit = $game_variables[LIT].to_i
      @steps = 0 unless pace
      return if lit == @last
      @last = lit
      @steps += 1 if pace
      return if pace.nil? || @steps <= TILES.length || (pace == FAST && lit != 1)
      PokeAccess.speak(lit.to_s, true)
    end
  end
end

PokeAccess::Game.define("ashenfrost") do
  board = PokeAccess::AshenBattleRoulette
  mechanic(:state, board::MAPS) do
    auto
    board::TILES.each_index { |i| name board::FIRST + i, lambda { board.tile(i) } }
    arrival_hint :ashen_rou_rule
    info { board.board }
  end
  poll_each_frame { board.tick }
end
