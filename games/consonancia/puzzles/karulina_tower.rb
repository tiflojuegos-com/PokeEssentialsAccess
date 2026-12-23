# The Karulina Tower's rooms (maps 152 to 156), each shut by a door that a voice explains when used. Six levers of six
# colours, two at most pulled at once, where the hall's statue of Dialga and Palkia asks for the blue one (switch 126) and
# the pink one (127); 106 glass tiles to step on once each (variable 110), where a cracked tile or one of the eleven holes
# drops the player at (11, 22) and starts them over; seven dragon statues turned a quarter at each use, the door counting
# the right ones (variable 111); five crystal shards forged at an altar into a sword laid on another; and two rooms made
# alike by taking the books off a shelf, and moving a pot and a candlestick (variable 112, three).
module PokeAccess
  module CNKarulina
    LEVERS = { 3 => :cons_lever_blue, 6 => :cons_lever_green, 7 => :cons_lever_pink, 8 => :cons_lever_yellow,
               5 => :cons_lever_orange, 4 => :cons_lever_red }
    ASKED = [3, 7]
    GLASS = (1..106).to_a
    HOLES = (107..117).to_a
    # The columns and rows of the glass, floor all round it, and the column past which the room ends.
    GLASS_BOX = [5, 17, 12, 20]
    ROOM_EDGE = 18
    # The tile before the glass.
    GLASS_DOORSTEP = [11, 21]
    GLASS_START = [11, 20]
    GLASS_MOVES = "LLLLLLUUUUUUUURRRRRRRRRRRRDDLLLULDDDDLLLLLUUURDDRURDRUULULLLLLDDRDLDRDDRURRDRURRRUUURRDLDDDRUURDDDLLLLULD"
    STEPS = { "U" => [0, -1], "D" => [0, 1], "L" => [-1, 0], "R" => [1, 0] }
    # The ways off a glass tile: a direction's name and where it leads.
    SIDES = { :toward_down => [0, 1], :toward_left => [-1, 0], :toward_right => [1, 0], :toward_up => [0, -1] }
    # How many straight runs of the glass order the assist tells at once.
    LEGS = 3
    DRAGONS = { 1 => :DRAGONITE, 2 => :FLYGON, 3 => :GARCHOMP, 4 => :HAXORUS, 5 => :HYDREIGON, 6 => :GOODRA,
                7 => :DRAGAPULT }
    SHARDS = [2, 8, 9, 10, 12]

    # The glass tiles in the order that steps on every one once, from the one before the entrance.
    def self.glass_order
      @glass_order ||= begin
        at = GLASS_START
        out = [at]
        GLASS_MOVES.split("").each do |m|
          at = [at[0] + STEPS[m][0], at[1] + STEPS[m][1]]
          out.push(at)
        end
        out
      end
    end

    # The self switch of event id on map.
    def self.on?(map, id, letter = "A")
      $game_self_switches[[map, id, letter]] ? true : false
    end

    # A lever's name and whether it is pulled, label naming its colour.
    def self.lever_label(ev, label)
      t = PokeAccess::I18n
      [:cons_lever_state, { :lever => t.t(label), :state => t.t(on?(152, ev.id) ? :cons_lever_on : :cons_lever_off) }]
    end

    # The levers left pulled that the statue does not ask for.
    def self.wrong_levers
      LEVERS.keys.reject { |id| ASKED.include?(id) || !on?(152, id) }
    end

    # Whether lever id is the next to use: a wrong one to put back, or with none an asked one still up; none with the
    # door open.
    def self.lever_due?(id)
      return false if on?(152, 2)
      wrong = wrong_levers
      wrong.empty? ? ASKED.include?(id) && !on?(152, id) : wrong.include?(id)
    end

    # The assist's line for the levers: the wrong ones to put back first, else which to pull.
    def self.levers_hint
      wrong = wrong_levers
      return :cons_levers_hint if wrong.empty?
      [:cons_levers_wrong, { :list => wrong.map { |id| PokeAccess::I18n.t(LEVERS[id]) }.join(", ") }]
    end

    # The glass tiles cracked now, as [x, y].
    def self.cracked
      GLASS.map do |id|
        ev = $game_map.events[id]
        ev && on?(153, id) ? [ev.x, ev.y] : nil
      end.compact
    end

    # True once every glass tile is cracked or the north door has opened.
    def self.glass_done?
      $game_variables[110].to_i >= GLASS.size || on?(153, 118)
    end

    # True when (x, y) is in the block of glass and holes.
    def self.glass?(x, y)
      x0, x1, y0, y1 = GLASS_BOX
      x >= x0 && x <= x1 && y >= y0 && y <= y1
    end

    # The next tile of the order while what is cracked follows it and the player can still step on it: from the last
    # tile stepped on, or from the floor round the glass onto its edge; nil otherwise and once all are stepped on.
    def self.glass_next
      done = cracked.sort
      order = glass_order
      tile = order[done.size]
      return nil unless tile && order[0, done.size].sort == done
      here = [$game_player.x, $game_player.y]
      return tile if done.size > 0 && here == order[done.size - 1]
      edge?(tile) && !glass?(here[0], here[1]) ? tile : nil
    end

    # True for a glass tile with floor beside it.
    def self.edge?(tile)
      SIDES.values.any? { |dx, dy| !glass?(tile[0] + dx, tile[1] + dy) }
    end

    # The next straight runs of the order from the player's tile, as "6 left, 8 up, 12 right".
    def self.glass_legs(from)
      legs = []
      at = [$game_player.x, $game_player.y]
      glass_order[from..-1].each do |tile|
        step = [tile[0] - at[0], tile[1] - at[1]]
        if legs[-1] && legs[-1][0] == step
          legs[-1][1] += 1
        else
          break if legs.length == LEGS
          legs.push([step, 1])
        end
        at = tile
      end
      legs.map { |step, n| PokeAccess::Puzzles.offset_phrase(step[0] * n, step[1] * n) }.join(", ")
    end

    # The assist's line for the glass from the player's tile: the way to its room, the next runs of the order or the tile
    # to go in by, the way off once every tile is stepped on, or how to start over.
    def self.glass_hint
      return PokeAccess::CNWays.hint(:cons_glass_away) if $game_player.x > ROOM_EDGE
      n = cracked.size
      return glass_out if n >= GLASS.size
      tile = glass_next
      return :cons_glass_restart unless tile
      here = [$game_player.x, $game_player.y]
      return [:cons_glass_next, { :place => glass_legs(n) }] if n > 0 && here == glass_order[n - 1]
      place = PokeAccess::Puzzles.offset_phrase(tile[0] - here[0], tile[1] - here[1])
      [:cons_glass_enter, { :place => place }]
    end

    # The assist's line with every tile stepped on: the side to leave the glass by (none: only starting over is left), or
    # from the floor round it the door.
    def self.glass_out
      x = $game_player.x
      y = $game_player.y
      return :cons_glass_door unless glass?(x, y)
      dir = SIDES.keys.find { |d| !glass?(x + SIDES[d][0], y + SIDES[d][1]) }
      dir ? [:cons_glass_leave, { :dir => PokeAccess::I18n.t(dir) }] : :cons_glass_restart
    end

    # The tile the assist lists as the way on: the doorstep of the glass from the rooms before it, and from the floor
    # round it the tile to go in by, or the nearest cracked one where only starting over is left; nil on the glass and
    # with every tile stepped on.
    def self.glass_spot
      return nil if glass_done?
      x = $game_player.x
      y = $game_player.y
      return GLASS_DOORSTEP if x > ROOM_EDGE
      return nil if glass?(x, y)
      glass_next || cracked.select { |t| edge?(t) }.min_by { |t| (t[0] - x).abs + (t[1] - y).abs }
    end

    # The rule of the glass, left out with the assist once the player is past its first tile, whose line it would bury.
    def self.glass_rule
      PokeAccess::Puzzles.assist? && cracked.size > 1 ? nil : :cons_glass_rule
    end

    # The dragon a statue shows, as the game names it.
    def self.dragon(ev)
      PokeAccess::Data.species_name(DRAGONS[ev.id]).to_s
    end

    # The crystal shards picked up.
    def self.shards
      SHARDS.count { |id| on?(155, id) }
    end

    # The assist's line in the sword room, from what is left to do.
    def self.sword_hint
      return :cons_sword_hint_door if on?(155, 13)
      return :cons_sword_hint_place if on?(155, 7)
      shards >= SHARDS.size ? :cons_sword_hint_forge : :cons_sword_hint_shards
    end

    # The assist's line in the mirrored rooms: the first move left, from the books to the candlestick.
    def self.mirror_hint
      return :cons_mirror_hint_books unless on?(156, 10)
      return :cons_mirror_hint_pot unless on?(156, 16, "B")
      return :cons_mirror_hint_candle unless on?(156, 20, "B")
      :cons_mirror_hint_door
    end
  end
