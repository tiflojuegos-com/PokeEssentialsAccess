module PokeAccess
  # Mining and the Slot Machine as Essentials rewrote them after v22 (UI::MiningGame, UI::SlotMachine and their
  # visuals): the lines the readers of the older scenes say, read through the new classes' own accessors.
  module Minigames
    # The wall damage a mining tool deals when UI::MiningGame::HIT_DAMAGE does not list it, as the game takes it.
    UI_HIT_DAMAGE = 4
    # The wall damage per frame of the crack bar when UI::MiningGameCounter::HITS_PER_FRAME is absent.
    UI_CRACK_FRAME = 4

    # Notes the mining screen whose game starts, for its cursor, which only knows its own square, and reads the cursor.
    def self.ui_mining_start(screen)
      @mine_ui = screen
      ui_mining_cursor(screen.visuals.sprites[:cursor])
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Forgets the mining screen whose game ended and the wall it published.
    def self.ui_mining_end
      @mine_ui = nil
      unpublish
    end

    # The wall's width and height (UI::MiningGameVisuals::BOARD_WIDTH and BOARD_HEIGHT), else 13 by 10.
    def self.ui_mine_size
      [(PokeAccess.const_at("UI::MiningGameVisuals::BOARD_WIDTH") || 13).to_i,
       (PokeAccess.const_at("UI::MiningGameVisuals::BOARD_HEIGHT") || 10).to_i]
    end

    # What square (x, y) of the wall shows: its rock left or, once dug through, part of an item (one already dug out
    # said apart), iron or nothing; nil for a square the wall does not have.
    def self.ui_mining_tile(screen, x, y)
      layer = (screen.visuals.tile_depth(x, y) rescue nil)
      return nil if layer.nil?
      return PokeAccess::I18n.t(:mg_rock, :n => layer.to_i) if layer.to_i > 0
      thing = screen.thing_at_position(x, y)
      return PokeAccess::I18n.t(thing[1][3] ? :mg_tile_item_won : :mg_tile_item) if thing[0] == :item
      PokeAccess::I18n.t(thing[0] == :iron ? :mg_tile_iron : :mg_tile_clear)
    end

    # A mining tool as said: the pick, the hammer, or one a game adds by its own name.
    def self.ui_tool_name(tool)
      return PokeAccess::I18n.t(:mg_pick) if tool == :pick
      return PokeAccess::I18n.t(:mg_hammer) if tool == :hammer
      tool.to_s
    end

    # Voices the mining cursor (UI::MiningGameCursor) as it moves or changes tool while its game is played: the
    # square, what it shows and, with a new tool, the tool and its blows left; publishes the wall for the info key.
    def self.ui_mining_cursor(cursor)
      screen = @mine_ui
      return unless screen
      x, y = cursor.position.map { |v| v.to_i }
      tool = cursor.mode
      sig = [x, y, tool]
      prev = cursor.instance_variable_get(:@pa_mine)
      return if sig == prev
      cursor.instance_variable_set(:@pa_mine, sig)
      taken = prev.nil? || prev[2] != tool
      left = (taken && prev) ? ui_mining_left(screen, tool) : nil
      line = mining_cursor_line(y + 1, x + 1, ui_mining_tile(screen, x, y), taken ? ui_tool_name(tool) : nil, left)
      PokeAccess.speak(line, true, :menu)
      publish(screen.visuals, ui_mining_board(screen))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The blows of tool left before the wall caves in (its damage past UI::MiningGame::BOARD_HEALTH), the one that
    # brings it down included; nil once it has, or with no health to count against.
    def self.ui_mining_left(screen, tool)
      health = PokeAccess.const_at("UI::MiningGame::BOARD_HEALTH")
      return nil if health.nil?
      damage = ((PokeAccess.const_at("UI::MiningGame::HIT_DAMAGE") || {})[tool] || UI_HIT_DAMAGE).to_i
      hits = screen.hit_count.to_i
      return nil if damage <= 0 || hits > health.to_i
      (health.to_i - hits) / damage + 1
    end

    # The crack bar counted in its own frames: [the frames drawn so far, the frame count that caves the wall in].
    def self.ui_mine_cracks(screen)
      per = (PokeAccess.const_at("UI::MiningGameCounter::HITS_PER_FRAME") || UI_CRACK_FRAME).to_i
      health = (PokeAccess.const_at("UI::MiningGame::BOARD_HEALTH") || 0).to_i
      [screen.hit_count.to_i / per, health / per + 1]
    end

    # The dug-through squares of the wall by index (row * width + column): [those showing part of an item not yet dug
    # out, those showing iron, how many in all].
    def self.ui_mining_sights(screen)
      w, h = ui_mine_size
      items = []
      iron = []
      dug = 0
      (0...(w * h)).each do |pos|
        next unless (screen.visuals.tile_depth(pos % w, pos / w) rescue 1).to_i == 0
        dug += 1
        thing = screen.thing_at_position(pos % w, pos / w)
        if thing[0] == :item
          items.push(pos) unless thing[1][3]
        elsif thing[0] == :iron
          iron.push(pos)
        end
      end
      [items, iron, dug]
    end

    # The info key's line for the wall, as mining_board gives it.
    def self.ui_mining_board(screen)
      items, iron, dug = ui_mining_sights(screen)
      cracks, max = ui_mine_cracks(screen)
      mining_board_line(cracks, max, items, iron, dug, ui_mine_size[0])
    end

    # After a blow (UI::MiningGame#hit): the items it unearthed, what else came into sight and the square under the
    # cursor, then the blows left as the crack bar reaches a new block.
    def self.ui_mining_blow(screen)
      ui_mining_found(screen)
      ui_mining_after_hit(screen)
      ui_mining_wall(screen)
    end

    # Voices every item the game marked dug out (@items rows flagged [3]) since the last blow.
    def self.ui_mining_found(screen)
      won = (screen.instance_variable_get(:@items) || []).select { |it| it[3] }
      named = screen.instance_variable_get(:@pa_mine_named) || []
      fresh = won.reject { |it| named.any? { |n| n.equal?(it) } }
      return if fresh.empty?
      screen.instance_variable_set(:@pa_mine_named, won)
      line = mining_found_line(fresh.map { |it| ui_mining_item_name(screen, it[0][0]) })
      PokeAccess.speak(line, false, :menu) if line
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A buried item's name: the item's own, or for a Sphere, which is no item, the name the game pays it out under.
    def self.ui_mining_item_name(screen, id)
      items = PokeAccess.const_at("GameData::Item")
      return PokeAccess::Data.item_name(id) if items && items.exists?(id)
      screen.sphere_name(id, false)
    end

    # Voices, queued, what came into sight since the last blow and the square under the cursor; republishes the wall.
    def self.ui_mining_after_hit(screen)
      w = ui_mine_size[0]
      items, iron = ui_mining_sights(screen)
      x, y = screen.visuals.position.map { |v| v.to_i }
      line = mining_blow_line(screen, items, iron, y * w + x, ui_mining_tile(screen, x, y), w)
      PokeAccess.speak(line, false, :menu) if line
      publish(screen.visuals, ui_mining_board(screen))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Voices, queued, the blows of the tool in hand left before the wall caves in, on each new block of the crack bar
    # after the first (CRACK_BLOCK frames).
    def self.ui_mining_wall(screen)
      frames = (PokeAccess.const_at("UI::MiningGameCounter::HITS_IN_SEGMENT") || CRACK_BLOCK).to_i
      block = ui_mine_cracks(screen)[0] / frames
      return unless PokeAccess::Cursor.changed?(screen, :mine_wall, block) && block > 0
      left = ui_mining_left(screen, screen.tool)
      PokeAccess.speak(PokeAccess::I18n.t(:mg_wall_left, :n => left), false, :menu) if left
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Notes the slot machine whose game starts, for the pulse to poll, and voices its opening line.
    def self.ui_slot_start(screen)
      @slot_ui = screen
      credit = screen.credit
      publish(screen.visuals, slot_info_line(credit, screen.wager.to_i))
      line = slot_open_line(credit)
      PokeAccess.speak(line, false, :menu) if line
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Forgets the slot machine whose game ended and the line it published.
    def self.ui_slot_end
      @slot_ui = nil
      unpublish
    end

    # Polled each frame while a slot machine is played: the wager as a coin goes in, as slot_wager says it; the 0 of a
    # new round and the free spin's 3 (@replay, no coin in) are recorded, unsaid.
    def self.ui_slot_poll
      screen = @slot_ui
      return unless screen
      w = screen.wager.to_i
      return unless PokeAccess::Cursor.changed?(screen, :slot_wager, w)
      credit = screen.credit
      publish(screen.visuals, slot_info_line(credit, w))
      return if w <= 0 || screen.instance_variable_get(:@replay)
      PokeAccess.speak(slot_wager_line(w, credit), true, :menu)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A reel icon (:cherries, :low1...) by its place in the game's ICON_POSITION, the order SLOT_SYMBOLS names.
    def self.ui_slot_number(icon)
      (PokeAccess.const_at("UI::SlotMachineReel::ICON_POSITION") || {})[icon]
    end

    # Voices, queued, the centre icon a reel (UI::SlotMachineReel) lands on; one the table does not place by its name.
    def self.ui_slot_reel_stop(reel)
      icon = reel.shown_icons[1]
      n = ui_slot_number(icon)
      PokeAccess.speak(n.nil? ? icon.to_s : slot_symbol(n), false, :menu)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Voices a spin's result as slot_payout does; republishes the info key's line, the coins played spent.
    # param before the credit before change_score paid out
    # param wager the coins played, sampled before change_score
    def self.ui_slot_payout(screen, before, wager)
      after = screen.credit
      won = (before && after) ? after.to_i - before.to_i : 0
      replay = screen.instance_variable_get(:@replay) ? true : false
      lines, bonus = ui_slot_lines(screen, wager.to_i)
      PokeAccess.speak(slot_result_line(lines, bonus, won, replay, after), false, :menu)
      publish(screen.visuals, slot_info_line(after, 0))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # slot_lines over the screen's three reels (UI::SlotMachine#reels, icons top to bottom); none when an icon has no
    # place in the game's table.
    def self.ui_slot_lines(screen, wager)
      cols = screen.reels.map { |icons| icons.map { |icon| ui_slot_number(icon) } }
      return [[], 0] if cols.length < 3 || cols.flatten.any? { |n| n.nil? }
      slot_lines(cols, wager)
    end
  end
