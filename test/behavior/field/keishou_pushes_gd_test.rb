# Keishou's boulder rooms (games/keishou/puzzles/push_plan.rb and its plans) with the hint done as it is said: over the
# maps' own tiles, a player who does the first thing the info key asks, and only that, until every socket has its boulder,
# from the start and from what a mistake leaves. Gamedata pass.
class KeishouPushesGdTest < PokeAccessTest
  # The rooms as the game's passability has them, from a corner tile: X shut, o open, a ledge by the way it is jumped.
  ROOMS = {
    113 => [[0, 28], %w[
      XooooooXoooooooXXooooX
      XooooXooXoooXoooooooXX
      XoooXoooooooXoXXoXXoXX
      ooXoooooXoooooXoooXooX
      oooXoooXXoooXooooooooX
      ooooooooooooooXoooXoXo
      ooooooooooooXoXXoXXooo
      ooooooooooooXooooXoooo
      XXoooXooooXooooooooXoo
      XXXXoXXooXooooXXXooooX
      XXXXXooooXoXoXoXoXoooo
      XXXXXXoXooooooooooooXo
    ]],
    136 => [[4, 5], %w[
      ooooooooooXooooooooooX
      ooooooooooooXooooooooX
      oooooooooooooXoooooooX
      oooooooooooooXoooooooX
      oooooXoooooooXoooooooX
      ooooooooooooXXXXXXXXXX
      oooooooooXooooXooooooX
      oooooooooXXXooooXooooX
      oooooooooXoXooooXoXooX
      oooooooooXoXoooXooooXX
      oooooooXoXooXooooXoooX
      oXooooXoooooXooooXXooX
      XooXXXXXXoooXXoXXXoooX
      ooXXooooXoooXXoooXoXoX
      oooXooooXoooXXoooXoooX
      oooXooooXoooXoXooXoooX
      ooooooooXoooXooooXoooX
      ooooooooXoooXooooXoooX
    ]],
    139 => [[4, 5], %w[
      oooooooooooooooooXooo
      ooooooooooo<ooooooooo
      oooooooooooXvXooXoooo
      oooooooooooooXXXoooXX
      ooooooooooooXXooXoXoo
      oooooooooooXoXooooooo
      ooooXooooooooXooXoooo
      XXXoXXXXoXXXoXoXoXXXo
      ooXoXooXoXoXoXXoooooX
      oo>ooooXoXoXoXooooooo
      oo>ooooXXooooXoooXooo
      ooXXooXXoooooXooXoXoo
      ooooXooXoooooXooooooo
      ooooXooXoooooXooXoXoo
      XXoXXvvXoooooXXXXoXXX
      oooXoooXooooooooooooo
      oooooXoXooooooooooooo
      oooXooXXooooooooooooo
    ]],
    140 => [[4, 5], %w[
      ooooooooooooXooooooooXXXXXXXXXooooooooooXXXXXXXoooo
      ooooooooooooXooooooooXXXXXXXXXooooooooooXXXXXXXoooo
      Xooooooooooo>ooooooooXXXXXXXXXXoooooooooXXXXXXXoooo
      oooooooooooo>ooooooooXXXXXXXXXooooooooooXXXXXXXoooo
      oooooooooooo>ooooooooXXXXXXXXXoooXXXXXXXXXXXXXXoooo
      oXXoooXooooo>ooooooooXXXXXXXXXoXXXXXXXXXXXXoooooooo
      oXXoooooooooXXXXXXXvvXXXXXXXXXoXXXXXoXXXXXXXXXXoooo
      oooooooooXXXXoooXXXooXXXXXXXXXoooXXoooXXXXXoooXXXoo
      oooooooooXoXXoooXXXooXXXXXXXXXoooXXooooXoXXoooXXXoo
      ooooooooXXoXXoooXoooXXXXXXXXXXoooXXoooXXoXXoooooooX
      ooooooooXoooXoooXoXooXXXXXXXXXooooooooXoooXoooooXoo
      oooXXXXXXoooXXXXXXoooXXXXXXXXXoooXXXXXXoooXoooXXooo
      ooo<ooooXoooooooXooooXXXXXXXXXooooXXXXXoooXoooXoooo
      ooo<ooooXooooXooXooooXXXXXXXXXooooXXXXXoooXXooXoooo
      ooo<ooooXoooXXvvXooooXXXXXXXXXooooooXXXoooXXXXXoooo
      XXXXooooXvvvXooooooooXXXXXXXXXooooooXXooooooooooooo
      oooooooo<ooooooooooooXXXXXXXXXooooooXXooooooooooooo
      oooooooo<ooooooooooooXXXXXXXXXooooooXXooooooooooooo
    ]],
    143 => [[2, 4], %w[
      XXXXXXXXXXXXXXoooooXooooooXoooooXXXXXXXXXooooooooooXXXXXXXXXoooooooXXXXXX
      XXXXXXXXXXXXXXoooooXooooooXoooooXXXXXXXXXooooooooooXXXXXXXXXoooooooooXXXX
      XXXXXXXXXXXXXXoooooXXXXXXXXoooooXXXXXXXXXooooooooooXXXXXXXXXXXXXXooXoXXXX
      XXXXXXXXXXXXXXoooooXooooooXoooooXXXXXXXXXooooooooooXXXXXXXXXoooooooXoooXX
      XXXXXXXXXXXXXXXoooXXooooooXoooooXXXXXXXXXooooooooooXXXXXXXXXoooooooXXXoXX
      XXXXXXXXooooooXoooooXoooooXoooooXXXXXXXXXooooooooooXXXXXXXXXooooooooooooX
      XXXXXXXXoooooXXooooXXXXXXXXXXXXXXXXXXXXXXoooooXXXXoooXXXXooXooooooooooooX
      XXXXXXoooooooXoooooXooooooXoooooXXXXXXXXXXXXXXXXXXXXoXXXXooXooooooooooooX
      XXXXXXoooooXoooXooooooooooXoooooXXXXXXXXXooooooooooXooXXXoooooooooooooooX
      XXXXXXoooooooXoooooXooooooXoooooXXXXXXXXXooooooooooooXXXXooXooooooooooooX
      XXXXXXooooooooXoooooXoooooXoooooXXXXXXXXXoooooooooooooXXXoooXoooooooooooX
      XXXXXXoooooooXoooooXooooooXoooooXXXXXXXXXoooooooooooooXXXooXooooooooooooX
      XXXXXXoooooooXoooooXXXXXXXXXXXXXXXXXXXXXXooooooooooooXXXXooXXXXXXXXXXXXXX
      XXXXXXoooooooXooooo<ooXooooooXooXXXXXXXXXooooooooooooXXXXooXXXXXXXXXXXXXX
      XXXXXXoooooXXXooooo<ooooooooooooXXXXXXXXXXXXXXXXoooXXXXXXooXXXXXXXXXXXXXX
      XoooXooooooooXooooo<oooooXooooooXXXXXXXXXoooXXXXoooooXXXXooXXXXXXXXXXXXXX
      XoooXooooooooXoooooXXooooooooooXXXXXXXXXXoooXooooooooXooooooXXXXXXXXXXXXX
      XooooXoooooooXXXXXXXoXoXXoooooooXXXXXXXXXooooXoooooooXXXXXXXXXXXXXXXXXXXX
      XooooooXooooo>oooooXooooooooooooXXXXXXXXXooooooXoooooXXXXXXXXXXXXXXXXXXXX
      XoooooXXooooo>oooooXooXXXoXoooooXXXXXXXXXooooooXoooooXXXXXXXXXXXXXXXXXXXX
      XooooooXooooo>oooooXXooXooooooXoXXXXXXXXXooooooXooXXXXXXXXXXXXXXXXXXXXXXX
      XXXXXXXXXXXvvXoooooXooXXXoooooooXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
      XXXXXXXXXXXooooooooXXooXXXXXXXXXXXXXXXXXXoooooooooXooooooooXXXXXXXXXXXXXX
      XXXXXXXXXXXoooooooooXoXo<ooooooXXXXXXXXXXoooooooooXoooooooooXXXXXXXXXXXXX
      XXXXXXXXXXXoooooooooXoXo<oooooooXXXXXXXXXoooooooooooooooooooXXXXXXXXXXXXX
      XXXXXXXXXXXooooooooXXoXoXXooooooXXXXXXXXXooooooooooooooooooXXXXXXXXXXXXXX
      XXXXXXXXXXXoooooooooooXo>oooooooXXXXXXXXXoooooooooooooooooooXXXXXXXXXXXXX
      XXXXXXXXXXXooooooooXoooo>oooooXoXXXXXXXXXoooooooooXooooooooXXXXXXXXXXXXXX
      XXXXXXXXXXXoooooooooXooo>oooooooXXXXXXXXXoooooooooXoooooooooXXXXXXXXXXXXX
    ]],
    104 => [[7, 19], %w[
      XXXXXXXXXXoooXXXXXXXXXXXX
      XXXXXXXXXXoooXXXXXXXXXXXX
      XXXXXXXXXXoooXXXXXXXXXXXX
      XXooooXXXoooooXoooXXoXXXX
      XooooooXXooooooooXXXooXXX
      XoXooooXXoooooooooooooXXX
      XooooooXXooXXXXoooooooXXX
      XooooooooXXXXooXoooXooXXX
      XoXXoXoooooooooXooXXooXXX
      XoXXooooooXoooooooooooXXX
      XooXXooooooooXXooooXXoXXX
      XooXXoXXXXXXXXXXoXXXXXXXX
      XoooooXXXXooooooXXXoooXXX
      XoooooooooooooooooooooXXX
      XoXXXoooooooXXooooooooXXX
      XoXXoooooooXXXooooXXooXXX
      XoooooooXXXXooooooXXooXXX
      XoooooXXXXooooooooooooXXX
      XXXXXXXXXXoooXXXXXXXXXXXX
    ]],
    :course1 => [[13, 17], %w[
      XXXXXXXXXXXXXXXXXX
      XXXXXXXXXXXXXXXXXX
      XXXXXoooooXooXXXXX
      XXXXXoooooooooooXX
      XXXooooXXXoooooXoX
      XXXooooXXooooooXoo
      XXXXXoooooooXooooo
      XXXXXXoooXooooXooo
      XXXXoooooXooooXooo
      XXXXXXoooXooooXooo
      XXXXXoooooooXooooo
      XXXooooXXooooooXoo
      XXXooooXXXoooooXoX
      XXXXXoooooooooooXX
      XXXXXoooooXooXXXXX
      XXXXXXXXXXXXXXXXXX
      XXXXXXXXXXXXXXXXXX
    ]],
    :course2 => [[44, 17], %w[
      XXXXXXXXXXXXXXXXXX
      XXXXXXXXXXXXXXXXXX
      XXooooooooooooooXX
      XXooooooXoooooXoXX
      XoXooXooXooXooooXX
      oooooooXXoooooooXX
      oooooXoooXooXooXXX
      ooXoXoooooooooXXXX
      ooooXoooooooXoXXXX
      ooooooooXXXXooooXX
      ooooXXXXXXooooooXX
      oooXoooooXooooooXX
      XooXooooooooXXXoXX
      XXoXooXoooooooooXX
      XXXXooooooooooooXX
      XXXXoooooooooXooXX
      XXooooXXooXoooooXX
      XXooooXXooooooooXX
      XXXXXXXXXXXXXXXXXX
    ]],
    :course3 => [[18, 33], %w[
      XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
      XXXXXXXXXXXXXXXXXoooooXXXXXXooooXXooooo
      XXXXXXXXXXXXXoooXoooooXoooXXXXXXXXXXXXX
      XXXXXXXXXXXXXoooooXXXoooooXXXXXXXXXXXXX
      XXXXXXoooooooooooooXoooooooooooooXXXXXX
      XXXXXXooXoooooXooooXooooXoooooXooXXXXXX
      XXXXXoooooXooooooooXooooooooXoooooXXXXX
      XXXXXoooooooXooooXoooXooooXoooooooXXXXX
      XXXXXooooXoooooooooXoooooooooXooooXXXXX
      XXXXXXoooXXXXoooXXXoXXXoooXXXXoooXXXXXX
      XXXXXXXXXXXoooooXXoooXXoooooXXXXXXXXXXX
      XXXXXXXXXoooooooXoooooXoooooooXXXXXXXXX
      XXXXXXXXXoooooXooXoooXooXoooooXXXXXXXXX
      XXXXXXXXXooXoooooooooooooooXooXXXXXXXXX
      XXXXXXXXXooooooXoooooooXooooooXXXXXXXXX
      XXXXXXXXXoooooooooooooooooooooXXXXXXXXX
      XXXXXXXXXXXXoooXXXoooXXXoooXXXXXXXXXXXX
      XXXXXXXXXXXXXXXXXoooooXXXXXXXXXXXXXXXXX
      XXXXXXXXXXXXXXXXXoooooXXXXXXXXXXXXXXXXX
      XXXXXXXXXXXXXXXXXoooooXXXXXXXXXXXXXXXXX
      XXXXXXXXXXXXXXXXXXoooXXXXXXXXXXXXXXXXXX
      XXXXXXXXXXXXXXXXXXoooXXXXXXXXXXXXXXXXXX
      XXXXXXXXXXXXXXXXXXoooXXXXXXXXXXXXXXXXXX
    ]],
    :kazan_a => [[10, 8], %w[
      oXoXXXooo
      oooXXoooo
      Xoooooooo
      ooXooooXo
      XXoooooXo
      XXooooooo
      oooXXXooX
      ooooXXooX
      oXoooooXX
      ooooXXXXX
      XoXooXXXo
      XoooXXXXo
      XXooXXooo
      XXXoXXooo
      XXXXXoooX
      XXXXXoooX
      XXXXXoooo
      XXXXXXooo
      XXXXXXooo
      XXXXXoooo
      XXXXXoooo
      XXXXooooo
      XXXXooooo
      XXXXXXooo
      XXXXXXooo
      XXXXXoooo
      XXXXooooo
      XXXXooooo
      XXXXXoXoX
      XooXXoooX
      XooXXoooX
      ooXoooooX
      XooooXooX
      XoooooooX
      XoooooooX
    ]],
    :kazan_b => [[28, 28], %w[
      oooXoooXX
      oooooooXX
      oooooooXo
      ooooooooo
      ooooooooo
      XXoooXXXo
      XXoXoXXXX
      XXoooXXXX
      XoooXooXX
      ooXooooXX
      oooooXXXX
      oooooXXXX
      XXooooXXX
      XXXooXXXX
      XXXXoXXXX
    ]],
    :kazan_c => [[21, 11], %w[
      XXXXXXXXXoooooooXoXXooooX
      XXXXXXXXXoooooooooXXooooX
      XXXXXXXXXXXoXXoooooooXXXX
      XXXXXXXXXXXXXXoooooooXXoX
      XXXXXXXXXXXXXXooooooooooX
      XXXXXXXXXXXXXXXXXoooooooX
      XXXXXXXXXXXXXXXXoXoXXoooX
      XXXXXXXXXXXXXXXXoooXXoXoX
      XXXXXXXXXXXXXXXXoooXoooXX
      XXXXXXXXXXXXXXXXooooXoooX
      XXXXXXXXXXXXXXXXXXXoooooX
      XXXXXXXooXXXXXXXXXXoXXoXX
      XXXXXXXoooXXXXXXooooXXooX
      XXXXXXXoooXXXXXXooooooooX
      XXXXXXXoooXXXXXXXXooooooX
      XXXXXXXoooXXXXXXXXooooXXX
      XXXXXXXoooXXXXXXXoooooXXX
      XXXXXXXoooXXXXXXoooXXXooX
      XXXXXXXoooXXXXXXoooXXoooX
      XXXXXXXoooXXXXXXooooooooX
      XXXXXXXoooXXXXXXXoooooooX
      XXXXXXXXoXXXXXXXXXXXXooXX
      XXoXXXXXoXXXXXXXXXooXooXX
      XoooXXoooXoXXXXXXXoooooXX
      XXoXXoooooooXXXXXXoXoooXX
      ooooooooooooooXXXXoooXoXX
      ooooooooooooooXooXoooooXX
      ooooooooooooooooooooXooXX
      oooooooooooooooooooooooXX
      oXXXXXX^^^XXXooooXXXXXXXX
      oXXXXXXooooXXooooXooXooXX
    ]],
    :kazan_d => [[33, 29], %w[
      XXXXXXXXXXXXXX
      XXXXoXXooXXXXX
      oooooooooXXXXX
      ooooXooooooooo
      XXXooooooXooXo
      XXXoooooXXoooo
      oooooXooXXoooo
      XXXXoXXXXXXXoo
      oooXoXXXXXXXoo
      oooooooXXXXooo
      ooXooXoXXXoooo
      oooXoooXXXoooX
      ooXXooXXXXoooX
      ooXXoooXXXooXX
    ]],
    :kazan_e => [[37, 13], %w[
      XXXXXXXXXXXXXXXooooooo
      XXXXXXXXXXXXXXooXXoooX
      XoooooooXXXXXoooXXoooX
      XoooooooooXXXoXXXXXooo
      XXXooooXooooooXXXXXooo
      XXXoXooooXooooXooXXXoo
      XXXoooXooooXXoooooXXoo
      oXXoooXXoooXXoooXooooo
      XoXoXoXXoooooooXXooooo
      XoooXooXXoooXXXXXXXXoo
      oooooooXXXooXXXXXXXXoo
    ]],
    :kazan_f => [[32, 8], %w[
      XXXXXXX
      XXXXXXX
      XoXXXXX
      ooooooX
      oooXXoX
      XooXXoo
      oXooooX
      oooooXo
      XXoooXo
      XXoXXXX
    ]],
    :kazan_g => [[10, 14], %w[
      oooooXXXXXXXXX
      oXXoXoXXXXoooo
      oXXooooooooooo
      ooooXXXXoXXXXX
      XoooXXoooXXXXX
      oooooooooXXXXX
      ooooooooooXXXX
    ]],
    :kazan_h => [[21, 36], %w[
      XoooooXXXXXXXXXXXXXX
      XoooooXXXXXXXXXooooX
      XooXXXXoooXooXXooooX
      oooXXXoooooooooXoooX
      XXooooooooooXXoXoXXX
      XXoooXooooXoXooooXXX
      XoooooXXXXooXoooooXX
      XoXoooXXXXooooXooooX
      XoooXoXXXXooooXXoooX
      XoooooXooXoXoooooXXX
      XXXXXooXoooXoXoooXXX
      XXXXXoooooooooXooooX
      XXXXXXXXXXXXXXXXXXXX
    ]]
  }.freeze
  # What each room holds: its boulders and rocks to break by their first tile, its sockets as [sensor, tile, the boulders it
  # takes], the tiles that lead elsewhere, those a boulder is carried from, its twin world, where the player comes in, the
  # tiles shut until a boulder gets to one, the courses done before it, whether a flame or a way out puts it all back, and
  # the pushes that take it off its way.
  HOLDS = {
    113 => { :rocks => { 1 => [2, 29] }, :breaks => { 9 => [1, 31], 6 => [12, 36], 7 => [16, 29], 8 => [20, 35] },
             :sockets => [[2, [16, 32], [1]]], :start => [0, 32] },
    136 => { :rocks => { 1 => [23, 6], 2 => [9, 19], 3 => [18, 17], 5 => [21, 12], 6 => [21, 14], 7 => [23, 15], 9 => [22, 11],
                         10 => [22, 12], 13 => [23, 16] },
             :breaks => { 4 => [21, 13], 8 => [21, 11], 11 => [23, 11], 12 => [23, 14] },
             :sockets => [[20, [11, 13], [1]], [24, [14, 16], [2]], [21, [17, 13], [3]]], :start => [7, 9],
             :doors => { [23, 21] => [19, 21] }, :pads => { [2, [5, 21]] => [14, 20] } },
    139 => { :rocks => { 1 => [7, 21], 3 => [8, 21], 6 => [21, 9], 7 => [21, 19], 10 => [15, 5], 11 => [20, 6] }, :breaks => {},
             :sockets => [[20, [14, 10], [1]], [8, [14, 16], [7]]], :start => [7, 9], :doors => { [9, 17] => [9, 17] },
             :pads => { [1, [5, 14]] => [7, 14] }, :time => { [9, 17] => [9, 16] } },
    140 => { :rocks => { 1 => [22, 7], 2 => [9, 19], 7 => [52, 7], 6 => [39, 19] }, :breaks => {}, :start => [7, 9],
             :sockets => [[9, [18, 13], [1]], [20, [10, 13], [2]]], :split => 30, :twins => { 1 => 7, 2 => 6 },
             :doors => { [14, 16] => [44, 16], [22, 20] => [52, 20], [12, 7] => [42, 7], [44, 16] => [14, 16],
                         [52, 20] => [22, 20], [42, 7] => [12, 7] } },
    143 => { :rocks => { 9 => [20, 16], 13 => [60, 16], 17 => [5, 14], 18 => [45, 14], 24 => [8, 21], 25 => [48, 21],
                         33 => [26, 22], 2 => [66, 22], 34 => [21, 30], 1 => [61, 30] }, :breaks => {}, :start => [18, 17],
             :sockets => [[35, [30, 7], [9]], [14, [46, 7], [18, 25]], [30, [46, 29], [18, 25, 1]], [10, [30, 29], [33]]],
             :split => 40, :twins => { 9 => 13, 17 => 18, 24 => 25, 33 => 2, 34 => 1 },
             :doors => { [21, 12] => [21, 12], [15, 12] => [15, 12], [26, 11] => [66, 11], [66, 11] => [26, 12],
                         [10, 18] => [50, 18], [50, 18] => [10, 18], [18, 29] => [58, 29], [58, 29] => [18, 29],
                         [44, 27] => [44, 22], [26, 13] => [32, 11], [30, 13] => [22, 8], [26, 8] => [32, 5], [24, 11] => [22, 4],
                         [24, 13] => [24, 4], [30, 11] => [24, 8], [24, 8] => [30, 11], [22, 8] => [30, 13], [32, 11] => [26, 13],
                         [32, 13] => [26, 4], [26, 4] => [32, 13], [32, 5] => [26, 8] },
             :pads => { [33, [30, 22]] => [30, 31], [17, [11, 9]] => [11, 7], [24, [11, 9]] => [11, 7] },
             :time => { [21, 12] => [19, 12], [15, 12] => [16, 12] } },
    104 => { :rocks => { 2 => [22, 33] }, :breaks => {}, :sockets => [[10, [18, 23], [2]]], :start => [18, 37], :flames => true },
    :course1 => { :map => 273, :rocks => { 9 => [29, 25] }, :breaks => {}, :sockets => [[10, [17, 25], [9]]], :start => [30, 25],
                  :flames => true },
    :course2 => { :map => 273, :rocks => { 1 => [45, 25] }, :breaks => {}, :sockets => [[25, [46, 34], [1]]], :start => [44, 25],
                  :flames => true, :over => [16] },
    :course3 => { :map => 273, :rocks => { 28 => [35, 36], 29 => [39, 36] }, :breaks => {}, :sockets => [[50, [37, 52], [28]]],
                  :start => [37, 34], :flames => true, :over => [16, 20],
                  :gates => { [28, [25, 40]] => [[41, 42], [42, 42], [43, 42]],
                              [29, [37, 42]] => [[31, 42], [32, 42], [33, 42], [36, 49], [37, 49], [38, 49]] } },
    :kazan30 => { :map => 123, :room => :kazan_a, :rocks => { 30 => [13, 10] }, :breaks => { 38 => [12, 10], 40 => [11, 17] },
                  :sockets => [[5, [13, 21], [30]]], :start => [11, 10], :flames => true },
    :kazan15 => { :map => 123, :room => :kazan_a, :rocks => { 15 => [16, 21] }, :breaks => {}, :sockets => [[6, [12, 41], [15]]],
                  :start => [17, 20], :flames => true, :off => [[16, 22, 8]] },
    :kazan16 => { :map => 123, :room => :kazan_b, :rocks => { 16 => [33, 30] }, :breaks => {}, :sockets => [[7, [32, 42], [16]]],
                  :start => [33, 29], :flames => true, :off => [[33, 31, 8]] },
    :kazan14 => { :map => 126, :room => :kazan_c, :rocks => { 14 => [41, 13] }, :breaks => { 12 => [39, 17], 13 => [40, 22] },
                  :sockets => [[22, [23, 34], [14]]], :start => [41, 12], :flames => true },
    :kazan2 => { :map => 127, :room => :kazan_d, :rocks => { 2 => [41, 32] }, :breaks => {}, :sockets => [[78, [34, 41], [2]]],
                 :start => [42, 32], :flames => true, :off => [[42, 32, 4], [41, 32, 4]] },
    :kazan2_west => { :map => 127, :room => :kazan_d, :rocks => { 2 => [41, 32] }, :breaks => {},
                      :sockets => [[78, [34, 41], [2]]], :start => [40, 32], :flames => true },
    :kazan6 => { :map => 127, :room => :kazan_e, :rocks => { 6 => [53, 19], 7 => [52, 19] }, :breaks => {},
                 :sockets => [[19, [38, 15], [6, 7]]], :start => [51, 20], :flames => true,
                 :off => [[52, 20, 8], [54, 19, 4], [53, 19, 4], [52, 19, 4], [50, 20, 8]] },
    :kazan20 => { :map => 127, :room => :kazan_f, :rocks => { 20 => [36, 15] }, :breaks => {}, :sockets => [[22, [33, 10], [20]]],
                  :start => [36, 16], :flames => true, :off => [[36, 14, 2]] },
    :kazan13 => { :map => 127, :room => :kazan_g, :rocks => { 13 => [18, 16] }, :breaks => {}, :sockets => [[24, [13, 19], [13]]],
                  :start => [19, 16], :flames => true },
    :kazan13_west => { :map => 127, :room => :kazan_g, :rocks => { 13 => [18, 16] }, :breaks => {},
                       :sockets => [[24, [13, 19], [13]]], :start => [17, 16], :flames => true },
    :kazan9 => { :map => 128, :room => :kazan_h, :rocks => { 9 => [37, 42] }, :breaks => {}, :sockets => [[7, [23, 45], [9]]],
                 :start => [38, 42], :flames => true, :off => [[37, 43, 8]] }
  }.freeze
  KAZAN = HOLDS.keys.select { |key| key.to_s =~ /kazan/ }.freeze
  LEDGES = { "v" => 2, "<" => 4, ">" => 6, "^" => 8 }.freeze
  WAYS = { :dir_down => 2, :dir_left => 4, :dir_right => 6, :dir_up => 8 }.freeze

  # The room played: the player's tile and the boulders' as the mod reads them.
  class Room
    attr_reader :hold, :map

    def initialize(test, room)
      @test = test
      @hold = HOLDS[room]
      @map = @hold[:map] || room
      (@x0, @y0), @rows = ROOMS[@hold[:room] || room]
      @time = nil
      @shut = (@hold[:gates] || {}).values.flatten(1)
      stand(@hold[:start])
    end

    def stand(at); $game_player.x, $game_player.y = at; end

    def me; [$game_player.x, $game_player.y]; end

    def rock(id); $game_map.events[id]; end

    def put(id, at); rock(id).x, rock(id).y = at; end

    def at(id); [rock(id).x, rock(id).y]; end

    def twin?; @hold[:split] && me[0] >= @hold[:split]; end

    def done?; @hold[:sockets].all? { |id, _at, _rocks| $game_self_switches[[@map, id, "A"]] }; end

    def tile(x, y)
      row = y >= @y0 ? @rows[y - @y0].to_s : ""
      x >= @x0 && x - @x0 < row.length ? row[x - @x0, 1] : "X"
    end

    def broken?(id); $game_self_switches[[@map, id, "A"]]; end

    # What stands on a tile: a boulder, a rock not broken yet or a gate still shut.
    def taken?(at)
      @shut.include?(at) || @hold[:rocks].keys.any? { |id| at(id) == at } || @hold[:breaks].any? { |id, there| there == at && !broken?(id) }
    end

    # Every tile the player can walk to, off the tiles that lead elsewhere.
    def reach
      seen = { me => true }
      todo = [me]
      until todo.empty?
        x, y = todo.pop
        PokeAccess::DIR_DELTA.each do |d, (dx, dy)|
          to = [x + dx, y + dy]
          next if taken?(to)
          to = LEDGES[tile(*to)] == d ? [x + dx * 2, y + dy * 2] : next if LEDGES[tile(*to)]
          next if tile(*to) != "o" || seen[to] || taken?(to) || (@hold[:doors] || {})[to]
          seen[to] = true
          todo.push(to)
        end
      end
      seen
    end

    # Walks to a tile, or beside it, after time sends the player back if there is no other way.
    def walk(at, beside = false)
      return door(at) if !beside && (@hold[:doors] || {})[at] == at && me != at
      spots = beside ? PokeAccess::DIR_DELTA.values.map { |dx, dy| [at[0] - dx, at[1] - dy] } : [at]
      hit = (seen = reach) && spots.find { |s| seen[s] }
      return stand(hit) if hit
      @test.assert @time, "no way to #{at.inspect} from #{me.inspect}, boulders #{@hold[:rocks].keys.map { |id| [id, at(id)] }.inspect}"
      time
      walk(at, beside)
    end

    def door(at)
      walk(at, true) unless me == at
      was = twin?
      @time = @hold[:time][at] if @hold[:time] && @hold[:time][at]
      stand(@hold[:doors][at])
      cross(was) if twin? != was
      settle
    end

    # The boulders of the world left taken over to the one entered.
    def cross(from_twin)
      by = from_twin ? -@hold[:split] : @hold[:split]
      @hold[:twins].each { |a, b| from_twin ? put(a, [at(b)[0] + by, at(b)[1]]) : put(b, [at(a)[0] + by, at(a)[1]]) }
    end

    # Time sends the player back: the temple's twin world takes the normal one's boulders, but for the north-east one.
    def time
      stand(@time)
      @time = nil
      return unless @hold[:twins]
      kept = at(13)
      cross(false)
      put(9, [kept[0] - 40, kept[1]])
      put(13, kept)
    end

    def leave
      return burnt if @hold[:flames]
      door(@hold[:doors].keys.find { |d| d[0] >= @hold[:split] && reach_beside?(d) }) if @map == 140 && twin?
      @time ? time : walk(@hold[:start]) if @map == 143
      walk(@map == 113 ? [0, 32] : @hold[:start])
      @hold[:rocks].each { |id, home| put(id, home) }
      stand(@hold[:start])
    end

    # A flame's touch: the player at the way in, the boulders on their first tiles and the gates shut.
    def burnt
      @hold[:rocks].each { |id, home| put(id, home) }
      @shut = (@hold[:gates] || {}).values.flatten(1)
      stand(@hold[:start])
    end

    def reach_beside?(at)
      seen = reach
      PokeAccess::DIR_DELTA.values.any? { |dx, dy| seen[[at[0] - dx, at[1] - dy]] } || me == at
    end

    def push(x, y, dir, n)
      walk([x, y])
      dx, dy = PokeAccess::DIR_DELTA[dir]
      n.times do |k|
        from = [x + dx * (k + 1), y + dy * (k + 1)]
        to = [from[0] + dx, from[1] + dy]
        id = @hold[:rocks].keys.find { |r| at(r) == from }
        @test.assert id, "no boulder on #{from.inspect}"
        @test.assert tile(*to) == "o" && !taken?(to) && !(@hold[:doors] || {})[to], "the boulder of #{from.inspect} is stuck"
        put(id, to)
        stand(from)
        settle
      end
    end

    # What the room's sensors do: open a gate, carry a boulder off a pad, count one on its socket.
    def settle
      (@hold[:gates] || {}).each { |(id, spot), tiles| @shut -= tiles if at(id) == spot }
      (@hold[:pads] || {}).each { |(id, pad), to| put(id, to) if at(id) == pad }
      @hold[:sockets].each { |id, socket, rocks| $game_self_switches[[@map, id, "A"]] = true if rocks.any? { |r| at(r) == socket } }
    end

    def save(from); walk(from); $game_switches[71] = true; $game_variables[59], $game_variables[60] = me; $game_variables[61] = @map; end

    def revert(from); walk(from); @time = nil; stand([$game_variables[59], $game_variables[60]]); end

    def out_of_twin; door(@hold[:doors].keys.find { |d| d[0] >= @hold[:split] && d != [44, 27] && reach_beside?(d) }); end
  end

  def setup
    super
    @map = $game_map.map_id
    @selfs = $game_self_switches
  end

  def teardown
    $game_self_switches = @selfs
    super
  end

  test "Yama's boulder gets to its tile by the hint, the rocks in its way broken first" do
    follow(room(113))
  end

  test "Yama's boulder pushed off its way is put back by leaving, and gets there" do
    r = room(113)
    r.push(1, 29, 6, 1)
    assert_includes info_key, t(:ks_o_yama_off)
    follow(r)
  end

  test "Kuukan's three boulders get to their sockets by the hint" do
    follow(room(136))
  end

  test "Kuukan says to leave and come back once its third boulder is pushed down the corridor it shuts" do
    r = room(136)
    [20, 24].each { |id| $game_self_switches[[136, id, "A"]] = true }
    r.push(18, 16, 2, 2)
    assert_includes info_key, t(:ks_o_kuukan_off)
    refute_includes info_key, t(:ks_push_leg, :x => 18, :y => 18, :n => 2, :dir => t(:dir_up))
    follow(r)
  end

  test "Kuukan's second boulder on the way out of its room is pushed off it" do
    r = room(136)
    r.stand([14, 18])
    r.put(2, [13, 16])
    follow(r)
  end

  test "Jikan's two boulders get to their sockets by the hint, one of them from inside the chamber it shuts" do
    follow(room(139))
  end

  test "Jikan starts over by the ladder with a boulder off its way, the timestamp of the chamber kept" do
    r = room(139)
    r.put(7, [21, 16])
    r.save([22, 13])
    r.put(7, [20, 17])
    assert_includes info_key, t(:ks_o_jikan_saved_hint)
    r.stand([7, 9])
    follow(r)
  end

  test "the way out of the room of Jikan's cyan gem goes by where its boulders and the player are" do
    r = room(139)
    out = lambda { PokeAccess::KeishouRuinPlans.jikan_gem_out }
    r.stand([24, 9])
    assert_includes out.call, leg(21, 10, :dir_up, 2)
    assert_includes out.call, t(:ks_o_jikan_gem_ledge)
    r.stand([22, 6])
    refute_includes out.call, leg(21, 10, :dir_up, 2)
    assert_includes out.call, leg(21, 6, :dir_left, 1)
    r.put(6, [20, 10])
    assert_includes out.call, t(:ks_o_jikan_gem_touch)
  end

  test "Hankoshi's two boulders get to their sockets by the hint, from one world to the other" do
    follow(room(140))
  end

  test "Hankoshi's first boulder pushed back up its corridor in the twin world is put back by leaving" do
    r = room(140)
    r.stand([53, 16])
    r.put(7, [53, 15])
    assert_includes info_key, t(:ks_o_hankoshi_off)
    follow(r)
  end

  test "Sakyu Temple's four boulders get to their sockets by the hint, and nothing is said once they are" do
    follow(room(143))
    refute_includes info_key.to_s, t(:ks_o_temple_off)
  end

  test "the temple's north-east boulder left in the way of its tiles is moved on, on 20, 12 and 22, 12" do
    [[20, 12], [22, 12]].each do |tile|
      r = room(143)
      r.put(9, tile)
      follow(r)
    end
  end

  test "the temple puts back by the ladder a boulder off its way, in the corner it is of" do
    [[17, [5, 13]], [24, [8, 22]], [34, [19, 30]], [33, [26, 21]]].each do |id, tile|
      r = room(143)
      r.put(id, tile)
      assert_includes info_key, t(:ks_o_temple_off)
      follow(r)
    end
  end

  test "the Fire Dream's boulder gets to its tile by the hint, and goes back once off its way" do
    follow(room(104))
    r = room(104)
    r.push(22, 34, 8, 1)
    assert_includes info_key, t(:ks_o_fire_off)
    follow(r)
  end

  test "each of Masao's three courses gets its boulder there by the hint, one after another" do
    [:course1, :course2, :course3].each { |course| follow(room(course)) }
  end

  test "Masao's courses say a boulder off its way goes back once a flame touches, at the cost of a try" do
    { :course1 => [[29, 26, 8]], :course2 => [[45, 24, 2]], :course3 => [[35, 35, 2], [36, 37, 4]] }.each do |course, pushes|
      r = room(course)
      pushes.each { |x, y, dir| r.push(x, y, dir, 1) }
      assert_includes info_key, t(:ks_o_fire_course_off)
      follow(r)
    end
  end

  test "each boulder of Kazan Mountain gets to its socket by the hint, from either side of it" do
    KAZAN.each { |key| on_foot(room(key)) { |r| follow(r) } }
  end

  test "Kazan Mountain says a boulder off its way goes back on leaving the map, and the hint starts over" do
    KAZAN.select { |key| HOLDS[key][:off] }.each do |key|
      on_foot(room(key)) do |r|
        r.hold[:off].each { |x, y, dir| r.push(x, y, dir, 1) }
        assert_includes info_key, t(*kazan_off(r)), key.to_s
        follow(r)
      end
    end
  end

  test "a plan asks for the item boulders move by before its first step while it is not in use, and no more once it is" do
    room(113)
    first = t(:ks_push_item, :item => "ItemSTRENGTHITEM")
    with_item do
      assert_includes info_key, PokeAccess.sentences([t(:ks_o_yama_hint), first, t(:ks_push_break, :x => 1, :y => 31)])
    end
    in_use { with_item { refute_includes info_key, first } }
  end

  test "the item is asked for in the twin world, on the mountain and on the way out of the cyan gem's room too" do
    first = t(:ks_push_item, :item => PokeAccess::FieldMoves.name(:STRENGTH))
    room(140).stand([53, 16])
    $game_map.events[7].y = 10
    assert_includes info_key, first
    on_foot(room(:kazan20)) { assert_includes info_key, first }
    r = room(139)
    [[24, 9], [22, 6]].each do |tile|
      r.stand(tile)
      assert_includes PokeAccess::KeishouRuinPlans.jikan_gem_out, PokeAccess.sentences([t(:ks_o_jikan_gem_room), first])
      in_use { refute_includes PokeAccess::KeishouRuinPlans.jikan_gem_out, first }
    end
  end

  test "nothing asks for the item off a plan, with no push left, nor in Masao's courses, whose start lets boulders be pushed" do
    first = t(:ks_push_item, :item => PokeAccess::FieldMoves.name(:STRENGTH))
    r = room(113)
    r.push(1, 29, 6, 1)
    refute_includes info_key, first
    r = room(139)
    $game_self_switches[[139, 20, "A"]] = true
    r.put(7, [21, 16])
    r.stand([22, 14])
    assert_includes info_key, t(:ks_o_jikan_save)
    refute_includes info_key, first
    [:course1, :course2, :course3].each do |course|
      room(course)
      refute_includes info_key, first
    end
  end

  private

  # Runs the block with the item the game's Advanced Items has handed Strength to.
  def with_item
    Object.send(:define_method, :pbCanUseItem) { |_config| true }
    Object.send(:private, :pbCanUseItem)
    Object.const_set(:AdvancedItemsFieldMoves, Module.new)
    AdvancedItemsFieldMoves.const_set(:STRENGTH_CONFIG, { :internal_name => :STRENGTHITEM, :active => true })
    yield
  ensure
    Object.send(:remove_const, :AdvancedItemsFieldMoves)
    Object.send(:remove_method, :pbCanUseItem)
  end

  # Runs the block with the item already used on the map.
  def in_use
    was = $PokemonMap
    $PokemonMap = Struct.new(:strengthUsed).new(true)
    yield
  ensure
    $PokemonMap = was
  end

  # Runs the block with the walks of the mod's planner taken over the room.
  def on_foot(room)
    planner = PokeAccess::Routes::Planner
    was = planner.method(:plan_from)
    planner.define_singleton_method(:plan_from) do |_fx, _fy, _level, tx, ty, *_onto|
      PokeAccess::Routes::Plan.new(room.reach[[tx, ty]] ? :walk : :none)
    end
    yield room
  ensure
    planner.define_singleton_method(:plan_from, was)
  end

  def kazan_off(room)
    x, y = room.hold[:rocks].values.first
    [:ks_volcano_rock_off, { :x => x, :y => y }]
  end

  # What the player does for each thing a hint says, by its key.
  def deeds(r)
    gone = %w[fire_off fire_course_off yama_off kuukan_off jikan_off jikan_saved_hint hankoshi_off temple_off temple_se_leave]
    middle = lambda { |tile| r.door(tile) if r.me[0].between?(16, 21) && r.me[1].between?(9, 20) }
    west = lambda { |tile| middle.call([15, 12]); r.door(tile) }
    north_east = lambda { middle.call([21, 12]); [[26, 13], [30, 13], [26, 8]].each { |d| r.door(d) }; r.walk([33, 7]) }
    list = {
      :ks_o_kuukan_plate => lambda { r.walk([7, 13], true); r.put(1, [9, 13]) }, :ks_o_kuukan_tile => lambda { r.door([23, 21]) },
      :ks_o_jikan_pocket => lambda { r.door([9, 17]) }, :ks_o_jikan_save => lambda { r.save([22, 13]) },
      :ks_o_jikan_revert_hint => lambda { r.revert([23, 20]) }, :ks_o_hankoshi_back => lambda { r.out_of_twin },
      :ks_o_hankoshi_count => lambda { r.out_of_twin },
      :ks_o_hankoshi_cross2 => lambda { r.door([[14, 16], [22, 20]].find { |d| r.reach_beside?(d) }) },
      :ks_o_temple_ne_in => lambda { middle.call([21, 12]); r.door([26, 11]) }, :ks_o_temple_ne_out => north_east,
      :ks_o_temple_nw_in => lambda { west.call([10, 18]) }, :ks_o_temple_sw_in2 => lambda { west.call([18, 29]) },
      :ks_o_temple_sw_in => lambda { west.call([18, 29]); r.door([44, 27]) }, :ks_o_temple_sw_corner => lambda { r.door([44, 27]) },
      :ks_o_temple_sw_plate => lambda { r.walk([49, 29], true); r.put(25, [48, 29]) },
      :ks_o_temple_se_save => lambda { r.save([30, 18]) }, :ks_o_temple_se_revert => lambda { r.revert([18, 11]) },
      :ks_o_temple_carry => lambda { r.door([50, 18]) }, :ks_o_temple_back => lambda { r.out_of_twin },
      :ks_o_temple_west => lambda { r.door([15, 12]) }, :ks_o_temple_ledge => lambda { r.walk([20, 18]) },
      :ks_o_temple_wait => lambda { r.time }
    }
    gone.each { |k| list["ks_o_#{k}".to_sym] = lambda { r.leave } }
    list[kazan_off(r)] = lambda { r.leave }
    list
  end

  # Does the first thing the info key asks, over and over, until the sockets are done.
  def follow(r)
    list = deeds(r)
    80.times do
      return assert(r.done?) if r.done?
      said = info_key.to_s
      found = legs_in(said).concat(breaks_in(said)).concat(crosses_in(said))
      list.each { |key, deed| (at = said.index(t(*key))) && found.push([at, lambda { deed.call }, key]) }
      refute_empty found, "nothing to do in: #{said}"
      _at, deed, *rest = found.min_by { |at, _deed, *_rest| at }
      case deed
      when :push then r.push(*rest)
      when :break then r.walk(rest, true); break_at(r, rest)
      when :cross then r.door(rest)
      else deed.call
      end
      World.next_frame
    end
    flunk "never done: #{info_key}"
  end

  def leg(x, y, way, n); t(:ks_push_leg, :x => x, :y => y, :n => n, :dir => t(way)); end

  # A line of the mod's as a pattern, its numbers taken out.
  def pattern(line); Regexp.new(Regexp.escape(line).gsub(/9\d\d/, "(\\d+)")); end

  # Every place a line comes in a text, as [where it starts, its numbers].
  def places(said, line)
    out = []
    said.scan(pattern(line)) { out.push([$~.begin(0), $~.captures.map { |n| n.to_i }]) }
    out
  end

  def legs_in(said)
    WAYS.map do |way, dir|
      one = places(said, leg(987, 965, way, 1)).map { |at, (x, y)| [at, :push, x, y, dir, 1] }
      one.concat(places(said, leg(987, 965, way, 943)).map { |at, (x, y, n)| [at, :push, x, y, dir, n] })
    end.flatten(1)
  end

  def breaks_in(said); places(said, t(:ks_push_break, :x => 987, :y => 965)).map { |at, (x, y)| [at, :break, x, y] }; end

  def crosses_in(said)
    places(said, t(:ks_o_hankoshi_cross, :x => 987, :y => 965)).map { |at, (x, y)| [at, :cross, x, y] }
  end

  def break_at(r, tile); $game_self_switches[[r.map, r.hold[:breaks].find { |_id, at| at == tile }[0], "A"]] = true; end

  # A room as the player finds it, with the assist on.
  def room(key)
    declare_puzzles
    map = HOLDS[key][:map] || key
    World.clear_events
    $game_self_switches = {}
    $game_switches[71] = false
    [55, 62, 63, 65].each { |i| $game_variables[i] = 0 }
    $game_map.map_id = map
    HOLDS[key][:rocks].each { |id, (x, y)| boulder(id, x, y) }
    (HOLDS[key][:over] || []).each { |id| $game_self_switches[[map, id, "B"]] = true }
    PokeAccess::Config.puzzle_assist = true
    PokeAccess::Caches.reset_all
    mechanics.forget
    Room.new(self, key)
  end

  class << self
    attr_accessor :declared
  end

  # Declares the profile's puzzles on their maps, loading its files once per process.
  def declare_puzzles
    self.class.declared ||= begin
      Harness.load_puzzles("keishou")
      all = mechanics.instance_variable_get(:@defs)
      HOLDS.map { |key, hold| hold[:map] || key }.uniq.map { |map| [map, all[map]] }
    end
    defs = mechanics.instance_variable_get(:@defs)
    self.class.declared.each { |map, list| defs[map] = list }
  end

  # The spoken text of an i18n key.
  def t(*args); PokeAccess::I18n.t(*args); end

  # The mechanics registry.
  def mechanics; PokeAccess::World::Mechanics; end

  # What the info key says on the map now.
  def info_key; PokeAccess::Info.map_text; end

  # A Strength boulder.
  def boulder(id, x, y)
    page = TestPage.new(:trigger => 1, :sprite => "Object boulder", :list => [TestCmd.new(355, ["pbPushThisBoulder"]), TestCmd.new(0, [])])
    $game_map.events[id] = TestGameEvent.new(:id => id, :x => x, :y => y, :name => "StrengthBoulder", :pages => [page])
    World.next_frame
  end
end