end

PokeAccess::Game.define("consonancia") do
  k = PokeAccess::CNKarulina
  assist = lambda { PokeAccess::Puzzles.assist? }

  mechanic(:state, 152) do
    k::LEVERS.each do |id, label|
      name id, lambda { |ev| k.lever_label(ev, label) }
      watch :self => [id, "A"], :label => label, :on => :cons_lever_on, :off => :cons_lever_off
    end
    both = lambda { $game_switches[126] && $game_switches[127] }
    open = lambda { k.on?(152, 2) }
    on_reach 14, { :text => 0 }, :cons_levers_colours
    k::LEVERS.each_key do |id|
      spot :event => id, :label => :puzzle_right_way, :assist => true, :when => lambda { k.lever_due?(id) }
    end
    phase lambda { assist.call && !open.call && !both.call }, :quiet => true, :hint => lambda { k.levers_hint }
    phase lambda { assist.call && !open.call }, :quiet => true, :hint => :cons_levers_door, :hidden => right_way(2)
    solved(nil, :quiet => true) { open.call }
  end

  mechanic(:grid, 153, :part => :glass) do
    auto
    tiles k::GLASS, :self => "A", :label => :cons_glass_tile, :count => :cons_glass_count,
                    :words => { true => :cons_glass_cracked, false => :cons_glass_whole }
    solved { k.glass_done? }
  end

  mechanic(:state, 153, :part => :glass_rule) do
    auto
    name k::HOLES, :cons_glass_hole
    avoid k::GLASS
    avoid k::HOLES, :assist => true
    spot :at => lambda { k.glass_spot }, :label => :puzzle_right_way, :onto => true, :assist => true
    on_glass = at(*k::GLASS_BOX)
    phase lambda { on_glass.call && !k.glass_done? }, :title => lambda { k.glass_rule }, :hint => lambda { k.glass_hint }
    phase lambda { assist.call && !k.glass_done? }, :quiet => true, :hint => lambda { k.glass_hint }
    phase lambda { assist.call && !k.on?(153, 118) }, :quiet => true, :hint => lambda { k.glass_hint },
                                                      :hidden => right_way(118)
    sent_back :cons_glass_reset, :to => [11, 22], :events => k::GLASS.dup.concat(k::HOLES)
    solved(nil, :quiet => true) { k.on?(153, 118) }
  end

  mechanic(:facing, 154) do
    statues(/\AEstatuasTorre[12]\z/, lambda { |ev| [:cons_dragon_statue, { :name => k.dragon(ev) }] })
    goals [12, 7] => 4, [12, 18] => 6, [12, 29] => 8, [25, 18] => 8, [38, 7] => 6, [38, 18] => 4, [38, 29] => 4
    solved(nil, :quiet => true) { $game_variables[111].to_i >= 7 || k.on?(154, 8) }
  end

  mechanic(:state, 154, :part => :rule) do
    phase lambda { assist.call && $game_variables[111].to_i < 7 }, :quiet => true, :hint => :cons_dragons_hint
    phase lambda { assist.call && !k.on?(154, 8) }, :quiet => true, :hint => :cons_dragons_door, :hidden => right_way(8)
    solved(nil, :quiet => true) { k.on?(154, 8) }
  end

  mechanic(:state, 155) do
    auto
    name 7, :cons_forge_altar
    name 13, :cons_sword_altar
    name k::SHARDS, :cons_crystal_shard, :assist => true
    count :cons_shards, :selfs => [k::SHARDS, "A"], :of => k::SHARDS.size, :assist => true
    spot :event => 1, :label => :puzzle_right_way, :assist => true, :when => lambda { k.on?(155, 13) && !k.on?(155, 1, "B") }
    phase lambda { assist.call && !k.on?(155, 1, "B") }, :quiet => true, :hint => lambda { k.sword_hint }
    solved(nil, :quiet => true) { k.on?(155, 1, "B") }
  end

  mechanic(:state, 156) do
    auto
    name [10, 11], :cons_bookshelf, :when => lambda { |_ev| !k.on?(156, 10) }
    name 14, :cons_pot
    name 18, :cons_candlestick
    name 16, :cons_pot_spot, :assist => true, :when => lambda { |_ev| k.on?(156, 14) && !k.on?(156, 16, "B") }
    name 20, :cons_candle_spot, :assist => true, :when => lambda { |_ev| k.on?(156, 18) && !k.on?(156, 20, "B") }
    spot :event => 9, :label => :puzzle_right_way, :assist => true,
         :when => lambda { $game_variables[112].to_i >= 3 && !k.on?(156, 9, "B") }
    phase lambda { assist.call && !k.on?(156, 9, "B") }, :quiet => true, :hint => lambda { k.mirror_hint }
    solved(nil, :quiet => true) { k.on?(156, 9, "B") }
  end
end
