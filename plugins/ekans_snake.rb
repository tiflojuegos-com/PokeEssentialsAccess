module PokeAccess
  # The Ekans snake minigame's setup menu (@index over @options, each Symbol named through Ekans_Game.option_name and
  # .rhs_text), its record table, its score and Sitrus Berry during the game, its pause and game-over panels, and what
  # the board shows from the snake's head: where the berry is and what it is about to crash into.
  module EkansSnake
    def self.row(scene)
      opts = PokeAccess.ivar(scene, :@options)
      i = PokeAccess.ivar(scene, :@index)
      return unless opts.is_a?(Array) && i.is_a?(Integer) && i >= 0 && i < opts.length
      c = opts[i]
      name = PokeAccess.clean((Ekans_Game.option_name(c) rescue "").to_s)
      return if name.empty?
      value = PokeAccess.clean((Ekans_Game.rhs_text(c) rescue "").to_s)
      text = value.empty? ? name : "#{name}, #{value}"
      PokeAccess::Cursor.announce(scene, :ekans_row, [i, value], true) { text }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The record table as one spoken block from the array the screen paints, its cells grouped into rows by y.
    def self.scores_text(positions)
      return nil unless positions.is_a?(Array)
      rows = {}
      order = []
      positions.each do |cell|
        t = PokeAccess.clean(cell[0].to_s)
        next if t.empty?
        y = cell[2]
        order.push(y) unless rows.key?(y)
        rows[y] ||= []
        rows[y].push(t)
      end
      return nil if order.empty?
      order.map { |y| rows[y].join(", ") }.join(". ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The Sitrus Berry's countdown, repainted each second with a sound tick: said once as the berry appears, queued
    # behind the score, with the seconds first painted and where it is. A spoken count each second would bury the score.
    def self.sitrus(scene, secs)
      n = secs.to_i
      return unless PokeAccess::Cursor.changed?(scene, :ekans_sitrus, n > 0) && n > 0
      time = "#{n} #{PokeAccess::I18n.t(:secs, :n => n)}"
      where = way_to(PokeAccess.ivar(scene, :@adapter), :sitrus)
      PokeAccess.speak([PokeAccess::I18n.t(:ekans_sitrus, :time => time), where].compact.join(", "), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The snake's headings as the game numbers them, each with its step and its word.
    HEADINGS = [[4, :dir_left], [6, :dir_right], [8, :dir_up], [2, :dir_down]]
    # How many tiles ahead a crash is told from.
    LOOK = 3

    # The signed steps from one place to another along a side of that size, the short way: the board wraps round.
    def self.steps(from, to, size)
      n = (to - from) % size
      n > size / 2 ? n - size : n
    end

    # How far a berry is from the head, as [across, down], or nil without one on the board.
    def self.offset(data, kind)
      at = data && (data.board || {}).to_a.find { |_tile, what| what == kind }
      return nil unless at
      head = data.snake.head
      [steps(head[0], at[0][0], ::Ekans_Game::BOARD_WIDTH), steps(head[1], at[0][1], ::Ekans_Game::BOARD_HEIGHT)]
    end

    # That distance in words, or nil.
    def self.way_to(data, kind)
      dx, dy = offset(data, kind)
      return nil if dx.nil?
      parts = []
      parts.push(PokeAccess::I18n.t(dx < 0 ? :moved_left : :moved_right, :n => dx.abs)) unless dx == 0
      parts.push(PokeAccess::I18n.t(dy < 0 ? :moved_up : :moved_down, :n => dy.abs)) unless dy == 0
      parts.join(", ")
    end

    # The Oran Berry and where it is, or nil.
    def self.berry_line(data)
      where = way_to(data, :oran)
      where && PokeAccess::I18n.t(:ekans_berry, :name => PokeAccess::Data.item_name(:ORANBERRY), :where => where)
    end

    # The steps left for the snake to crash on its heading, or nil past LOOK; with the headings that are open now. Its
    # tail gives up a tile a step, but the one after an Oran Berry.
    def self.crash(data)
      heading = data.snake.direction
      tile = data.snake.head
      tail = data.snake.body.reverse
      held = PokeAccess.ivar(data, :@ate_oran_berry) ? 2 : 1
      left = (1..LOOK).find do |n|
        tile = data.tile_after_direction(heading, tile)
        data.space_occupied?(tile[0], tile[1]) && !tail[0, [n - held, 0].max].include?(tile)
      end
      return nil if left.nil?
      open = HEADINGS.reject { |h, _word| h == heading || h == 10 - heading }
      open = open.reject { |h, _word| data.space_occupied?(*data.tile_after_direction(h)) }
      [left, open.map { |_h, word| PokeAccess::I18n.t(word) }]
    end

    # A crash ahead in words.
    def self.crash_line(left, open)
      free = open.empty? ? nil : PokeAccess::I18n.t(:ekans_open, :list => open.join(", "))
      PokeAccess.sentences([PokeAccess::I18n.t(:ekans_crash, :n => left), free])
    end

    # After each step: a crash that comes within LOOK on this heading, cutting in, or the berry as the snake draws level
    # with it, where it has to turn. The info key keeps both as they are now.
    def self.stepped(data)
      ahead = crash(data)
      berry = berry_line(data)
      PokeAccess::Info.set_info(:text, PokeAccess.sentences([berry, ahead && crash_line(*ahead)]))
      heading = data.snake.direction
      fresh = @heading != heading || @ahead.nil?
      @heading = heading
      @ahead = ahead
      return PokeAccess.speak(crash_line(*ahead), true) if ahead && fresh
      dx, dy = offset(data, :oran)
      level = heading == 4 || heading == 6 ? dx == 0 && dy != 0 : dy == 0 && dx != 0
      PokeAccess.speak(berry, true) if level && !dx.nil?
    end

    # A game starts or ends: nothing of the last one is kept.
    def self.forget
      @heading = nil
      @ahead = nil
      PokeAccess::Info.clear_text
    end
  end
end

# draw runs on open and on every move or value change; the value joins the dedup key, as a change keeps the index.
PokeAccess::Hooks.after_hook("Ekans_Interface_Main", :draw, :optional => true) do |scene, _r, _a|
  PokeAccess::EkansSnake.row(scene)
end

# Back from a game or the records on the same row and value: reset the dedup so the row is said again. A container,
# since the record screen it opens has its own hook.
PokeAccess::Hooks.after_hook("Ekans_Interface_Main", :do_action, :optional => true, :hook_container => true) do |scene, _r, _a|
  PokeAccess::Cursor.reset(scene, :ekans_row)
end

# The record table, read from get_text_pos: the constructor paints it and then blocks until a key.
PokeAccess::Hooks.after_hook("Ekans_Interface_Hiscores", :get_text_pos, :optional => true) do |_s, ret, _a|
  t = PokeAccess::EkansSnake.scores_text(ret)
  PokeAccess.speak(t, false) if t
end

# The pause and game-over panels, whose words exist only in their images: said in the mod's own (lang/).
PokeAccess::Hooks.before_hook("Ekans_Interface_Game", :do_pause_menu, :optional => true) do |_s, _a|
  PokeAccess.speak(PokeAccess::Verbosity.with_hint(PokeAccess::I18n.t(:ekans_pause), PokeAccess::I18n.t(:ekans_pause_hint)), true)
end
PokeAccess::Hooks.before_hook("Ekans_Interface_Game", :lose_game, :optional => true) do |scene, _a|
  n = (PokeAccess.ivar(scene, :@adapter).score rescue nil)
  PokeAccess.speak(PokeAccess::I18n.t(:ekans_gameover, :n => n.to_i), true)
end

# The score line (update_score_display) as painted, captured on each berry that changes it and as the game starts, when
# the next berry is already on the board: where that one is, after it.
PokeAccess::Hooks.around_hook("Ekans_Interface_Game", :update_score_display, :optional => true) do |scene, nxt, _a|
  ret = PokeAccess::PaintCapture.speak_around(:ekans_score, true) { nxt.call }
  berry = PokeAccess::EkansSnake.berry_line(PokeAccess.ivar(scene, :@adapter))
  PokeAccess.speak(berry, false) if berry
  ret
end

# Each step the snake takes, and the game's whole loop, after which nothing of it is kept.
PokeAccess::Hooks.after_hook("Ekans_Game_Data", :make_move, :optional => true) do |data, alive, _a|
  PokeAccess::EkansSnake.stepped(data) if alive
end
PokeAccess::Hooks.around_hook("Ekans_Interface_Game", :main_loop, :optional => true) do |_scene, nxt, _a|
  begin
    nxt.call
  ensure
    PokeAccess::EkansSnake.forget
  end
end

# The Sitrus Berry's countdown (set_sitrus_timer): painted as the berry appears and each second after, cleared at 0.
PokeAccess::Hooks.after_hook("Ekans_Interface_Game", :set_sitrus_timer, :optional => true) do |scene, _r, args|
  PokeAccess::EkansSnake.sitrus(scene, args[0])
end
