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
    GLASS = (1..106).to_a
    HOLES = (107..117).to_a
    GLASS_START = [11, 20]
    GLASS_MOVES = "LLLLLLUUUUUUUURRRRRRRRRRRRDDLLLULDDDDLLLLLUUURDDRURDRUULULLLLLDDRDLDRDDRURRDRURRRUUURRDLDDDRUURDDDLLLLULD"
    STEPS = { "U" => [0, -1], "D" => [0, 1], "L" => [-1, 0], "R" => [1, 0] }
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

    # The assist's line for the glass: where the next tile of the order lies, or how to start over.
    def self.glass_hint
      done = cracked.sort
      order = glass_order
      return :cons_glass_restart unless order[0, done.size].sort == done
      return :cons_glass_door if done.size >= order.size
      tile = order[done.size]
      place = PokeAccess::Puzzles.offset_phrase(tile[0] - $game_player.x, tile[1] - $game_player.y)
      [:cons_glass_next, { :place => place }]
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
    phase lambda { assist.call && !open.call && !both.call }, :quiet => true, :hint => :cons_levers_hint,
                                                               :hidden => right_way(3, 7)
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
    on_glass = at(5, 17, 12, 20)
    phase lambda { on_glass.call && !k.glass_done? }, :title => :cons_glass_rule, :hint => lambda { k.glass_hint }
    phase lambda { assist.call && !k.on?(153, 118) }, :quiet => true, :hint => lambda { k.glass_hint }
    sent_back :cons_glass_reset, :to => [11, 22], :events => k::GLASS.dup.concat(k::HOLES)
    solved(nil, :quiet => true) { k.on?(153, 118) }
  end

  mechanic(:facing, 154) do
    statues(/\AEstatuasTorre[12]\z/, lambda { |ev| [:cons_dragon_statue, { :name => k.dragon(ev) }] })
    goals [12, 7] => 4, [12, 18] => 6, [12, 29] => 8, [25, 18] => 8, [38, 7] => 6, [38, 18] => 4, [38, 29] => 4
    solved(nil, :quiet => true) { $game_variables[111].to_i >= 7 }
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
    phase lambda { assist.call && !k.on?(156, 9, "B") }, :quiet => true, :hint => lambda { k.mirror_hint }
    solved(nil, :quiet => true) { k.on?(156, 9, "B") }
  end
end
