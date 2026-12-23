# Ripley's mission on Route 8 (map 163): nine S51 sentinels (events 1 to 9) that patrol a loop and see three or four tiles
# straight ahead; whoever they see goes back to (9, 11), except under event 5, which always sends the player to (18, 31).
# The patrol boxes come from the sentinels' move routes; 6 and 7 stand still, shut in by the trees under them. Every way
# crosses tiles seen at some moment: the hint's crosses the fewest, a stretch at a time from where the player stands, each
# from one spot nobody sees to the next. Row 37 has none from 21 to 35: it is run at once, begun as event 9 climbs column
# 28 while event 8 is on column 27 or row 33.
module PokeAccess
  # The sentinels' patrol boxes and their names.
  module UraniumRipley
    # The sentinels that see three tiles; the rest see four.
    def self.short_sight
      [1, 6, 7]
    end

    # The patrol box of each sentinel that walks, as x0, y0, x1, y1.
    def self.patrols
      { 1 => [18, 7, 18, 13], 2 => [17, 16, 22, 21], 3 => [17, 16, 22, 21], 4 => [19, 26, 20, 31],
        5 => [17, 26, 18, 31], 8 => [22, 33, 27, 37], 9 => [28, 33, 34, 37] }
    end

    # True while a sentinel stands in its patrol box; event 5, once it has seen the player, is set at (22, 19) and walks
    # its route from there for the rest of the visit.
    def self.in_box?(event)
      box = event && patrols[event.id]
      box ? event.x.between?(box[0], box[2]) && event.y.between?(box[1], box[3]) : false
    end

    # A sentinel's name, all alike; with the assist, how far it sees and the box it patrols while it stands in it.
    def self.label(event)
      return PokeAccess::I18n.t(:ura_po_s51) unless PokeAccess::Puzzles.assist?
      base = PokeAccess::I18n.t(short_sight.include?(event.id) ? :ura_po_s51_3 : :ura_po_s51_4)
      return base unless in_box?(event)
      box = patrols[event.id]
      base + ". " + PokeAccess::I18n.t(:ura_po_s51_patrol, :x0 => box[0], :y0 => box[1], :x1 => box[2], :y1 => box[3])
    end

    # The next stretch of the way from (x, y): [how it is watched, :column or :row, where it ends].
    def self.stretch(x, y)
      return y > 32 ? east_stretch(x, y) : column_stretch(x, y) if x > 21 || y < 33
      return [:run, :row, 35, 37] if [x, y] == [21, 37]
      y == 33 && x < 17 ? [:free, :column, 16, 37] : [:free, :row, 21, 37]
    end

    # The stretches down column 16, past events 2 and 3; and past event 5, seen by which leads on to (18, 31), and event 4,
    # who sees column 16 once event 5 no longer walks between them.
    def self.column_stretch(x, y)
      return [:free, :column, 16, 19] if y < 20 && [x, y] != [16, 19]
      return [:watched, :column, 16, 22] if y < 22
      return [:free, :row, 16, 32] if y > 30 && x > 16
      return [:free, :column, 16, 37] if y == 32
      return [:ahead, :column, 16, 37] if in_box?($game_map.events[5])
      [x, y] == [16, 30] || y == 31 ? [:watched, :column, 16, 32] : [:free, :column, 16, 30]
    end

    # The stretches past column 21, along the two rows events 8 and 9 patrol, and out.
    def self.east_stretch(x, y)
      return [:watched, :row, *(y < 36 ? [39, 33] : [35, 37])] if x < 35
      x == 41 || y > 37 ? [:free, :column, 41, 40] : [:free, :row, 41, 37]
    end

    # The assist's hint: the next stretch alone, with how to cross it when it is watched.
    def self.hint
      how, line, x, y = stretch($game_player.x, $game_player.y)
      along = PokeAccess::I18n.t("ura_po_s51_#{line}".to_sym, :n => line == :column ? x : y)
      ["ura_po_s51_#{how}".to_sym, { :line => along, :x => x, :y => y }]
    end
  end
end

PokeAccess::Game.define("uranium") do
  mechanic(:state, 163) do
    auto
    arrival_hint :ura_po_s51_rule, :once => true
    name 1..9, lambda { |ev| PokeAccess::UraniumRipley.label(ev) }
    sent_back :ura_po_s51_sent, :to => [9, 11], :events => [1, 2, 3, 4, 6, 7, 8, 9]
    sent_back :ura_po_s51_sent_here, :to => [18, 31], :events => 5
    hint lambda { PokeAccess::UraniumRipley.hint }
  end
end
