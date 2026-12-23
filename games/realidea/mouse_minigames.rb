# Keyboard routes for Realidea's mouse-only minigames: each input method is replaced whole (around, never
# calling through), with arrows moving a mod cursor and the accept key making the calls the clicks made.
module PokeAccess
  module ReaMouse
    # Says, queued, the keys a minigame is played with, which the game asks to play with the mouse.
    def self.say_keys(key)
      keys = PokeAccess::KeyHints.localize(PokeAccess::I18n.t(key))
      PokeAccess.speak(PokeAccess.sentences([PokeAccess::I18n.t(:rmg_keyboard), keys]), false)
    end

    # ---- The mansion's games (Cockteles, Perlita and the Gastly photos): an intro on a closed door, a verdict a
    # round and the result as a picture. ----

    # Runs an intro, which paints its instructions on the door and then the round's counters: these are said, queued,
    # as it ends, and the instructions by intro_poll while they show.
    # param keys the i18n key of the minigame's keys
    def self.intro(keys)
      @intro_keys = keys
      PokeAccess::PaintCapture.arm(:rmg_intro)
      yield
    ensure
      @intro_keys = nil
      PokeAccess.speak(PokeAccess::PaintCapture.text(PokeAccess::PaintCapture.take(:rmg_intro)), false)
    end

    # From the frame poller: the instructions an intro has just painted, then the minigame's keys.
    def self.intro_poll
      return unless @intro_keys && PokeAccess::PaintCapture.pending?(:rmg_intro)
      keys = @intro_keys
      @intro_keys = nil
      PokeAccess.speak(PokeAccess::PaintCapture.text(PokeAccess::PaintCapture.take(:rmg_intro)), true)
      say_keys(keys)
      PokeAccess::PaintCapture.arm(:rmg_intro)
    end

    # The rounds won and lost so far.
    def self.score(scene)
      [PokeAccess.ivar_i(scene, :@victorias), PokeAccess.ivar_i(scene, :@derrotas)]
    end

    # Says, queued, what a round asks for, and parks it for the info key until the player's choice.
    def self.ask(scene, line)
      PokeAccess.speak(line, false)
      PokeAccess::Minigames.publish(scene, line)
    end

    # As the game goes to resolve the player's choice: notes the wins before it, for verdict, and drops what the round
    # asked for.
    def self.choosing(scene)
      scene.instance_variable_set(:@access_wins_before, score(scene)[0])
      PokeAccess::Minigames.unpublish
    end

    # Says once the round the player's choice ended: hit or miss, the wins and the rounds played of tot.
    def self.verdict(scene, tot)
      before = PokeAccess.ivar(scene, :@access_wins_before)
      return if before.nil?
      scene.instance_variable_set(:@access_wins_before, nil)
      won, lost = score(scene)
      key = won > before ? :rmg_ck_hit : :rmg_ck_miss
      PokeAccess.speak(PokeAccess::I18n.t(key, :v => won, :n => won + lost, :tot => tot), true)
    end

    # The picture an outro slides in, victory from least wins up and defeat below, queued.
    def self.result(wins, least)
      PokeAccess.speak(PokeAccess::I18n.t(wins >= least ? :rmg_victory : :rmg_defeat), false)
    end

    # ---- Cockteles: four bottles, mix two, match the shown cocktail; 9 rounds. ----
    BOTTLES = [["rojo", :rmg_rojo], ["azul", :rmg_azul], ["amarillo", :rmg_amarillo], ["blanco", :rmg_blanco]]
    COCKTAILS = {
      "rojo2" => :rmg_ck_rojo2, "azul2" => :rmg_ck_azul2, "amarillo2" => :rmg_ck_amarillo2,
      "blanco2" => :rmg_ck_blanco2, "verde" => :rmg_verde, "morado" => :rmg_ck_morado,
      "naranja" => :rmg_ck_naranja, "rosa" => :rmg_ck_rosa, "pollo" => :rmg_ck_pollo,
      "celeste" => :rmg_ck_celeste
    }

    def self.cocktail_name(sel)
      k = COCKTAILS[sel.to_s]
      k ? PokeAccess::I18n.t(k) : sel.to_s
    end

    # The cocktail to make, once a round.
    def self.ck_target(scene)
      sel = PokeAccess.ivar(scene, :@seleccion)
      return if sel.nil? || !PokeAccess::Cursor.changed?(scene, :ck_target, score(scene))
      ask(scene, PokeAccess::I18n.t(:rmg_ck_target, :name => cocktail_name(sel)))
    end

    # As the bar opens: the first cocktail and the bottle the cursor starts on.
    def self.ck_open(scene)
      ck_target(scene)
      PokeAccess.speak(PokeAccess::I18n.t(BOTTLES[0][1]), false)
    end

    # Cocktails by keyboard: names each round's cocktail, LEFT/RIGHT walk the bottle row, C pours the focused bottle;
    # the verdict and score follow the game's own resolution.
    def self.ck_input(scene)
      ck_target(scene)
      idx = (scene.instance_variable_get(:@access_ck_idx) || 0).to_i
      moved = false
      if Input.trigger?(Input::LEFT)
        idx = (idx - 1) % BOTTLES.length
        moved = true
      elsif Input.trigger?(Input::RIGHT)
        idx = (idx + 1) % BOTTLES.length
        moved = true
      end
      if moved
        scene.instance_variable_set(:@access_ck_idx, idx)
        PokeAccess.speak(PokeAccess::I18n.t(BOTTLES[idx][1]), true)
      end
      if Input.trigger?(Input::C) && scene.instance_variable_get(:@intentos).to_i < 9
        color = BOTTLES[idx][0]
        player = scene.instance_variable_get(:@player)
        first = player.is_a?(Array) && player.empty?
        player.push(color)
        choosing(scene) unless first
        scene.send(:colorescopa)
        if first
          PokeAccess.speak(PokeAccess::I18n.t(:rmg_ck_poured, :name => PokeAccess::I18n.t(BOTTLES[idx][1])), true)
        else
          verdict(scene, 9)
        end
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # ---- Tresenraya: 3x3 board, the enemy answers inside the same frame. ----
    def self.ttt_cell(scene, r, c)
      return :yours if (scene.instance_variable_get(:@playpos)[r][c] rescue false)
      return :enemy if (scene.instance_variable_get(:@enempos)[r][c] rescue false)
      :free
    end

    def self.ttt_say_cell(scene, r, c, interrupt = true)
      st = ttt_cell(scene, r, c)
      k = st == :yours ? :rmg_ttt_yours : (st == :enemy ? :rmg_ttt_enemy : :rmg_ttt_free)
      PokeAccess.speak(PokeAccess::I18n.t(:rmg_ttt_cell, :row => r, :col => c, :state => PokeAccess::I18n.t(k)), interrupt)
    end

    # As the board opens: its keys and the cell the cursor starts on.
    def self.ttt_open(scene)
      say_keys(:rmg_ttt_keys)
      ttt_say_cell(scene, 2, 2, false)
    end

    # Tic-tac-toe by keyboard: arrows move a cell cursor over the 3x3 board, C plays the focused cell, and the
    # enemy's reply is announced by the cell it took.
    def self.ttt_input(scene)
      r = (scene.instance_variable_get(:@access_ttt_r) || 2).to_i
      c = (scene.instance_variable_get(:@access_ttt_c) || 2).to_i
      nr, nc = r, c
      nr -= 1 if Input.trigger?(Input::UP)
      nr += 1 if Input.trigger?(Input::DOWN)
      nc -= 1 if Input.trigger?(Input::LEFT)
      nc += 1 if Input.trigger?(Input::RIGHT)
      nr = 1 if nr < 1; nr = 3 if nr > 3
      nc = 1 if nc < 1; nc = 3 if nc > 3
      if nr != r || nc != c
        scene.instance_variable_set(:@access_ttt_r, nr)
        scene.instance_variable_set(:@access_ttt_c, nc)
        ttt_say_cell(scene, nr, nc)
      end
      r, c = nr, nc
      if Input.trigger?(Input::C) && scene.instance_variable_get(:@turno) == 0 &&
         ttt_cell(scene, r, c) == :free
        scene.instance_variable_get(:@sprites)["hueco#{r}_#{c}"].setBitmap("Graphics/Pictures/Tresenraya/cruz")
        scene.instance_variable_get(:@playpos)[r][c] = true
        scene.send(:comprobar)
        scene.instance_variable_set(:@turno, 1)
        PokeAccess.speak(PokeAccess::I18n.t(:rmg_ttt_placed, :row => r, :col => c), true)
      end
      if scene.instance_variable_get(:@turno) == 1 && scene.instance_variable_get(:@resultado) == 0
        before = snapshot_enemy(scene)
        scene.send(:turnoenemigo)
        played = enemy_diff(scene, before)
        PokeAccess.speak(PokeAccess::I18n.t(:rmg_ttt_enemy_move, :row => played[0], :col => played[1]), false) if played
      end
      scene.instance_variable_set(:@cerrar, 1) if Input.trigger?(Input::B)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    def self.snapshot_enemy(scene)
      e = scene.instance_variable_get(:@enempos)
      out = {}
      (1..3).each { |i| (1..3).each { |j| out[[i, j]] = (e[i][j] rescue false) } }
      out
    end

    def self.enemy_diff(scene, before)
      e = scene.instance_variable_get(:@enempos)
      (1..3).each do |i|
        (1..3).each { |j| return [i, j] if (e[i][j] rescue false) && !before[[i, j]] }
      end
      nil
    end

    # ---- Menuminior: already keyboard-driven, only mute. Difficulty rows are pictures. ----
    MM_ROWS = [:rmg_mm_easy, :rmg_mm_normal, :rmg_mm_hard]

    # As the menu opens: the next board says its keys, and the line of the one it follows is dropped.
    def self.mm_open
      @mg_keys = true
      PokeAccess::Minigames.unpublish
    end

    # Menuminior after its own input: the help overlay when it opens, else the difficulty row on a change and as the
    # help goes, with the keys the menu paints after its first. The overlay is up while its dark sheet shows.
    # param painted the rows the game's input painted this frame (the help overlay, on the frame it opens)
    def self.mm_after(scene, painted = nil)
      if (PokeAccess.sprite(scene, "negro").visible rescue false)
        PokeAccess::Cursor.reset(scene, :mm_sel)
        PokeAccess::Cursor.announce(scene, :mm_help, 1, true) { PokeAccess::PaintCapture.text(painted) }
        return
      end
      PokeAccess::Cursor.reset(scene, :mm_help)
      sel = scene.instance_variable_get(:@selec).to_i
      if PokeAccess::Cursor.changed?(scene, :mm_sel, sel) && MM_ROWS[sel]
        PokeAccess.speak(PokeAccess::I18n.t(MM_ROWS[sel]), true)
        mm_keys if PokeAccess::Cursor.changed?(scene, :mm_keys, true)
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The keys the menu paints at its foot, queued.
    def self.mm_keys
      return unless PokeAccess::Verbosity.hints?
      PokeAccess.speak(PokeAccess::KeyHints.localize(PokeAccess::I18n.t(:rmg_mm_keys)), false)
    end

    # ---- Miniorgame board: 10x9 falling grid; a cell speaks its colour and group size, a round its goal, a burst its
    # score once the board has settled. ----
    MG_COLORS = {
      "miniorrojo" => :rmg_rojo, "minioramarillo" => :rmg_amarillo, "miniorverde" => :rmg_verde,
      "miniorazul" => :rmg_azul, "miniorlila" => :rmg_lila
    }

    def self.mg_cell_text(scene, r, c)
      m = (scene.instance_variable_get(:@miniorsmatrix)[r][c] rescue nil)
      return PokeAccess::I18n.t(:rmg_mg_empty, :row => r + 1, :col => c + 1) if m.nil?
      ck = MG_COLORS[m.color.to_s]
      cname = ck ? PokeAccess::I18n.t(ck) : m.color.to_s
      n = (scene.send(:contar_vecinos, r, c, m.color) rescue 1)
      PokeAccess::I18n.t(:rmg_mg_cell, :color => cname, :n => n, :row => r + 1, :col => c + 1)
    end

    # The variable that holds the easy round's reward; the two harder ones' follow it.
    MG_REWARD = 77

    # The item the board shows under "Recompensa", which the round gives when it is won.
    def self.mg_reward(scene)
      name = PokeAccess::Data.item_name($game_variables[MG_REWARD + PokeAccess.ivar_i(scene, :@dificultad)])
      name.to_s.empty? ? nil : PokeAccess::I18n.t(:quest_reward, :what => name)
    end

    # Once, queued, as a round starts: the goal and counters repetir paints on its first frame ("¡Puedes dejarte hasta 5
    # Minior! Pts: 0. Restantes: 90") with the reward, the keys on the first round after the menu, and the focused cell.
    def self.mg_goal(scene)
      return unless PokeAccess::PaintCapture.pending?(:rmg_mg_goal)
      goal = PokeAccess::PaintCapture.take(:rmg_mg_goal)
      scene.instance_variable_set(:@access_mg_goal, PokeAccess.clean(goal.first))
      mg_publish(scene)
      PokeAccess.speak_clean(PokeAccess.sentences(goal.push(mg_reward(scene))), false)
      say_keys(:rmg_mg_keys) if @mg_keys
      @mg_keys = false
      PokeAccess.speak(mg_cell_text(scene, 9, 0), false)
    end

    # Both counters as the mod says them.
    def self.mg_score(scene)
      PokeAccess::I18n.t(:rmg_mg_score, :pts => PokeAccess.ivar_i(scene, :@total), :left => PokeAccess.ivar_i(scene, :@count))
    end

    # Parks for the info key the round's goal, as the game paints it, both counters and the reward.
    def self.mg_publish(scene)
      parts = [PokeAccess.ivar(scene, :@access_mg_goal), mg_score(scene), mg_reward(scene)]
      PokeAccess::Minigames.publish(scene, PokeAccess.sentences(parts))
    end

    # After a burst, whose miniors the game takes away over several frames while the rest fall: once the board is as it
    # was a frame before, the score and the cell the cursor is left on.
    def self.mg_settle(scene, r, c)
      was = PokeAccess.ivar(scene, :@access_mg_burst)
      return if was.nil?
      now = scene.instance_variable_get(:@miniorsmatrix).flatten
      return scene.instance_variable_set(:@access_mg_burst, now) unless was == now
      mg_counted(scene, mg_cell_text(scene, r, c))
    end

    # As the game finds no group left, which ends the round within the frame: the score of the burst that did it.
    def self.mg_over(scene)
      return if PokeAccess.ivar_i(scene, :@gameover) != 1 || PokeAccess.ivar(scene, :@access_mg_burst).nil?
      mg_counted(scene)
    end

    # Says a burst's score, queued, with what goes after it, and parks the counters it left.
    def self.mg_counted(scene, after = nil)
      scene.instance_variable_set(:@access_mg_burst, nil)
      mg_publish(scene)
      PokeAccess.speak(PokeAccess.sentences([mg_score(scene), after]), false)
    end

    # Minior board by keyboard: B closes and A resets (the game's own keys), arrows move a cell cursor, C bursts
    # the focused group; a cell names its colour and group size, and the score follows a burst.
    def self.mg_input(scene)
      mg_goal(scene)
      scene.instance_variable_set(:@cerrar, 1) if Input.trigger?(Input::B)
      scene.instance_variable_set(:@reset, 1) if Input.trigger?(Input::A)
      r = (scene.instance_variable_get(:@access_mg_r) || 9).to_i
      c = (scene.instance_variable_get(:@access_mg_c) || 0).to_i
      nr, nc = r, c
      nr -= 1 if Input.trigger?(Input::UP)
      nr += 1 if Input.trigger?(Input::DOWN)
      nc -= 1 if Input.trigger?(Input::LEFT)
      nc += 1 if Input.trigger?(Input::RIGHT)
      nr = 0 if nr < 0; nr = 9 if nr > 9
      nc = 0 if nc < 0; nc = 8 if nc > 8
      if nr != r || nc != c
        scene.instance_variable_set(:@access_mg_r, nr)
        scene.instance_variable_set(:@access_mg_c, nc)
        PokeAccess.speak(mg_cell_text(scene, nr, nc), true)
      end
      r, c = nr, nc
      if Input.trigger?(Input::C)
        m = (scene.instance_variable_get(:@miniorsmatrix)[r][c] rescue nil)
        if m && (scene.send(:contar_vecinos, r, c, m.color) rescue 0) > 1
          scene.send(:buscarvecinos, r, c, m.color)
          scene.instance_variable_set(:@access_mg_burst, true)
        else
          PokeAccess.speak(PokeAccess::I18n.t(:rmg_mg_no_group), true)
        end
      end
      mg_settle(scene, r, c)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # ---- Perlita: a shell game. The layout is said as the bags close, each shuffle as the two positions that swap and
    # the pearl to find once the game shows it; the pick is by position, never by bag, so the player tracks the pearls. ----
    PL_BAGS = { "sacoazul" => ["azul", :rmg_pl_azul], "sacoamarillo" => ["amarilla", :rmg_pl_amarilla],
                "sacorojo" => ["roja", :rmg_pl_roja] }
    PL_POS = [:rmg_pl_left, :rmg_pl_center, :rmg_pl_right]

    def self.pl_sorted(scene)
      sprites = scene.instance_variable_get(:@sprites)
      PL_BAGS.keys.map { |k| [sprites[k], k] }.select { |sp, _k| sp }.sort_by { |sp, _k| sp.x }
    end

    # The pearl to find, once a round.
    def self.pl_target(scene)
      return unless PokeAccess::Cursor.changed?(scene, :pl_target, score(scene))
      sk = scene.instance_variable_get(:@saquito).to_s
      pair = PL_BAGS.values.find { |resp, _key| resp == sk }
      ask(scene, PokeAccess::I18n.t(:rmg_pl_target, :color => pair ? PokeAccess::I18n.t(pair[1]) : sk))
    end

    # As the bags close over the pearls: their layout, queued behind the intro or the verdict of the round before, the
    # pearl to find going first with the puzzle assist on.
    def self.pl_layout(scene)
      pl_target(scene) if PokeAccess::Puzzles.assist?
      order = pl_sorted(scene)
      if order.length == 3
        names = order.map { |_sp, k| PokeAccess::I18n.t(PL_BAGS[k][1]) }
        PokeAccess.speak(PokeAccess::I18n.t(:rmg_pl_layout, :l => names[0], :c => names[1], :r => names[2]), false)
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    def self.pl_swap(scene, before)
      after_x = {}
      pl_sorted(scene).each { |sp, k| after_x[k] = sp.x }
      moved = before.keys.select { |k| before[k] != after_x[k] }
      return unless moved.length == 2
      ranks = before.values.sort
      a = ranks.index(before[moved[0]])
      b = ranks.index(before[moved[1]])
      a, b = b, a if a > b
      PokeAccess.speak(PokeAccess::I18n.t(:rmg_pl_swap, :a => PokeAccess::I18n.t(PL_POS[a]),
                                          :b => PokeAccess::I18n.t(PL_POS[b])), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Shell game by keyboard: as each round's shuffles end the bubble with the pearl to find comes up, and the pearl and
    # the focused position are said; LEFT/RIGHT walk the three bags by position, C opens the focused bag; its verdict
    # comes before the next round or, after the fifth, before the outro.
    def self.pl_input(scene)
      scene.instance_variable_get(:@sprites)["bocadillo"].visible = true
      scene.instance_variable_get(:@sprites)["bolabocadillo"].visible = true
      pl_target(scene)
      idx = (scene.instance_variable_get(:@access_pl_idx) || 1).to_i
      PokeAccess::Cursor.announce(scene, :pl_round, score(scene), false) { PokeAccess::I18n.t(PL_POS[idx]) }
      moved = false
      if Input.trigger?(Input::LEFT)
        idx -= 1; moved = true
      elsif Input.trigger?(Input::RIGHT)
        idx += 1; moved = true
      end
      idx = 0 if idx < 0; idx = 2 if idx > 2
      if moved
        scene.instance_variable_set(:@access_pl_idx, idx)
        PokeAccess.speak(PokeAccess::I18n.t(PL_POS[idx]), true)
      end
      if Input.trigger?(Input::C)
        order = pl_sorted(scene)
        pick = order[idx]
        if pick
          choosing(scene)
          scene.instance_variable_set(:@respuesta, PL_BAGS[pick[1]][0])
          scene.send(:abrirsaquito)
        end
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # ---- Unowngame: a balance of Roman-numeral Unown to equalise; only a piece's side matters, so the
    # keyboard moves it across in one frame (pick, relocate, score). ----
    UNOWN = [["M", 3, 1000], ["D", 4, 500], ["C", 4, 100], ["L", 2, 50], ["X", 1, 10], ["V", 2, 5], ["I", 2, 1]]

    def self.un_pieces(scene)
      sprites = scene.instance_variable_get(:@sprites)
      out = []
      UNOWN.each do |letter, count, value|
        count.times do |i|
          key = (letter == "X") ? "X" : "#{letter}#{i}"
          sp = sprites[key]
          out.push([key, letter, value, sp]) if sp && !(sp.disposed? rescue false)
        end
      end
      out
    end

    def self.un_side(scene, sp)
      lim = scene.instance_variable_get(:@limite).to_i
      sp.x >= lim ? :right : :left
    end

    def self.un_say(scene, piece, interrupt = true)
      side = un_side(scene, piece[3]) == :right ? :rmg_un_right : :rmg_un_left
      PokeAccess.speak(PokeAccess::I18n.t(:rmg_un_piece, :letter => piece[1], :value => piece[2],
                                          :side => PokeAccess::I18n.t(side)), interrupt)
    end

    # Both sides' sums, as the balance paints them over it.
    def self.un_totals(scene, interrupt)
      PokeAccess.speak(PokeAccess::I18n.t(:rmg_un_totals, :right => PokeAccess.ivar_i(scene, :@puntuacion1),
                                          :left => PokeAccess.ivar_i(scene, :@puntuacion2)), interrupt)
    end

    # As the balance opens: its keys, both sums and the piece the cursor starts on.
    def self.un_open(scene)
      say_keys(:rmg_un_keys)
      un_totals(scene, false)
      piece = un_pieces(scene).first
      un_say(scene, piece, false) if piece
    end

    # Unown puzzle by keyboard: left/up and right/down walk the pieces, C moves the focused one to the other side
    # and says both scores, A says them again.
    def self.un_input(scene)
      pieces = un_pieces(scene)
      return if pieces.empty?
      idx = (scene.instance_variable_get(:@access_un_idx) || 0).to_i % pieces.length
      moved = false
      if Input.trigger?(Input::LEFT) || Input.trigger?(Input::UP)
        idx = (idx - 1) % pieces.length
        moved = true
      elsif Input.trigger?(Input::RIGHT) || Input.trigger?(Input::DOWN)
        idx = (idx + 1) % pieces.length
        moved = true
      end
      if moved
        scene.instance_variable_set(:@access_un_idx, idx)
        un_say(scene, pieces[idx])
      end
      if Input.trigger?(Input::C)
        piece = pieces[idx]
        sp = piece[3]
        lim = scene.instance_variable_get(:@limite).to_i
        scene.instance_variable_set(:@seleccion, sp)
        scene.instance_variable_set(:@guardarx, sp.x)
        sp.x = (sp.x >= lim) ? (lim - 120) : (lim + 120)
        scene.send(:puntuacion)
        scene.instance_variable_set(:@seleccion, nil)
        p1 = scene.instance_variable_get(:@puntuacion1).to_i
        p2 = scene.instance_variable_get(:@puntuacion2).to_i
        PokeAccess.speak(PokeAccess::I18n.t(:rmg_un_moved, :letter => piece[1], :right => p1, :left => p2), true)
      end
      un_totals(scene, true) if Input.trigger?(Input::A)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("realidea") do
  poll_each_frame { PokeAccess::ReaMouse.intro_poll }
  around("Cockteles", :intro) { |_s, nxt, _a| PokeAccess::ReaMouse.intro(:rmg_ck_keys) { nxt.call } }
  before("Cockteles", :actu) { |s, _a| PokeAccess::ReaMouse.ck_open(s) }
  around("Cockteles", :input) { |s, _nxt, _a| PokeAccess::ReaMouse.ck_input(s) }
  before("Cockteles", :outro) do |s, _a|
    PokeAccess::ReaMouse.verdict(s, 9)
    PokeAccess::ReaMouse.result(PokeAccess::ReaMouse.score(s)[0], 5)
  end
  before("Tresenraya", :actu) { |s, _a| PokeAccess::ReaMouse.ttt_open(s) }
  around("Tresenraya", :input) { |s, _nxt, _a| PokeAccess::ReaMouse.ttt_input(s) }
  before("Miniorgame", :repetir) { |_s, _a| PokeAccess::PaintCapture.arm(:rmg_mg_goal) }
  around("Miniorgame", :input) { |s, _nxt, _a| PokeAccess::ReaMouse.mg_input(s) }
  after("Miniorgame", :comprobarGO) { |s, _r, _a| PokeAccess::ReaMouse.mg_over(s) }
  before("Unowngame", :actu) { |s, _a| PokeAccess::ReaMouse.un_open(s) }
  around("Unowngame", :input) do |s, _nxt, _a|
    PokeAccess::ReaMouse.un_input(s)
  end
  around("Perlita", :intro) { |_s, nxt, _a| PokeAccess::ReaMouse.intro(:rmg_pl_keys) { nxt.call } }
  around("Perlita", :input) { |s, _nxt, _a| PokeAccess::ReaMouse.pl_input(s) }
  after("Perlita", :escogersaquito) { |s, _r, _a| PokeAccess::ReaMouse.pl_layout(s) }
  before("Perlita", :cerrarsaquitos) { |s, _a| PokeAccess::ReaMouse.verdict(s, 5) }
  before("Perlita", :outro) do |s, _a|
    PokeAccess::ReaMouse.verdict(s, 5)
    PokeAccess::ReaMouse.result(PokeAccess::ReaMouse.score(s)[0], 3)
  end
  kernel("outrogastly") { |_a, _r| PokeAccess::ReaMouse.result($game_variables[96].to_i, 5) }
  around("Perlita", :moversaquitos) do |s, nxt, _a|
    before = {}
    PokeAccess::ReaMouse.pl_sorted(s).each { |sp, k| before[k] = sp.x }
    begin
      nxt.call
    ensure
      PokeAccess::ReaMouse.pl_swap(s, before)
    end
  end
  before("Menuminior", :updateloop) { |_s, _a| PokeAccess::ReaMouse.mm_open }
  around("Menuminior", :input) do |s, nxt, _a|
    PokeAccess::PaintCapture.arm(:rmg_mm_help)
    begin
      nxt.call
    ensure
      PokeAccess::ReaMouse.mm_after(s, PokeAccess::PaintCapture.take(:rmg_mm_help))
    end
  end
end