end

# Mining rewritten (UI::MiningGame, its cursor UI::MiningGameCursor), only where its visuals class exists: the game is
# noted for its cursor as it starts and forgotten as it ends, the cursor read once it moves or changes tool, and each
# blow read once dealt. Around, to read after each method.
if PokeAccess::Engine.has?("UI::MiningGameVisuals")
  PokeAccess::Hooks.around_hook("UI::MiningGame", :main, :optional => true) do |screen, nxt, _a|
    PokeAccess::Minigames.ui_mining_start(screen)
    begin; nxt.call; ensure; PokeAccess::Minigames.ui_mining_end; end
  end
  [:set_position, :set_tool].each do |meth|
    PokeAccess::Hooks.around_hook("UI::MiningGameCursor", meth, :optional => true) do |cursor, nxt, _a|
      ret = nxt.call
      PokeAccess::Minigames.ui_mining_cursor(cursor)
      ret
    end
  end
  PokeAccess::Hooks.around_hook("UI::MiningGame", :hit, :optional => true) do |screen, nxt, _a|
    ret = nxt.call
    PokeAccess::Minigames.ui_mining_blow(screen)
    ret
  end
end

# The Slot Machine rewritten (UI::SlotMachine, its reels UI::SlotMachineReel), only where its visuals class exists:
# the credit and keys as the game starts, the wager polled each frame, the reels as they start and as each lands,
# and the result once paid out, the credit sampled on both sides.
if PokeAccess::Engine.has?("UI::SlotMachineVisuals")
  PokeAccess::Hooks.around_hook("UI::SlotMachine", :main, :optional => true) do |screen, nxt, _a|
    PokeAccess::Minigames.ui_slot_start(screen)
    begin; nxt.call; ensure; PokeAccess::Minigames.ui_slot_end; end
  end
  PokeAccess::Frame.each_pulse { PokeAccess::Minigames.ui_slot_poll }
  PokeAccess::Hooks.before_hook("UI::SlotMachine", :start_spinning, :optional => true) do |_screen, _a|
    PokeAccess::Minigames.ui_slot_poll
    PokeAccess.speak(PokeAccess::Minigames.slot_spin_line, false, :menu)
  end
  PokeAccess::Hooks.around_hook("UI::SlotMachineReel", :stop_spinning, :optional => true) do |reel, nxt, _a|
    ret = nxt.call
    PokeAccess::Minigames.ui_slot_reel_stop(reel)
    ret
  end
  PokeAccess::Hooks.around_hook("UI::SlotMachine", :change_score, :optional => true) do |screen, nxt, _a|
    before = (screen.credit rescue nil)
    wager = (screen.wager rescue nil)
    begin; nxt.call; ensure; PokeAccess::Minigames.ui_slot_payout(screen, before, wager); end
  end
end
